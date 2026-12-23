#!/usr/bin/env python3
"""Build offline Stage 3 effect/ItemSet candidates. Never install without proc implementation."""
import hashlib, json, sys
from pathlib import Path
from build_partial_sets import parse, append


def build(partial, originals, out):
    def checked(p, expected):
        data = p.read_bytes()
        assert hashlib.sha256(data).hexdigest() == expected, p.name
        return data

    raw = checked(partial/'Spell.dbc', '9dc33c0f336a9347ab9521482f2e79edbd74ed7276068321fd5407acc88bcc3a')
    items = checked(partial/'Item.dbc', 'd24d219ec899a38a5c349f173621eaa6181ff17cd9cc42de2429628b82a6c0de')
    sets = checked(originals/'ItemSet.dbc', '28c285ea7cab86b74c06ad30138c62c26d5ea5303f1fd2bccb9b3285a95d3467')
    durations = checked(originals/'SpellDuration.dbc', 'caa2cbec7fa711bba180af10c253ab0d111609ec2bda1c354fef09e54bc279e4')
    ranges = checked(originals/'SpellRange.dbc', '82d261be5e42d90f62a13642a3fd8f421fe1b0056ad8ed7dea73cdf4f8c8cb7f')
    dur = {r[0]:r[1:] for r in parse(durations)[0]}
    assert dur[1] == (10000,0,10000) and dur[21][0] == 0xffffffff
    assert {1,5}.issubset({r[0] for r in parse(ranges)[0]})
    old, st, f = parse(raw)
    assert f == 234
    index = {r[0]:r for r in old}
    strings = bytearray(st)
    added = []
    records = []

    def spell(id, name, desc, duration, effects, visual, school=1, passive=False, external=False):
        # Construct a neutral record, not a class/rank/resource-bearing clone.
        a = [0]*234
        a[0], a[28], a[35], a[40], a[46], a[68], a[225] = id, 1, 101, duration, 5 if external else 1, 0xffffffff, school
        a[4] = 192 if passive else 0
        # No reflection/critical, outgoing caster/weapon procs or caster scaling.
        if not passive:
            a[5], a[6], a[7], a[8] = 128, 0x20000000, 0x20010000, 0x800000
        a[16] = 2 if external else 0
        # Native damage-class NONE keeps base healing without caster scaling
        # (assuming no spell_bonus_data override). Normal recipient pct mods remain.
        a[213] = 1 if external and id != 90122 else 0
        for i,(effect, amount, target, aura, misc) in enumerate(effects):
            a[71+i], a[74+i], a[80+i], a[86+i], a[95+i], a[110+i] = effect, 1, (amount-1)&0xffffffff, target, aura, misc
        a[131:134] = index[visual][131:134]
        for off, value in [(136,name),(170,desc),(187,desc if duration and not passive else '')]:
            if value:
                a[off] = len(strings); strings.extend(value.encode()+b'\0')
        for off in (152,169,186,203): a[off] = index[90114][off]
        assert not any(a[116:131]) and not any(a[204:213]) and a[34] == a[36] == 0
        added.append(a)
        records.append(dict(id=id,name=name,duration=duration,effects=effects,visual_source=visual))

    # Listener auras intentionally inert until native event scripts are bound.
    spell(90116,'Searing Infusion','Direct damaging and healing spells have a 10% chance to empower your next direct spell. 45 sec cooldown.',21,[(6,1,1,4,0)],90114,passive=True)
    spell(90119,"Ragefire's Fury",'Successful melee attacks have a 10% chance to grant a molten shield and attack power for 10 sec. 45 sec cooldown.',21,[(6,1,1,4,0)],90117,passive=True)
    spell(90120,'Searing Infusion','Your next direct spell is empowered. Expires in 10 sec.',1,[(6,1,1,4,0)],34936,school=4)
    spell(90121,'Searing Infusion - Fire','Deals 20 additional Fire damage.',0,[(2,20,6,0,0)],90104,school=4,external=True)
    spell(90122,'Searing Infusion - Healing','Restores 25 additional health.',0,[(10,25,21,0,0)],2050,school=2,external=True)
    spell(90123,'Searing Infusion - Mana','Restores 30 mana.',0,[(30,30,1,0,0)],20272)
    spell(90124,"Ragefire's Fury - Shield",'Absorbs up to 30 damage for 10 sec.',1,[(6,30,1,69,127)],543,school=4)
    spell(90125,"Ragefire's Fury",'Increases attack power by 20 for 10 sec.',1,[(6,20,1,99,0),(6,20,1,124,0)],28777)
    result = append(raw, added, bytes(strings))
    current, set_strings, f = parse(sets)
    assert f == 53
    set_strings = bytearray(set_strings)
    available_items = {r[0] for r in parse(items)[0]}
    available_spells = {r[0] for r in parse(result)[0]}
    set_rows = []
    for id, name, first, spells in [(910,'Searing Blade Vestments',102025,[90114,90115,90116]),(911,'Ragefire Battlegear',102030,[90117,90118,90119])]:
        a = [0]*53
        a[0] = id; a[1] = len(set_strings); set_strings.extend(name.encode()+b'\0')
        a[17] = current[-1][17]
        a[18:23] = list(range(first,first+5))
        a[35:38], a[43:46] = spells,[2,3,5]
        assert set(a[18:23]) <= available_items and set(spells) <= available_spells
        set_rows.append(a)
    set_result = append(sets, set_rows, bytes(set_strings))
    out.mkdir(exist_ok=False)
    for name,data in [('Spell.dbc',result),('ItemSet.dbc',set_result)]:
        (out/name).write_bytes(data)
        print(name,hashlib.sha256(data).hexdigest())
    (out/'effect-review.json').write_text(json.dumps({'spells':records,'sets':set_rows,'warning':'INERT listeners; no proc bindings or runtime implementation; do not install'},indent=2)+'\n')
    print('RFC_STAGE3_SET_ASSETS_PASS spells=8 sets=2; offline data only; proc listeners inert')

if __name__ == '__main__':
    build(*map(Path,sys.argv[1:]))
