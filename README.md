# A cyclic schedule for 55 people in groups of five and six

[中文说明与证明](README.zh-CN.md) · [Tables by round](tables.csv) · [Individual itineraries](people.csv) · [Full schedule](schedule.json)

**Eight rounds, ten tables per round, no repeated pair.** Give each person a permanent ID from 1 to 55. Tables 1–5 seat six people each. Tables 6–10 seat five each. Players 49–55 remain at tables 1–7 respectively and can serve as hosts.

<pre>Pairs per round    5 × 15 + 5 × 10 = 125
Pairs meeting once 8 × 125 = 1,000
Pairs never meeting 1,485 − 1,000 = 485</pre>

The schedule does not balance time at larger tables. The counts of people with 0, 3, 4, 5 or 8 visits to six-person tables are 2, 8, 24, 16 and 5 respectively.

## One round specifies all eight

| Table | Player IDs in round 1 |
|---:|:---|
| 1 | 49, 34, 16, 23, 25, 43 |
| 2 | 50, 3, 20, 47, 14, 37 |
| 3 | 51, 42, 31, 4, 13, 18 |
| 4 | 52, 1, 40, 26, 19, 15 |
| 5 | 53, 12, 7, 44, 22, 28 |
| 6 | 54, 27, 24, 38, 41 |
| 7 | 55, 5, 46, 29, 17 |
| 8 | 30, 21, 8, 2, 10 |
| 9 | 32, 9, 45, 39, 11 |
| 10 | 36, 35, 48, 33, 6 |

Divide players 1–48 into six consecutive groups A through F of eight players. Advance each mobile ID by one within its group every round, wrapping 8 to 1, 16 to 9 and so on. Keep the seven hosts in place. For a mobile player numbered `8g + i + 1` in the [starter](starter.txt), with group g from 0 to 5 and index i from 0 to 7, use

<pre>round r + 1     8g + ((i + r) mod 8) + 1     for r = 0,…,7.</pre>

## Why no pair repeats

The first round uses each ID once. Each shift is a permutation, preserving attendance and table sizes.

**Pairs involving a host.** Hosts sit separately. The mobile groups at the seven host tables are EBCDF, ACFBE, FDABC, AEDCB, BAFCD, DCEF and AFDC. Within each table the letters are distinct. Each host therefore meets all eight members of every represented group exactly once.

**Different mobile groups.** For each pair of groups in alphabetical order, record the index of the second player minus the index of the first, modulo 8. This difference is unchanged by a shift. The upper triangle gives all differences at the starter tables, one digit per pair. For example, players 3 and 14 at table 2 have indices 2 and 5, yielding difference 3 for AB.

| Group | A | B | C | D | E | F |
|:--|:--|:--|:--|:--|:--|:--|
| A | 2 | 012356 | 1234567 | 013456 | 23567 | 12456 |
| B | | 2 | 234567 | 0123457 | 12467 | 012345 |
| C | | | — | 1234567 | 1356 | 013456 |
| D | | | | — | 1367 | 012356 |
| E | | | | | 123 | 1234567 |
| F | | | | | | — |

There is no repeated digit within any off-diagonal entry. Thus the same pair of people could only come from one starter pair. Its first member changes on every shift, ruling out repetition.

**Same mobile group.** The diagonal lists the shorter circular distance `min(|i − j|, 8 − |i − j|)`. A dash means no such pair. The distances within each entry are distinct and none equals 4. Each pair therefore has a unique short arc, whose starting point visits all eight indices. A distance of 4 would have exchanged the endpoints after four shifts.

The table contains 92 digits. Together with the 33 host–mobile pairs this accounts for all 125 pairs of the starter.

## Two limits of this particular schedule

[structure.py](structure.py) checks both claims by finite enumeration.

1. **A ninth round cannot be appended unchanged.** For each player from 33 through 40, list everyone they have never met. Try all four- and five-person subsets of that list whose members have never met each other. Each player has exactly three possible sets of four companions and none of five. Any table with two of the eight players must also contain 51, 53 and 55. Only one such table is possible. Seating all eight would need at least seven five-person tables, but only five are available. This says nothing about the maximum after changing earlier rounds.
2. **No direct deletion from a 60-person all-sixes schedule gives this design.** Restoring just one deleted person would require picking one five-person table in every round with no original participant appearing twice among those tables. Enumerating all choices, allowing skipped rounds, gives at most six rounds and eight ways to attain six. This obstruction survives relabeling of people, rounds and tables.

## Verify and reproduce

Run from the repository root with Python 3.10 or later, standard library only.

~~~sh
python -B verify.py
python -B structure.py
~~~

[verify.py](verify.py) checks the JSON directly, with no symmetry assumptions. It also accepts a path to a different JSON file. [structure.py](structure.py) checks the starter, regenerates all exports in a temporary directory and counts all 1,485 pairs from the itineraries. To overwrite the three exports from the starter, run `python -B build.py`. JSON is nested by round, table and player. An empty last seat in the table CSV indicates a five-person table.

To repeat the optional search with a C++14 compiler, use

~~~sh
g++ -O3 -std=c++14 find_starter.cpp -o find_starter
./find_starter
~~~

In PowerShell run `.\find_starter.exe`. The [search](find_starter.cpp) uses swaps of mobile seats and simulated annealing to penalize duplicate pair differences, repeated groups at a host table and antipodal pairs. With seed 42, GCC 6.3.0 reproduced the supplied starter on run 12 at step 9,883. Search trajectories can depend on the toolchain. The certificate and the direct checks require no search.

## Related constructions

[Miller, Valkov and Abel, supplementary Table 7](https://eprints.gla.ac.uk/377866/4/377866_suppl.pdf#page=8) list seven rounds and an upper bound of eleven for this profile. [Witt-Dörring's public dataset](https://doi.org/10.5281/zenodo.23022671) already implies eight rounds. In the 60-person design with ten groups of six and nine rounds, discard one round and delete five members of one table of that round. They must sit at five distinct tables in each remaining round. The result has the required sizes. The second obstruction above distinguishes the present schedule from every such deletion.

[Walsh](https://github.com/DrewWalsh/no-repeat-rounds/blob/0af152a10803cf0d650da363b8fc20795f8ee241/orbit-search.mjs) and [Gonal](https://github.com/Rahul-Gonal/vibemath/blob/88d5e8bcc759a1b3e373e198ae0dbd7f82ebf6a3/social-golfer/src/sgp_algebra.py#L556-L606) use related group actions and pair orbits. The starter here was found by a separate search. This repository provides an explicit design with fixed hosts, without claiming a new round record, a new search method or global optimality.

The construction and software were developed and checked with AI assistance.
