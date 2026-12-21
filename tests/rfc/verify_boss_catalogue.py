#!/usr/bin/env python3
"""Read-only Stage 2 catalogue and proposed DBC structural row review.
Never writes DBCs or SQL. A pass is not activation authorization.
"""
import argparse
import csv
import json
import struct
from collections import Counter
from pathlib import Path


def require(condition, message):
    if not condition:
        raise ValueError(message)


def load_dbc(directory, name, width):
    data = (directory / (name + '.dbc')).read_bytes()
    require(len(data) >= 20, name + ': truncated header')
    magic, count, fields, stride, strings = struct.unpack_from('<4s4I', data)
    require(magic == b'WDBC' and fields == width and stride == width * 4
            and len(data) == 20 + count * stride + strings, name + ': invalid layout')
    rows = {}
    for row in struct.iter_unpack('<' + 'I' * width, data[20:20 + count * stride]):
        require(row[0] not in rows, name + ': duplicate ID')
        rows[row[0]] = row
    return rows


def review(catalogue, directory):
    with catalogue.open(encoding='utf-8', newline='') as stream:
        rows = list(csv.DictReader(stream, delimiter='\t'))
    require([int(row['id']) for row in rows] == list(range(102000, 102025)), 'wrong item IDs')
    require(len({row['name'] for row in rows}) == 25, 'duplicate name')
    require(Counter(int(row['boss']) for row in rows) == {11517:6,11518:4,11519:9,11520:6}, 'wrong boss counts')
    items = load_dbc(directory, 'Item', 8)
    displays = load_dbc(directory, 'ItemDisplayInfo', 25)
    spells = load_dbc(directory, 'Spell', 234)
    categories = load_dbc(directory, 'ItemLimitCategory', 20)
    require(90 not in categories, 'horn category collision')
    result = []
    for row in rows:
        item_id = int(row['id'])
        require(item_id not in items, f'{item_id}: occupied item ID')
        role = int(row['effect_role'])
        require(not role or role not in spells, f'{item_id}: occupied effect ID')
        ref = items[int(row['model_ref'])]
        display = int(row['display'])
        require(display in displays, f'{item_id}: missing display')
        require(item_id >= 102022 or display == ref[5], f'{item_id}: unexpected display substitution')
        require(ref[1] in (2,4), f'{item_id}: non-equipment reference')
        require(int(row['quality']) in (2,3) and int(row['req']) >= 14, f'{item_id}: quality or level')
        require(0 <= int(row['sell']) <= int(row['buy']), f'{item_id}: pricing')
        require(0 <= int(row['damage_min']) <= int(row['damage_max']), f'{item_id}: damage')
        if row['stats'] != '-':
            stats = [tuple(map(int, pair.split(':'))) for pair in row['stats'].split(',')]
            require(len({k for k,v in stats}) == len(stats) and all(k in (3,4,5,6,7,45) and v > 0 for k,v in stats), f'{item_id}: stats')
        if item_id >= 102022:
            require(ref[1:3] == (4,0) and ref[6] == 12 and int(row['unique_equip']) == 1
                    and int(row['limit_category']) == 90, f'{item_id}: horn restrictions')
        result.append([item_id, *ref[1:5], display, *ref[6:]])
    return result


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--catalogue', type=Path, required=True)
    parser.add_argument('--dbc-dir', type=Path, required=True)
    args = parser.parse_args()
    result = review(args.catalogue, args.dbc_dir)
    print(json.dumps({'status':'CANDIDATE_ONLY', 'item_count':len(result), 'item_dbc_rows':result}, indent=2))
