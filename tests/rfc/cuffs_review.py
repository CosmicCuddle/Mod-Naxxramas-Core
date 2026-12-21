#!/usr/bin/env python3
"""Full preimage guard for 14148. Preview only; never connects to MySQL."""
import sqlite3
from build_boss_sql_review import COLUMNS, literal

# Owner-provided 138-column row, 2026-12-21. All unlisted columns are zero.
BEFORE = dict.fromkeys(COLUMNS, 0)
BEFORE.update(entry=14148, subclass=1, SoundOverrideSubclass=-1,
              name='Crystalline Cuffs', displayid=24983, Quality=2,
              BuyCount=1, BuyPrice=1043, SellPrice=208, InventoryType=9,
              AllowableClass=-1, AllowableRace=-1, ItemLevel=18, RequiredLevel=13,
              stackable=1, stat_type1=6, stat_value1=2, stat_type2=5,
              stat_value2=1, armor=14, bonding=1, description='', Material=7,
              MaxDurability=20, RequiredDisenchantSkill=25, ScriptName='',
              DisenchantID=2, VerifiedBuild=12340)
BEFORE['class'] = 4
for i in range(1, 6):
    BEFORE[f'spellcooldown_{i}'] = BEFORE[f'spellcategorycooldown_{i}'] = -1
DELTA = dict(Quality=3, ItemLevel=19, RequiredLevel=14, armor=16,
             stat_value2=3, stat_type3=45, stat_value3=4, DisenchantID=41)
AFTER = dict(BEFORE, **DELTA)


def statement(before, after, mysql=True):
    changes = ', '.join(f'`{k}` = {literal(after[k])}' for k in COLUMNS if before[k] != after[k])
    guard = []
    for key in COLUMNS:
        value = literal(before[key])
        if isinstance(before[key], str):
            lhs = f'CAST(`{key}` AS BINARY)' if mysql else f'`{key}` COLLATE BINARY'
            rhs = f'CAST({value} AS BINARY)' if mysql else value
        else:
            lhs, rhs = f'`{key}`', value
        guard.append(f'{lhs} {"<=>" if mysql else "IS"} {rhs}')
    return 'UPDATE `item_template` SET ' + changes + '\nWHERE ' + '\n  AND '.join(guard) + ';'


def test():
    cases = 0
    def run(row, expected, forward=True):
        nonlocal cases
        db = sqlite3.connect(':memory:')
        db.execute('CREATE TABLE item_template (' + ', '.join(f'`{k}`' + (' INTEGER PRIMARY KEY' if k == 'entry' else '') for k in COLUMNS) + ')')
        old, new = (BEFORE, AFTER) if forward else (AFTER, BEFORE)
        if row is not None:
            db.execute('INSERT INTO item_template VALUES (' + ','.join('?' for _ in COLUMNS) + ')', tuple(row[k] for k in COLUMNS))
        db.commit()
        initial = db.execute('SELECT * FROM item_template').fetchall()
        db.execute('BEGIN')
        assert db.execute(statement(old, new, False)).rowcount == expected
        result = db.execute('SELECT * FROM item_template').fetchall()
        assert result == ([tuple(new[k] for k in COLUMNS)] if expected else initial)
        db.rollback()
        assert db.execute('SELECT * FROM item_template').fetchall() == initial
        db.close()
        cases += 1
    for forward, old, new in [(True, BEFORE, AFTER), (False, AFTER, BEFORE)]:
        run(old, 1, forward)
        run(new, 0, forward)
        run(None, 0, forward)
        for k in COLUMNS:
            changed = dict(old)
            changed[k] = old[k] + 'x' if isinstance(old[k], str) else old[k] + 1
            run(changed, 0, forward)
    print(f'RFC_CUFFS_PREIMAGE_PASS cases={cases} fields={len(COLUMNS)} changes={len(DELTA)}')


if __name__ == '__main__':
    test()
