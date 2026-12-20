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

    test('BFS visits level-order while DFS follows deep branches first', () {
      final users = [
        GraphUser(id: 'A', handle: 'a', displayName: 'A', roleTitle: 'R', community: 'C', interests: const [], avatarHue: 180, posX: 0.2, posY: 0.5),
        GraphUser(id: 'B', handle: 'b', displayName: 'B', roleTitle: 'R', community: 'C', interests: const [], avatarHue: 180, posX: 0.4, posY: 0.3),
        GraphUser(id: 'C', handle: 'c', displayName: 'C', roleTitle: 'R', community: 'C', interests: const [], avatarHue: 180, posX: 0.4, posY: 0.7),
        GraphUser(id: 'D', handle: 'd', displayName: 'D', roleTitle: 'R', community: 'C', interests: const [], avatarHue: 180, posX: 0.6, posY: 0.3),
        GraphUser(id: 'E', handle: 'e', displayName: 'E', roleTitle: 'R', community: 'C', interests: const [], avatarHue: 180, posX: 0.8, posY: 0.3),
      ];
      final edges = [
        const GraphEdge(id: 'e1', userA: 'A', userB: 'B', weight: 9),
        const GraphEdge(id: 'e2', userA: 'A', userB: 'C', weight: 8),
        const GraphEdge(id: 'e3', userA: 'B', userB: 'D', weight: 9),
        const GraphEdge(id: 'e4', userA: 'D', userB: 'E', weight: 9),
      ];
      final branchEngine = SocialGraphEngine(users, edges);

      final bfs = branchEngine.runTraversal(algorithm: TraversalAlgorithm.bfs, sourceUserId: 'A');
      final dfs = branchEngine.runTraversal(algorithm: TraversalAlgorithm.dfs, sourceUserId: 'A');

      // BFS must visit all depth-1 neighbors (B, C) before depth-2 (D) and depth-3 (E)
      expect(bfs.visitedOrder, ['A', 'B', 'C', 'D', 'E']);
      // DFS must go deep down A -> B -> D -> E before backtracking to C
      expect(dfs.visitedOrder, ['A', 'B', 'D', 'E', 'C']);
    });
  });
}
