#!/usr/bin/env python3
"""Offline RFC Stage 2 dependency correction; no database or live writes."""
import argparse
import hashlib
import struct
from pathlib import Path

SOURCE_SHA = {
    'SpellDuration': 'caa2cbec7fa711bba180af10c253ab0d111609ec2bda1c354fef09e54bc279e4',
    'SpellRadius': '409b1612d19bb7860de2a2ea0f18669be1cf40477f85f5c6e12c4758277f3475',
    'SpellRange': '82d261be5e42d90f62a13642a3fd8f421fe1b0056ad8ed7dea73cdf4f8c8cb7f',
    'SpellCategory': '0026cb005df9a7bc5f48c55fa453fc531c89fd28f50f217ffbc35684490b70c1',
    'Spell': 'a8965c5a0cccf0dbc30ffedf38fc2b4e17d5534b4c03612b6b2e037bc7817302',
}
CANDIDATE_SHA = '9cbcdea3b0d7c1707194f701de226e0c1c6e34f8481c597294d99ae656b2b17b'
AREA_IDS = (90100, 90101, 90104)
HORNS = (90111, 90112, 90113)
NEW_IDS = set(range(90100,90107)) | set(range(90109,90114))


def require(ok, message):
    if not ok:
        raise ValueError(message)


def digest(data):
    return hashlib.sha256(data).hexdigest()


def parse(data, width):
    magic, count, fields, stride, string_size = struct.unpack_from('<4s4I', data)
    require(magic == b'WDBC' and fields == width and stride == 4*width and len(data) == 20+count*stride+string_size, 'invalid DBC structure')
    rows = {row[0]:row for row in struct.iter_unpack('<'+'I'*width, data[20:20+count*stride])}
    require(len(rows)==count, 'duplicate DBC ID')
    return rows, data[20+count*stride:]


def read_original(source, name, width):
    data = (source/(name+'.dbc')).read_bytes()
    require(digest(data)==SOURCE_SHA[name], 'unreviewed source: '+name)
    rows, strings = parse(data, width)
    return data, rows, strings


def f32(bits):
    return struct.unpack('<f', struct.pack('<I', bits))[0]


def build(source, candidate, output):
    require(not output.exists(), 'output directory must not exist')
    _, duration, _ = read_original(source,'SpellDuration',4)
    _, radius, _ = read_original(source,'SpellRadius',4)
    _, ranges, _ = read_original(source,'SpellRange',40)
    category_data, category, category_strings = read_original(source,'SpellCategory',2)
    _, base, base_strings = read_original(source,'Spell',234)
    old = candidate.read_bytes()
    require(digest(old)==CANDIDATE_SHA,'unreviewed candidate')
    rows, strings = parse(old,234)
    require(set(rows)-set(base)==NEW_IDS and all(rows[k]==v for k,v in base.items()) and strings.startswith(base_strings),'original spells changed')
    for index,ms in [(8,15000),(32,6000),(105,9000)]:
        require(duration[index]==(index,ms,0,ms),'duration mismatch')
    require(duration[21]==(21,0xffffffff,0,0xffffffff),'permanent duration mismatch')
    require(tuple(map(f32,radius[13][1:]))==(10.,0.,10.) and tuple(map(f32,radius[8][1:]))==(5.,0.,5.),'radius mismatch')
    require(tuple(map(f32,ranges[2][1:5]))==(0.,0.,5.,5.) and ranges[2][5]==1,'combat range mismatch')
    require(tuple(map(f32,ranges[13][1:5]))==(0.,0.,50000.,50000.),'previous range mismatch')
    require(tuple(map(f32,ranges[155][1:5]))==(0.,0.,45.,45.) and ranges[155][5]==2,'hunter range mismatch')
    require(65000 not in category and not any(row[1]==65000 for row in rows.values()),'cooldown category collision')
    edits = {sid:{92:8} for sid in AREA_IDS}
    edits[90101][46] = 155
    for sid in HORNS:
        edits[sid] = {1:65000,30:300000}
    require(all(rows[sid][92]==13 for sid in AREA_IDS) and rows[90101][46]==13,'unexpected area preimage')
    require(all(rows[sid][1]==0 and rows[sid][29:31]==(300000,0) for sid in HORNS),'unexpected horn preimage')
    result = bytearray(old)
    for i,sid in enumerate(rows):
        for field,value in edits.get(sid,{}).items():
            struct.pack_into('<I',result,20+i*936+field*4,value)
    final, final_strings = parse(result,234)
    require(final_strings==strings and all(final[k]==v for k,v in base.items()),'original spell content changed')
    for sid,row in rows.items():
        expected=list(row)
        for field,value in edits.get(sid,{}).items():
            expected[field]=value
        require(final[sid]==tuple(expected),'unexpected row change')
    for sid in NEW_IDS:
        row=final[sid]
        require((not row[40] or row[40] in duration) and row[46] in ranges and all(not k or k in radius for k in row[92:95]),'missing duration, range or radius dependency')
    # Explicit neutral flags; SQL also supplies the same item cooldown category.
    end=20+len(category)*8
    new_category=struct.pack('<4s4I',b'WDBC',len(category)+1,2,8,len(category_strings))+category_data[20:end]+struct.pack('<2I',65000,0)+category_strings
    after_category,after_strings=parse(new_category,2)
    require(after_strings==category_strings and all(after_category[k]==v for k,v in category.items()) and set(after_category)-set(category)=={65000} and after_category[65000]==(65000,0),'category preservation failure')
    require(all(not final[sid][1] or final[sid][1] in after_category for sid in NEW_IDS),'missing spell category')
    output.mkdir(parents=True,exist_ok=False)
    for name,data in [('Spell.dbc',bytes(result)),('SpellCategory.dbc',new_category)]:
        with (output/name).open('xb') as f:
            f.write(data)
        require((output/name).read_bytes()==data,'output readback failure')
        print(name,digest(data))
    print('RFC_BOSS_DEPENDENCIES_PASS original_spells=50039 new_spells=12 changed_fields=10 category_records=262->263')


if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--dbc-dir',type=Path,required=True)
    p.add_argument('--candidate',type=Path,required=True)
    p.add_argument('--output',type=Path,required=True)
    a=p.parse_args()
    build(a.dbc_dir,a.candidate,a.output)
