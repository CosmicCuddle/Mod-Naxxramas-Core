#!/usr/bin/env python3
"""Append RFC custom records to copied DBCs; no original game data is embedded.
Use only a fresh disposable test data directory, not installed server assets.
"""
import argparse
import hashlib
import json
import struct
from pathlib import Path

LAYOUTS = {'Item': (8, set()), 'ItemLimitCategory': (20, set(range(1,17))),
           'Spell': (234, {i for j in (136,153,170,187) for i in range(j,j+16)}),
           'SpellCategory': (2, set())}
IDS = {'Item': set(range(102000,102025)), 'ItemLimitCategory': {90},
       'Spell': set(range(90100,90107)) | set(range(90109,90114)), 'SpellCategory': {65000}}


def require(ok, message):
    if not ok:
        raise ValueError(message)


def read(data, width):
    magic,count,fields,stride,size=struct.unpack_from('<4s4I',data)
    require(magic==b'WDBC' and fields==width and stride==4*width and len(data)==20+count*stride+size,'bad DBC layout')
    end=20+count*stride
    rows=list(struct.iter_unpack('<'+'I'*width,data[20:end]))
    require(len({row[0] for row in rows})==count,'duplicate original ID')
    return rows,data[end:]


def f32(bits):
    return struct.unpack('<f',struct.pack('<I',bits))[0]


def stage(source, recipe, dest):
    require(source.is_dir() and not dest.exists(),'fresh output required')
    spec=json.loads(recipe.read_text(encoding='utf-8'))
    require(set(spec)==set(LAYOUTS),'unexpected recipe tables')
    duration=dict((r[0],r) for r in read((source/'SpellDuration.dbc').read_bytes(),4)[0])
    radius=dict((r[0],r) for r in read((source/'SpellRadius.dbc').read_bytes(),4)[0])
    ranges=dict((r[0],r) for r in read((source/'SpellRange.dbc').read_bytes(),40)[0])
    casts=dict((r[0],r) for r in read((source/'SpellCastTimes.dbc').read_bytes(),4)[0])
    displays={r[0] for r in read((source/'ItemDisplayInfo.dbc').read_bytes(),25)[0]}
    for key,ms in ((8,15000),(32,6000),(105,9000),(21,0xffffffff)):
        require(duration[key]==(key,ms,0,ms),'duration dependency drift')
    require(tuple(map(f32,radius[8][1:]))==(5.,0.,5.),'radius dependency drift')
    require(tuple(map(f32,ranges[1][1:5]))==(0.,0.,0.,0.) and ranges[1][5]==0,'self range drift')
    require(tuple(map(f32,ranges[2][1:5]))==(0.,0.,5.,5.) and ranges[2][5]==1,'melee range drift')
    require(tuple(map(f32,ranges[155][1:5]))==(0.,0.,45.,45.) and ranges[155][5]==2,'ranged dependency drift')
    require(casts[1]==(1,0,0,0),'instant cast dependency drift')
    outputs={}
    for name,(width,text_fields) in LAYOUTS.items():
        data=(source/(name+'.dbc')).read_bytes()
        original,strings=read(data,width)
        used={row[0] for row in original}
        require(not used.intersection(IDS[name]),'occupied ID in '+name)
        if name=='Spell':
            require(all(row[1]!=65000 for row in original),'occupied spell category')
        require(spec[name]['width']==width,'recipe width drift')
        extra=bytearray(); new=[]
        for entry in spec[name]['rows']:
            row=[0]*width
            for field,value in entry['words'].items():
                i=int(field)
                require(0<=i<width and i not in text_fields and isinstance(value,int) and 0<=value<=0xffffffff,'invalid numeric word')
                row[i]=value
            for field,value in entry['text'].items():
                i=int(field)
                require(i in text_fields and isinstance(value,str) and value and '\0' not in value,'invalid string field')
                row[i]=len(strings)+len(extra)
                extra.extend(value.encode('utf-8')+b'\0')
            require(row[0] in IDS[name] and row[0] not in used,'unexpected or repeated ID')
            used.add(row[0]); new.append(tuple(row))
            if name=='Item':
                require(row[5] in displays,'missing item display')
            if name=='Spell':
                require(row[28] in casts and row[46] in ranges and (not row[40] or row[40] in duration) and all(not k or k in radius for k in row[92:95]),'missing spell dependency')
        require({row[0] for row in new}==IDS[name],'incomplete delta')
        end=20+len(original)*width*4
        out=struct.pack('<4s4I',b'WDBC',len(original)+len(new),width,width*4,len(strings)+len(extra))+data[20:end]+b''.join(struct.pack('<'+'I'*width,*row) for row in new)+strings+extra
        after,after_strings=read(out,width)
        require(after==original+new and after_strings==strings+extra,'preservation failure')
        outputs[name]=out
    dest.mkdir(parents=True,exist_ok=False)
    for name,data in outputs.items():
        path=dest/(name+'.dbc')
        with path.open('xb') as f:
            f.write(data)
        require(path.read_bytes()==data,'readback mismatch')
        print(name,len(IDS[name]),hashlib.sha256(data).hexdigest(),flush=True)
    print('RFC_DISPOSABLE_DBC_DELTA_PASS items=25 spells=12 categories=2',flush=True)


if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('source',type=Path)
    p.add_argument('recipe',type=Path)
    p.add_argument('dest',type=Path)
    a=p.parse_args()
    stage(a.source,a.recipe,a.dest)
