#!/usr/bin/env python3
"""Exercise candidate INSERT and rollback on a local SQLite fixture, not MySQL."""
import argparse
import sqlite3
from pathlib import Path
from build_boss_sql_review import COLUMNS, insert_statement, make_rows


def test(catalogue, dbc_dir):
    rows = make_rows(catalogue, dbc_dir)
    sql = insert_statement(rows)
    assert all(len(row) == 138 for row in rows)
    assert rows[6]['Material'] == 1 and rows[11]['Material'] == -1
    assert rows[2]['ammo_type'] == 2 and rows[12]['stat_type2'] == 45
    assert rows[22]['spellcooldown_1'] == 300000 and rows[22]['ItemLimitCategory'] == 90
    assert all(row['spellcategory_1'] == 65000 and row['spellcategorycooldown_1'] == 300000 for row in rows[22:25])
    fixtures = (
        ('clean', [(14145, 'Cursed Felblade')], 25),
        ('id collision', [(102012, 'Other')], 0),
        ('name collision', [(555, 'FLINTSTONE BOW')], 0),
        ('replay', [(102000, rows[0]['name'])], 0),
        ('category collision', [(555, 'Unrelated Trinket')], 0),
    )
    for label, existing, expected in fixtures:
        conn = sqlite3.connect(':memory:')
        columns = ', '.join('`' + key + '` ' + ('INTEGER PRIMARY KEY' if key == 'entry' else 'TEXT COLLATE NOCASE' if key == 'name' else '') for key in COLUMNS)
        conn.execute('CREATE TABLE item_template (' + columns + ')')
        conn.executemany('INSERT INTO item_template(entry,name) VALUES (?,?)', existing)
        if label == 'category collision':
            conn.execute('UPDATE item_template SET spellcategory_5=65000 WHERE entry=555')
        conn.commit()
        before = conn.execute('SELECT * FROM item_template').fetchall()
        conn.execute('BEGIN')
        assert conn.execute(sql).rowcount == expected, label
        assert conn.execute('SELECT COUNT(*) FROM item_template').fetchone()[0] == len(existing) + expected
        if expected:
            for row in rows:
                actual = conn.execute('SELECT * FROM item_template WHERE entry=?', (row['entry'],)).fetchone()
                assert actual == tuple(row[key] for key in COLUMNS), row['entry']
        conn.rollback()
        assert conn.execute('SELECT * FROM item_template').fetchall() == before
        conn.close()
        print('RFC_SQL_FIXTURE_PASS', label, expected)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--catalogue', type=Path, required=True)
    parser.add_argument('--dbc-dir', type=Path, required=True)
    args = parser.parse_args()
    test(args.catalogue, args.dbc_dir)
