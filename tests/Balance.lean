import Std

/- Arithmetic model of the lease, independent of rendering or random seeds.
   The contracts below are exercised on Lease by tests/lease_test.gd.
   This does not verify the Godot runtime or a human player's choices. -/
namespace LeaseBalance

def fatigue (day : Nat) : Nat :=
  if day < 8 then 1 else if day < 21 then 2 else if day < 31 then 3 else 5

-- Time is minutes since midnight. The runtime floors the hours remaining
-- until 22:00 and clamps a negative credit to zero.
def debit (day minute : Nat) : Nat := fatigue day - (1320 - minute) / 60

theorem early_sleep (day minute : Nat) :
    debit day minute ≤ debit day (minute + 60) ∧
    debit day (minute + 60) ≤ debit day minute + 1 ∧
    debit day 1020 = 0 ∧ debit day 1320 = fatigue day := by
  unfold debit fatigue
  split <;> repeat' first | omega | split

theorem chore_fits (minute duration : Nat) :
    (minute < 1440 ∧ minute + duration ≤ 1440) →
    minute ≤ minute + duration ∧ minute + duration ≤ 1440 := by
  omega

def heat (temp : Nat) (fan cutoff : Bool) : Nat :=
  if fan || cutoff then (temp - 79 + 1) / 2 else temp - 79

theorem relief (temp : Nat) :
    heat temp true true = heat temp false true ∧
    heat temp true true = heat temp true false ∧
    heat temp true true ≤ heat temp false false ∧
    temp - 79 ≤ 2 * heat temp true true ∧
    2 * heat temp true true ≤ temp - 79 + 1 := by
  simp [heat]
  omega

-- B01 resident sleeping at home, no drainage for three previous nights.
-- The daily caps are separate, so this overestimates what fits before midnight.
-- A clean shirt on interview night can add five points. This bound excludes
-- visits, delivery, heart-to-hearts, photos and optional invitation rewards.
theorem flooded_day (rest meal wash cleaning duty breakfast night : Int)
    (interview : Bool)
    (hr : rest ≤ 4) (hm : meal ≤ 1) (hw : wash ≤ 2) (hc : cleaning ≤ 3)
    (hd : duty ≤ 2) (hb : breakfast ≤ 2)
    (hn : night ≤ (if interview then 5 else 0) - 15) :
    rest + meal + wash + cleaning + duty + breakfast + night ≤
      if interview then 4 else -1 := by
  cases interview <;> simp at hn ⊢ <;> omega

-- Gross expected health + mood for next morning, measured in hundredths
-- of a point before cap or game over. An oversized box grants +6 or -7.
def gross (risk : Int) : Int := (100 - risk) * 6 - risk * 7

theorem box_tradeoff : gross 45 < 300 ∧ 300 < gross 20 ∧ gross 20 < gross 0 := by
  decide

-- A necessary cash condition irrespective of purchase order. This ideal
-- budget excludes the optional yard sale, meals out and available time.
theorem full_cart (moves : Nat) :
    (20 + 5 * 12 + moves * 5 ≥ 14 * 10 + 25 + 55 + 3 + 5) ↔ 30 ≤ moves := by
  omega

-- On a night with room for dinner but no breakfast, delivery buys a larger
-- recovery even if one meter is capped. Neither meter can exceed 100.
theorem delivery (hp mood : Nat) (h : hp < 97 ∨ mood < 99) :
    min 100 (hp + 3) ≤ min 100 (hp + 14) ∧
    min 100 (mood + 1) ≤ min 100 (mood + 18) ∧
    min 100 (hp + 3) + min 100 (mood + 1) < min 100 (hp + 14) + min 100 (mood + 18) ∧
    min 100 (hp + 14) + min 100 (mood + 18) ≤ 200 := by
  omega

end LeaseBalance
