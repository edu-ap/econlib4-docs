# Compositional Economics Sorry Burn-Down

> **Module:** `EconLib4.Compositional`
> **Total sorrys:** 6
> **Last audited:** 2026-04-06

---

## Sorry Inventory

### 1. Monoidal Category Axioms

| Field | Detail |
|---|---|
| **Theorem** | The category of economic games (with tensor product as parallel composition) forms a monoidal category: the associator α, left unitor λ, and right unitor ρ satisfy the pentagon and triangle coherence axioms. |
| **Proof sketch** | 1. Define the tensor bifunctor ⊗ on objects (game pairs) and morphisms (strategy pairs). 2. Construct the natural isomorphisms α, λ, ρ from the underlying type-level isomorphisms. 3. Verify the pentagon: α ∘ α = (id ⊗ α) ∘ α ∘ (α ⊗ id) by unfolding definitions and applying associativity of product types. 4. Verify the triangle: (id ⊗ λ) ∘ α = ρ ⊗ id similarly. |
| **Complexity** | ⭐⭐⭐ (3/5) |
| **Dependencies** | `CategoryTheory.MonoidalCategory` (Mathlib skeleton), `EconGame.tensor_bifunctor` |

### 2. Functor Coherence

| Field | Detail |
|---|---|
| **Theorem** | The "utility functor" U : EconGame → Meas (mapping games to their measurable outcome spaces) preserves composition and identities: U(f ∘ g) = U(f) ∘ U(g) and U(id) = id. |
| **Proof sketch** | 1. Unfolding: U is defined on morphisms as the pushforward of the outcome measure along the strategy map. 2. Composition: pushforward is functorial — (f ∘ g)_* = f_* ∘ g_* — by change-of-variables. 3. Identity: id_* = id is immediate. |
| **Complexity** | ⭐⭐ (2/5) |
| **Dependencies** | `MeasureTheory.Measure.map_map`, `CategoryTheory.Functor` |

### 3. Natural Transformation Composition

| Field | Detail |
|---|---|
| **Theorem** | Vertical composition of natural transformations between economic functors is again a natural transformation: if η : F ⟹ G and ε : G ⟹ H, then (ε ∘ᵥ η) : F ⟹ H with components (ε ∘ᵥ η)_X = ε_X ∘ η_X satisfies the naturality square. |
| **Proof sketch** | 1. For any morphism f : X → Y, we need H(f) ∘ (ε_X ∘ η_X) = (ε_Y ∘ η_Y) ∘ F(f). 2. Expand: H(f) ∘ ε_X ∘ η_X = ε_Y ∘ G(f) ∘ η_X (naturality of ε) = ε_Y ∘ η_Y ∘ F(f) (naturality of η). |
| **Complexity** | ⭐⭐ (2/5) |
| **Dependencies** | `functor_coherence`, `CategoryTheory.NatTrans` |

### 4. Adjunction Unit-Counit

| Field | Detail |
|---|---|
| **Theorem** | The free-forgetful adjunction between EconGame and the category of strategy profiles satisfies the triangle identities: (εF) ∘ (Fη) = id_F and (Gε) ∘ (ηG) = id_G, where η is the unit and ε the counit. |
| **Proof sketch** | 1. Define F (free game construction) and G (forgetful functor to strategy profiles). 2. Define unit η_A : A → GF(A) (embed a strategy profile into the free game) and counit ε_B : FG(B) → B (evaluate the free game at the underlying strategies). 3. Triangle 1: ε_{F(A)} ∘ F(η_A) = id by showing that constructing the free game then evaluating recovers the original. 4. Triangle 2: G(ε_B) ∘ η_{G(B)} = id by the universal property of the free construction. |
| **Complexity** | ⭐⭐⭐⭐ (4/5) |
| **Dependencies** | `monoidal_category_axioms`, `functor_coherence`, `CategoryTheory.Adjunction` |

### 5. Day Convolution

| Field | Detail |
|---|---|
| **Theorem** | The Day convolution product on presheaves over EconGame (the "lax monoidal structure on [EconGameᵒᵖ, Set]") is associative and unital, making the presheaf category monoidal. |
| **Proof sketch** | 1. Define (F ⊛ G)(C) = ∫^{A,B} EconGame(A ⊗ B, C) × F(A) × G(B) (coend formula). 2. Associativity: use the associator of EconGame and the coend calculus (Fubini for coends) to show (F ⊛ G) ⊛ H ≅ F ⊛ (G ⊛ H). 3. Unit: the representable y(I) (where I is the monoidal unit) satisfies y(I) ⊛ F ≅ F by the Yoneda lemma. |
| **Complexity** | ⭐⭐⭐⭐⭐ (5/5) |
| **Dependencies** | `monoidal_category_axioms`, `yoneda_lemma_instance`, `CategoryTheory.Limits.Coend` |

### 6. Yoneda Lemma Instance

| Field | Detail |
|---|---|
| **Theorem** | The Yoneda embedding y : EconGame → [EconGameᵒᵖ, Set] is full and faithful, and the Yoneda isomorphism Nat(y(A), F) ≅ F(A) holds naturally in A and F. |
| **Proof sketch** | 1. Define the map Φ : Nat(y(A), F) → F(A) by Φ(α) = α_A(id_A). 2. Define the inverse Ψ : F(A) → Nat(y(A), F) by (Ψ(x))_B(f) = F(f)(x). 3. Φ ∘ Ψ = id: immediate by functoriality (F(id) = id). 4. Ψ ∘ Φ = id: for any α, (Ψ(Φ(α)))_B(f) = F(f)(α_A(id)) = α_B(f) by naturality of α. |
| **Complexity** | ⭐⭐⭐ (3/5) |
| **Dependencies** | `functor_coherence`, `natural_transformation_composition` |

---

## Burn-Down Roadmap

Priority order (lowest complexity first):

| Priority | Sorry | Complexity | Rationale |
|---|---|---|---|
| P1 | Functor coherence | 2 | Foundation for all functor-based proofs |
| P2 | Natural transformation composition | 2 | Depends only on P1 |
| P3 | Monoidal category axioms | 3 | Core structural result; needed by P4, P5 |
| P4 | Yoneda lemma instance | 3 | Needs P1, P2; unlocks Day convolution |
| P5 | Adjunction unit-counit | 4 | Needs P1, P3 |
| P6 | Day convolution | 5 | Hardest; needs P3, P4; capstone |

### Milestones

- **M1 (P1-P2):** Close functor coherence and natural transformation composition. Mostly Mathlib glue code.
- **M2 (P3-P4):** Monoidal axioms and Yoneda. Moderate — pentagon/triangle coherence is tedious but well-understood.
- **M3 (P5):** Adjunction. Requires careful construction of the free-forgetful pair.
- **M4 (P6):** Day convolution — capstone. Requires coend calculus not yet in Mathlib; may need custom formalisation.

---

## API Contract

```lean
/-- EconGame with tensor product forms a monoidal category. -/
instance : MonoidalCategory EconGame where
  tensorObj := EconGame.tensor
  tensorHom := EconGame.tensor_hom
  tensorUnit := EconGame.trivial
  associator := sorry  -- pentagon coherence
  leftUnitor := sorry  -- triangle coherence (left)
  rightUnitor := sorry -- triangle coherence (right)

/-- The utility functor preserves composition and identities. -/
theorem utility_functor_coherence :
    (utilityFunctor : EconGame ⥤ Meas).map (f ≫ g) =
      (utilityFunctor).map f ≫ (utilityFunctor).map g := by
  sorry

/-- Vertical composition of natural transformations is natural. -/
theorem nat_trans_vcomp_natural
    {F G H : EconGame ⥤ Meas} (η : F ⟶ G) (ε : G ⟶ H)
    {X Y : EconGame} (f : X ⟶ Y) :
    H.map f ≫ (η ≫ ε).app X = (η ≫ ε).app Y ≫ F.map f := by
  sorry

/-- Free-forgetful adjunction satisfies triangle identities. -/
theorem adjunction_triangle
    (adj : freeGameFunctor ⊣ forgetStrategyFunctor) :
    (adj.counit.app (freeGameFunctor.obj A)) ≫
      (freeGameFunctor.map (adj.unit.app A)) = 𝟙 _ := by
  sorry

/-- Day convolution is associative. -/
theorem day_convolution_assoc
    (F G H : EconGameᵒᵖ ⥤ Type) :
    dayConv (dayConv F G) H ≅ dayConv F (dayConv G H) := by
  sorry

/-- Yoneda isomorphism for EconGame. -/
theorem yoneda_iso
    (A : EconGame) (F : EconGameᵒᵖ ⥤ Type) :
    (yoneda.obj A ⟶ F) ≃ F.obj (Opposite.op A) := by
  sorry
```
