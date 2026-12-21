#!/usr/bin/env python3
"""Produce a rollback-only fixture SQL preview. Never connect to a database."""
import argparse
import csv
from pathlib import Path
from verify_boss_catalogue import review

COLUMNS = ('entry class subclass SoundOverrideSubclass name displayid Quality Flags FlagsExtra BuyCount BuyPrice SellPrice InventoryType AllowableClass AllowableRace ItemLevel RequiredLevel RequiredSkill RequiredSkillRank requiredspell requiredhonorrank RequiredCityRank RequiredReputationFaction RequiredReputationRank maxcount stackable ContainerSlots'.split()
    + [f'stat_{part}{i}' for i in range(1,11) for part in ('type','value')]
    + 'ScalingStatDistribution ScalingStatValue dmg_min1 dmg_max1 dmg_type1 dmg_min2 dmg_max2 dmg_type2 armor holy_res fire_res nature_res frost_res shadow_res arcane_res delay ammo_type RangedModRange'.split()
    + [f'{part}_{i}' for i in range(1,6) for part in ('spellid','spelltrigger','spellcharges','spellppmRate','spellcooldown','spellcategory','spellcategorycooldown')]
    + 'bonding description PageText LanguageID PageMaterial startquest lockid Material sheath RandomProperty RandomSuffix block itemset MaxDurability area Map BagFamily TotemCategory socketColor_1 socketContent_1 socketColor_2 socketContent_2 socketColor_3 socketContent_3 socketBonus GemProperties RequiredDisenchantSkill ArmorDamageModifier duration ItemLimitCategory HolidayId ScriptName DisenchantID FoodType minMoneyLoot maxMoneyLoot flagsCustom VerifiedBuild'.split())
assert len(COLUMNS) == len(set(COLUMNS)) == 138


def signed(value):
    return value if value < 2**31 else value - 2**32


def make_rows(catalogue, dbc_dir):
    structural = {row[0]: row for row in review(catalogue, dbc_dir)}
    with catalogue.open(encoding='utf-8', newline='') as stream:
        source = list(csv.DictReader(stream, delimiter='\t'))
    rows = []
    for item in source:
        number = lambda key: int(item[key])
        item_id = number('id')
        _, cls, sub, sound, material, display, slot, sheath = structural[item_id]
        row = dict.fromkeys(COLUMNS, 0)
        row.update(entry=item_id, name=item['name'], subclass=sub,
                   SoundOverrideSubclass=signed(sound), Material=signed(material),
                   displayid=display, InventoryType=slot, sheath=sheath, Quality=number('quality'),
                   ItemLevel=number('ilvl'), RequiredLevel=number('req'), MaxDurability=number('durability'),
                   BuyCount=1, BuyPrice=number('buy'), SellPrice=number('sell'), AllowableClass=-1,
                   AllowableRace=-1, stackable=1, bonding=1, armor=number('armor'), block=number('block'),
                   fire_res=number('fire_res'), nature_res=number('nature_res'), dmg_min1=number('damage_min'),
                   dmg_max1=number('damage_max'), dmg_type1=number('damage_school'), delay=number('delay_ms'),
                   Flags=0x80000 if number('unique_equip') else 0, ItemLimitCategory=number('limit_category'),
                   RequiredDisenchantSkill=number('de_skill'), DisenchantID=number('de_id'),
                   description='', ScriptName='', VerifiedBuild=None)
        row['class'] = cls
        # Use existing bow ammunition convention; never inherit unrelated flags or stats.
        row['ammo_type'] = 2 if (cls,sub,slot) == (2,2,15) else 0
        for i in range(1,6):
            row[f'spellcooldown_{i}'] = row[f'spellcategorycooldown_{i}'] = -1
        if item['stats'] != '-':
            for i, pair in enumerate(item['stats'].split(','), 1):
                row[f'stat_type{i}'], row[f'stat_value{i}'] = map(int,pair.split(':'))
        role = number('effect_role')
        if role:
            row['spellid_1'] = role
            row['spelltrigger_1'] = 2 if number('effect_role') <= 90106 else (1 if role in (90109,90110) else 0)
            row['spellppmRate_1'] = float(item['ppm'])
            if role in (90111,90112,90113):
                row['spellcooldown_1'] = 300000
                # Provisional family category; verify installed data and client before deployment.
                row['spellcategory_1'] = 65000
                row['spellcategorycooldown_1'] = 300000
        if item_id == 102011:
            row['description'] = 'An ember that refuses to extinguish.'
        rows.append(row)
    return rows


def literal(value):
    if value is None:
        return 'NULL'
    if isinstance(value, str):
        if '\\' in value or '\n' in value or '\r' in value:
            raise ValueError('unsupported SQL string')
        return "'" + value.replace("'", "''") + "'"
    return str(value)


def insert_statement(rows):
    if [row['entry'] for row in rows] != list(range(102000,102025)):
        raise ValueError('unexpected candidate IDs')
    cols = ', '.join(f'`{col}`' for col in COLUMNS)
    selects = []
    for i,row in enumerate(rows):
        selects.append('SELECT ' + ', '.join(literal(row[col]) + (f' AS `{col}`' if i == 0 else '') for col in COLUMNS))
    names = ', '.join(literal(row['name']) for row in rows)
    category_collision = ' OR '.join(f'`spellcategory_{i}` = 65000' for i in range(1,6))
    return (f'INSERT INTO `item_template` ({cols})\nSELECT candidate.* FROM (\n' + '\nUNION ALL\n'.join(selects)
            + '\n) AS candidate\nCROSS JOIN (SELECT COUNT(*) AS conflicts FROM `item_template`\n'
            + f' WHERE `entry` BETWEEN 102000 AND 102024 OR `name` IN ({names}) OR {category_collision}) AS guard\nWHERE guard.conflicts = 0;')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--catalogue', type=Path, required=True)
    parser.add_argument('--dbc-dir', type=Path, required=True)
    args = parser.parse_args()
    rows = make_rows(args.catalogue, args.dbc_dir)
    print('-- FIXTURE REVIEW ONLY. DO NOT RUN ON A LIVE SERVER.\n-- Weapon effects and provisional horn category are not release-validated. No COMMIT permitted.\nSTART TRANSACTION;')
    print(insert_statement(rows))
    print('SELECT ROW_COUNT() AS inserted_fixture_rows;\nROLLBACK;')
