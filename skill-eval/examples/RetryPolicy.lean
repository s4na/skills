/-
通知手順の N1 と N4 を満たす最速の再送方針を求めます。
初回の応答がない時点（N2）から始め、到着を知る手段を変えます。

初回の配信結果は確定しており、遅れて届くことはありません。
再送は必ず1件届き、受信側に重複排除はありません。
送信者は待つか、1回だけ再送して停止します。
目標は「常に最大1件、いつか1件以上届く」です。
送信者が到着を知ることや、必ず待機を終了することは求めません。
-/
namespace Retry

-- W は想定する全状況、O は各時点で得られる観測です。
-- signal は再送せず待ったときの観測列で、無応答も1回の観測に含めます。
structure Model (W O : Type) where
  arrived : W → Bool
  signal : W → Nat → O

abbrev Policy (O : Type) := List O → Bool

namespace Model
variable {W O : Type} (m : Model W O)

def history (w : W) (n : Nat) : List O :=
  (List.range n).map (m.signal w)

@[simp] theorem history_length (w : W) (n : Nat) :
    (m.history w n).length = n := by simp [history]

-- 方針が初めて true を返すと再送します。後の true は追加の再送を生みません。
def ResentBy (p : Policy O) (w : W) (n : Nat) : Prop :=
  ∃ k ≤ n, p (m.history w k) = true

-- 初回に届いた場合の再送だけが二重配信を引き起こします。
def Safe (p : Policy O) : Prop :=
  ∀ w n, m.ResentBy p w n → m.arrived w = false

def Delivered (p : Policy O) : Prop :=
  ∀ w, m.arrived w = true ∨ ∃ n, m.ResentBy p w n

-- 見えている履歴と両立するすべての状況で、初回は未着です。
def CertainLoss (h : List O) : Prop :=
  ∀ v, m.history v h.length = h → m.arrived v = false

-- 未着の場合ごとに有限の判定時点があればよく、一律の期限は不要です。
def Detectable : Prop :=
  ∀ w, m.arrived w = false → ∃ n, m.CertainLoss (m.history w n)

theorem safe_iff (p : Policy O) :
    m.Safe p ↔ ∀ h, p h = true → m.CertainLoss h := by
  constructor
  · intro safe h trigger v same
    exact safe v h.length ⟨h.length, Nat.le_refl _, same.symm ▸ trigger⟩
  · rintro allowed w n ⟨k, _, trigger⟩
    exact allowed _ trigger w (by rw [history_length])

-- 理論上の最速方針です。一般の状況集合では「未着確定」が計算できるとは限りません。
noncomputable def earliest (h : List O) : Bool := by
  classical
  exact decide (m.CertainLoss h)

@[simp] theorem earliest_iff (h : List O) :
    m.earliest h = true ↔ m.CertainLoss h := by simp [earliest]

theorem earliest_safe : m.Safe m.earliest :=
  (m.safe_iff _).mpr fun h => (m.earliest_iff h).mp

-- どの安全な方針と比べても、各状況で再送が遅くなることはありません。
theorem fastest (p : Policy O) (safe : m.Safe p) (w : W) (n : Nat) :
    m.ResentBy p w n → m.ResentBy m.earliest w n := by
  rintro ⟨k, le, trigger⟩
  exact ⟨k, le, (m.earliest_iff _).mpr ((m.safe_iff p).mp safe _ trigger)⟩

-- 一つの方針で全状況に対応できるための必要十分条件です。
theorem feasible_iff :
    (∃ p, m.Safe p ∧ m.Delivered p) ↔ m.Detectable := by
  constructor
  · rintro ⟨p, safe, delivered⟩ w lost
    rcases delivered w with arrived | ⟨_, k, _, trigger⟩
    · simp [lost] at arrived
    · exact ⟨k, (m.safe_iff p).mp safe _ trigger⟩
  · intro detectable
    refine ⟨m.earliest, m.earliest_safe, ?_⟩
    intro w
    cases hw : m.arrived w with
    | true => exact Or.inl rfl
    | false =>
      obtain ⟨n, known⟩ := detectable w hw
      exact Or.inr ⟨n, n, Nat.le_refl _, (m.earliest_iff _).mpr known⟩

end Model

-- 実行可能な例。初回に届いた場合 (none) はずっと無応答です。
-- 未着 (some k) の場合だけ、k 回の無応答のあとに失敗通知が1回届きます。
def negativeOnly : Model (Option Nat) Bool where
  arrived := Option.isNone
  signal w i := w == some i

def onFailure (h : List Bool) : Bool := h.contains true

#guard onFailure [] == false
#guard onFailure [false, false, false] == false
#guard onFailure [false, false, true] == true

theorem trigger_iff (w : Option Nat) (n : Nat) :
    onFailure (negativeOnly.history w n) = true ↔ ∃ i < n, w = some i := by
  simp [onFailure, Model.history, negativeOnly]

theorem correct : negativeOnly.Safe onFailure ∧ negativeOnly.Delivered onFailure := by
  constructor
  · rintro w n ⟨j, _, trigger⟩
    obtain ⟨i, _, rfl⟩ := (trigger_iff w j).mp trigger
    rfl
  · intro w
    cases w with
    | none => exact Or.inl rfl
    | some k =>
      exact Or.inr ⟨k+1, k+1, Nat.le_refl _, (trigger_iff _ _).mpr
        ⟨k, Nat.lt_succ_self k, rfl⟩⟩

-- 最初の k 回が無応答の間は到着済みの場合と区別できません。
theorem no_earlier (p : Policy Bool) (safe : negativeOnly.Safe p) (k : Nat) :
    ¬ negativeOnly.ResentBy p (some k) k := by
  rintro ⟨j, le, trigger⟩
  have same : negativeOnly.history (some k) j = negativeOnly.history none j := by
    apply List.map_congr_left
    intro i hi
    have lt := Nat.lt_of_lt_of_le (List.mem_range.mp hi) le
    simp [negativeOnly, Nat.ne_of_gt lt]
  rw [same] at trigger
  have bad := safe none j ⟨j, Nat.le_refl _, trigger⟩
  contradiction

-- 失敗通知があれば再送する実行可能な方針も、この環境で最速です。
theorem onFailure_fastest (p : Policy Bool) (safe : negativeOnly.Safe p)
    (w : Option Nat) (n : Nat) (sent : negativeOnly.ResentBy p w n) :
    negativeOnly.ResentBy onFailure w n := by
  cases w with
  | none =>
    have bad := safe none n sent
    contradiction
  | some k =>
    rcases Nat.lt_or_ge k n with lt | le
    · exact ⟨n, Nat.le_refl _, (trigger_iff _ _).mpr ⟨k, lt, rfl⟩⟩
    · obtain ⟨j, hj, trigger⟩ := sent
      exact False.elim (no_earlier p safe k ⟨j, Nat.le_trans hj le, trigger⟩)

#print axioms Model.history_length
#print axioms Model.safe_iff
#print axioms Model.earliest_iff
#print axioms Model.earliest_safe
#print axioms Model.fastest
#print axioms Model.feasible_iff
#print axioms trigger_iff
#print axioms correct
#print axioms no_earlier
#print axioms onFailure_fastest
end Retry
