"""Check a schedule independently of the construction. Python 3.8+."""
import json
import sys
from collections import Counter
from itertools import combinations
from pathlib import Path


def check(rounds):
    if type(rounds) is not list or len(rounds) != 8:
        raise ValueError("expected exactly 8 rounds")
    people = list(range(1, 56))
    seen = {}
    for r, tables in enumerate(rounds, 1):
        if type(tables) is not list or any(type(t) is not list for t in tables):
            raise ValueError(f"round {r}: expected a list of tables")
        if sorted(map(len, tables)) != [5]*5 + [6]*5:
            raise ValueError(f"round {r}: incorrect table sizes")
        ids = [p for t in tables for p in t]
        if any(type(p) is not int for p in ids) or sorted(ids) != people:
            raise ValueError(f"round {r}: expected each integer from 1 to 55 once")
        for j, table in enumerate(tables, 1):
            for pair in combinations(sorted(table), 2):
                if pair in seen:
                    raise ValueError(f"pair {pair} repeated at (round, table) {seen[pair]} and {(r,j)}")
                seen[pair] = (r, j)
    counts = Counter(int(pair in seen) for pair in combinations(people, 2))
    if counts != {0: 485, 1: 1000}:
        raise ValueError(f"unexpected pair counts {counts}")
    return len(seen)


if __name__ == "__main__":
    path = Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).with_name("schedule.json")
    try:
        n = check(json.loads(path.read_text(encoding="utf-8-sig")))
    except (ValueError, OSError) as e:
        sys.exit(f"FAIL: {e}")
    print(f"PASS: 8 rounds, IDs 1..55 once per round, 5x5 + 5x6 each round, {n} distinct pairs, 0 repeats, 485 unused.")
