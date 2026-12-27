# A kernel-checked cyclic schedule · 循环赛程的形式化验证

[Cyclic55.lean](Cyclic55.lean) uses only Lean 4.24.0 and its bundled `Std`.
The reference is [the public schedule at a2d0f7a](https://github.com/alenlili/social-golfer-55-cyclic-schedule/tree/a2d0f7ab87c2734e7042d3c8524b03f7bbd93124).

## What the proof establishes

The only schedule data in Lean are the ten ordered rows of [starter.txt](starter.txt).
`seats r t` uses the README's shift by `r` within each block of eight mobile IDs.
Add one to the `Fin 8` round index and the `Fin 10` table index for the printed numbers.
Player IDs already run from 1 through 55.

* `first` and `period` recover the starter and show that adding eight to a shift leaves every ID unchanged.
* `tables` proves that tables 1–5 have six distinct players each and tables 6–10 have five each. All IDs are in range. Hosts 49–55 sit at tables 1–7 respectively.
* `attendance` gives each ID exactly one table per round. With distinct seats on each table this gives exactly one seat.
* `noRepeat` proves that tables in different rounds share at most one player, for every choice of rounds and tables.

Undoing the first shift reduces any two rounds to the starter and one translate. Exchanging the rounds reduces the circular gap to 1, 2, 3 or 4. Lean checks the 400 resulting intersections and proves the reduction. This uses the cyclic symmetry directly, without needing the README's difference table.

## 证明范围

Lean 只录入 [starter.txt](starter.txt) 的十桌，按 README 的公式在每个八人组内轮换。轮次与桌号的内部索引从 0 开始，对外均加 1。人员编号沿用 1 至 55。

* `first` 与 `period` 证明首轮还原和八步周期。
* `tables` 证明每轮第 1 至 5 桌各有六人，第 6 至 10 桌各有五人，编号合法且桌内无重复，49 至 55 号分别固定在第 1 至 7 桌。
* `attendance` 证明每人每轮恰好在一桌，结合桌内无重复即恰好入座一次。
* `noRepeat` 证明不同轮的任意两桌至多相交一人。先同时逆移到首轮，必要时交换两轮，将轮差化为 1 至 4。Lean 证明该归约并核查全部 400 个交集。

The Lean theorem concerns the generated schedule. JSON and CSV correspondence is a separate data check. The proofs do not cover the two extension/deletion obstructions, visit statistics, search or global optimality.

定理针对构造出的完整八轮赛程。JSON、CSV 与构造的一致性另行核对。未形式化两项扩展与删除障碍、大桌次数分布、搜索过程或全局最优性。

## Replay · 复验

Run from the repository root with Lean 4.24.0 on the path. 在仓库根目录运行以下命令。

```sh
lean -j1 Cyclic55.lean
```

Expected exit status 0 and the following output. 正常退出码为 0，输出如下。

```text
'Cyclic55.first' depends on axioms: [propext, Quot.sound]
'Cyclic55.period' depends on axioms: [propext, Quot.sound]
'Cyclic55.tables' depends on axioms: [propext, Classical.choice, Quot.sound]
'Cyclic55.attendance' depends on axioms: [propext, Classical.choice, Quot.sound]
'Cyclic55.noRepeat' depends on axioms: [propext, Classical.choice, Quot.sound]
```

For an optional seat-by-seat comparison with [schedule.json](schedule.json), use Python 3.10+ with the same Lean installation. 以下可选命令逐座位核对公开 JSON，使用 Python 3.10 及以上版本。成功时输出 `440 seats match`。

```sh
python -B -c "import json,pathlib,subprocess; p=pathlib.Path; src=p('Cyclic55.lean').read_text(encoding='utf8')+'\n#eval IO.println (toString Cyclic55.schedule)\n'; out=subprocess.check_output(['lean','-j1','--stdin'],input=src.encode()); assert json.loads(out.splitlines()[-1])==json.loads(p('schedule.json').read_bytes()); print('440 seats match')"
```

The original [verification instructions](README.md#verify-and-reproduce) also check both CSV files.
原仓库的[复验命令](README.md#verify-and-reproduce)还会核对两份 CSV。
