"""Compara a leitura do ObraSoft com as máquinas do Vistto e gera a migração + os SQL dos documentos.
Uso: python3 obrasoft_sync.py <prefixo_arquivos_obrasoft> <arquivo_vistto> <AAAA-MM-DD> <HHhMM> <num_migracao>
"""
import json, glob, re, sys, collections, os

def junta(prefixo):
    parts = {}
    for f in glob.glob(prefixo + '*'):
        raw = open(f).read()
        try: txt = ''.join(x.get('text', '') for x in json.loads(raw))
        except Exception: txt = raw
        m = re.search(r'@@(\d)@@', txt)
        if not m: continue
        s = txt[m.end():]; parts[int(m.group(1))] = s[:s.index('@@FIM@@')]
    full = ''.join(parts[k] for k in sorted(parts))
    try: return json.loads(full)
    except Exception: return json.loads(json.loads('"' + full + '"'))

def le_vistto(arq):
    raw = open(arq).read()
    try: txt = ''.join(x['text'] for x in json.loads(raw))
    except Exception: txt = raw
    s = txt[txt.index('@@E@@') + 5:txt.index('@@FIM@@')]
    try: return json.loads(s)
    except Exception: return json.loads(json.loads('"' + s + '"'))

def main():
    pref, varq, dia, hora, num = sys.argv[1:6]
    BANCO = '/home/claude/vistto-app/banco'
    O = junta(pref); V = le_vistto(varq); E = V['e']
    json.dump(O, open(f'{BANCO}/obrasoft/obrasoft-docs-{dia}.json', 'w'), ensure_ascii=False)
    C = {c['id']: c['t'] for c in O['controles']}
    lido = f"{dia[8:10]}/{dia[5:7]}/{dia[:4]} {hora}"; hh, mm = hora.split('h'); ts = f'{dia}T{hh}:{mm}:00-03:00'
    q = lambda s: "'" + s.replace("'", "''") + "'"
    segs = lambda s: [p.strip().upper() for p in s.split('/')]
    tipoC = {}
    for x in E:
        if x.get('origem') and 'Controle de Vencimentos · ' in x['origem']:
            c = x['origem'].split('Controle de Vencimentos · ')[1].split(' (lido')[0]; tipoC.setdefault(c, x['tipo'])
    porDesc = collections.defaultdict(list); porSeg = collections.defaultdict(list)
    for x in E:
        porDesc[x['descricao'] or ''].append(x)
        for p in segs(x['descricao'] or '')[1:]:
            if len(p) >= 5: porSeg[p].append(x)
    def escolhe(cands, ctrl):
        cands = list({c['id']: c for c in cands}.values())
        if len(cands) == 1: return cands[0]
        tp = tipoC.get(ctrl); m = [c for c in cands if c['tipo'] == tp]
        if len(m) == 1: return m[0]
        at = [c for c in (m or cands) if c['ativo']]
        return at[0] if len(at) == 1 else None
    ups, ins, mapa, novas, mudou, ambig = [], [], [], [], [], []
    usados = set()
    for it in O['itens']:
        r = it['ref']; ctrl = C[it['ctrl']]
        if not r: continue
        org = f"ObraSoft · Controle de Vencimentos · {ctrl} (lido em {lido})"
        ex = porDesc.get(r, [])
        if ex:
            e = escolhe(ex, ctrl)
            if e: mapa.append((it, e['id'])); usados.add(e['id'])
            if e and not e['ativo']: ups.append(f"update public.equipamentos set ativo = true, origem = {q(org)} where id = {q(e['id'])};"); mudou.append((ctrl, e['descricao'], r, 'reativada'))
            continue
        cand = [c for p in segs(r)[1:] if len(p) >= 5 for c in porSeg.get(p, [])]
        e = escolhe(cand, ctrl) if cand else None
        if not e and cand and len(segs(r)) > 1:
            pl = [c for c in {c['id']: c for c in cand}.values() if segs(r)[1] in segs(c['descricao'] or '')]
            if len(pl) == 1: e = pl[0]
        if e:
            mapa.append((it, e['id'])); usados.add(e['id'])
            ups.append(f"update public.equipamentos set descricao = {q(r)}, origem = {q(org)}, ativo = true where id = {q(e['id'])};"); mudou.append((ctrl, e['descricao'], r, 'descrição'))
        elif cand: ambig.append((ctrl, r, [c['id'] for c in cand]))
        else:
            s = segs(r); modelo = r.split('/')[0].strip(); placa = s[1] if len(s) > 1 else s[0]
            pref = next((p for p in s[1:] if re.match(r'^[A-Z]{1,4}-\d', p)), placa)
            nid = 'eq-' + re.sub(r'[^a-z0-9]+', '-', placa.lower()).strip('-'); tp = tipoC.get(ctrl)
            if not tp: ambig.append((ctrl, r, ['tipo do controle desconhecido'])); continue
            mapa.append((it, nid)); novas.append((ctrl, r))
            ins.append(f"insert into public.equipamentos (id, tipo, prefixo, modelo, serie, descricao, ativo, origem) values ({q(nid)}, {q(tp)}, {q(pref)}, {q(modelo)}, {q(placa)}, {q(r)}, true, {q(org)}) on conflict (id) do nothing;")
    orefs = set(it['ref'] for it in O['itens'] if it['ref'])
    sairam = [x for x in E if x['ativo'] and x['id'] not in usados and x['descricao'] not in orefs and (x.get('origem') or '').startswith('ObraSoft')]
    sql = f"""-- Vistto · migração {num}: máquinas com a leitura do ObraSoft de {lido} (só leitura no ObraSoft)
begin;
{chr(10).join(ups)}
{chr(10).join(ins)}
select (select count(*) from public.equipamentos where ativo) as ativas_agora, (select count(*) from public.equipamentos) as total;
commit;
"""
    mig = f'{BANCO}/migracao-{num}-maquinas-obrasoft-{dia[8:10]}-{dia[5:7]}.sql'
    if ups or ins: open(mig, 'w').write(sql)
    # documentos
    rows = {}
    for it, eid in mapa:
        docs = []
        for r in sorted(it['req'], key=lambda r: r['o']):
            d = {'n': r['n'], 'tipo': 'data' if r['tc'] == 1 else 'atende'}
            if r['tc'] == 1 and r['venc'] and not r['venc'].startswith('0001'): d['venc'] = r['venc']
            d['resp'] = r['resp']; d['ap'] = r['ap']
            if r['obs']: d['obs'] = r['obs']
            if r['na']: d['na'] = True
            docs.append(d)
        row = {'equipamento_id': eid, 'controle': C[it['ctrl']], 'referencia': it['ref'], 'situacao': it['st'], 'aprovacao': it['ap'], 'docs': docs}
        if eid in rows and tipoC.get(rows[eid]['controle']) == next((x['tipo'] for x in E if x['id'] == eid), None): continue
        rows[eid] = row
    rows = list(rows.values()); n = 4; k = (len(rows) + n - 1) // n
    for f in glob.glob(f'{BANCO}/obrasoft/docs-{dia}-{hora}-parte*.sql'): os.remove(f)
    for p in range(n):
        ch = rows[p * k:(p + 1) * k]; js = json.dumps(ch, ensure_ascii=False).replace("'", "''")
        open(f'{BANCO}/obrasoft/docs-{dia}-{hora}-parte{p + 1}.sql', 'w').write(f"""-- Vistto · documentos das máquinas lidos do ObraSoft em {dia} {hora} (parte {p + 1} de {n}) · só leitura no ObraSoft
insert into public.equipamento_docs (equipamento_id, controle, referencia, situacao, aprovacao, docs, lido_em)
select x.equipamento_id, x.controle, x.referencia, x.situacao, x.aprovacao, x.docs, '{ts}'::timestamptz
from jsonb_to_recordset('{js}'::jsonb) as x(equipamento_id text, controle text, referencia text, situacao text, aprovacao text, docs jsonb)
where exists (select 1 from public.equipamentos e where e.id = x.equipamento_id)
on conflict (equipamento_id) do update set controle = excluded.controle, referencia = excluded.referencia, situacao = excluded.situacao,
  aprovacao = excluded.aprovacao, docs = excluded.docs, lido_em = excluded.lido_em;
select count(*) filter (where lido_em = '{ts}'::timestamptz) as lidos_agora, count(*) as total from public.equipamento_docs;
""")
    ap = collections.Counter(x['ap'] for x in O['itens'] if x['ref'])
    def ca(it):
        r = next((r for r in it['req'] if re.search('checklist de aprova', r['n'], re.I)), None)
        return None if not r else ('falta' if re.search('n[aã]o enviado', r['resp'] or '', re.I) or not (r['resp'] or '').strip() else 'reprovado' if 'eprov' in (r['ap'] or '') else 'ok')
    cac = collections.Counter(ca(it) for it in O['itens'] if it['ref'])
    res = {'itens': len(O['itens']), 'vistto_ativas': sum(1 for x in E if x['ativo']), 'novas': novas, 'mudou': mudou, 'ambiguas': ambig, 'sairam': [(x['id'], x['descricao']) for x in sairam],
           'sem_nome': sum(1 for it in O['itens'] if not it['ref']), 'aprovacao': ap, 'ca': cac, 'docs_rows': len(rows), 'migracao': mig if (ups or ins) else None}
    print(json.dumps(res, ensure_ascii=False, indent=1, default=str))

if __name__ == '__main__': main()
