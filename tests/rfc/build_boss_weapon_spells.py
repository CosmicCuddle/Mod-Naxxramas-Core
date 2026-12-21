#!/usr/bin/env python3
"""Append four single-target RFC weapon spell candidates to reviewed buff copy."""
import argparse
import hashlib
import struct
from pathlib import Path
from build_boss_dbc import append_rows
from verify_boss_catalogue import load_dbc, require

SOURCE_SHA = '3c3e3dd7370c48f27189fddebefdeb59d160361ef0ed0dbf53f895543b916b6c'
# ID, reference, name, text, effect, points, school, duration, period, dispel
# Duration IDs 32 and 105 follow native Deep Wounds and Rake respectively.
# Actual SpellDuration.dbc values must be checked before release.
SPECS = (
    (90102, 13897, 'Blazing Felblade', 'Burns the target for $o1 Fire damage over $d.', 6, 6, 4, 32, 2000, 0),
    (90103, 20004, "Hungerer's Felblade", 'Drains $s1 health from the target and transfers it to the wielder.', 9, 12, 32, 0, 0, 0),
    (90105, 13518, "Bazzalan's Fang", 'Poisons the target for $s1 Nature damage every $t1 sec for $d. Does not stack.', 6, 6, 8, 105, 3000, 4),
    (90106, 13486, "Bazzalan's Wicked Fang", 'Deals $s1 additional Physical damage.', 2, 10, 1, 0, 0, 0),
)


def build(source, output):
    require(source.name == output.name == 'Spell.dbc' and not output.exists(), 'new Spell.dbc output required')
    raw = source.read_bytes()
    require(hashlib.sha256(raw).hexdigest() == SOURCE_SHA, 'unreviewed buff snapshot')
    original = load_dbc(source.parent, 'Spell', 234)
    _, count, _, stride, string_size = struct.unpack_from('<4s4I', raw)
    rows, extra = [], bytearray()
    for sid, ref, name, desc, effect, amount, school, duration, period, dispel in SPECS:
        require(sid not in original, 'occupied ID')
        base = original[ref]
        # Explicit clean spell fields, not inherited class, level, proc or resource restrictions.
        row = [0]*234
        fields = {0:sid, 2:dispel, 5:0x80, 6:0x20000000,
                  7:0x20010000, 8:0x00800000, 28:1, 35:101,
                  40:duration, 46:2, 68:0xffffffff, 71:effect,
                  74:1, 80:amount-1, 86:6, 95:3 if effect==6 else 0,
                  98:period, 101:0x3f800000 if effect==9 else 0,
                  131:base[131], 133:base[133], 213:1 if school != 1 else 2,
                  216:0x3f800000, 217:0x3f800000, 218:0x3f800000, 225:school}
        for i,v in fields.items():
            row[i]=v
        # No reflection, caster/weapon proc chaining or caster damage modifiers.
        # Non-critical fixed base effect; target mitigation remains native.
        # Non-stacking periodic aura; generic family, no Rogue family flags.
        for offset, value in [(136,name),(170,desc),(187,desc if effect==6 else '')]:
            if value:
                row[offset] = string_size+len(extra)
                row[offset+16] = base[offset+16]
                extra.extend(value.encode('utf-8')+b'\0')
        require(row[71:74]==[effect,0,0] and row[86:92]==[6,0,0,0,0,0], 'unexpected target')
        rows.append(row)
    data = append_rows(source, rows, bytes(extra))
    with output.open('xb') as stream:
        stream.write(data)
    after=load_dbc(output.parent,'Spell',234)
    require(len(after)==count+4 and all(after[k]==v for k,v in original.items()),'prior rows changed')
    for row,spec in zip(rows,SPECS):
        require(after[row[0]]==tuple(row),'new row changed')
        for offset,value in [(136,spec[2]),(170,spec[3])]:
            start=20+(count+4)*stride+row[offset]
            require(data[start:data.index(b'\0',start)].decode()==value,'text changed')
        require(row[80]+row[74]==spec[5] and row[225]==spec[6], 'amount/school mismatch')
    print('RFC_WEAPON_SPELL_CANDIDATES_PASS',count,'->',len(after),hashlib.sha256(data).hexdigest())


if __name__ == '__main__':
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--source',type=Path,required=True)
    p.add_argument('--output',type=Path,required=True)
    a=p.parse_args()
    build(a.source,a.output)
