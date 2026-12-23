#!/usr/bin/env python3
"""Build only RFC Stage 2 Item and ItemLimitCategory copies. No deployment."""
import argparse
import hashlib
import struct
from pathlib import Path
from verify_boss_catalogue import load_dbc, require, review


def append_rows(source, rows, extra_strings=b''):
    data = source.read_bytes()
    magic, count, width, stride, strings = struct.unpack_from('<4s4I', data)
    require(magic == b'WDBC' and stride == width * 4 and len(data) == 20 + count * stride + strings, 'invalid DBC')
    end = 20 + count * stride
    raw = data[20:end]
    ids = {row[0] for row in struct.iter_unpack('<' + 'I' * width, raw)}
    require(len(ids) == count, 'duplicate source ID')
    for row in rows:
        require(len(row) == width and row[0] not in ids, 'invalid or occupied new ID')
        ids.add(row[0])
    addition = b''.join(struct.pack('<' + 'I' * width, *row) for row in rows)
    result = struct.pack('<4s4I', magic, count + len(rows), width, stride, strings + len(extra_strings)) + raw + addition + data[end:] + extra_strings
    require(result[20:end] == raw and result[end+len(addition):end+len(addition)+strings] == data[end:], 'original bytes changed')
    return result


def build(catalogue, source, output):
    require(not output.exists(), 'output must be a new directory')
    item_rows = review(catalogue, source)
    original_categories = load_dbc(source, 'ItemLimitCategory', 20)
    category = list(original_categories[6])  # existing English equip-one category layout
    require(category[18:] == [1, 1] and all(v == 0 for v in category[2:17]), 'unexpected category reference')
    category_source = source / 'ItemLimitCategory.dbc'
    original_strings = struct.unpack_from('<4s4I', category_source.read_bytes())[4]
    label = b'Horns of Bazzalan\0'
    category[0], category[1] = 90, original_strings
    outputs = {
        'Item.dbc': append_rows(source / 'Item.dbc', item_rows),
        'ItemLimitCategory.dbc': append_rows(category_source, [category], label),
    }
    output.mkdir(parents=True, exist_ok=False)
    for name, data in outputs.items():
        path = output / name
        with path.open('xb') as stream:
            stream.write(data)
        require(path.read_bytes() == data, 'written bytes differ')
        print(name, hashlib.sha256(data).hexdigest())
    for name, width, new in [('Item', 8, item_rows), ('ItemLimitCategory', 20, [category])]:
        before = load_dbc(source, name, width)
        after = load_dbc(output, name, width)
        require(len(after) == len(before) + len(new), 'wrong record count')
        require(all(after[k] == v for k, v in before.items()), 'original record changed')
        require(all(after[row[0]] == tuple(row) for row in new), 'new record differs')
        print(f'{name}: {len(before)} -> {len(after)}; preserved all original records')
    data = outputs['ItemLimitCategory.dbc']
    _, count, _, stride, _ = struct.unpack_from('<4s4I', data)
    require(data[20+count*stride+category[1]:].split(b'\0',1)[0] == label[:-1], 'wrong category label')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--catalogue', type=Path, required=True)
    parser.add_argument('--dbc-dir', type=Path, required=True)
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    build(args.catalogue, args.dbc_dir, args.output)
