defmodule EconLib4.SorryOracleStubTest do
  use ExUnit.Case, async: true

  alias EconLib4.SorryOracleStub

  describe "scan_info_tree/1" do
    test "returns lean_elaborator_required error" do
      assert {:error, :lean_elaborator_required} = SorryOracleStub.scan_info_tree(:fake_tree)
    end
  end

  describe "sorry_depth_graph/0" do
    test "returns lean_elaborator_required error" do
      assert {:error, :lean_elaborator_required} = SorryOracleStub.sorry_depth_graph()
    end
  end

  describe "critical_sorrys/1" do
    test "returns lean_elaborator_required error" do
      assert {:error, :lean_elaborator_required} = SorryOracleStub.critical_sorrys(3)
    end
  end

  describe "emit_oracle_event/1" do
    test "returns lean_elaborator_required error" do
      event = %{timestamp: 0, module: "test", action: "scan", site: nil, graph: nil}
      assert {:error, :lean_elaborator_required} = SorryOracleStub.emit_oracle_event(event)
    end
  end

  describe "closed_sorrys/0" do
    test "returns 2 closed sorrys" do
      closed = SorryOracleStub.closed_sorrys()
      assert length(closed) == 2
    end

    test "filtration_measurability has correct lean4_sketch" do
      closed = SorryOracleStub.closed_sorrys()
      fm = Enum.find(closed, &(&1.id == :filtration_measurability))
      assert fm.lean4_sketch == "exact Filtration.measurable_of_adapted hf hn"
    end
  end

  describe "sorry_count/0" do
    test "returns correct tuple" do
      assert {:ok, 21, 19, 2} = SorryOracleStub.sorry_count()
    end
  end

  describe "sorry_depth/0" do
    test "returns depth 2" do
      assert {:ok, 2} = SorryOracleStub.sorry_depth()
    end
  end

  describe "mock_scan/1" do
    test "returns ok tuple with graph for non-empty list" do
      assert {:ok, graph} = SorryOracleStub.mock_scan(["a", "b", "c"])
      assert length(graph.sites) == 3
      assert graph.total_depth == 2
    end

    test "returns empty graph for empty list" do
      assert {:ok, graph} = SorryOracleStub.mock_scan([])
      assert graph.sites == []
      assert graph.edges == []
      assert graph.total_depth == 0
    end

    test "builds correct linear dependency chain" do
      {:ok, graph} = SorryOracleStub.mock_scan(["x", "y", "z"])

      [site_x, site_y, site_z] = graph.sites
      assert site_x.blocked_by == []
      assert site_x.blocks == ["y"]
      assert site_y.blocked_by == ["x"]
      assert site_y.blocks == ["z"]
      assert site_z.blocked_by == ["y"]
      assert site_z.blocks == []
    end

    test "assigns incrementing depths" do
      {:ok, graph} = SorryOracleStub.mock_scan(["a", "b", "c", "d"])
      depths = Enum.map(graph.sites, & &1.depth)
      assert depths == [0, 1, 2, 3]
    end

    test "caps complexity at 5" do
      names = Enum.map(1..7, &"sorry_#{&1}")
      {:ok, graph} = SorryOracleStub.mock_scan(names)
      complexities = Enum.map(graph.sites, & &1.complexity)
      assert Enum.all?(complexities, &(&1 >= 1 and &1 <= 5))
    end

    test "generates correct edges" do
      {:ok, graph} = SorryOracleStub.mock_scan(["a", "b", "c"])
      assert graph.edges == [{"a", "b"}, {"b", "c"}]
    end

    test "single-element list has no edges" do
      {:ok, graph} = SorryOracleStub.mock_scan(["alone"])
      assert graph.edges == []
      assert graph.total_depth == 0
      [site] = graph.sites
      assert site.blocked_by == []
      assert site.blocks == []
    end

    test "sites have stub positions" do
      {:ok, graph} = SorryOracleStub.mock_scan(["a", "b"])
      [site_a, site_b] = graph.sites
      assert site_a.position == {"stub.lean", 1, 0}
      assert site_b.position == {"stub.lean", 2, 0}
    end
  end

  describe "mock_depth_graph/1" do
    test "wraps mock_scan with roots, leaves, critical_path" do
      {:ok, dg} = SorryOracleStub.mock_depth_graph(["a", "b", "c"])
      assert dg.roots == ["a"]
      assert dg.leaves == ["c"]
      assert dg.critical_path == ["a", "b", "c"]
      assert length(dg.graph.sites) == 3
    end

    test "handles empty list" do
      {:ok, dg} = SorryOracleStub.mock_depth_graph([])
      assert dg.roots == []
      assert dg.leaves == []
      assert dg.critical_path == []
    end
  end

  describe "mock_oracle_event/3" do
    test "creates event with correct fields" do
      event = SorryOracleStub.mock_oracle_event("SourceCoding", "scan")
      assert event.module == "SourceCoding"
      assert event.action == "scan"
      assert event.site == nil
      assert event.graph == nil
      assert is_integer(event.timestamp)
    end

    test "accepts a site parameter" do
      site = %{
        name: "test_sorry",
        position: {"test.lean", 1, 0},
        depth: 0,
        complexity: 1,
        blocked_by: [],
        blocks: []
      }

      event = SorryOracleStub.mock_oracle_event("FTAP", "update", site)
      assert event.site == site
      assert event.action == "update"
    end
  end
end
