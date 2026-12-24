/-
# Lewis Modal Realism Tests Using Foundation - CORRECT IMPORT VERSION
正確導入 lewisModalRealism.lean 並使用 Foundation 進行技術證明

Lewis 的世界當成 Foundation 的 Kripke 模型：每個世界都通達每個世界，原子命題說「有個 P」。
每個定理只說它證明了的事；需要各論題一起成立的，前提裡會寫 `(T : LewisTheory)`。

Author: PhD Dissertation Project
-/

-- 正確導入 Foundation 和我們的 Lewis 系統
import Foundation.Modal.Kripke.Basic
import lewisModalRealism.lewisModalRealism

-- 使用我們建立的 Lewis 系統
open LewisModalRealism

namespace LewisTestsFoundationCorrect

variable [LewisPrimitives]

-- ========================================================================
-- FOUNDATION + LEWIS INTEGRATION (正確版本)
-- ========================================================================

/-- Lewis 的世界構成的 Kripke 模型。`properties n` 是第 n 個原子命題所談的性質。 -/
def lewis_model (T : LewisTheory) (properties : ℕ → Property) : LO.Modal.Kripke.Model where
  World := {w : Entity // is_world w}
  Rel := fun _ _ => True
  world_nonempty := ⟨⟨actual_world, T.indexical_actuality.1⟩⟩
  Val := fun n w => there_is (properties n) w.1

/-- 第 n 個性質對應的 Foundation 公式：「有個 P」。 -/
def lewis_to_foundation (n : ℕ) : LO.Modal.Formula ℕ :=
  LO.Modal.Formula.atom n

-- Foundation 的模態運算子
def lewis_necessary_foundation (n : ℕ) : LO.Modal.Formula ℕ :=
  LO.Modal.Formula.box (lewis_to_foundation n)

def lewis_possible_foundation (n : ℕ) : LO.Modal.Formula ℕ :=
  LO.Modal.Formula.dia (lewis_to_foundation n)

-- ========================================================================
-- 支持案例：使用真正的 Lewis 定義
-- ========================================================================

section SupportiveCases

-- 測試 1: 在任何世界，Foundation 的 ◇「有個 P」就是 Lewis 的 possible P
theorem lewis_possibility_foundation_compatible (T : LewisTheory) (properties : ℕ → Property)
    (w : (lewis_model T properties).World) (n : ℕ) :
    LO.Modal.Formula.Kripke.Satisfies (lewis_model T properties) w (lewis_possible_foundation n) ↔
      possible (properties n) := by
  constructor
  · intro h
    refine Classical.byContradiction fun hno => h fun v _ hv => ?_
    exact hno ⟨v.1, v.2, hv⟩
  · rintro ⟨v, hv, hP⟩ h
    exact h ⟨v, hv⟩ trivial hP

-- 測試 2: 在任何世界，Foundation 的 □「有個 P」就是 Lewis 的 necessarily_exists P
theorem lewis_necessity_foundation_compatible (T : LewisTheory) (properties : ℕ → Property)
    (w : (lewis_model T properties).World) (n : ℕ) :
    LO.Modal.Formula.Kripke.Satisfies (lewis_model T properties) w (lewis_necessary_foundation n) ↔
      necessarily_exists (properties n) := by
  constructor
  · intro h v hv
    exact h ⟨v, hv⟩ trivial
  · intro h v _
    exact h v.1 v.2

-- 測試 3: Lewis 的 necessary P（每個世界的每個東西都是 P）就是 Foundation 的 ◇「有個非 P」不成立
theorem lewis_necessary_foundation_dual (T : LewisTheory) (properties : ℕ → Property)
    (w : (lewis_model T properties).World) (n m : ℕ)
    (complement : properties m = fun x => ¬properties n x) :
    necessary (properties n) ↔
      ¬LO.Modal.Formula.Kripke.Satisfies (lewis_model T properties) w
        (lewis_possible_foundation m) := by
  rw [lewis_possibility_foundation_compatible, complement]
  exact necessary_dual _

-- 測試 4: 世界不會是空的
theorem lewis_worlds_well_defined :
    ∀ w : Entity, is_world w → ∃ x, part_of x w :=
  fun _ h => h.2.1

end SupportiveCases

-- ========================================================================
-- 檢驗案例：批評者會追問的地方
-- ========================================================================

section CriticalCases

-- 檢驗 1: 豐富原則要求無限多個世界（每個 n 一個，彼此不同）
theorem lewis_abundance_infinite_worlds (T : LewisTheory) :
    ∃ f : ℕ → Entity, (∀ n, is_world (f n)) ∧ ∀ m n, f m = f n → m = n :=
  T.infinitely_many_worlds

-- 檢驗 2: 現實性是相對的：對任何世界的居民，「現實世界」就是他自己的世界，沒有哪個世界特別
theorem lewis_actuality_relative (T : LewisTheory) :
    ∀ speaker w : Entity, is_world w → part_of speaker w →
      ∀ v, is_world v → (part_of speaker v ↔ v = w) :=
  fun _ _ hw hs => T.actuality_is_relative hw hs

-- 檢驗 3: 自相矛盾的排列不算組合上可能，所以豐富原則不會要求它
theorem lewis_contradictory_arrangement_excluded :
    ¬combinatorially_possible (fun _ => False) :=
  fun h => h.2.elim fun _ hx => hx.2.2

end CriticalCases

-- ========================================================================
-- 真正的整合演示
-- ========================================================================

def run_correct_lewis_foundation_analysis : IO Unit := do
  IO.println "LEWIS + FOUNDATION"
  IO.println ""
  IO.println "Proved, for any interpretation of the primitives in which the theses hold:"
  IO.println "  - Foundation's ◇ and □ on Lewis's worlds are `possible` and `necessarily_exists`."
  IO.println "  - `necessary P` holds exactly when Foundation's ◇ of a thing that is not P fails."
  IO.println "  - There are infinitely many worlds."
  IO.println "  - Every world is the actual one for its own inhabitants."
  IO.println "Proved without the theses:"
  IO.println "  - No world is empty."
  IO.println "  - A contradictory arrangement is not combinatorially possible."
  IO.println ""
  IO.println "Such an interpretation exists: `lewis_theory_consistent` in lewisModalRealism.lean."

-- 驗證正確的導入
#check LewisModalRealism.Entity           -- 來自導入的檔案
#check LewisModalRealism.is_world         -- 來自導入的檔案
#check LewisModalRealism.possible         -- 來自導入的檔案
#check LewisModalRealism.abundance        -- 來自導入的檔案
#check LO.Modal.Formula                   -- 來自 Foundation
#check LO.Modal.Formula.box               -- 來自 Foundation

-- 只能出現 Lean 自己的公理：propext、Classical.choice、Quot.sound
#print axioms lewis_possibility_foundation_compatible
#print axioms lewis_necessity_foundation_compatible
#print axioms lewis_necessary_foundation_dual
#print axioms lewis_abundance_infinite_worlds
#print axioms lewis_actuality_relative

-- 執行正確的分析
#eval run_correct_lewis_foundation_analysis

end LewisTestsFoundationCorrect
