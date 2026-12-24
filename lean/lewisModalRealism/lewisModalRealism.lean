/-
# Lewis Modal Realism
Based on theoretical clarifications:
1. Spatiotemporal connection = pure topological adjacency
2. Similarity is primitive (not reducible)
3. Natural properties = binary (natural vs unnatural)
4. Abundance = combinatorially possible only
5. Worlds = maximal spatiotemporal sums
6. Counterfactual similarity = context-dependent

How the file is built:
* `LewisPrimitives` lists every notion that is taken as primitive.
* Each thesis is a definition of type `Prop`, at the place where it is discussed. A definition only
  says what the thesis is; it does not assert it.
* `LewisTheory` asserts the theses together. A theorem that needs them says so: `(T : LewisTheory)`.
* `Model` gives one interpretation of the primitives and proves every thesis true in it
  (`lewis_theory_consistent`), so the theses do not contradict one another.

The file declares no `axiom` and leaves no proof open.

Page numbers: [OPW] Lewis, *On the Plurality of Worlds*, Blackwell 1986; [CT] Lewis, "Counterpart
Theory and Quantified Modal Logic", *Journal of Philosophy* 65 (1968); [C] Lewis, "Causation",
*Journal of Philosophy* 70 (1973).

Author: PhD Dissertation Project
Version: 2.0 (proposal)
-/

namespace LewisModalRealism

-- ========================================================================
-- CORE ONTOLOGY - SIMPLIFIED AND ACCURATE
-- ========================================================================

inductive Entity : Type where
  | individual : String → Entity
  | world : Nat → Entity
deriving DecidableEq, Repr

/-- Everything the theory leaves undefined. -/
class LewisPrimitives where
  /-- Primitive spatiotemporal relation (pure topological adjacency). -/
  spatiotemporally_adjacent : Entity → Entity → Prop
  /-- Spatiotemporal connectedness, near or far. -/
  spatiotemporally_connected : Entity → Entity → Prop
  /-- `part_of x w`: the individual `x` is part of the world `w`. -/
  part_of : Entity → Entity → Prop
  /-- `concrete x`: `x` exists concretely. -/
  concrete : Entity → Prop
  /-- Whoever is speaking when "actual" is said. -/
  we : Entity
  /-- `overall_similarity x y`: `x` and `y` are similar enough to be counterparts. -/
  overall_similarity : Entity → Entity → Prop
  /-- `resembles_more x y z`: `y` resembles `x` more than `z` does. -/
  resembles_more : Entity → Entity → Entity → Prop
  /-- Natural vs unnatural properties (primitive distinction). -/
  natural_property : (Entity → Prop) → Prop
  /-- `similarity_in_context c w v u`: in context `c`, world `v` is closer to `w` than `u` is. -/
  similarity_in_context : String → Entity → Entity → Entity → Prop
  /-- Properties used in the examples. -/
  human : Entity → Prop
  rational : Entity → Prop
  sitting : Entity → Prop

export LewisPrimitives (spatiotemporally_adjacent spatiotemporally_connected part_of concrete we
  overall_similarity resembles_more natural_property similarity_in_context human rational sitting)

section Theory

variable [LewisPrimitives]

-- Properties of spatiotemporal connectedness
def spatio_refl : Prop := ∀ x, spatiotemporally_connected x x
def spatio_symm : Prop := ∀ x y, spatiotemporally_connected x y → spatiotemporally_connected y x
def spatio_trans : Prop := ∀ x y z,
  spatiotemporally_connected x y → spatiotemporally_connected y z → spatiotemporally_connected x z
def spatio_adj_conn : Prop := ∀ x y,
  spatiotemporally_adjacent x y → spatiotemporally_connected x y

-- Worlds as maximal spatiotemporally connected sums
def is_world (w : Entity) : Prop :=
  (∃ n, w = Entity.world n) ∧
  -- A world is the totality of what it contains, so there is no empty world [OPW 73]
  (∃ x, part_of x w) ∧
  -- All parts are spatiotemporally connected to each other
  (∀ x y, part_of x w → part_of y w → spatiotemporally_connected x y) ∧
  -- Maximal: includes everything connected to any part
  (∀ x, (∃ y, part_of y w ∧ spatiotemporally_connected x y) → part_of x w)

-- Worldmates: parts of the same world [OPW 69]
def worldmates (x y : Entity) : Prop :=
  ∃ w, is_world w ∧ part_of x w ∧ part_of y w

-- Possible individuals: parts of some world
def possible_individual (x : Entity) : Prop :=
  ∃ w, is_world w ∧ part_of x w

/-- For possible individuals, being worldmates is being spatiotemporally related [OPW 71]. -/
theorem worldmates_iff_connected {x : Entity} (y : Entity) (hx : possible_individual x)
    (symm : spatio_symm) : worldmates x y ↔ spatiotemporally_connected x y := by
  constructor
  · rintro ⟨w, hw, hxw, hyw⟩
    exact hw.2.2.1 x y hxw hyw
  · intro h
    obtain ⟨w, hw, hxw⟩ := hx
    exact ⟨w, hw, hxw, hw.2.2.2 y ⟨x, hxw, symm x y h⟩⟩

-- ========================================================================
-- LEWIS'S CORE THESES - REFINED
-- ========================================================================

-- Isolation: no spatiotemporal relations between distinct worlds
-- (proved from `no_overlap` below: `isolation_of_no_overlap`)
def isolation : Prop := ∀ w1 w2 : Entity, is_world w1 → is_world w2 → w1 ≠ w2 →
  ∀ x y, part_of x w1 → part_of y w2 → ¬spatiotemporally_adjacent x y

-- Concreteness: worlds exist as concrete entities (primitive notion)
def concreteness : Prop := ∀ w : Entity, is_world w → concrete w

-- Duplicates have the same natural properties
def duplicate (x y : Entity) : Prop :=
  ∀ P : Entity → Prop, natural_property P → (P x ↔ P y)

-- Two lists match when they are equally long and duplicates of each other, place by place
def duplicates (xs ys : List Entity) : Prop :=
  xs.length = ys.length ∧
  ∀ (i : Nat) (x y : Entity), xs[i]? = some x → ys[i]? = some y → duplicate x y

-- Abundance: only combinatorially possible arrangements exist
def combinatorially_possible (arrangement : List Entity → Prop) : Prop :=
  -- It says what kinds of things there are, not which individuals they are
  (∀ xs ys, duplicates xs ys → arrangement xs → arrangement ys) ∧
  -- It is satisfied by some possible individuals, taken from any worlds, repetition allowed
  (∃ xs, xs ≠ [] ∧ (∀ x ∈ xs, possible_individual x) ∧ arrangement xs)

-- Every such arrangement is realised by the parts of some world, with nothing left over
def abundance : Prop := ∀ arrangement : List Entity → Prop,
  combinatorially_possible arrangement →
  ∃ w : Entity, is_world w ∧
    ∃ parts : List Entity, parts.Nodup ∧ (∀ x, part_of x w ↔ x ∈ parts) ∧ arrangement parts

-- Indexical actuality: the actual world is the one we are part of [OPW 92-93]
def actual_world : Entity := Entity.world 0
def indexical_actuality : Prop :=
  is_world actual_world ∧ ∀ w : Entity, is_world w → (w = actual_world ↔ part_of we w)

-- ========================================================================
-- MODAL CONCEPTS VIA WORLD QUANTIFICATION
-- ========================================================================

def Property := Entity → Prop

-- "There might be a P": some world has a P among its parts
def possible (P : Property) : Prop :=
  ∃ w : Entity, is_world w ∧ ∃ x, part_of x w ∧ P x

-- "There must be a P": every world has a P among its parts
def necessary (P : Property) : Prop :=
  ∀ w : Entity, is_world w → ∃ x, part_of x w ∧ P x

-- "There might be a P and there might be none"
def contingent (P : Property) : Prop :=
  possible P ∧ ¬necessary P

-- "Everything must be P": every part of every world is P [OPW 7: necessarily all swans are birds]
def necessary_of_everything (P : Property) : Prop :=
  ∀ w : Entity, is_world w → ∀ x, part_of x w → P x

/-- The dual of `possible` is `necessary_of_everything`, not `necessary`. -/
theorem necessary_of_everything_dual (P : Property) :
    necessary_of_everything P ↔ ¬possible (fun x => ¬P x) := by
  constructor
  · rintro h ⟨w, hw, x, hx, hP⟩
    exact hP (h w hw x hx)
  · intro h w hw x hx
    exact Classical.byContradiction fun hP => h ⟨w, hw, x, hx, hP⟩

-- ========================================================================
-- COUNTERPART THEORY - PRIMITIVE SIMILARITY
-- ========================================================================

-- Symmetry of similarity. The counterpart relation is still not symmetric, as Lewis requires
-- [CT 115-116]; see `Model.counterpart_relation_not_symmetric`.
def similarity_symmetric : Prop := ∀ x y, overall_similarity x y ↔ overall_similarity y x

-- "Resembles more" is an ordering, and whatever resembles x more than something similar is similar
def comparative_similarity : Prop :=
  (∀ x y z, resembles_more x y z → ¬resembles_more x z y) ∧
  (∀ x y z u, resembles_more x y z → resembles_more x z u → resembles_more x y u) ∧
  (∀ x y z, overall_similarity x z → resembles_more x y z → overall_similarity x y)

-- Counterpart relation based on primitive similarity: y in w2 is a counterpart of x in w1
def counterpart_relation (x y : Entity) (w1 w2 : Entity) : Prop :=
  part_of x w1 ∧ part_of y w2 ∧ w1 ≠ w2 ∧
  overall_similarity x y ∧
  -- y is among the most similar to x in w2; twins may tie [CT 114, 116]
  ∀ z, part_of z w2 → ¬resembles_more x z y

-- An essential property is shared with all counterparts [CT 122]. Lewis counts x as its own
-- counterpart [CT 114, P6]; `counterpart_relation` leaves that out, so `P x` is stated apart.
def has_property_essentially (x : Entity) (P : Property) : Prop :=
  P x ∧ ∀ w1 w2 y : Entity, is_world w1 → is_world w2 → counterpart_relation x y w1 w2 → P y

def has_property_accidentally (x : Entity) (P : Property) : Prop :=
  P x ∧ ∃ w1 w2 y : Entity, is_world w1 ∧ is_world w2 ∧ counterpart_relation x y w1 w2 ∧ ¬P y

-- ========================================================================
-- NATURAL PROPERTIES - BINARY DISTINCTION
-- ========================================================================

-- `natural_property` is a primitive; `duplicate` is defined above, before its first use.

-- Things alike in all natural properties are duplicates. This is what "duplicate" means here, so it
-- is proved rather than assumed.
theorem duplication_principle : ∀ x y : Entity,
    (∀ P : Property, natural_property P → (P x ↔ P y)) → duplicate x y :=
  fun _ _ h => h

-- ========================================================================
-- COUNTERFACTUALS - CONTEXT-DEPENDENT SIMILARITY
-- ========================================================================

-- Propositions as sets of worlds
def Proposition := Entity → Prop

-- The proposition that there is a P
def there_is (P : Property) : Proposition := fun w => ∃ x, part_of x w ∧ P x

-- "If A were true, C would be true", said at w [C 560]: there is no A-world, or some world where
-- both hold is closer to w than any world where A holds without C
def counterfactual_at (context : String) (w : Entity) (A C : Proposition) : Prop :=
  (¬∃ v, is_world v ∧ A v) ∨
  ∃ v, is_world v ∧ A v ∧ C v ∧
    ∀ u, is_world u → A u → ¬C u → similarity_in_context context w v u

-- Context-dependent counterfactuals: "if there were an A, there would be a C", said here
def would_be_true_if_in_context (context : String) (A C : Property) : Prop :=
  counterfactual_at context actual_world (there_is A) (there_is C)

-- Default counterfactual (when context is unspecified)
def would_be_true_if (A C : Property) : Prop :=
  would_be_true_if_in_context "default" A C

-- ========================================================================
-- COMBINATORIAL PRINCIPLES
-- ========================================================================

-- An assignment lists, for each place, the natural properties that go there. It is consistent when
-- each of these bundles is possible by itself.
def consistent_assignment (assignment : List (List Property)) : Prop :=
  ∀ bundle ∈ assignment,
    (∀ P ∈ bundle, natural_property P) ∧ possible (fun x => ∀ P ∈ bundle, P x)

-- Recombination: any consistent assignment of natural properties is possible, that is, one world
-- has a different part for every place (proved from `abundance` below: `recombination_of_abundance`)
def recombination : Prop := ∀ assignment : List (List Property),
  consistent_assignment assignment →
  ∃ w : Entity, is_world w ∧
    ∃ parts : List Entity, parts.Nodup ∧ parts.length = assignment.length ∧
      ∀ (i : Nat) (x : Entity) (bundle : List Property),
        parts[i]? = some x → assignment[i]? = some bundle → part_of x w ∧ ∀ P ∈ bundle, P x

-- No overlap: no individual exists in multiple worlds
def no_overlap : Prop := ∀ x w1 w2, is_world w1 → is_world w2 → w1 ≠ w2 →
  part_of x w1 → ¬part_of x w2

-- ========================================================================
-- PHILOSOPHICAL APPLICATIONS
-- ========================================================================

-- Properties as sets of possible objects
def Property_exists (P : Property) : Prop :=
  ∃ w x, is_world w ∧ part_of x w ∧ P x

def proposition_true_at (p : Proposition) (w : Entity) : Prop :=
  is_world w ∧ p w

-- Content as sets of worlds
def Content := Proposition

-- Causation via counterfactual dependence: there is a C and an E, and without a C there would have
-- been no E. This is one link; Lewis's causation is a chain of such links [C 563].
def causes (C E : Property) : Prop :=
  C ≠ E ∧ there_is C actual_world ∧ there_is E actual_world ∧
  counterfactual_at "default" actual_world (fun w => ¬there_is C w) (fun w => ¬there_is E w)

-- ========================================================================
-- EXAMPLES AND TESTS
-- ========================================================================

def socrates : Entity := Entity.individual "socrates"
def plato : Entity := Entity.individual "plato"

def socrates_actual : Prop := part_of socrates actual_world

-- Examples of essential vs accidental properties
def rationality_natural : Prop := natural_property rational
def humanity_natural : Prop := natural_property human

-- Test case: rationality essential to Socrates, but sitting accidental
def rationality_essential_to_socrates : Prop := has_property_essentially socrates rational
def sitting_accidental_to_socrates : Prop := has_property_accidentally socrates sitting

-- ========================================================================
-- THE THEORY
-- ========================================================================

/-- The theses, asserted together. `isolation`, `duplication_principle` and `recombination` are
missing because they are proved. -/
structure LewisTheory : Prop where
  spatio_refl : LewisModalRealism.spatio_refl
  spatio_symm : LewisModalRealism.spatio_symm
  spatio_trans : LewisModalRealism.spatio_trans
  spatio_adj_conn : LewisModalRealism.spatio_adj_conn
  concreteness : LewisModalRealism.concreteness
  abundance : LewisModalRealism.abundance
  indexical_actuality : LewisModalRealism.indexical_actuality
  similarity_symmetric : LewisModalRealism.similarity_symmetric
  comparative_similarity : LewisModalRealism.comparative_similarity
  no_overlap : LewisModalRealism.no_overlap
  -- The examples
  socrates_actual : LewisModalRealism.socrates_actual
  rationality_natural : LewisModalRealism.rationality_natural
  humanity_natural : LewisModalRealism.humanity_natural
  rationality_essential_to_socrates : LewisModalRealism.rationality_essential_to_socrates
  sitting_accidental_to_socrates : LewisModalRealism.sitting_accidental_to_socrates

-- ========================================================================
-- WHAT FOLLOWS FROM THE THEORY
-- ========================================================================

/-- Isolation adds nothing to `no_overlap`: if parts of two worlds were adjacent, maximality would
put one of them in both worlds. -/
theorem isolation_of_no_overlap (conn : spatio_adj_conn) (h : no_overlap) : isolation := by
  intro w1 w2 hw1 hw2 hne x y hx hy hadj
  exact h x w1 w2 hw1 hw2 hne hx (hw2.2.2.2 x ⟨y, hy, conn x y hadj⟩)

/-- All that `no_overlap` adds to the definition of a world is that worlds with the same parts are
the same world: worlds that share one part share all of them. -/
theorem same_parts_of_overlap {x w1 w2 : Entity} (hw1 : is_world w1) (hw2 : is_world w2)
    (h1 : part_of x w1) (h2 : part_of x w2) (y : Entity) : part_of y w1 ↔ part_of y w2 :=
  ⟨fun hy => hw2.2.2.2 y ⟨x, h2, hw1.2.2.1 y x hy h1⟩,
   fun hy => hw1.2.2.2 y ⟨x, h1, hw2.2.2.1 y x hy h2⟩⟩

/-- Recombination adds nothing to `abundance`: take an instance of each bundle, from whatever
world, and ask for a world of duplicates of them. -/
theorem recombination_of_abundance (habundance : abundance) (hactual : indexical_actuality) :
    recombination := by
  intro assignment hcons
  -- An instance of each bundle
  have instances : ∀ bundles : List (List Property), consistent_assignment bundles →
      ∃ xs : List Entity, xs.length = bundles.length ∧ (∀ x ∈ xs, possible_individual x) ∧
        ∀ (i : Nat) (x : Entity) (b : List Property),
          xs[i]? = some x → bundles[i]? = some b → ∀ P ∈ b, P x := by
    intro bundles
    induction bundles with
    | nil => intro _; exact ⟨[], rfl, by simp, by simp⟩
    | cons b bs ih =>
      intro h
      obtain ⟨xs, hlen, hposs, hxs⟩ := ih fun c hc => h c (List.mem_cons_of_mem _ hc)
      obtain ⟨_, w, hw, x, hx, hP⟩ := h b List.mem_cons_self
      refine ⟨x :: xs, by simp [hlen], ?_, ?_⟩
      · intro y hy
        rcases List.mem_cons.1 hy with rfl | hy
        · exact ⟨w, hw, hx⟩
        · exact hposs y hy
      · intro i y c hy hc
        cases i with
        | zero =>
          simp only [List.getElem?_cons_zero, Option.some.injEq] at hy hc
          subst hy; subst hc; exact hP
        | succ i =>
          simp only [List.getElem?_cons_succ] at hy hc
          exact hxs i y c hy hc
  obtain ⟨xs, hlen, hposs, hxs⟩ := instances assignment hcons
  by_cases hnil : xs = []
  · -- Nothing is asked for, so any world will do
    subst hnil
    exact ⟨actual_world, hactual.1, [], List.nodup_nil, hlen, by simp⟩
  · obtain ⟨w, hw, parts, hnodup, hparts, hdup⟩ :=
      habundance (fun ys => duplicates xs ys)
        ⟨fun ys zs hyz hxy => ⟨hxy.1.trans hyz.1, fun i x z hx hz => by
            obtain ⟨y, hy⟩ : ∃ y, ys[i]? = some y := by
              have : i < ys.length := by
                have := (List.getElem?_eq_some_iff.1 hz).1
                rw [hyz.1]; exact this
              exact ⟨ys[i], List.getElem?_eq_getElem this⟩
            intro P hP
            exact (hxy.2 i x y hx hy P hP).trans (hyz.2 i y z hy hz P hP)⟩,
          xs, hnil, hposs, rfl, fun i x y hx hy P _ => by
            rw [hx] at hy; cases hy; exact Iff.rfl⟩
    refine ⟨w, hw, parts, hnodup, hdup.1.symm.trans hlen, ?_⟩
    intro i y b hy hb
    obtain ⟨x, hx⟩ : ∃ x, xs[i]? = some x := by
      have : i < xs.length := by
        have := (List.getElem?_eq_some_iff.1 hy).1
        rw [hdup.1]; exact this
      exact ⟨xs[i], List.getElem?_eq_getElem this⟩
    refine ⟨(hparts y).2 (List.mem_of_getElem? hy), fun P hP => ?_⟩
    have hnat := (hcons b (List.mem_of_getElem? hb)).1 P hP
    exact (hdup.2 i x y hx hy P hnat).1 (hxs i x b hx hb P hP)

theorem LewisTheory.isolation (T : LewisTheory) : LewisModalRealism.isolation :=
  isolation_of_no_overlap T.spatio_adj_conn T.no_overlap

theorem LewisTheory.recombination (T : LewisTheory) : LewisModalRealism.recombination :=
  recombination_of_abundance T.abundance T.indexical_actuality

/-- Every world is actual for its own inhabitants, and only that one is [OPW 93]. -/
theorem LewisTheory.actuality_is_relative (T : LewisTheory) {speaker w : Entity}
    (hw : is_world w) (hs : part_of speaker w) :
    ∀ v, is_world v → (part_of speaker v ↔ v = w) := by
  intro v hv
  constructor
  · intro h
    exact Classical.byContradiction fun hne => T.no_overlap speaker v w hv hw hne h hs
  · rintro rfl; exact hs

/-- There is a world with exactly `n + 1` parts, for every `n`: that many duplicates of Socrates. -/
theorem LewisTheory.world_of_each_size (T : LewisTheory) (n : Nat) :
    ∃ w, is_world w ∧ ∃ parts : List Entity,
      parts.Nodup ∧ parts.length = n + 1 ∧ ∀ x, part_of x w ↔ x ∈ parts := by
  obtain ⟨w, hw, parts, hnodup, hparts, hlen⟩ :=
    T.abundance (fun xs => xs.length = n + 1)
      ⟨fun xs ys h hx => h.1.symm.trans hx, List.replicate (n + 1) socrates, by simp,
        fun x hx => by
          rw [List.eq_of_mem_replicate hx]
          exact ⟨actual_world, T.indexical_actuality.1, T.socrates_actual⟩,
        by simp⟩
  exact ⟨w, hw, parts, hnodup, hlen, hparts⟩

omit [LewisPrimitives] in
theorem length_le_of_nodup : ∀ {xs ys : List Entity}, xs.Nodup → (∀ x ∈ xs, x ∈ ys) →
    xs.length ≤ ys.length
  | [], _, _, _ => Nat.zero_le _
  | x :: xs, ys, hnodup, hsub => by
    have hx := List.nodup_cons.1 hnodup
    have hle := length_le_of_nodup (ys := ys.erase x) hx.2 fun y hy =>
      (List.mem_erase_of_ne fun h : y = x => hx.1 (h ▸ hy)).2 (hsub y (List.mem_cons_of_mem _ hy))
    have hmem := hsub x List.mem_cons_self
    have hpos := List.length_pos_of_mem hmem
    rw [List.length_erase_of_mem hmem] at hle
    rw [List.length_cons]
    omega

/-- There are infinitely many worlds: one for each number, all different. -/
theorem LewisTheory.infinitely_many_worlds (T : LewisTheory) :
    ∃ f : Nat → Entity, (∀ n, is_world (f n)) ∧ ∀ m n, f m = f n → m = n := by
  have size := T.world_of_each_size
  refine ⟨fun n => Classical.choose (size n), fun n => (Classical.choose_spec (size n)).1, ?_⟩
  intro m n h
  obtain ⟨_, ps, hps, hm, hp⟩ := Classical.choose_spec (size m)
  obtain ⟨_, qs, hqs, hn, hq⟩ := Classical.choose_spec (size n)
  have same : ∀ x, x ∈ ps ↔ x ∈ qs := fun x =>
    (hp x).symm.trans ((iff_of_eq (congrArg (part_of x) h)).trans (hq x))
  have h1 := length_le_of_nodup hps fun x hx => (same x).1 hx
  have h2 := length_le_of_nodup hqs fun x hx => (same x).2 hx
  omega

/-- Anything can fail to coexist with anything that is not a duplicate of it [OPW 88]. -/
theorem LewisTheory.can_fail_to_coexist (T : LewisTheory) {x y : Entity}
    (hx : possible_individual x) (hxy : ¬duplicate x y) :
    ∃ w, is_world w ∧ (∃ x', part_of x' w ∧ duplicate x x') ∧
      ¬∃ y', part_of y' w ∧ duplicate y y' := by
  obtain ⟨w, hw, parts, _, hparts, x', rfl, hx'⟩ :=
    T.abundance (fun zs => ∃ z, zs = [z] ∧ duplicate x z)
      ⟨by
        rintro xs ys h ⟨z, rfl, hz⟩
        obtain ⟨z', rfl⟩ := List.length_eq_one_iff.1 h.1.symm
        exact ⟨z', rfl, fun P hP => (hz P hP).trans (h.2 0 z z' rfl rfl P hP)⟩,
      [x], by simp, by simpa using hx, x, rfl, fun _ _ => Iff.rfl⟩
  refine ⟨w, hw, ⟨x', (hparts x').2 (by simp), hx'⟩, ?_⟩
  rintro ⟨y', hy', hdup⟩
  obtain rfl : y' = x' := by simpa using (hparts y').1 hy'
  exact hxy fun P hP => (hx' P hP).trans (hdup P hP).symm

/-- Being this very individual is never a natural property: there is a world with two duplicates of
it, and they cannot both be it. -/
theorem LewisTheory.no_natural_haecceity (T : LewisTheory) {x : Entity}
    (hx : possible_individual x) : ¬natural_property (fun y => y = x) := by
  intro hnat
  obtain ⟨w, _, parts, hnodup, _, hdup⟩ :=
    T.abundance (fun zs => duplicates [x, x] zs)
      ⟨fun ys zs hyz hxy => ⟨hxy.1.trans hyz.1, fun i a c ha hc => by
          have hi : i < ys.length := by
            have := (List.getElem?_eq_some_iff.1 hc).1
            rw [hyz.1]; exact this
          have hb := List.getElem?_eq_getElem hi
          exact fun P hP => (hxy.2 i a _ ha hb P hP).trans (hyz.2 i _ c hb hc P hP)⟩,
        [x, x], by simp, by simpa using hx, rfl, fun i a b ha hb P _ => by
          rw [ha] at hb; cases hb; exact Iff.rfl⟩
  match parts, hnodup, hdup with
  | [a, b], hnodup, hdup =>
    have ha : a = x := (hdup.2 0 x a rfl rfl _ hnat).1 rfl
    have hb : b = x := (hdup.2 1 x b rfl rfl _ hnat).1 rfl
    simp [ha, hb] at hnodup
  | [], _, hdup => exact absurd hdup.1 (by simp)
  | [_], _, hdup => exact absurd hdup.1 (by simp)
  | _ :: _ :: _ :: _, _, hdup => exact absurd hdup.1 (by simp)

theorem system_supports_distinction (T : LewisTheory) :
  ∃ P Q : Property, ∃ x : Entity,
    has_property_essentially x P ∧ has_property_accidentally x Q :=
  ⟨rational, sitting, socrates, T.rationality_essential_to_socrates,
    T.sitting_accidental_to_socrates⟩

end Theory

-- ========================================================================
-- A MODEL: THE THEORY IS CONSISTENT
-- ========================================================================

/-!
Things come in eight kinds: human or not, rational or not, sitting or not. A world is a finite row
of things, each adjacent to the next. The actual world holds Socrates (a sitting philosopher), Plato
(a standing one) and a cup. For every finite row of kinds there is a further world with that row.
Similar enough means: alike in being human and in being rational. More similar means: alike in more
of the three respects.
-/

namespace Model

structure Kind where
  human : Bool
  rational : Bool
  sitting : Bool
deriving DecidableEq, Repr

def sitting_philosopher : Kind := ⟨true, true, true⟩
def standing_philosopher : Kind := ⟨true, true, false⟩
def cup : Kind := ⟨false, false, false⟩
def standing_donkey_that_talks : Kind := ⟨false, true, false⟩

/-- The eight kinds, numbered 0 to 7. -/
def kind_number (n : Nat) : Kind := ⟨n / 4 % 2 == 0, n / 2 % 2 == 0, n % 2 == 0⟩

theorem kind_number_surjective (k : Kind) : ∃ n, n < 8 ∧ kind_number n = k := by
  match k with
  | ⟨true, true, true⟩ => exact ⟨0, by decide, rfl⟩
  | ⟨true, true, false⟩ => exact ⟨1, by decide, rfl⟩
  | ⟨true, false, true⟩ => exact ⟨2, by decide, rfl⟩
  | ⟨true, false, false⟩ => exact ⟨3, by decide, rfl⟩
  | ⟨false, true, true⟩ => exact ⟨4, by decide, rfl⟩
  | ⟨false, true, false⟩ => exact ⟨5, by decide, rfl⟩
  | ⟨false, false, true⟩ => exact ⟨6, by decide, rfl⟩
  | ⟨false, false, false⟩ => exact ⟨7, by decide, rfl⟩

/-- The non-empty rows of kinds, numbered. -/
def row (n : Nat) : List Kind :=
  kind_number (n % 8) :: if n < 8 then [] else row (n / 8 - 1)
termination_by n
decreasing_by omega

theorem row_surjective : ∀ (k : Kind) (ks : List Kind), ∃ n, row n = k :: ks := by
  intro k ks
  induction ks generalizing k with
  | nil =>
    obtain ⟨n, hn, rfl⟩ := kind_number_surjective k
    exact ⟨n, by rw [row, if_pos hn, Nat.mod_eq_of_lt hn]⟩
  | cons k' ks ih =>
    obtain ⟨n, hn, rfl⟩ := kind_number_surjective k
    obtain ⟨m, hm⟩ := ih k'
    refine ⟨n + 8 * (m + 1), ?_⟩
    rw [row, if_neg (by omega), show (n + 8 * (m + 1)) % 8 = n by omega,
      show (n + 8 * (m + 1)) / 8 - 1 = m by omega, hm]

/-- The kinds of the things in world `n`, in order. World 0 is the actual world. -/
def things : Nat → List Kind
  | 0 => [sitting_philosopher, standing_philosopher, cup]
  | n + 1 => row n

theorem things_pos : ∀ n, 0 < (things n).length
  | 0 => by decide
  | n + 1 => by rw [things, row]; simp

/-- The name of the thing at place `i` in world `n`: outside the actual world, `n` times "w" and
then `i` times "i". -/
def name : Nat → Nat → String
  | 0, 0 => "socrates"
  | 0, 1 => "plato"
  | 0, 2 => "the cup"
  | n, i => String.ofList (List.replicate n 'w' ++ List.replicate i 'i')

theorem name_succ (n i : Nat) :
    name (n + 1) i = String.ofList (List.replicate (n + 1) 'w' ++ List.replicate i 'i') := by
  rw [name] <;> simp

/-- `at_place x n i`: `x` is the thing at place `i` in world `n`. -/
def at_place (x : Entity) (n i : Nat) : Prop :=
  x = Entity.individual (name n i) ∧ i < (things n).length

theorem w_count (n i : Nat) : (name (n + 1) i).toList.count 'w' = n + 1 := by
  rw [name_succ, String.toList_ofList, List.count_append, List.count_replicate_self,
    List.count_replicate]
  simp

theorem i_count (n i : Nat) : (name (n + 1) i).toList.count 'i' = i := by
  rw [name_succ, String.toList_ofList, List.count_append, List.count_replicate_self,
    List.count_replicate]
  simp

theorem w_count_actual {i : Nat} (h : i < 3) : (name 0 i).toList.count 'w' = 0 := by
  match i, h with
  | 0, _ => decide
  | 1, _ => decide
  | 2, _ => decide

theorem place_unique {x : Entity} {n m i j : Nat} (h : at_place x n i) (h' : at_place x m j) :
    n = m ∧ i = j := by
  obtain ⟨rfl, hi⟩ := h
  obtain ⟨he, hj⟩ := h'
  have he : name n i = name m j := Entity.individual.inj he
  have hw := congrArg (fun s => s.toList.count 'w') he
  have hc := congrArg (fun s => s.toList.count 'i') he
  cases n with
  | zero =>
    cases m with
    | zero =>
      refine ⟨rfl, ?_⟩
      have distinct : ∀ i < 3, ∀ j < 3, name 0 i = name 0 j → i = j := by decide
      exact distinct i hi j hj he
    | succ m =>
      simp only [w_count, w_count_actual hi] at hw
      omega
  | succ n =>
    cases m with
    | zero =>
      simp only [w_count, w_count_actual hj] at hw
      omega
    | succ m =>
      simp only [w_count, i_count] at hw hc
      exact ⟨hw, hc⟩

def has_kind (x : Entity) (k : Kind) : Prop := ∃ n i, at_place x n i ∧ (things n)[i]? = some k

theorem kind_unique {x : Entity} {k k' : Kind} (h : has_kind x k) (h' : has_kind x k') :
    k = k' := by
  obtain ⟨n, i, hx, hk⟩ := h
  obtain ⟨m, j, hx', hk'⟩ := h'
  obtain ⟨rfl, rfl⟩ := place_unique hx hx'
  exact Option.some.inj (hk.symm.trans hk')

/-- In how many of the three respects two kinds agree. -/
def agreement (a b : Kind) : Nat :=
  (if a.human = b.human then 1 else 0) + (if a.rational = b.rational then 1 else 0) +
    (if a.sitting = b.sitting then 1 else 0)

/-- Similar in both respects that matter, and then one that agrees in more respects: all three. -/
theorem similar_of_more_agreement : ∀ a b c : Kind, a.human = c.human → a.rational = c.rational →
    agreement a c < agreement a b → a.human = b.human ∧ a.rational = b.rational := by
  rintro ⟨a1, a2, a3⟩ ⟨b1, b2, b3⟩ ⟨c1, c2, c3⟩
  revert a1 a2 a3 b1 b2 b3 c1 c2 c3
  decide

/-- How far world `m` is from world `n`. In the context "few things" smaller worlds are closer.
Otherwise a world is close when it has every kind of thing that world `n` has. -/
def distance (context : String) (n m : Nat) : Nat :=
  if n = m then 0
  else if context = "few things" then (things m).length
  else if ∀ k ∈ things n, k ∈ things m then 1 else 2

theorem distance_few_things {m : Nat} (h : 0 ≠ m) :
    distance "few things" 0 m = (things m).length := by
  rw [distance, if_neg h, if_pos rfl]

/-- The interpretation of the primitives. -/
@[reducible] def interpretation : LewisPrimitives where
  spatiotemporally_adjacent x y :=
    ∃ n i j, at_place x n i ∧ at_place y n j ∧ (j = i + 1 ∨ i = j + 1)
  spatiotemporally_connected x y := x = y ∨ ∃ n i j, at_place x n i ∧ at_place y n j
  part_of x w := ∃ n i, w = Entity.world n ∧ at_place x n i
  concrete x := (∃ n, x = Entity.world n) ∨ ∃ n i, at_place x n i
  we := plato
  overall_similarity x y := ∃ a b, has_kind x a ∧ has_kind y b ∧
    a.human = b.human ∧ a.rational = b.rational
  resembles_more x y z := ∃ a b c, has_kind x a ∧ has_kind y b ∧ has_kind z c ∧
    agreement a c < agreement a b
  natural_property P := P = (fun x => ∃ k, has_kind x k ∧ k.human = true) ∨
    P = (fun x => ∃ k, has_kind x k ∧ k.rational = true) ∨
    P = (fun x => ∃ k, has_kind x k ∧ k.sitting = true)
  similarity_in_context context w v u := ∃ n m l, w = Entity.world n ∧ v = Entity.world m ∧
    u = Entity.world l ∧ distance context n m < distance context n l
  human x := ∃ k, has_kind x k ∧ k.human = true
  rational x := ∃ k, has_kind x k ∧ k.rational = true
  sitting x := ∃ k, has_kind x k ∧ k.sitting = true

attribute [local instance] interpretation

theorem part_iff {x : Entity} {n : Nat} : part_of x (Entity.world n) ↔ ∃ i, at_place x n i := by
  constructor
  · rintro ⟨_, i, h, hx⟩; cases h; exact ⟨i, hx⟩
  · rintro ⟨i, hx⟩; exact ⟨n, i, rfl, hx⟩

theorem world_is_world (n : Nat) : is_world (Entity.world n) := by
  refine ⟨⟨n, rfl⟩, ⟨_, part_iff.2 ⟨0, rfl, things_pos n⟩⟩, ?_, ?_⟩
  · intro x y hx hy
    obtain ⟨i, hx⟩ := part_iff.1 hx
    obtain ⟨j, hy⟩ := part_iff.1 hy
    exact Or.inr ⟨n, i, j, hx, hy⟩
  · rintro x ⟨y, hy, rfl | ⟨m, i, j, hx, hy'⟩⟩
    · exact hy
    · obtain ⟨k, hy⟩ := part_iff.1 hy
      obtain ⟨rfl, rfl⟩ := place_unique hy hy'
      exact part_iff.2 ⟨i, hx⟩

theorem kind_exists {x : Entity} {n i : Nat} (h : at_place x n i) :
    ∃ k, has_kind x k ∧ (things n)[i]? = some k :=
  ⟨(things n)[i]'h.2, ⟨n, i, h, List.getElem?_eq_getElem h.2⟩, List.getElem?_eq_getElem h.2⟩

theorem kind_of_possible {x : Entity} (h : possible_individual x) : ∃ k, has_kind x k := by
  obtain ⟨w, _, n, i, _, hx⟩ := h
  obtain ⟨k, hk, _⟩ := kind_exists hx
  exact ⟨k, hk⟩

theorem duplicate_of_same_kind {x y : Entity} {k : Kind} (hx : has_kind x k) (hy : has_kind y k) :
    duplicate x y := by
  have transfer : ∀ f : Kind → Bool,
      (∃ k, has_kind x k ∧ f k = true) ↔ (∃ k, has_kind y k ∧ f k = true) := fun f =>
    ⟨fun ⟨_, h, hf⟩ => ⟨k, hy, kind_unique h hx ▸ hf⟩,
     fun ⟨_, h, hf⟩ => ⟨k, hx, kind_unique h hy ▸ hf⟩⟩
  rintro P (rfl | rfl | rfl)
  · exact transfer Kind.human
  · exact transfer Kind.rational
  · exact transfer Kind.sitting

theorem socrates_place : at_place socrates 0 0 := ⟨rfl, by decide⟩
theorem plato_place : at_place plato 0 1 := ⟨rfl, by decide⟩
theorem socrates_kind : has_kind socrates sitting_philosopher := ⟨0, 0, socrates_place, rfl⟩
theorem plato_kind : has_kind plato standing_philosopher := ⟨0, 1, plato_place, rfl⟩

theorem holds_no_overlap : no_overlap := by
  rintro x _ _ ⟨⟨n, rfl⟩, _⟩ ⟨⟨m, rfl⟩, _⟩ hne h1 h2
  obtain ⟨i, h1⟩ := part_iff.1 h1
  obtain ⟨j, h2⟩ := part_iff.1 h2
  exact hne (by rw [(place_unique h1 h2).1])

theorem holds_abundance : abundance := by
  rintro arrangement ⟨hqual, xs, hnil, hposs, hxs⟩
  -- The kinds of the things that satisfy the arrangement
  have kinds : ∀ zs : List Entity, (∀ x ∈ zs, possible_individual x) →
      ∃ ks : List Kind, zs.length = ks.length ∧
        ∀ (i : Nat) (x : Entity) (k : Kind), zs[i]? = some x → ks[i]? = some k → has_kind x k := by
    intro zs
    induction zs with
    | nil => intro _; exact ⟨[], rfl, by simp⟩
    | cons z zs ih =>
      intro h
      obtain ⟨k, hk⟩ := kind_of_possible (h z List.mem_cons_self)
      obtain ⟨ks, hlen, hks⟩ := ih fun x hx => h x (List.mem_cons_of_mem _ hx)
      refine ⟨k :: ks, by simp [hlen], ?_⟩
      intro i x k' hx hk'
      cases i with
      | zero =>
        simp only [List.getElem?_cons_zero, Option.some.injEq] at hx hk'
        subst hx; subst hk'; exact hk
      | succ i =>
        simp only [List.getElem?_cons_succ] at hx hk'
        exact hks i x k' hx hk'
  obtain ⟨ks, hlen, hks⟩ := kinds xs hposs
  obtain ⟨n, hn⟩ : ∃ n, things (n + 1) = ks := by
    cases ks with
    | nil => exact absurd (List.eq_nil_of_length_eq_zero hlen) hnil
    | cons k ks => exact row_surjective k ks
  refine ⟨Entity.world (n + 1), world_is_world _,
    (List.range ks.length).map (fun i => Entity.individual (name (n + 1) i)), ?_, ?_, ?_⟩
  · -- No thing is listed twice
    refine List.pairwise_map.2 (List.nodup_range.imp_of_mem ?_)
    intro i j hi hj hne h
    rw [List.mem_range, ← hn] at hi hj
    exact hne (place_unique ⟨rfl, hi⟩ ⟨h, hj⟩).2
  · intro x
    rw [part_iff, List.mem_map]
    constructor
    · rintro ⟨i, rfl, hi⟩; exact ⟨i, List.mem_range.2 (hn ▸ hi), rfl⟩
    · rintro ⟨i, hi, rfl⟩; exact ⟨i, rfl, hn ▸ List.mem_range.1 hi⟩
  · refine hqual xs _ ⟨by simp [hlen], ?_⟩ hxs
    intro i x y hx hy
    simp only [List.getElem?_map, Option.map_eq_some_iff] at hy
    obtain ⟨j, hj, rfl⟩ := hy
    obtain ⟨hi, rfl⟩ := List.getElem?_eq_some_iff.1 hj
    simp only [List.length_range] at hi
    simp only [List.getElem_range]
    exact duplicate_of_same_kind (hks i x ks[i] hx (List.getElem?_eq_getElem hi))
      ⟨n + 1, i, ⟨rfl, hn ▸ hi⟩, by rw [hn, List.getElem?_eq_getElem hi]⟩

/-- World 2 holds one thing, a standing philosopher. -/
theorem things_two : things 2 = [standing_philosopher] := by
  rw [things, row]; rfl

def standing_counterpart : Entity := Entity.individual (name 2 0)

theorem standing_counterpart_place : at_place standing_counterpart 2 0 :=
  ⟨rfl, things_pos 2⟩

theorem standing_counterpart_kind : has_kind standing_counterpart standing_philosopher :=
  ⟨2, 0, standing_counterpart_place, by rw [things_two]; rfl⟩

theorem only_thing_in_two {z : Entity} (h : part_of z (Entity.world 2)) :
    z = standing_counterpart := by
  obtain ⟨i, rfl, hi⟩ := part_iff.1 h
  rw [things_two] at hi
  obtain rfl : i = 0 := by simpa using hi
  rfl

theorem socrates_has_counterpart :
    counterpart_relation socrates standing_counterpart actual_world (Entity.world 2) := by
  refine ⟨part_iff.2 ⟨0, socrates_place⟩, part_iff.2 ⟨0, standing_counterpart_place⟩, by decide,
    ⟨_, _, socrates_kind, standing_counterpart_kind, rfl, rfl⟩, ?_⟩
  rintro z hz ⟨a, b, c, _, hb, hc, hlt⟩
  rw [only_thing_in_two hz] at hb
  rw [kind_unique hb hc] at hlt
  exact Nat.lt_irrefl _ hlt

/-- Every thesis is true in the model. -/
theorem holds : LewisTheory where
  spatio_refl x := Or.inl rfl
  spatio_symm := by
    rintro x y (rfl | ⟨n, i, j, hx, hy⟩)
    · exact Or.inl rfl
    · exact Or.inr ⟨n, j, i, hy, hx⟩
  spatio_trans := by
    rintro x y z (rfl | ⟨n, i, j, hx, hy⟩) (rfl | ⟨m, k, l, hy', hz⟩)
    · exact Or.inl rfl
    · exact Or.inr ⟨m, k, l, hy', hz⟩
    · exact Or.inr ⟨n, i, j, hx, hy⟩
    · obtain ⟨rfl, rfl⟩ := place_unique hy hy'
      exact Or.inr ⟨n, i, l, hx, hz⟩
  spatio_adj_conn := by
    rintro x y ⟨n, i, j, hx, hy, _⟩
    exact Or.inr ⟨n, i, j, hx, hy⟩
  concreteness := by
    rintro w ⟨h, _⟩
    exact Or.inl h
  abundance := holds_abundance
  indexical_actuality := by
    refine ⟨world_is_world 0, ?_⟩
    rintro _ ⟨⟨n, rfl⟩, _⟩
    constructor
    · intro h
      rw [h]
      exact part_iff.2 ⟨1, plato_place⟩
    · intro h
      obtain ⟨i, h⟩ := part_iff.1 h
      rw [(place_unique h plato_place).1]; rfl
  similarity_symmetric := by
    have half : ∀ x y, overall_similarity x y → overall_similarity y x := by
      rintro x y ⟨a, b, ha, hb, h, r⟩
      exact ⟨b, a, hb, ha, h.symm, r.symm⟩
    exact fun x y => ⟨half x y, half y x⟩
  comparative_similarity := by
    refine ⟨?_, ?_, ?_⟩
    · rintro x y z ⟨a, b, c, ha, hb, hc, h⟩ ⟨a', c', b', ha', hc', hb', h'⟩
      rw [kind_unique ha' ha, kind_unique hb' hb, kind_unique hc' hc] at h'
      omega
    · rintro x y z u ⟨a, b, c, ha, hb, hc, h⟩ ⟨a', c', d, ha', hc', hd, h'⟩
      rw [kind_unique ha' ha, kind_unique hc' hc] at h'
      exact ⟨a, b, d, ha, hb, hd, by omega⟩
    · rintro x y z ⟨a, c, ha, hc, hh, hr⟩ ⟨a', b, c', ha', hb, hc', h⟩
      rw [kind_unique ha' ha, kind_unique hc' hc] at h
      exact ⟨a, b, ha, hb, similar_of_more_agreement a b c hh hr h⟩
  no_overlap := holds_no_overlap
  socrates_actual := part_iff.2 ⟨0, socrates_place⟩
  rationality_natural := Or.inr (Or.inl rfl)
  humanity_natural := Or.inl rfl
  rationality_essential_to_socrates := by
    refine ⟨⟨_, socrates_kind, rfl⟩, ?_⟩
    rintro w1 w2 y _ _ ⟨_, _, _, ⟨a, b, ha, hb, _, hr⟩, _⟩
    rw [kind_unique ha socrates_kind] at hr
    exact ⟨b, hb, hr.symm⟩
  sitting_accidental_to_socrates := by
    refine ⟨⟨_, socrates_kind, rfl⟩, actual_world, Entity.world 2, standing_counterpart,
      world_is_world 0, world_is_world 2, socrates_has_counterpart, ?_⟩
    rintro ⟨k, hk, hs⟩
    rw [kind_unique hk standing_counterpart_kind] at hs
    exact Bool.noConfusion hs

-- The model does not make the theses true by making them empty: each notion below both holds of
-- something and fails of something.

/-- Lewis's reason why the counterpart relation is not symmetric [CT 116]: the standing philosopher
of world 2 is a counterpart of Socrates, but Plato resembles him more than Socrates does. -/
theorem counterpart_relation_not_symmetric :
    counterpart_relation socrates standing_counterpart actual_world (Entity.world 2) ∧
    ¬counterpart_relation standing_counterpart socrates (Entity.world 2) actual_world ∧
    counterpart_relation standing_counterpart plato (Entity.world 2) actual_world := by
  refine ⟨socrates_has_counterpart, ?_, ?_⟩
  · rintro ⟨_, _, _, _, h⟩
    exact h plato (part_iff.2 ⟨1, plato_place⟩)
      ⟨_, _, _, standing_counterpart_kind, plato_kind, socrates_kind, by decide⟩
  · refine ⟨part_iff.2 ⟨0, standing_counterpart_place⟩, part_iff.2 ⟨1, plato_place⟩, by decide,
      ⟨_, _, standing_counterpart_kind, plato_kind, rfl, rfl⟩, ?_⟩
    rintro z _ ⟨a, b, c, ha, _, hc, h⟩
    rw [kind_unique ha standing_counterpart_kind, kind_unique hc plato_kind] at h
    have most : ∀ b, ¬agreement standing_philosopher standing_philosopher <
        agreement standing_philosopher b := by
      rintro ⟨b1, b2, b3⟩; revert b1 b2 b3; decide
    exact most b h

/-- The model also satisfies the stronger principle that lets natural properties combine freely:
every bundle of them is possible, so every assignment of them is consistent. -/
theorem every_assignment_consistent (assignment : List (List Property))
    (h : ∀ bundle ∈ assignment, ∀ P ∈ bundle, natural_property P) :
    consistent_assignment assignment := by
  refine fun bundle hb => ⟨h bundle hb, actual_world, world_is_world 0, socrates,
    part_iff.2 ⟨0, socrates_place⟩, fun P hP => ?_⟩
  rcases h bundle hb P hP with rfl | rfl | rfl <;> exact ⟨_, socrates_kind, rfl⟩

/-- Not everything is concrete: some names name nothing that is anywhere. -/
theorem not_everything_concrete : ¬concrete (Entity.individual "the number seven") := by
  rintro (⟨n, h⟩ | ⟨n, i, h, hi⟩)
  · exact Entity.noConfusion h
  · have h : "the number seven" = name n i := Entity.individual.inj h
    cases n with
    | zero =>
      match i, hi with
      | 0, _ | 1, _ | 2, _ => exact absurd h (by decide)
    | succ n =>
      have hw := congrArg (fun s => s.toList.count 'w') h
      have hw' : "the number seven".toList.count 'w' = 0 := by decide
      simp only [w_count, hw'] at hw
      omega

/-- Socrates and Plato are worldmates; Socrates and his counterpart are not. -/
theorem worldmates_and_not :
    worldmates socrates plato ∧ ¬worldmates socrates standing_counterpart := by
  refine ⟨⟨actual_world, world_is_world 0, part_iff.2 ⟨0, socrates_place⟩,
    part_iff.2 ⟨1, plato_place⟩⟩, ?_⟩
  rintro ⟨_, ⟨⟨n, rfl⟩, _⟩, h1, h2⟩
  obtain ⟨i, h1⟩ := part_iff.1 h1
  obtain ⟨j, h2⟩ := part_iff.1 h2
  have e1 := (place_unique h1 socrates_place).1
  have e2 := (place_unique h2 standing_counterpart_place).1
  omega

/-- There might be a human and there might be none. -/
theorem humans_contingent : contingent human := by
  refine ⟨⟨actual_world, world_is_world 0, socrates, part_iff.2 ⟨0, socrates_place⟩, _,
    socrates_kind, rfl⟩, fun h => ?_⟩
  obtain ⟨n, hn⟩ := row_surjective cup []
  obtain ⟨x, hx, k, ⟨m, j, hx', hk⟩, hh⟩ := h (Entity.world (n + 1)) (world_is_world _)
  obtain ⟨i, hx⟩ := part_iff.1 hx
  obtain ⟨rfl, rfl⟩ := place_unique hx hx'
  have hmem := List.mem_of_getElem? hk
  rw [things, hn, List.mem_singleton] at hmem
  subst hmem
  exact Bool.noConfusion hh

/-- Something of the given sort is in world `n` when one of its kinds is. -/
theorem there_is_iff {f : Kind → Bool} {n : Nat} :
    there_is (fun x => ∃ k, has_kind x k ∧ f k = true) (Entity.world n) ↔
      ∃ k ∈ things n, f k = true := by
  constructor
  · rintro ⟨x, hx, k, ⟨m, j, hx', hk⟩, hf⟩
    obtain ⟨i, hx⟩ := part_iff.1 hx
    obtain ⟨rfl, rfl⟩ := place_unique hx hx'
    exact ⟨k, List.mem_of_getElem? hk, hf⟩
  · rintro ⟨k, hk, hf⟩
    obtain ⟨i, hi, rfl⟩ := List.getElem_of_mem hk
    exact ⟨_, part_iff.2 ⟨i, rfl, hi⟩, _, ⟨n, i, ⟨rfl, hi⟩, List.getElem?_eq_getElem hi⟩, hf⟩

/-- A rational thing that is not human, such as a donkey that talks. -/
def talking_donkey : Property :=
  fun x => ∃ k, has_kind x k ∧ (k.rational && !k.human) = true

/-- "If there were a talking donkey, someone would be sitting" is true where the facts of the actual
world count, and false where only having few things counts. -/
theorem counterfactual_depends_on_context :
    would_be_true_if talking_donkey sitting ∧
    ¬would_be_true_if_in_context "few things" talking_donkey sitting := by
  have actual_none : ¬∃ k ∈ things 0, (k.rational && !k.human) = true := by decide
  constructor
  · obtain ⟨n, hn⟩ := row_surjective standing_donkey_that_talks (things 0)
    have hn : things (n + 1) = standing_donkey_that_talks :: things 0 := hn
    refine Or.inr ⟨Entity.world (n + 1), world_is_world _,
      there_is_iff.2 ⟨standing_donkey_that_talks, by simp [hn], rfl⟩,
      there_is_iff.2 ⟨sitting_philosopher, by rw [hn]; simp [things], rfl⟩, ?_⟩
    rintro _ ⟨⟨m, rfl⟩, _⟩ hA hC
    refine ⟨0, n + 1, m, rfl, rfl, rfl, ?_⟩
    have hm : 0 ≠ m := by
      rintro rfl; exact actual_none (there_is_iff.1 hA)
    have hfar : ¬∀ k ∈ things 0, k ∈ things m := fun h =>
      hC (there_is_iff.2 ⟨sitting_philosopher, h _ (by simp [things]), rfl⟩)
    have hnear : ∀ k ∈ things 0, k ∈ things (n + 1) := by
      intro k hk; rw [hn]; exact List.mem_cons_of_mem _ hk
    have hctx : ¬("default" = "few things") := by decide
    rw [distance, distance, if_neg (by omega), if_neg hm, if_neg hctx, if_neg hctx, if_pos hnear,
      if_neg hfar]
    decide
  · obtain ⟨n, hn⟩ := row_surjective standing_donkey_that_talks []
    have hn : things (n + 1) = [standing_donkey_that_talks] := hn
    have hA : there_is talking_donkey (Entity.world (n + 1)) :=
      there_is_iff.2 ⟨standing_donkey_that_talks, by simp [hn], rfl⟩
    have hC : ¬there_is sitting (Entity.world (n + 1)) := by
      intro h
      obtain ⟨k, hk, hs⟩ := there_is_iff.1 h
      rw [hn, List.mem_singleton] at hk
      subst hk
      exact Bool.noConfusion hs
    rintro (h | ⟨_, ⟨⟨m, rfl⟩, _⟩, hA', _, h⟩)
    · exact h ⟨_, world_is_world _, hA⟩
    · obtain ⟨a, b, c, ha, hb, hc, hlt⟩ := h _ (world_is_world (n + 1)) hA hC
      cases ha; cases hb; cases hc
      have hm : 0 ≠ m := by
        rintro rfl; exact actual_none (there_is_iff.1 hA')
      have hpos := things_pos m
      rw [distance_few_things hm, distance_few_things (by omega), hn] at hlt
      simp only [List.length_singleton] at hlt
      omega

end Model

/-- The theses can all be true together. -/
theorem lewis_theory_consistent : ∃ P : LewisPrimitives, @LewisTheory P :=
  ⟨Model.interpretation, Model.holds⟩

-- ========================================================================
-- DEMONSTRATION
-- ========================================================================

def demonstrate_refined_system : IO Unit := do
  IO.println "=== LEWIS MODAL REALISM ==="
  IO.println ""
  IO.println "Theoretical clarifications:"
  IO.println "1. Spatiotemporal = pure topological adjacency"
  IO.println "2. Similarity = primitive relation"
  IO.println "3. Natural properties = binary (natural/unnatural)"
  IO.println "4. Abundance = combinatorially possible only"
  IO.println "5. Worlds = maximal spatiotemporal sums"
  IO.println "6. Counterfactuals = context-dependent similarity"
  IO.println ""
  IO.println "Proved in this file:"
  IO.println "- The theses have a model, so they are consistent."
  IO.println "- Isolation follows from no overlap, and recombination from abundance."
  IO.println "- In the model Socrates is essentially rational and accidentally sitting."
  IO.println ""
  IO.println "Not proved: that this is the only or the best way to state Lewis."

#eval demonstrate_refined_system

-- Verification
#check isolation
#check abundance
#check duplication_principle
#check recombination
#check no_overlap

-- Only Lean's own axioms may appear here: propext, Classical.choice, Quot.sound
#print axioms lewis_theory_consistent
#print axioms LewisTheory.isolation
#print axioms LewisTheory.recombination
#print axioms LewisTheory.infinitely_many_worlds
#print axioms LewisTheory.no_natural_haecceity
#print axioms system_supports_distinction
#print axioms Model.counterpart_relation_not_symmetric
#print axioms Model.counterfactual_depends_on_context

end LewisModalRealism
