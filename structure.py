"""Check the cyclic construction, the exports and both extension obstructions."""

import csv
import json
from collections import Counter
from itertools import combinations
from pathlib import Path
from tempfile import TemporaryDirectory

from build import ROOT, write_data
from verify import check


def require(condition, message):
    if not condition:
        raise ValueError(message)


def extra_guest(rounds, used=frozenset()):
    # Use one five-seat group or skip the current round.
    if not rounds:
        yield len(used) // 5
        return
    yield from extra_guest(rounds[1:], used)
    for t in rounds[0]:
        if len(t) == 5 and used.isdisjoint(t):
            yield from extra_guest(rounds[1:], used.union(t))


def starter_test(first):
    differences = set()
    fixed = set()
    for t in first:
        for a, b in combinations(sorted(t), 2):
            i, x = divmod(a - 1, 8)
            j, y = divmod(b - 1, 8)
            if b > 48:
                require(a <= 48 and (i, b) not in fixed, (a, b))
                fixed.add((i, b))
            else:
                d = (y - x) % 8
                if i == j:
                    d = min(d, 8 - d)
                    require(1 <= d <= 3, (a, b))
                require((i, j, d) not in differences, (a, b))
                differences.add((i, j, d))
    require((len(fixed), len(differences)) == (33, 92), 'pair orbits')


def exports(rounds):
    with TemporaryDirectory() as tmp:
        path = Path(tmp)
        write_data(path)
        for name in ('tables.csv', 'people.csv', 'schedule.json'):
            require((path/name).read_text('utf8') == (ROOT/name).read_text('utf8'), name)
    with (ROOT/'people.csv').open(encoding='utf8', newline='') as f:
        itineraries = {int(r[0]): list(map(int, r[1:])) for r in list(csv.reader(f))[1:]}
    require(sorted(itineraries) == list(range(1, 56)), 'player IDs')
    pairs = Counter(sum(a == b for a, b in zip(x, y))
                    for x, y in combinations(itineraries.values(), 2))
    require(pairs == {0: 485, 1: 1000}, pairs)
    for r, tables in enumerate(rounds):
        for index, table in enumerate(tables, 1):
            require(all(itineraries[p][r] == index for p in table), (r, table))
    freq = Counter(sum(t <= 5 for t in row) for row in itineraries.values())
    require(freq == {0: 2, 3: 8, 4: 24, 5: 16, 8: 5}, freq)
    print('Exports agree. Visits to six-person tables:', sorted(freq.items()))


def extension_tests(rounds):
    counts = Counter(extra_guest(rounds))
    require(max(counts) == 6 and counts[6] == 8, counts)
    print('Guest choices by number of rounds:', sorted(counts.items()))
    met = {tuple(sorted(pair)) for w in rounds for t in w for pair in combinations(t, 2)}
    group = set(range(33, 41))
    for p in sorted(group):
        strangers = [x for x in range(1, 56)
                     if x != p and tuple(sorted((p, x))) not in met]
        companions = [t for k in (4, 5) for t in combinations(strangers, k)
                      if met.isdisjoint(combinations(t, 2))]
        require(len(companions) == 3 and all(len(t) == 4 for t in companions), p)
        shared = [set(t) for t in companions if group.intersection(t)]
        require(len(shared) == 1 and len(shared[0] & group) == 1
                and {51, 53, 55} <= shared[0], p)
        print('Possible new companions for', p, companions)
    print('At least 7 five-person tables required for players 33 to 40.')


if __name__ == '__main__':
    schedule = json.loads((ROOT/'schedule.json').read_bytes())
    check(schedule)
    starter_test(schedule[0])
    exports(schedule)
    extension_tests(schedule)
    print('PASS')
