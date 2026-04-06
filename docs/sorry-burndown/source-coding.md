# SourceCoding Sorry Burn-Down

> **Module:** `EconLib4.SourceCoding`
> **Total sorrys:** 7
> **Last audited:** 2026-04-06

---

## Sorry Inventory

### 1. Shannon Entropy Proof

| Field | Detail |
|---|---|
| **Theorem** | Shannon's source-coding theorem: the entropy H(X) is a tight lower bound on the expected code length for any uniquely-decodable code over source X. |
| **Proof sketch** | 1. Define prefix-free codes and Kraft inequality. 2. Show that the expected length L ≥ H(X) via Gibbs' inequality (KL-divergence non-negativity). 3. Construct an optimal code achieving L < H(X) + 1 using Shannon-Fano assignment ℓᵢ = ⌈−log pᵢ⌉. |
| **Complexity** | ⭐⭐ (2/5) |
| **Dependencies** | `Real.log_sum_le`, `Finset.sum_prob_eq_one` |

### 2. Channel Capacity Theorem

| Field | Detail |
|---|---|
| **Theorem** | For a discrete memoryless channel, the capacity C = max_{p(x)} I(X;Y) is achievable: there exist codes of rate R < C with error probability → 0 as block length n → ∞. |
| **Proof sketch** | 1. Random-coding argument: draw 2^{nR} codewords i.i.d. from the capacity-achieving input distribution. 2. Jointly-typical decoding: show P_error → 0 by AEP (asymptotic equipartition property). 3. Converse via Fano's inequality: R > C implies P_error bounded away from 0. |
| **Complexity** | ⭐⭐⭐⭐⭐ (5/5) |
| **Dependencies** | `AEP_theorem`, `Fano_inequality`, `MutualInfo.chain_rule` |

### 3. Rate-Distortion Proof

| Field | Detail |
|---|---|
| **Theorem** | The rate-distortion function R(D) = min_{p(x̂|x): E[d(X,X̂)]≤D} I(X;X̂) characterises the minimum achievable rate at distortion level D. |
| **Proof sketch** | 1. Achievability: random codebook of size 2^{nR}, covering lemma shows distortion ≤ D + ε for R > R(D). 2. Converse: any code at distortion ≤ D must satisfy nR ≥ I(Xⁿ;X̂ⁿ) ≥ nR(D) by data processing and single-letterisation. |
| **Complexity** | ⭐⭐⭐⭐ (4/5) |
| **Dependencies** | `CoveringLemma`, `DataProcessing_inequality`, `Shannon_entropy_proof` |

### 4. Huffman Optimality Proof

| Field | Detail |
|---|---|
| **Theorem** | Huffman coding produces an optimal prefix-free code: no other prefix-free code for the same source has a shorter expected length. |
| **Proof sketch** | 1. Induction on alphabet size |Σ|. 2. Base case |Σ| = 2 is trivial. 3. Show that in any optimal code, the two least-probable symbols are siblings at maximum depth. 4. Merge them, apply the induction hypothesis to the reduced source, and reconstruct the original code. |
| **Complexity** | ⭐⭐ (2/5) |
| **Dependencies** | `Kraft_inequality`, `Shannon_entropy_proof` |

### 5. Arithmetic Coding Convergence

| Field | Detail |
|---|---|
| **Theorem** | Arithmetic coding achieves expected code length L satisfying H(X) ≤ L < H(X) + 2/n for a block of n symbols (approaching entropy as n → ∞). |
| **Proof sketch** | 1. Show the coding interval after n symbols has width ∏ᵢ pᵢ. 2. The code length is ⌈−log₂(width)⌉ + 1. 3. By the law of large numbers, (1/n) ∑ (−log pᵢ) → H(X), giving convergence to entropy rate. |
| **Complexity** | ⭐⭐⭐ (3/5) |
| **Dependencies** | `Real.log_prod`, `LLN_iid` |

### 6. LZ77 Correctness

| Field | Detail |
|---|---|
| **Theorem** | The Lempel-Ziv 77 algorithm achieves the entropy rate: for any stationary ergodic source, the compression ratio converges to H almost surely. |
| **Proof sketch** | 1. Relate LZ77 phrase lengths to recurrence times. 2. Apply the Ornstein-Weiss return-time theorem: (1/n) log Rₙ → H a.s. for ergodic sources. 3. Show the number of LZ77 phrases c(n) satisfies c(n) log n / n → H. |
| **Complexity** | ⭐⭐⭐⭐ (4/5) |
| **Dependencies** | `Ergodic.return_time`, `OrnsteinWeiss_theorem` |

### 7. Kolmogorov Complexity Incomputability

| Field | Detail |
|---|---|
| **Theorem** | The Kolmogorov complexity K(x) is not a computable function: there is no Turing machine that, given string x, outputs K(x). |
| **Proof sketch** | 1. Assume for contradiction that K is computable. 2. Construct a program that enumerates strings by increasing K-value and outputs the first string x with K(x) > n. 3. This program has description length O(log n), but it produces a string of complexity > n — contradiction for large n. |
| **Complexity** | ⭐⭐ (2/5) |
| **Dependencies** | `Computability.halting_undecidable` (for the broader context; the proof itself is self-contained) |

---

## Burn-Down Roadmap

Priority order (lowest complexity first):

| Priority | Sorry | Complexity | Rationale |
|---|---|---|---|
| P1 | Shannon entropy proof | 2 | Foundation — most other proofs depend on it |
| P2 | Huffman optimality proof | 2 | Depends only on Shannon + Kraft |
| P3 | Kolmogorov complexity incomputability | 2 | Self-contained diagonal argument |
| P4 | Arithmetic coding convergence | 3 | Needs LLN; moderate |
| P5 | Rate-distortion proof | 4 | Needs covering lemma + Shannon |
| P6 | LZ77 correctness | 4 | Needs ergodic theory |
| P7 | Channel capacity theorem | 5 | Most complex; needs AEP + Fano |

### Milestones

- **M1 (P1-P3):** Close the three complexity-2 sorrys. Unlocks downstream dependencies.
- **M2 (P4):** Arithmetic coding. Requires `LLN_iid` from Mathlib.
- **M3 (P5-P6):** Rate-distortion and LZ77. Parallel work possible if different contributors.
- **M4 (P7):** Channel capacity — capstone proof. Attempt after all others are closed.

---

## API Contract

```lean
/-- Shannon entropy of a discrete random variable. -/
noncomputable def shannon_entropy (p : α → ℝ) (hp : ∀ a, 0 ≤ p a)
    (hsum : ∑ a, p a = 1) : ℝ :=
  - ∑ a, p a * Real.log (p a)

/-- The source-coding theorem: expected code length ≥ entropy. -/
theorem source_coding_lower_bound
    (p : α → ℝ) (hp : ∀ a, 0 ≤ p a) (hsum : ∑ a, p a = 1)
    (ℓ : α → ℕ) (hkraft : ∑ a, (2 : ℝ)⁻¹ ^ ℓ a ≤ 1) :
    shannon_entropy p hp hsum ≤ ∑ a, p a * ℓ a := by
  sorry

/-- Channel capacity is achievable. -/
theorem channel_capacity_achievable
    (W : α → β → ℝ) (hW : ∀ x, ∑ y, W x y = 1)
    (C : ℝ) (hC : C = channel_capacity W hW)
    (R : ℝ) (hR : R < C) (ε : ℝ) (hε : 0 < ε) :
    ∃ n : ℕ, ∃ code : BlockCode α β n,
      code.rate = R ∧ code.error_prob ≤ ε := by
  sorry

/-- Rate-distortion function characterisation. -/
theorem rate_distortion_characterisation
    (p : α → ℝ) (d : α → α → ℝ) (D : ℝ) (hD : 0 ≤ D) :
    rate_distortion_function p d D =
      iInf (fun q => mutual_info p q) := by
  sorry

/-- Huffman coding is optimal among prefix-free codes. -/
theorem huffman_optimal
    (p : Fin n → ℝ) (hp : ∀ i, 0 < p i) (hsum : ∑ i, p i = 1)
    (ℓ : Fin n → ℕ) (hprefix : is_prefix_free ℓ) :
    ∑ i, p i * (huffman_lengths p) i ≤ ∑ i, p i * ℓ i := by
  sorry

/-- Arithmetic coding converges to entropy rate. -/
theorem arithmetic_coding_convergence
    (p : α → ℝ) (hp : ∀ a, 0 < p a) (hsum : ∑ a, p a = 1) :
    Filter.Tendsto (fun n => arithmetic_code_length p n / n)
      Filter.atTop (nhds (shannon_entropy p (le_of_lt ∘ hp) hsum)) := by
  sorry

/-- LZ77 achieves the entropy rate for stationary ergodic sources. -/
theorem lz77_entropy_rate
    (μ : StationaryErgodic α) :
    Filter.Tendsto (fun n => lz77_compressed_length μ n / n)
      Filter.atTop (nhds μ.entropy_rate) := by
  sorry

/-- Kolmogorov complexity is not computable. -/
theorem kolmogorov_incomputable :
    ¬ Computable kolmogorov_complexity := by
  sorry
```
