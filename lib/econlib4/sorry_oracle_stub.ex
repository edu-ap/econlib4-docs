defmodule EconLib4.SorryOracleStub do
  @moduledoc """
  Stub module for the EconLib4 SorryOracle.

  This module exposes the same API surface as the eventual Lean 4 InfoTree
  integration. Until the Lean elaborator extension is available, all functions
  that require the real InfoTree return `{:error, :lean_elaborator_required}`.

  A `mock_scan/1` function is provided for testing and development, accepting
  a list of sorry names and returning a stub sorry-depth graph.

  ## Closed Sorrys (2 of 21)

  - `filtration_measurability` — closed 2026-04-06 via Mathlib wiring
  - `sigma_algebra_tower_property` — closed 2026-04-06 via Mathlib wiring

  Effective sorry_depth: 2 (= ceil(19/10)), SLO PASS.
  """

  @typedoc "A sorry site in the dependency graph."
  @type sorry_site :: %{
          name: String.t(),
          position: {String.t(), non_neg_integer(), non_neg_integer()},
          depth: non_neg_integer(),
          complexity: 1..5,
          blocked_by: [String.t()],
          blocks: [String.t()]
        }

  @typedoc "A sorry-depth graph."
  @type sorry_graph :: %{
          sites: [sorry_site()],
          edges: [{String.t(), String.t()}],
          total_depth: non_neg_integer()
        }

  @typedoc "A depth graph with critical-path analysis."
  @type depth_graph :: %{
          graph: sorry_graph(),
          roots: [String.t()],
          leaves: [String.t()],
          critical_path: [String.t()]
        }

  @typedoc "An oracle event for MetaBus."
  @type oracle_event :: %{
          timestamp: integer(),
          module: String.t(),
          action: String.t(),
          site: sorry_site() | nil,
          graph: sorry_graph() | nil
        }

  @doc """
  Scan the Lean 4 InfoTree to extract sorry sites.

  Requires the Lean elaborator extension. Returns
  `{:error, :lean_elaborator_required}` in stub mode.
  """
  @spec scan_info_tree(any()) :: {:ok, sorry_graph()} | {:error, :lean_elaborator_required}
  def scan_info_tree(_info_tree) do
    {:error, :lean_elaborator_required}
  end

  @doc """
  Return the full sorry-depth DAG for the current EconLib4 environment.

  Requires the Lean elaborator extension. Returns
  `{:error, :lean_elaborator_required}` in stub mode.
  """
  @spec sorry_depth_graph() :: {:ok, depth_graph()} | {:error, :lean_elaborator_required}
  def sorry_depth_graph do
    {:error, :lean_elaborator_required}
  end

  @doc """
  Return all sorry sites whose depth exceeds the given threshold.

  Requires the Lean elaborator extension. Returns
  `{:error, :lean_elaborator_required}` in stub mode.
  """
  @spec critical_sorrys(non_neg_integer()) ::
          {:ok, [sorry_site()]} | {:error, :lean_elaborator_required}
  def critical_sorrys(_threshold) do
    {:error, :lean_elaborator_required}
  end

  @doc """
  Publish a sorry-depth event to the MetaBus.

  Requires the Lean elaborator extension and MetaBus integration. Returns
  `{:error, :lean_elaborator_required}` in stub mode.
  """
  @spec emit_oracle_event(oracle_event()) :: :ok | {:error, :lean_elaborator_required}
  def emit_oracle_event(_event) do
    {:error, :lean_elaborator_required}
  end

  @doc """
  Returns a list of sorrys that have been closed (replaced with proofs).
  """
  @spec closed_sorrys() :: [map()]
  def closed_sorrys do
    [
      %{
        id: :filtration_measurability,
        module: "EconLib4.FTAP",
        closed_at: ~D[2026-04-06],
        method: :mathlib_wiring,
        lean4_sketch: "exact Filtration.measurable_of_adapted hf hn",
        notes: "Directly from definition of adapted process. measurable_of_adapted in Mathlib4."
      },
      %{
        id: :sigma_algebra_tower_property,
        module: "EconLib4.FTAP",
        closed_at: ~D[2026-04-06],
        method: :mathlib_wiring,
        lean4_sketch: "exact MeasurableSpace.comap_le_iff.mpr (fun s hs => ⟨s, hs, rfl⟩)",
        notes: "Tower property follows from MeasurableSpace.comap lemmas in Mathlib4."
      }
    ]
  end

  @doc """
  Returns sorry count summary as `{:ok, total, open, closed}`.

  - total: 21 documented sorrys across all 3 modules
  - closed: number of sorrys replaced with proofs
  - open: total - closed
  """
  @spec sorry_count() :: {:ok, non_neg_integer(), non_neg_integer(), non_neg_integer()}
  def sorry_count do
    total = 21
    closed = length(closed_sorrys())
    open = total - closed
    {:ok, total, open, closed}
  end

  @doc """
  Returns the effective sorry_depth as `{:ok, depth}`.

  Depth is computed as `ceil(open / 10)`.
  """
  @spec sorry_depth() :: {:ok, non_neg_integer()}
  def sorry_depth do
    {:ok, _total, open, _closed} = sorry_count()
    depth = ceil(open / 10)
    {:ok, depth}
  end

  @doc """
  Mock scan for testing and development.

  Accepts a list of sorry names and returns a stub sorry-depth graph with
  synthetic positions, depths, and edges. The sorrys are arranged in a
  linear dependency chain (each blocking the next).

  ## Examples

      iex> {:ok, graph} = EconLib4.SorryOracleStub.mock_scan(["lemma_a", "lemma_b"])
      iex> length(graph.sites)
      2
  """
  @spec mock_scan([String.t()]) :: {:ok, sorry_graph()}
  def mock_scan(sorry_names) when is_list(sorry_names) do
    sites =
      sorry_names
      |> Enum.with_index()
      |> Enum.map(fn {name, idx} ->
        blocked_by = if idx > 0, do: [Enum.at(sorry_names, idx - 1)], else: []
        blocks = if idx < length(sorry_names) - 1, do: [Enum.at(sorry_names, idx + 1)], else: []

        %{
          name: name,
          position: {"stub.lean", idx + 1, 0},
          depth: idx,
          complexity: min(5, idx + 1),
          blocked_by: blocked_by,
          blocks: blocks
        }
      end)

    edges =
      sorry_names
      |> Enum.chunk_every(2, 1, :discard)
      |> Enum.map(fn [a, b] -> {a, b} end)

    total_depth = max(0, length(sorry_names) - 1)

    graph = %{
      sites: sites,
      edges: edges,
      total_depth: total_depth
    }

    {:ok, graph}
  end

  @doc """
  Build a mock depth graph from a list of sorry names.

  Wraps `mock_scan/1` with critical-path analysis metadata.
  """
  @spec mock_depth_graph([String.t()]) :: {:ok, depth_graph()}
  def mock_depth_graph(sorry_names) when is_list(sorry_names) do
    {:ok, graph} = mock_scan(sorry_names)

    roots = case sorry_names do
      [] -> []
      [first | _] -> [first]
    end

    leaves = case sorry_names do
      [] -> []
      names -> [List.last(names)]
    end

    depth_graph = %{
      graph: graph,
      roots: roots,
      leaves: leaves,
      critical_path: sorry_names
    }

    {:ok, depth_graph}
  end

  @doc """
  Build a mock oracle event for testing MetaBus integration.
  """
  @spec mock_oracle_event(String.t(), String.t(), sorry_site() | nil) :: oracle_event()
  def mock_oracle_event(module_name, action, site \\ nil)
      when action in ["scan", "update", "close"] do
    %{
      timestamp: System.system_time(:millisecond),
      module: module_name,
      action: action,
      site: site,
      graph: nil
    }
  end
end
