#!/usr/bin/env python3
"""Append three RFC area-proc candidates. Required script bindings are not optional."""
import argparse
import hashlib
import struct
from pathlib import Path
from build_boss_dbc import append_rows
from verify_boss_catalogue import load_dbc, require

SOURCE_SHA = 'd46c540ac320d3bdc9fbc0ed869101a794e994911863865520843bbb96af33e9'
SPECS = (
    (90100, 845, 'Bonecrusher Cleave', 'Deals $s1 Physical damage to one additional nearby engaged enemy.', 10, 1, 2, 2),
    (90101, 29653, 'Flintstone Splinter', 'Deals $s1 Physical damage to one additional nearby engaged enemy.', 8, 1, 3, 13),
    (90104, 12470, 'Hungerer\'s Fire Nova', 'Deals $s1 Fire damage to the target and up to two additional engaged enemies within 5 yards.', 12, 4, 1, 2),
)


def build(source, output):
    require(source.name == output.name == 'Spell.dbc' and not output.exists(), 'new Spell.dbc output required')
    raw = source.read_bytes()
    require(hashlib.sha256(raw).hexdigest() == SOURCE_SHA, 'unreviewed weapon snapshot')
    original = load_dbc(source.parent, 'Spell', 234)
    _, count, _, stride, string_size = struct.unpack_from('<4s4I', raw)
    rows, extra = [], bytearray()
    for sid, ref, name, desc, amount, school, dmgclass, range_id in SPECS:
        require(sid not in original, 'occupied ID')
        base = original[ref]
        row = list(original[90106])
        # Destination at the primary target; native enemy area search. The mandatory
        # script filters and caps candidates. Broad native radius reference 13 must
        # cover 5 yd; the actual SpellRadius.dbc value is a release check.
        for i,v in {0:sid, 16:2, 46:range_id, 80:amount-1, 86:53, 89:16, 92:13,
                    131:base[131], 133:base[133], 212:0, 213:dmgclass, 225:school}.items():
            row[i]=v
        for offset,value in [(136,name),(153,''),(170,desc),(187,'')]:
            row[offset:offset+16]=[0]*16
            if value:
                row[offset]=string_size+len(extra)
                row[offset+16]=base[offset+16]
                extra.extend(value.encode('utf-8')+b'\0')
        require(row[71:74]==[2,0,0] and row[80]+row[74]==amount, 'effect mismatch')
        rows.append(row)
    data=append_rows(source,rows,bytes(extra))
    with output.open('xb') as stream:
        stream.write(data)
    after=load_dbc(output.parent,'Spell',234)
    require(len(after)==count+3 and all(after[k]==v for k,v in original.items()), 'prior records changed')
    for row,spec in zip(rows,SPECS):
        require(after[row[0]]==tuple(row), 'new record changed')
        for offset,value in [(136,spec[2]),(170,spec[3])]:
            start=20+(count+3)*stride+row[offset]
            require(data[start:data.index(b'\0',start)].decode()==value, 'text changed')
    print('RFC_AREA_SPELL_CANDIDATES_PASS',count,'->',len(after),hashlib.sha256(data).hexdigest())


if __name__ == '__main__':
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--source',type=Path,required=True)
    p.add_argument('--output',type=Path,required=True)
    a=p.parse_args()
    build(a.source,a.output)
