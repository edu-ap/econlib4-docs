# EconLib4.SorryOracle — Design Document

> **Module:** `EconLib4.SorryOracle`
> **Metacognition level:** π8.7
> **Status:** Design phase
> **Last updated:** 2026-04-06

---

## Current Status

| Metric | Value |
|---|---|
| **Total sorrys** | 21 |
| **Closed** | 2 |
| **Open** | 19 |
| **Effective sorry_depth** | 2 (= ceil(19/10)) |
| **SLO status** | **PASS** (depth 2 ≤ limit 2) |

Closed sorrys:
- `filtration_measurability` (FTAP) — 2026-04-06
- `sigma_algebra_tower_property` (FTAP) — 2026-04-06

---

## Purpose

The `SorryOracle` module parses the Lean 4 `InfoTree` to extract sorry-depth
graphs — a directed acyclic graph showing which `sorry` stubs block which
downstream theorems, and at what depth. This enables automated prioritisation
of sorry elimination: the oracle identifies critical-path sorrys whose closure
would maximally reduce the overall sorry count in EconLib4.

---

## Architecture

### Core API

| Function | Signature | Description |
|---|---|---|
| `scan_info_tree/1` | `InfoTree → SorryGraph` | Traverse the elaborator's InfoTree, collecting all `sorry` nodes with their source positions, parent theorem names, and dependency edges. |
| `sorry_depth_graph/0` | `() → DepthGraph` | Return the full sorry-depth DAG for the current EconLib4 environment. Nodes are sorry sites; edges represent "blocks" relationships. Depth = longest path from any root theorem to the sorry. |
| `critical_sorrys/1` | `(threshold : Nat) → List SorrySite` | Return all sorry sites whose depth exceeds `threshold`. These are the highest-priority targets for proof completion. |
| `emit_oracle_event/1` | `(event : OracleEvent) → IO Unit` | Publish a sorry-depth event to the MetaBus for consumption by CI dashboards, proof-progress trackers, and the burn-down automation. |

### Data Types

```
structure SorrySite where
  name       : Name           -- fully qualified theorem name
  position   : Position       -- file, line, column
  depth      : Nat            -- sorry-depth in the dependency DAG
  complexity : Nat            -- estimated proof complexity (1-5)
  blockedBy  : List Name      -- sorrys this one depends on
  blocks     : List Name      -- sorrys that depend on this one

structure SorryGraph where
  sites : List SorrySite
  edges : List (Name × Name)  -- (blocker, blocked)
  totalDepth : Nat            -- max depth across all sites

structure DepthGraph where
  graph     : SorryGraph
  roots     : List Name       -- theorems with no sorry dependencies
  leaves    : List Name       -- terminal sorrys (not blocking anything)
  critPath  : List Name       -- longest path through the DAG

structure OracleEvent where
  timestamp : Nat
  module    : Name
  action    : String          -- "scan" | "update" | "close"
  site      : Option SorrySite
  graph     : Option SorryGraph
```

---

## Lean 4 Pseudo-Code: InfoTree Traversal

```lean
/-- Traverse the Lean 4 InfoTree to extract sorry sites. -/
partial def scanInfoTree (tree : InfoTree) : StateM SorryGraph Unit := do
  match tree with
  | InfoTree.node info children =>
    -- Check if this node is a sorry placeholder
    match info with
    | Info.ofTermInfo termInfo =>
      if termInfo.expr.isSorry then
        let site : SorrySite := {
          name       := termInfo.toElabInfo.stx.getHeadInfo.getD default
                        |>.getPos?.getD 0
                        |> fun _ => extractTheoremName termInfo
          position   := termInfo.toElabInfo.stx.getPos?.getD default
          depth      := 0  -- computed in post-pass
          complexity := estimateComplexity termInfo
          blockedBy  := []
          blocks     := []
        }
        modify fun g => { g with sites := site :: g.sites }
    | _ => pure ()
    -- Recurse into children
    for child in children do
      scanInfoTree child
  | InfoTree.context _ child =>
    scanInfoTree child
  | InfoTree.hole _ => pure ()

/-- Extract the parent theorem name from elaboration info. -/
private def extractTheoremName (info : TermInfo) : Name :=
  -- Walk up the syntax tree to find the enclosing `theorem` or `def`
  -- This requires access to the elaboration context
  info.lctx.decls.toList.filterMap id
    |>.head?.map (·.userName)
    |>.getD Name.anonymous

/-- Estimate proof complexity from the goal type. -/
private def estimateComplexity (info : TermInfo) : Nat :=
  let ty := info.expectedType?.getD (Expr.sort Level.zero)
  -- Heuristic: count binders and match depth
  let binderCount := ty.getForallBinderNames.length
  let matchDepth := countMatchExprs ty
  min 5 (1 + binderCount / 3 + matchDepth)

/-- Build the full dependency graph by resolving inter-sorry edges. -/
def buildDepthGraph (env : Environment) : IO DepthGraph := do
  let mut graph : SorryGraph := { sites := [], edges := [], totalDepth := 0 }
  -- Scan all declarations in the environment
  for (name, info) in env.constants.map₁.toList do
    match info with
    | ConstantInfo.thmInfo thm =>
      let tree ← getInfoTree name  -- requires elaborator extension
      let (_, g) ← (scanInfoTree tree).run graph
      graph := g
    | _ => continue
  -- Resolve edges: if sorry A's type references theorem B which has sorry C,
  -- then C blocks A
  let edges := resolveBlockingEdges graph.sites env
  let withEdges := { graph with edges := edges }
  -- Compute depths via topological sort
  let depths := computeDepths withEdges
  let finalSites := withEdges.sites.map fun s =>
    { s with depth := depths.find? s.name |>.getD 0 }
  let maxDepth := finalSites.map (·.depth) |>.foldl max 0
  let finalGraph := { sites := finalSites, edges := edges, totalDepth := maxDepth }
  -- Find critical path
  let critPath := longestPath finalGraph
  let roots := finalSites.filter (·.blockedBy.isEmpty) |>.map (·.name)
  let leaves := finalSites.filter (·.blocks.isEmpty) |>.map (·.name)
  return { graph := finalGraph, roots, leaves, critPath }
```

---

## Implementation Roadmap

| Step | Description | Deliverable |
|---|---|---|
| **1. Parse InfoTree** | Implement `scanInfoTree` as a Lean 4 meta-program that traverses `InfoTree` nodes and collects sorry sites with position info. | `EconLib4.SorryOracle.Scan` module |
| **2. Resolve dependencies** | Build the edge set by analysing which theorems reference which sorry-containing declarations. Use `Environment.constants` and expression traversal. | `EconLib4.SorryOracle.Graph` module |
| **3. Compute depths** | Topological sort on the sorry DAG. Assign depth = longest path from any root. Identify critical path. | `DepthGraph` type + `buildDepthGraph` |
| **4. Threshold filtering** | Implement `critical_sorrys/1` — filter by depth threshold, sort by blocking impact (number of downstream sorrys). | `critical_sorrys` function |
| **5. MetaBus integration** | Define `OracleEvent` and implement `emit_oracle_event/1` to publish events. Wire into the EconLib4 MetaBus event system. | `EconLib4.SorryOracle.Events` module |
| **6. Lake plugin** | Package the oracle as a Lake plugin that runs automatically on `lake build`, emitting a JSON sorry-depth report. | `lakefile.lean` plugin registration |

---

## Blockers

| Blocker | Severity | Mitigation |
|---|---|---|
| **Lean elaborator extension** | High | The `InfoTree` API is internal to the Lean elaborator. We need a stable way to hook into the elaboration pipeline. Current approach: use `Lean.Elab.InfoTree` from the Lean 4 meta-programming library, which is semi-stable but may change between toolchain versions. |
| **Lake plugin API** | Medium | Lake's plugin system is evolving. The oracle must be resilient to Lake API changes. Mitigation: abstract the Lake interface behind a thin adapter layer. |
| **InfoTree completeness** | Medium | The `InfoTree` may not capture all sorry sites in all elaboration modes (e.g., `#check` vs `theorem`). We need to ensure full coverage by scanning at the `Environment` level as a fallback. |
| **Performance** | Low | For large projects, InfoTree traversal may be slow. Mitigation: cache the sorry graph and only rescan changed files (using Lake's incremental build info). |
| **MetaBus availability** | Medium | The MetaBus event system must be operational before step 5. If unavailable, the oracle can fall back to writing JSON files to disk. |
