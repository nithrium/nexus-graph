import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_graph/core/data/seed_graph_data.dart';
import 'package:nexus_graph/core/graph/graph_ds_engine.dart';
import 'package:nexus_graph/core/models/graph_models.dart';

void main() {
  group('SocialGraphEngine DS Tests', () {
    final preset = SeedGraphData.defaultNetwork();
    final engine = SocialGraphEngine(preset.users, preset.edges);

    test('builds correct vertex and edge counts', () {
      expect(engine.vertexCount, 18);
      expect(engine.edgeCount, 29);
      expect(engine.countConnectedComponents(), 1);
    });

    test('BFS discovers 2-hop friend suggestions and excludes direct friends', () {
      const sourceId = '00000000-0000-0000-0000-000000000001';
      final directFriends = engine.neighborsOf(sourceId);
      final result = engine.runTraversal(
        algorithm: TraversalAlgorithm.bfs,
        sourceUserId: sourceId,
      );

      expect(result.suggestions, isNotEmpty);
      for (final s in result.suggestions) {
        expect(s.user.id, isNot(sourceId));
        expect(directFriends.contains(s.user.id), isFalse);
        expect(s.hopDistance, greaterThanOrEqualTo(2));
      }
      // Ananya Sharma (004) has 2 mutual friends (Diya + Rohan) at 2 hops
      expect(result.suggestions.first.hopDistance, 2);
      expect(result.suggestions.first.mutualFriends.length, greaterThanOrEqualTo(2));
    });

    test('DFS visits all reachable vertices in a connected graph', () {
      const sourceId = '00000000-0000-0000-0000-000000000001';
      final result = engine.runTraversal(
        algorithm: TraversalAlgorithm.dfs,
        sourceUserId: sourceId,
      );
      expect(result.visitedOrder.length, 18);
      expect(result.visitedOrder.first, sourceId);
    });

    test('Dijkstra computes valid weighted shortest path between source and target', () {
      const sourceId = '00000000-0000-0000-0000-000000000001';
      const targetId = '00000000-0000-0000-0000-000000000016';
      final result = engine.runTraversal(
        algorithm: TraversalAlgorithm.dijkstra,
        sourceUserId: sourceId,
        targetUserId: targetId,
      );
      expect(result.shortestPath.first, sourceId);
      expect(result.shortestPath.last, targetId);
      expect(result.totalPathCost, greaterThan(0));
    });

    test('MinHeap pops elements in ascending priority order', () {
      final heap = MinHeap<int>((a, b) => a.compareTo(b));
      for (final n in [14, 3, 9, 1, 22, 5]) {
        heap.push(n);
      }
      final popped = <int>[];
      while (heap.isNotEmpty) {
        popped.add(heap.pop());
      }
      expect(popped, [1, 3, 5, 9, 14, 22]);
    });
  });
}
