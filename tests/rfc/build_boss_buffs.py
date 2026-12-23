#!/usr/bin/env python3
"""RFC: five native boss-item buff candidates, offline only."""
import argparse
import hashlib
import struct
from pathlib import Path
from build_boss_dbc import append_rows
from verify_boss_catalogue import load_dbc, require

# Exact reviewed 3.3.5a owner snapshot. Re-review before using another snapshot.
SOURCE_SHA = 'a8965c5a0cccf0dbc30ffedf38fc2b4e17d5534b4c03612b6b2e037bc7817302'
# (new ID, native reference ID, display name, description, aura tooltip, changed fields)
# Duration index 8 is the existing Kiss of the Spider/Blood Fury duration;
# verify actual SpellDuration.dbc before installation. Item SQL supplies category.
BUFFS = (
    (90109, 7686, 'Smouldering Ember', 'Increases Fire spell damage by up to $s1.', '', {}),
    (90110, 7707, 'Searing Blade Grimoire', 'Increases Shadow spell damage by up to $s1.', '', {80:4}),
    (90111, 28777, 'Horn of Bazzalan', 'Increases melee and ranged attack power by $s1 for $d.', 'Attack power increased by $s1.', {40:8,80:9,81:9,29:300000}),
    (90112, 55565, 'Enchanted Horn of Bazzalan', 'Increases spell power by $s1 for $d.', 'Spell power increased by $s1.', {4:0,40:8,80:7,81:7,110:126,111:126,29:300000}),
    (90113, 10342, 'Hardened Horn of Bazzalan', 'Increases armor by $s1 for $d.', 'Armor increased by $s1.', {4:0,38:0,39:0,80:99,29:300000}),
)


def build(source, output):
    raw = source.read_bytes()
    require(hashlib.sha256(raw).hexdigest() == SOURCE_SHA, 'unreviewed Spell.dbc snapshot')
    original = load_dbc(source.parent, 'Spell', 234)
    require(source.name == 'Spell.dbc' and not output.exists(), 'use a new output file')
    _, count, _, stride, string_size = struct.unpack_from('<4s4I', raw)
    extra = bytearray()
    rows = []
    for new, ref, name, description, tooltip, edits in BUFFS:
        require(new not in original, 'occupied spell ID')
        row = list(original[ref])
        row[0] = new
        for i,v in edits.items():
            row[i] = v
        # English-only custom text; retain original language mask conventions.
        for base, value in [(136,name),(153,''),(170,description),(187,tooltip)]:
            row[base:base+16] = [0]*16
            if value:
                row[base] = string_size + len(extra)
                extra.extend(value.encode('utf-8') + b'\0')
        require(row[71]==6 and row[86]==1 and row[208]==0 and not any(row[116:119]), 'unexpected aura or trigger')
        require(not any(row[52:68]) and not row[42] and not row[204], 'unexpected cost')
        rows.append(row)
    data = append_rows(source, rows, bytes(extra))
    with output.open('xb') as stream:
        stream.write(data)
    require(output.read_bytes() == data, 'written bytes differ')
    after = load_dbc(output.parent, 'Spell', 234)
    require(len(after)==len(original)+5 and all(after[k]==v for k,v in original.items()), 'original spell changed')
    for row, spec in zip(rows, BUFFS):
        require(after[row[0]]==tuple(row), 'new record differs')
        for base,value in [(136,spec[2]),(170,spec[3]),(187,spec[4])]:
            if value:
                offset = 20+(count+5)*stride+row[base]
                require(data[offset:data.index(b'\0',offset)].decode('utf-8')==value, 'string differs')
    print('RFC_BOSS_BUFFS_CANDIDATE_PASS', len(original), '->', len(after), hashlib.sha256(data).hexdigest())


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--source', type=Path, required=True)
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    require(args.output.name=='Spell.dbc', 'output must be named Spell.dbc')
    build(args.source, args.output)
