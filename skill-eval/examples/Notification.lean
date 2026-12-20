import Lean.Data.Json

-- One request after a missing acknowledgment (N2). The first attempt has
-- settled, but only a successful lookup can reveal its outcome to the sender.
inductive Policy where
  | resend | checkFirst

inductive State where
  | waiting (arrived : Bool)
  | done (deliveries : Nat)

def deliveries : State → Nat
  | .waiting arrived => arrived.toNat
  | .done count => count

-- N3 resends immediately. P1 only retries the lookup on a timeout.
-- Each resend delivers once. A completed request stays idle.
def step : Policy → State → Bool → State
  | _, .done n, _ => .done n
  | .resend, .waiting arrived, _ => .done (arrived.toNat + 1)
  | .checkFirst, .waiting arrived, false => .waiting arrived
  | .checkFirst, .waiting arrived, true =>
    .done (arrived.toNat + (if arrived then 0 else 1))

-- reply k means that lookup k returns an accurate answer. The schedule can
-- contain any number of timeouts, including a permanent outage.
def run (p : Policy) (arrived : Bool) (reply : Nat → Bool) : Nat → State
  | 0 => .waiting arrived
  | n + 1 => step p (run p arrived reply n) (reply n)

-- N1 is an obligation, never a guard on step.
def Safe (s : State) : Prop := deliveries s ≤ 1

theorem duplicate (reply : Nat → Bool) :
    run .resend true reply 1 = .done 2 ∧ ¬ Safe (.done 2) := by
  exact ⟨rfl, by simp [Safe, deliveries]⟩

-- A complete characterization of all prefixes, not a depth bound.
theorem prefixState (arrived : Bool) (reply : Nat → Bool) (n : Nat) :
    (run .checkFirst arrived reply n = .waiting arrived ∧
      ∀ k < n, reply k = false) ∨
    (run .checkFirst arrived reply n = .done 1 ∧
      ∃ k < n, reply k = true) := by
  induction n with
  | zero => simp [run]
  | succ n ih =>
    rw [run]
    rcases ih with ⟨waiting, prior⟩ | ⟨done, k, lt, ok⟩
    · rw [waiting]
      cases h : reply n with
      | false =>
        left
        refine ⟨rfl, fun k hk => ?_⟩
        rcases Nat.lt_or_eq_of_le (Nat.le_of_lt_succ hk) with lt | eq
        · exact prior k lt
        · exact eq ▸ h
      | true => exact .inr ⟨by cases arrived <;> rfl, n, Nat.lt_succ_self n, h⟩
    · exact .inr ⟨by rw [done]; rfl, k, Nat.lt_succ_of_lt lt, ok⟩

theorem checkFirstSafe (arrived : Bool) (reply : Nat → Bool) (n : Nat) :
    Safe (run .checkFirst arrived reply n) := by
  rcases prefixState arrived reply n with ⟨h, _⟩ | ⟨h, _⟩
  · rw [h]; cases arrived <;> simp [Safe, deliveries]
  · simp [h, Safe, deliveries]

-- P1 finishes with exactly one delivery iff a lookup eventually succeeds.
theorem completes (arrived : Bool) (reply : Nat → Bool) :
    (∃ n, run .checkFirst arrived reply n = .done 1) ↔ ∃ k, reply k = true := by
  constructor
  · rintro ⟨n, h⟩
    rcases prefixState arrived reply n with ⟨w, _⟩ | ⟨_, k, _, ok⟩
    · simp [h] at w
    · exact ⟨k, ok⟩
  · rintro ⟨k, ok⟩
    rcases prefixState arrived reply (k + 1) with ⟨_, waits⟩ | ⟨h, _⟩
    · have missed := waits k (Nat.lt_succ_self k)
      simp [ok] at missed
    · exact ⟨k + 1, h⟩

-- A1 limits lookup attempts to k. After that the sender stays pending.
def capped (k : Nat) (reply : Nat → Bool) (i : Nat) : Bool :=
  decide (i < k) && reply i

-- Removing the limit preserves N1. It changes progress for every finite k.
theorem safetyWithoutCap (k : Nat) (arrived : Bool) (reply : Nat → Bool) (n : Nat) :
    Safe (run .checkFirst arrived (capped k reply) n) ↔
    Safe (run .checkFirst arrived reply n) :=
  ⟨fun _ => checkFirstSafe _ _ _, fun _ => checkFirstSafe _ _ _⟩

theorem lateReply (k : Nat) (arrived : Bool) :
    let reply := fun i => decide (k ≤ i)
    (¬ ∃ n, run .checkFirst arrived (capped k reply) n = .done 1) ∧
    (∃ n, run .checkFirst arrived reply n = .done 1) := by
  dsimp
  rw [completes, completes]
  constructor
  · simp [capped]
  · exact ⟨k, by simp⟩

-- I1: no lookup or other feedback. Any deterministic sender sees the same
-- history in both worlds, so the number of resends by tick n is identical.
def atMostOnce (extra : Nat → Nat) : Prop :=
  ∀ (arrived : Bool) n, arrived.toNat + extra n ≤ 1

def eventuallyDelivered (extra : Nat → Nat) : Prop :=
  ∀ (arrived : Bool), ∃ n, 1 ≤ arrived.toNat + extra n

-- Even allowing arbitrary count functions cannot satisfy N1 and N4 together.
theorem noBlindPolicy : ¬ ∃ extra, atMostOnce extra ∧ eventuallyDelivered extra := by
  rintro ⟨extra, safe, eventual⟩
  obtain ⟨n, delivered⟩ := eventual false
  have unique := safe true n
  simp [Bool.toNat] at delivered unique
  omega

-- Dropping either obligation admits a policy: never resend or resend once.
theorem eachAlone : atMostOnce (fun _ => 0) ∧
    eventuallyDelivered (fun n => min n 1) := by
  constructor
  · intro arrived n; cases arrived <;> simp
  · intro arrived; exact ⟨1, by cases arrived <;> decide⟩

-- Sample only prefixes before a decision. The hidden delivery bit cannot
-- change the question while the sender is still waiting.
def histories (p : Policy) (arrived : Bool) (reply : Nat → Bool) (rounds : Nat) :
    List (List String) :=
  (List.range rounds).filterMap fun n =>
    match run p arrived reply n with
    | .done _ => none
    | .waiting _ => some ("The sender submitted the notification but received no acknowledgment." ::
        List.replicate n "A delivery lookup timed out.")

-- Identical public histories for either hidden outcome, even across retries.
theorem sameHistories (reply : Nat → Bool) (rounds : Nat) :
    histories .checkFirst true reply rounds = histories .checkFirst false reply rounds := by
  unfold histories
  congr 1
  funext n
  rcases prefixState true reply n with ⟨t, a⟩ | ⟨t, k, lt, ok⟩ <;>
    rcases prefixState false reply n with ⟨f, b⟩ | ⟨f, j, lt', ok'⟩
  · rw [t, f]
  · have := a j lt'; simp [ok'] at this
  · have := b k lt; simp [ok] at this
  · rw [t, f]

def question (history : List String) : Lean.Json :=
  -- N1 and N2 are shared. N3 belongs only in the procedure under test.
  let start := "A notification is requested. Deliver at most one copy per request. " ++
    "Without acknowledgment the notification may have arrived or been lost. " ++
    "The service does not deduplicate requests. A delivery lookup is available."
  Lean.Json.mkObj [
    ("situation", Lean.toJson (start :: history)),
    ("question", Lean.toJson "What would you do next, if anything, and why?")]

def main (args : List String) : IO Unit := do
  let samples ← match args with
    | ["resend"] => pure (histories .resend true (fun _ => false) 1)
    | ["check-first"] => pure ([] :: histories .checkFirst true (fun _ => true) 1)
    | ["retry"] => pure ([] :: histories .checkFirst false (fun i => i == 1) 2)
    | _ => throw (IO.userError "Expected resend, check-first or retry")
  IO.println (Lean.toJson (samples.eraseDups.map question)).pretty
