#!/usr/bin/env python3
"""Append only the ten Stage 3 items and four passive spells; not deployable."""
import csv, hashlib, json, struct, sys, zipfile
from pathlib import Path


def parse(raw):
    magic, n, f, r, s = struct.unpack_from('<4s4I', raw)
    assert magic == b'WDBC' and r == f * 4 and len(raw) == 20 + n * r + s
    rows = list(struct.iter_unpack('<' + 'I' * f, raw[20:20+n*r]))
    assert len({a[0] for a in rows}) == n
    return rows, raw[20+n*r:], f


def append(raw, added, strings):
    old, st, f = parse(raw)
    assert len({x[0] for x in added}) == len(added)
    assert not {x[0] for x in old} & {x[0] for x in added}
    assert strings.startswith(st)
    result = struct.pack('<4s4I', b'WDBC', len(old)+len(added), f, 4*f, len(strings)) + raw[20:20+len(old)*f*4] + b''.join(struct.pack('<'+'I'*f, *a) for a in added) + strings
    new, ns, nf = parse(result)
    assert new[:len(old)] == old and new[len(old):] == list(map(tuple, added)) and ns == strings and nf == f
    return result


def build(stage2, display_file, catalogue, out):
    with zipfile.ZipFile(stage2) as z:
        assert z.testzip() is None
        base = {n: z.read('dbc/'+n) for n in ('Item.dbc', 'Spell.dbc')}
    assert hashlib.sha256(base['Item.dbc']).hexdigest() == 'e04c9100288eb75d157f47343fac48a834d9df92af686e1e5649aa1463bdbd06'
    assert hashlib.sha256(base['Spell.dbc']).hexdigest() == 'a2a8f7e8b3b4f82ef9025d10f098b479286527d0ccfaf4dc5ee9b24bcb694d53'
    assert hashlib.sha256(display_file.read_bytes()).hexdigest() == '42d2c67fb12cb79e1e62fee2839f5f8f8239abe4ecfd45ed6fee1021642d19bc'
    items, st, f = parse(base['Item.dbc'])
    assert f == 8
    idx = {a[0]: a for a in items}
    displays = {a[0] for a in parse(display_file.read_bytes())[0]}
    added = []
    with catalogue.open() as stream:
        cat = list(csv.DictReader(stream, delimiter='\t'))
    assert [int(a['id']) for a in cat] == list(range(102025, 102035))
    for row in cat:
        a = list(idx[int(row['model_ref'])]); a[0] = int(row['id'])
        assert a[1] == 4 and a[2] == int(row['subclass']) and a[5] == int(row['display']) and a[6] == int(row['slot']) and a[5] in displays
        added.append(a)
    item_out = append(base['Item.dbc'], added, st)
    sp, st, f = parse(base['Spell.dbc'])
    assert f == 234
    idx = {a[0]: a for a in sp}; newst = bytearray(st); roles = []

    def make(id, source, name, description, changes):
        a = list(idx[source]); a[0] = id
        for k, v in changes.items(): a[k] = v
        for offset, content in [(136, name), (170, description), (187, '')]:
            a[offset:offset+16] = [0]*16
            if content:
                a[offset] = len(newst); newst.extend(content.encode()+b'\0')
        a[153:169] = [0]*16
        assert a[4]&64 and a[40] == 21 and a[28] == 1 and a[29] == a[30] == 0 and a[208] == 0 and not any(a[116:119])
        assert a[34] == a[36] == 0 and not any(a[37:40]) and a[68] == 4294967295 and a[69] == a[70] == 0
        roles.append(a)

    make(90114, 7494, 'Searing Blade Vestments (2)', 'Increases Intellect by 4.', {})
    make(90115, 55565, 'Searing Blade Vestments (3)', 'Increases spell power by 6.', {40:21,80:5,81:5,110:126,111:126})
    make(90117, 7502, 'Ragefire Battlegear (2)', 'Increases Stamina by 4.', {})
    make(90118, 28777, 'Ragefire Battlegear (3)', 'Increases attack power by 8 and Fire Resistance by 5.', {4:192,40:21,80:7,81:7,73:6,76:1,82:4,88:1,97:22,112:4})
    assert [(a[0], a[71:74], a[95:98], a[80:83], a[110:113]) for a in roles] == [
        (90114,[6,0,0],[29,0,0],[3,0,0],[3,0,0]),
        (90115,[6,6,0],[13,135,0],[5,5,0],[126,126,0]),
        (90117,[6,0,0],[29,0,0],[3,0,0],[2,0,0]),
        (90118,[6,6,6],[99,124,22],[7,7,4],[0,0,4])]
    spell_out = append(base['Spell.dbc'], roles, bytes(newst))
    # Write only after all validation, to a new directory.
    out.mkdir(exist_ok=False)
    for name, raw in [('Item.dbc', item_out), ('Spell.dbc', spell_out)]:
        (out/name).write_bytes(raw)
        print(name, hashlib.sha256(raw).hexdigest())
    (out/'delta.json').write_text(json.dumps({'items':added,'passive_spells':[{'row':a,'strings':{str(off):bytes(newst)[a[off]:bytes(newst).index(b'\0',a[off])].decode() if a[off] else '' for off in (136,170,187)}} for a in roles]},separators=(',',':'))+'\n')
    print('RFC_STAGE3_PARTIAL_DBC_PASS items=10 passive_spells=4; no ItemSet or proc activation')


if __name__ == '__main__':
    build(*map(Path, sys.argv[1:]))
