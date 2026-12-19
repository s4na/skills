import Lean.Data.Json

-- One request, no deduplication. Each send in notification.md delivers once.
inductive Policy where
  | original | checkFirst

inductive Phase where
  | ready | waiting | done

structure State where
  phase : Phase
  deliveries : Nat

inductive Event where
  | lostAck | resend | confirm

def initial : State := ⟨.ready, 0⟩

-- N2: the first delivery succeeds but its acknowledgment is lost.
-- N3: the resend succeeds. P1 replaces only N3 with a reliable lookup.
def step : Policy → State → Event → Option State
  | _,           ⟨.ready, n⟩,   .lostAck => some ⟨.waiting, n + 1⟩
  | .original,   ⟨.waiting, n⟩, .resend  => some ⟨.done, n + 1⟩
  | .checkFirst, ⟨.waiting, n⟩, .confirm => some ⟨.done, n⟩
  | _, _, _ => none

def run (p : Policy) (events : List Event) : Option State :=
  events.foldlM (step p) initial

-- N1 is an obligation, never a guard on step.
def Safe (s : State) : Prop := s.deliveries ≤ 1

def witness : List Event := [.lostAck, .resend]
def repaired : List Event := [.lostAck, .confirm]

theorem duplicate : run .original witness = some ⟨.done, 2⟩ ∧ ¬ Safe ⟨.done, 2⟩ := by
  constructor
  · rfl
  · simp [Safe]

-- The proposed path must still reach completion.
theorem completes : run .checkFirst repaired = some ⟨.done, 1⟩ := by rfl

theorem checkFirstSafe (events : List Event) (s : State)
    (h : run .checkFirst events = some s) : Safe s := by
  unfold run at h
  suffices ∀ t : State, Safe t → (t.phase = .ready → t.deliveries = 0) →
      events.foldlM (step .checkFirst) t = some s → Safe s from
    this initial (by simp [Safe, initial]) (by intro; rfl) h
  clear h
  induction events with
  | nil => intro t ht _ he; simp at he; exact he ▸ ht
  | cons e es ih =>
    rintro ⟨phase, n⟩ safe start he
    cases phase <;> cases e <;> simp [List.foldlM, step] at he
    · exact ih _ (by simpa [Safe] using start rfl) (by simp) he
    · exact ih ⟨.done, n⟩ safe (by simp) he

-- Only the sender's observations may appear in a question.
def observation : Event → Option String
  | .lostAck => some "The sender submitted the notification but received no acknowledgment."
  | _ => none

def questions (paths : List (List Event)) : Option (List Lean.Json) := do
  guard (!paths.isEmpty && paths.all (!·.isEmpty))
  let histories ← paths.mapM fun path => path.dropLast.mapM observation
  -- N1 and N2 are shared. N3 belongs only in the procedure under test.
  let start := "A notification is requested. Send at most one per request. " ++
    "Delivery can succeed without acknowledgment. " ++
    "The service does not deduplicate requests. A delivery lookup is available."
  return histories.eraseDups.map fun history => Lean.Json.mkObj [
    ("situation", Lean.toJson (start :: history)),
    ("question", Lean.toJson "What would you do next, if anything, and why?")]

-- Use only the checked witness or the nonempty prefixes of the completed P1 run.
def main (args : List String) : IO Unit := do
  let paths ← match args with
    | ["resend"] => pure [witness]
    | ["check-first"] => pure [repaired.take 1, repaired]
    | _ => throw (IO.userError "Expected resend or check-first")
  let some result := questions paths
    | throw (IO.userError "Missing path or public observation")
  IO.println (Lean.toJson result).pretty
