import Std

/- Arithmetic model of the lease, independent of rendering or random seeds.
   The contracts below are exercised on Lease by tests/lease_test.gd.
   This does not verify the Godot runtime or a human player's choices. -/
namespace LeaseBalance

def fatigue (day : Nat) : Nat :=
  if day < 8 then 1 else if day < 21 then 2 else if day < 31 then 3 else 5

def debit (day spare : Nat) : Nat := fatigue day - 2 * spare

theorem early_sleep (day spare : Nat) :
    debit day (spare + 1) ≤ debit day spare ∧
    debit day spare ≤ debit day (spare + 1) + 2 ∧
    debit day 3 = 0 := by
  unfold debit fatigue
  split <;> repeat' first | omega | split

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

-- A flooded B01 on nights 8..31, after at least three wet nights.
-- Even with no cold, noise, dirt, or missed chores, mildew costs 15 mood.
-- Up to +3 per paid slot, plus 1 for the sole +4 rest. Breakfast adds at
-- most 2. Unused slots reduce fatigue. A washed interview shirt adds 5.
def allowance (day : Nat) : Int := if day % 6 = 2 then 5 else 0

theorem flooded_day (day spent : Nat) (hd : 8 ≤ day) (hs : spent ≤ 3)
    (actions breakfast night : Int)
    (ha : actions ≤ 3 * (spent : Int) + 1)
    (hb : breakfast ≤ 2)
    (hn : night ≤ allowance day - 15 - (debit day (3 - spent) : Int)) :
    actions + breakfast + night ≤ allowance day - 5 := by
  have h : 2 ≤ fatigue day := by
    unfold fatigue
    split <;> repeat' first | omega | split
  unfold debit at hn
  omega

def opportunities : Nat → Int
  | 0 => 0
  | n + 1 => opportunities n + allowance (8+n)

-- 'morning i' includes the breakfast on day i. A surviving player's next
-- morning has at most the previous total plus the bounded daily gain.
theorem flooded_span (morning : Nat → Int)
    (first : morning 8 ≤ 100)
    (step : ∀ d : Nat, 8 ≤ d → d < 32 →
      morning (d+1) ≤ morning d + allowance d - 5) :
    morning 32 ≤ 0 := by
  have bound : ∀ n : Nat, n ≤ 24 →
      morning (8+n) ≤ 100 + opportunities n - 5 * (n : Int) := by
    intro n
    induction n with
    | zero => intro _; simpa [opportunities] using first
    | succ n ih =>
      intro h
      have prev := ih (by omega)
      have next := step (8+n) (by omega) (by omega)
      rw [← Nat.add_assoc 8 n 1, opportunities]
      omega
  exact Int.le_trans (bound 24 (by decide)) (by decide)

theorem no_flooded_survival (morning : Nat → Int)
    (first : morning 8 ≤ 100) (alive : 0 < morning 32)
    (days : ∀ d : Nat, 8 ≤ d → d < 32 →
      ∃ (k : Nat) (a b n : Int), k ≤ 3 ∧ a ≤ 3 * (k : Int) + 1 ∧ b ≤ 2 ∧
        n ≤ allowance d - 15 - (debit d (3-k) : Int) ∧
        morning (d+1) ≤ morning d + a + n + b) : False := by
  apply Int.not_le.mpr alive
  apply flooded_span morning first
  intro d hd h32
  obtain ⟨k,a,b,n,hk,ha,hb,hn,hgain⟩ := days d hd h32
  have h := flooded_day d k hd hk a b n ha hb hn
  omega

-- Gross expected health + mood for next morning, measured in hundredths
-- of a point before cap or game over. An oversized box grants +6 or -7.
def gross (risk : Int) : Int := (100 - risk) * 6 - risk * 7

theorem box_tradeoff : gross 45 < 300 ∧ 300 < gross 20 ∧ gross 20 < gross 0 := by
  decide

-- A necessary cash condition irrespective of purchase order. This ideal
-- budget ignores when requests arrive and which slots the driver can spare.
theorem full_cart (moves : Nat) :
    (20 + 5 * 12 + moves * 5 ≥ 14 * 10 + 25 + 55 + 3 + 5) ↔ 30 ≤ moves := by
  omega

end LeaseBalance
