/-
「どの状況でも要件を守る選択肢を一つ選ぶ」という設問を扱います。
同じ情報が見える全状況について、各行に許容される選択肢を列挙します。
行がなければ根拠不足です。行があっても共通解がなければ、設問の条件が両立しません。
状況や選択肢の列挙が完全かどうかは、別途原文と照合します。
-/
namespace Grading
variable {Answer : Type} [DecidableEq Answer]

-- 根拠となる状況がない場合は採点しません。
def Valid (rows : List (List Answer)) (a : Answer) : Prop :=
  rows ≠ [] ∧ ∀ row ∈ rows, a ∈ row

def accepted : List (List Answer) → List Answer
  | [] => []
  | first :: rest => first.filter fun a => rest.all fun row => decide (a ∈ row)

-- 独立に定めた条件を満たす回答だけを、別解も含めてすべて残します。
theorem accepted_iff (rows : List (List Answer)) (a : Answer) :
    a ∈ accepted rows ↔ Valid rows a := by
  cases rows <;> simp [accepted, Valid]

-- 採点できるための必要十分条件です。
theorem scorable_iff (rows : List (List Answer)) :
    (∃ a, Valid rows a) ↔ accepted rows ≠ [] := by
  simp only [← accepted_iff]
  cases accepted rows <;> simp

-- 同じ制約を守る他のどの採点案と比較しても、有効な別解を取りこぼしません。
theorem maximal (rows : List (List Answer)) (other : List Answer)
    (sound : ∀ a ∈ other, Valid rows a) : other ⊆ accepted rows :=
  fun a ha => (accepted_iff rows a).mpr (sound a ha)

-- どの2行にも共通の選択肢がありますが、3行すべてに共通するものはありません。
#guard accepted [[1, 2], [2, 3]] == [2]
#guard accepted [[1, 2], [1, 3]] == [1]
#guard accepted [[2, 3], [1, 3]] == [3]
#guard accepted [[1, 2], [2, 3], [1, 3]] == []
#guard accepted [[1, 2, 3], [3, 2]] == [2, 3]
#guard accepted [[1], []] == []
#guard accepted ([] : List (List Nat)) == []

#print axioms accepted_iff
#print axioms scorable_iff
#print axioms maximal
end Grading
