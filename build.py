"""Build the three public data files from the first round, using Python 3.10+."""

import csv
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent


def rotate(p, r):
    if p > 48:
        return p
    group, index = divmod(p - 1, 8)
    return group * 8 + (index + r) % 8 + 1


def generate():
    first = [list(map(int, line.split())) for line in
             (ROOT / 'starter.txt').read_text(encoding='ascii').splitlines()]
    return [[[rotate(p, r) for p in table] for table in first] for r in range(8)]


def write_data(folder):
    rounds = generate()
    data = ',\n'.join('  [\n' + ',\n'.join('    ' + json.dumps(t) for t in rnd)
                        + '\n  ]' for rnd in rounds)
    (folder / 'schedule.json').write_bytes(('[\n' + data + '\n]\n').encode('ascii'))
    with (folder / 'tables.csv').open('w', encoding='utf8', newline='') as f:
        w = csv.writer(f, lineterminator='\n')
        w.writerow(['round', 'table'] + [f'seat_{i}' for i in range(1, 7)])
        for r, rnd in enumerate(rounds, 1):
            for i, t in enumerate(rnd, 1):
                w.writerow([r, i, *t] + [''] * (6 - len(t)))
    with (folder / 'people.csv').open('w', encoding='utf8', newline='') as f:
        w = csv.writer(f, lineterminator='\n')
        w.writerow(['player'] + [f'round_{r}' for r in range(1, 9)])
        for p in range(1, 56):
            w.writerow([p] + [next(i for i, t in enumerate(rnd, 1) if p in t)
                              for rnd in rounds])


if __name__ == '__main__':
    write_data(ROOT)
