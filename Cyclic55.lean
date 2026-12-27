import Std

/-!
A cyclic social golfer design. The external round and table numbers are
their Fin indices plus one. Player numbers are already one-based.
-/

namespace Cyclic55

abbrev Table := Fin 10
abbrev Round := Fin 8

/-- The ten rows of starter.txt in seat order. -/
def starter (t : Table) : List Nat :=
  match t.val with
  | 0 => [49, 34, 16, 23, 25, 43]
  | 1 => [50, 3, 20, 47, 14, 37]
  | 2 => [51, 42, 31, 4, 13, 18]
  | 3 => [52, 1, 40, 26, 19, 15]
  | 4 => [53, 12, 7, 44, 22, 28]
  | 5 => [54, 27, 24, 38, 41]
  | 6 => [55, 5, 46, 29, 17]
  | 7 => [30, 21, 8, 2, 10]
  | 8 => [32, 9, 45, 39, 11]
  | _ => [36, 35, 48, 33, 6]

def shift (r p : Nat) : Nat :=
  if 1 ≤ p ∧ p ≤ 48 then 8 * ((p - 1) / 8) + ((p - 1) % 8 + r) % 8 + 1 else p

def seats (r : Round) (t : Table) : List Nat := (starter t).map (shift r.val)

def schedule : List (List (List Nat)) :=
  (List.finRange 8).map fun r => (List.finRange 10).map (seats r)

private theorem shift_add (a b p : Nat) :
    shift a (shift b p) = shift ((b + a) % 8) p := by
  unfold shift
  split
  · split <;> omega
  · rfl

private theorem shift_zero (p : Nat) : shift 0 p = p := by
  unfold shift
  split <;> omega

private theorem undo (r : Round) (p : Nat) :
    shift (8 - r.val) (shift r.val p) = p := by
  rw [shift_add, show (r.val + (8 - r.val)) % 8 = 0 by omega, shift_zero]

private theorem redo (r : Round) (p : Nat) :
    shift r.val (shift (8 - r.val) p) = p := by
  rw [shift_add, show (8 - r.val + r.val) % 8 = 0 by omega, shift_zero]

private theorem same (r : Round) {p q : Nat} (h : shift r.val p = shift r.val q) : p = q := by
  simpa only [undo] using congrArg (shift (8 - r.val)) h

private theorem range_shift (a p : Nat) (hp : 1 ≤ p ∧ p ≤ 55) :
    1 ≤ shift a p ∧ shift a p ≤ 55 := by
  unfold shift
  split <;> omega

theorem first (t : Table) : seats 0 t = starter t := by
  have id0 : shift 0 = id := funext shift_zero
  simp [seats, id0]

theorem period (r p : Nat) : shift (r + 8) p = shift r p := by
  unfold shift
  split <;> omega

private theorem back (r : Round) (t : Table) (p : Nat) :
    p ∈ seats r t ↔ shift (8 - r.val) p ∈ starter t := by
  constructor
  · intro h
    obtain ⟨q, hq, rfl⟩ := List.mem_map.mp h
    rwa [undo]
  · exact fun h => List.mem_map.mpr ⟨_, h, redo r p⟩

-- Only the starter is checked for sizes, validity, hosts and attendance.
private theorem rows : ∀ t : Table,
    (starter t).length = (if t.val < 5 then 6 else 5) ∧
    (starter t).Nodup ∧
    (∀ p ∈ starter t, 1 ≤ p ∧ p ≤ 55) ∧
    (t.val < 7 → 49 + t.val ∈ starter t) := by decide +kernel

private theorem covers : ∀ i : Fin 55, ∃ t : Table, i.val + 1 ∈ starter t ∧
    ∀ u : Table, i.val + 1 ∈ starter u → u = t := by decide +kernel

theorem tables (r : Round) (t : Table) :
    (seats r t).length = (if t.val < 5 then 6 else 5) ∧
    (seats r t).Nodup ∧
    (∀ p ∈ seats r t, 1 ≤ p ∧ p ≤ 55) ∧
    (t.val < 7 → 49 + t.val ∈ seats r t) := by
  obtain ⟨len, nd, ok, hosts⟩ := rows t
  refine ⟨by simpa [seats] using len, ?_, ?_, ?_⟩
  · apply List.pairwise_map.mpr
    exact List.Pairwise.imp (fun h he => h (same r he)) nd
  · intro p hp
    obtain ⟨q, hq, rfl⟩ := List.mem_map.mp hp
    exact range_shift _ q (ok q hq)
  · intro h
    apply (back r t _).mpr
    simpa [shift, show ¬ 49 + t.val ≤ 48 by omega] using hosts h

theorem attendance (r : Round) (p : Nat) (hp : 1 ≤ p ∧ p ≤ 55) :
    ∃ t : Table, p ∈ seats r t ∧ ∀ u : Table, p ∈ seats r u → u = t := by
  have h := range_shift (8 - r.val) p hp
  have z := covers ⟨shift (8 - r.val) p - 1, by omega⟩
  simp only [Nat.sub_add_cancel h.1] at z
  simpa only [back] using z

-- For a positive circular gap one can exchange the rounds to get gap ≤ 4.
-- Only four translates, with 10 × 10 intersections each, are needed.
set_option maxHeartbeats 1500000 in
private theorem gaps : ∀ i : Fin 4, ∀ t u : Table,
    ((starter t).filter fun p => (seats ⟨i.val + 1, by omega⟩ u).contains p).length ≤ 1 := by
  decide +kernel

private theorem atMostOne {l : List Nat} {x y : Nat}
    (h : l.length ≤ 1) (hx : x ∈ l) (hy : y ∈ l) : x = y := by
  match l with
  | [] => simp at hx
  | [z] => exact (List.eq_of_mem_singleton hx).trans (List.eq_of_mem_singleton hy).symm
  | _ :: _ :: _ => simp at h

private theorem shortGap (r s : Round) (t u : Table) (x y : Nat)
    (hx : x ∈ seats r t ∧ x ∈ seats s u) (hy : y ∈ seats r t ∧ y ∈ seats s u)
    (hd : 1 ≤ (s.val + (8 - r.val)) % 8 ∧ (s.val + (8 - r.val)) % 8 ≤ 4) :
    x = y := by
  let d := (s.val + (8 - r.val)) % 8
  let i : Fin 4 := ⟨d - 1, by unfold d; omega⟩
  let v : Round := ⟨i.val + 1, by omega⟩
  have hv : v.val = d := Nat.sub_add_cancel hd.1
  have hit (p : Nat) (hp : p ∈ seats r t ∧ p ∈ seats s u) :
      shift (8 - r.val) p ∈ (starter t).filter (fun z => (seats v u).contains z) := by
    refine List.mem_filter.mpr ⟨(back r t p).mp hp.1, List.contains_iff_mem.mpr ?_⟩
    obtain ⟨q, hq, he⟩ := List.mem_map.mp hp.2
    exact List.mem_map.mpr ⟨q, hq, by rw [hv, ← he, shift_add]⟩
  have e := congrArg (shift r.val) (atMostOne (gaps i t u) (hit x hx) (hit y hy))
  simpa only [redo] using e

/-- Two people at one table in each of two distinct rounds must be the same person. -/
theorem noRepeat (r s : Round) (hrs : r ≠ s) (t u : Table) (x y : Nat)
    (xr : x ∈ seats r t) (yr : y ∈ seats r t)
    (xs : x ∈ seats s u) (ys : y ∈ seats s u) : x = y := by
  have hn : r.val ≠ s.val := fun he => hrs (Fin.ext he)
  by_cases h : (s.val + (8 - r.val)) % 8 ≤ 4
  · exact shortGap r s t u x y ⟨xr, xs⟩ ⟨yr, ys⟩ (by omega)
  · exact shortGap s r u t x y ⟨xs, xr⟩ ⟨ys, yr⟩ (by omega)

#print axioms first
#print axioms period
#print axioms tables
#print axioms attendance
#print axioms noRepeat

end Cyclic55
