import 'dart:collection';
import 'dart:math' as math;

import '../models/graph_models.dart';

/// Weighted adjacency entry for an undirected social graph G = (V, E).
class AdjacencyEntry {
  final String neighborId;
  final int weight;
  final String sharedContext;

  const AdjacencyEntry({
    required this.neighborId,
    required this.weight,
    required this.sharedContext,
  });
}

/// Custom Binary Min-Heap Priority Queue for Dijkstra's Shortest Path (O(log V) push/pop).
class MinHeap<T> {
  final List<T> _heap = [];
  final int Function(T a, T b) _compare;

  MinHeap(this._compare);

  bool get isEmpty => _heap.isEmpty;
  bool get isNotEmpty => _heap.isNotEmpty;
  int get length => _heap.length;

  void push(T item) {
    _heap.add(item);
    _siftUp(_heap.length - 1);
  }

  T pop() {
    if (_heap.isEmpty) {
      throw StateError('Cannot pop from an empty MinHeap');
    }
    final top = _heap.first;
    final last = _heap.removeLast();
    if (_heap.isNotEmpty) {
      _heap[0] = last;
      _siftDown(0);
    }
    return top;
  }

  void _siftUp(int index) {
    while (index > 0) {
      final parent = (index - 1) >> 1;
      if (_compare(_heap[index], _heap[parent]) < 0) {
        final tmp = _heap[index];
        _heap[index] = _heap[parent];
        _heap[parent] = tmp;
        index = parent;
      } else {
        break;
      }
    }
  }

  void _siftDown(int index) {
    final n = _heap.length;
    while (true) {
      var smallest = index;
      final left = (index << 1) + 1;
      final right = left + 1;
      if (left < n && _compare(_heap[left], _heap[smallest]) < 0) {
        smallest = left;
      }
      if (right < n && _compare(_heap[right], _heap[smallest]) < 0) {
        smallest = right;
      }
      if (smallest == index) break;
      final tmp = _heap[index];
      _heap[index] = _heap[smallest];
      _heap[smallest] = tmp;
      index = smallest;
    }
  }

  List<T> toList() => List.unmodifiable(_heap);
}

class _DijkstraNode {
  final String id;
  final double distance;
  const _DijkstraNode(this.id, this.distance);
}

/// Core Data Structures & Graph Traversal Engine.
/// Implements Adjacency List, Adjacency Matrix, FIFO Queue BFS, LIFO Stack DFS,
/// Binary Min-Heap Dijkstra, Jaccard Coefficient, and Adamic-Adar Index.
class SocialGraphEngine {
  final Map<String, GraphUser> usersById = {};
  final Map<String, List<AdjacencyEntry>> adjacencyList = {};
  final List<GraphEdge> edges = [];

  SocialGraphEngine(List<GraphUser> users, List<GraphEdge> graphEdges) {
    for (final user in users) {
      usersById[user.id] = user;
      adjacencyList[user.id] = [];
    }
    for (final edge in graphEdges) {
      if (!usersById.containsKey(edge.userA) ||
          !usersById.containsKey(edge.userB) ||
          edge.userA == edge.userB) {
        continue;
      }
      edges.add(edge);
      adjacencyList[edge.userA]!.add(
        AdjacencyEntry(
          neighborId: edge.userB,
          weight: edge.weight,
          sharedContext: edge.sharedContext,
        ),
      );
      adjacencyList[edge.userB]!.add(
        AdjacencyEntry(
          neighborId: edge.userA,
          weight: edge.weight,
          sharedContext: edge.sharedContext,
        ),
      );
    }
    // Sort adjacency lists deterministically by weight desc, then display name
    for (final entry in adjacencyList.entries) {
      entry.value.sort((a, b) {
        final cmp = b.weight.compareTo(a.weight);
        if (cmp != 0) return cmp;
        return (usersById[a.neighborId]?.displayName ?? '')
            .compareTo(usersById[b.neighborId]?.displayName ?? '');
      });
    }
  }

  int get vertexCount => usersById.length;
  int get edgeCount => edges.length;

  double get averageDegree =>
      vertexCount == 0 ? 0 : (2.0 * edgeCount) / vertexCount;

  double get graphDensity {
    if (vertexCount < 2) return 0;
    return (2.0 * edgeCount) / (vertexCount * (vertexCount - 1));
  }

  int degreeOf(String userId) => adjacencyList[userId]?.length ?? 0;

  Set<String> neighborsOf(String userId) =>
      (adjacencyList[userId] ?? const []).map((e) => e.neighborId).toSet();

  /// Generates an N x N Adjacency Matrix where M[i][j] = edge weight (0 if no edge).
  List<List<int>> buildAdjacencyMatrix(List<GraphUser> orderedUsers) {
    final indexMap = <String, int>{};
    for (var i = 0; i < orderedUsers.length; i++) {
      indexMap[orderedUsers[i].id] = i;
    }
    final n = orderedUsers.length;
    final matrix = List.generate(n, (_) => List<int>.filled(n, 0));
    for (final edge in edges) {
      final i = indexMap[edge.userA];
      final j = indexMap[edge.userB];
      if (i != null && j != null) {
        matrix[i][j] = edge.weight;
        matrix[j][i] = edge.weight;
      }
    }
    return matrix;
  }

  /// Counts connected components using BFS.
  int countConnectedComponents() {
    final visited = <String>{};
    var components = 0;
    for (final id in usersById.keys) {
      if (visited.contains(id)) continue;
      components++;
      final queue = ListQueue<String>()..add(id);
      visited.add(id);
      while (queue.isNotEmpty) {
        final curr = queue.removeFirst();
        for (final edge in adjacencyList[curr] ?? const <AdjacencyEntry>[]) {
          if (visited.add(edge.neighborId)) {
            queue.add(edge.neighborId);
          }
        }
      }
    }
    return components;
  }

  /// Local clustering coefficient C(u) = 2 * E_neighbors / (k * (k - 1)).
  double clusteringCoefficient(String userId) {
    final nbrs = neighborsOf(userId).toList();
    final k = nbrs.length;
    if (k < 2) return 0;
    var links = 0;
    for (var i = 0; i < k; i++) {
      final nbrSet = neighborsOf(nbrs[i]);
      for (var j = i + 1; j < k; j++) {
        if (nbrSet.contains(nbrs[j])) links++;
      }
    }
    return (2.0 * links) / (k * (k - 1));
  }

  /// Runs the selected DS traversal algorithm & computes ranked friend suggestions.
  TraversalResult runTraversal({
    required TraversalAlgorithm algorithm,
    required String sourceUserId,
    String? targetUserId,
  }) {
    final sw = Stopwatch()..start();
    late final TraversalResult result;

    switch (algorithm) {
      case TraversalAlgorithm.bfs:
        result = _runBfs(sourceUserId, targetUserId, sw);
        break;
      case TraversalAlgorithm.dfs:
        result = _runDfs(sourceUserId, targetUserId, sw);
        break;
      case TraversalAlgorithm.dijkstra:
        result = _runDijkstra(sourceUserId, targetUserId, sw);
        break;
      case TraversalAlgorithm.adamicAdar:
        result = _runAdamicAdar(sourceUserId, targetUserId, sw);
        break;
    }

    return result;
  }

  TraversalResult _runBfs(
    String sourceId,
    String? targetId,
    Stopwatch sw,
  ) {
    final steps = <TraversalStep>[];
    final queue = ListQueue<String>()..add(sourceId);
    final visited = <String>{sourceId};
    final depth = <String, int>{sourceId: 0};
    final parent = <String, String?>{sourceId: null};
    final discoveredEdges = <String>{};
    final directedEdges = <String>[];
    final visitedOrder = <String>[];

    steps.add(
      TraversalStep(
        stepIndex: 0,
        currentNodeId: sourceId,
        frontierIds: queue.toList(),
        visitedIds: Set.from(visited),
        discoveredEdgeKeys: Set.from(discoveredEdges),
        activeEdgeKey: null,
        description:
            'Initialize FIFO Queue with source ${_name(sourceId)} (depth 0).',
        structureSnapshot: 'Queue: [${_names(queue)}]',
      ),
    );

    var stepCounter = 1;
    while (queue.isNotEmpty) {
      final current = queue.removeFirst();
      visitedOrder.add(current);
      final currentDepth = depth[current] ?? 0;

      for (final adj in adjacencyList[current] ?? const <AdjacencyEntry>[]) {
        final next = adj.neighborId;
        final edgeKey = GraphEdge.edgeKey(current, next);
        if (!visited.contains(next)) {
          visited.add(next);
          depth[next] = currentDepth + 1;
          parent[next] = current;
          queue.add(next);
          discoveredEdges.add(edgeKey);
          directedEdges.add('$current->$next');

          steps.add(
            TraversalStep(
              stepIndex: stepCounter++,
              currentNodeId: next,
              frontierIds: queue.toList(),
              visitedIds: Set.from(visited),
              discoveredEdgeKeys: Set.from(discoveredEdges),
              directedEdges: List.from(directedEdges),
              activeEdgeKey: edgeKey,
              activeFromId: current,
              activeToId: next,
              description:
                  'Level ${currentDepth + 1}: ${_name(current)} → discovered ${_name(next)} (w=${adj.weight}).',
              structureSnapshot: 'Queue: [${_names(queue)}]',
            ),
          );
        }
      }
    }

    final suggestions = _buildSuggestions(
      sourceId: sourceId,
      depthMap: depth,
      parentMap: parent,
      prioritizeAdamicAdar: false,
    );
    final shortestPath = targetId != null
        ? _reconstructPath(parent, sourceId, targetId)
        : (suggestions.isNotEmpty ? suggestions.first.shortestPathIds : <String>[]);

    sw.stop();
    return TraversalResult(
      algorithm: TraversalAlgorithm.bfs,
      sourceUserId: sourceId,
      targetUserId: targetId,
      steps: steps,
      suggestions: suggestions,
      shortestPath: shortestPath,
      totalPathCost: shortestPath.length > 1 ? (shortestPath.length - 1).toDouble() : 0,
      executionMicros: sw.elapsedMicroseconds,
      visitedOrder: visitedOrder,
    );
  }

  TraversalResult _runDfs(
    String sourceId,
    String? targetId,
    Stopwatch sw,
  ) {
    final steps = <TraversalStep>[];
    final stack = <String>[sourceId];
    final visited = <String>{};
    final parent = <String, String?>{sourceId: null};
    final depth = <String, int>{sourceId: 0};
    final discoveredEdges = <String>{};
    final directedEdges = <String>[];
    final visitedOrder = <String>[];

    steps.add(
      TraversalStep(
        stepIndex: 0,
        currentNodeId: sourceId,
        frontierIds: List.from(stack),
        visitedIds: Set.from(visited),
        discoveredEdgeKeys: Set.from(discoveredEdges),
        activeEdgeKey: null,
        description: 'Push source ${_name(sourceId)} onto LIFO Stack.',
        structureSnapshot: 'Stack: [${_names(stack)}]',
      ),
    );

    var stepCounter = 1;
    while (stack.isNotEmpty) {
      final current = stack.removeLast();
      if (!visited.add(current)) continue;
      visitedOrder.add(current);

      final prev = parent[current];
      String? activeKey;
      if (prev != null) {
        activeKey = GraphEdge.edgeKey(prev, current);
        discoveredEdges.add(activeKey);
        directedEdges.add('$prev->$current');
      }

      final neighbors = (adjacencyList[current] ?? const <AdjacencyEntry>[])
          .reversed
          .toList();
      for (final adj in neighbors) {
        if (!visited.contains(adj.neighborId)) {
          parent[adj.neighborId] = current;
          depth[adj.neighborId] = (depth[current] ?? 0) + 1;
          stack.add(adj.neighborId);
        }
      }

      final activeStack = stack.where((id) => !visited.contains(id)).toList();

      steps.add(
        TraversalStep(
          stepIndex: stepCounter++,
          currentNodeId: current,
          frontierIds: activeStack,
          visitedIds: Set.from(visited),
          discoveredEdgeKeys: Set.from(discoveredEdges),
          directedEdges: List.from(directedEdges),
          activeEdgeKey: activeKey,
          activeFromId: prev,
          activeToId: current.id,
          description:
              'Pop ${_name(current)} (depth ${depth[current] ?? 0}) • Visited: ${_names(visitedOrder)}',
          structureSnapshot: 'Stack: [${_names(activeStack)}]',
        ),
      );
    }

    // Use true BFS hop distances for suggestion metadata so hop counts are exact
    final bfsDepths = _computeHopDistances(sourceId);
    final suggestions = _buildSuggestions(
      sourceId: sourceId,
      depthMap: bfsDepths,
      parentMap: parent,
      prioritizeAdamicAdar: false,
    );
    final shortestPath = targetId != null
        ? _reconstructPath(parent, sourceId, targetId)
        : (suggestions.isNotEmpty ? suggestions.first.shortestPathIds : <String>[]);

    sw.stop();
    return TraversalResult(
      algorithm: TraversalAlgorithm.dfs,
      sourceUserId: sourceId,
      targetUserId: targetId,
      steps: steps,
      suggestions: suggestions,
      shortestPath: shortestPath,
      totalPathCost: shortestPath.length > 1 ? (shortestPath.length - 1).toDouble() : 0,
      executionMicros: sw.elapsedMicroseconds,
      visitedOrder: visitedOrder,
    );
  }

  TraversalResult _runDijkstra(
    String sourceId,
    String? targetId,
    Stopwatch sw,
  ) {
    final steps = <TraversalStep>[];
    final dist = <String, double>{sourceId: 0.0};
    final parent = <String, String?>{sourceId: null};
    final visited = <String>{};
    final discoveredEdges = <String>{};
    final directedEdges = <String>[];
    final visitedOrder = <String>[];

    final heap = MinHeap<_DijkstraNode>(
      (a, b) => a.distance.compareTo(b.distance),
    )..push(_DijkstraNode(sourceId, 0.0));

    steps.add(
      TraversalStep(
        stepIndex: 0,
        currentNodeId: sourceId,
        frontierIds: [sourceId],
        visitedIds: const {},
        discoveredEdgeKeys: const {},
        activeEdgeKey: null,
        description:
            'Insert ${_name(sourceId)} into Min-Heap (cost = 0.0). Edge cost = 11 - weight.',
        structureSnapshot: 'MinHeap: [${_name(sourceId)}:0.0]',
      ),
    );

    var stepCounter = 1;
    while (heap.isNotEmpty) {
      final current = heap.pop();
      if (!visited.add(current.id)) continue;
      visitedOrder.add(current.id);

      final prev = parent[current.id];
      String? activeKey;
      if (prev != null) {
        activeKey = GraphEdge.edgeKey(prev, current.id);
        discoveredEdges.add(activeKey);
      }

      for (final adj in adjacencyList[current.id] ?? const <AdjacencyEntry>[]) {
        if (visited.contains(adj.neighborId)) continue;
        // Stronger friendship weight (10) -> lower traversal cost (1.0)
        final edgeCost = (11 - adj.weight).toDouble();
        final alt = current.distance + edgeCost;
        if (alt < (dist[adj.neighborId] ?? double.infinity)) {
          dist[adj.neighborId] = alt;
          parent[adj.neighborId] = current.id;
          heap.push(_DijkstraNode(adj.neighborId, alt));
        }
      }

      final heapPreview = heap
          .toList()
          .take(5)
          .map((n) => '${_name(n.id)}:${n.distance.toStringAsFixed(0)}')
          .join(', ');

      steps.add(
        TraversalStep(
          stepIndex: stepCounter++,
          currentNodeId: current.id,
          frontierIds: heap.toList().map((e) => e.id).toSet().toList(),
          visitedIds: Set.from(visited),
          discoveredEdgeKeys: Set.from(discoveredEdges),
          directedEdges: List.from(directedEdges),
          activeEdgeKey: activeKey,
          activeFromId: prev,
          activeToId: current.id,
          description:
              'Extract min ${_name(current.id)} (affinity cost ${current.distance.toStringAsFixed(1)}).',
          structureSnapshot: 'MinHeap: [$heapPreview]',
        ),
      );
    }

    final hopDistances = _computeHopDistances(sourceId);
    final suggestions = _buildSuggestions(
      sourceId: sourceId,
      depthMap: hopDistances,
      parentMap: parent,
      dijkstraCosts: dist,
      prioritizeAdamicAdar: false,
    );

    final effectiveTarget = targetId ??
        (suggestions.isNotEmpty ? suggestions.first.user.id : null);
    final shortestPath = effectiveTarget != null
        ? _reconstructPath(parent, sourceId, effectiveTarget)
        : <String>[];
    final totalCost =
        effectiveTarget != null ? (dist[effectiveTarget] ?? 0.0) : 0.0;

    sw.stop();
    return TraversalResult(
      algorithm: TraversalAlgorithm.dijkstra,
      sourceUserId: sourceId,
      targetUserId: effectiveTarget,
      steps: steps,
      suggestions: suggestions,
      shortestPath: shortestPath,
      totalPathCost: totalCost,
      executionMicros: sw.elapsedMicroseconds,
      visitedOrder: visitedOrder,
    );
  }

  TraversalResult _runAdamicAdar(
    String sourceId,
    String? targetId,
    Stopwatch sw,
  ) {
    final bfsBase = _runBfs(sourceId, targetId, Stopwatch()..start());
    final hopDistances = _computeHopDistances(sourceId);
    final parentMap = _computeBfsParents(sourceId);
    final suggestions = _buildSuggestions(
      sourceId: sourceId,
      depthMap: hopDistances,
      parentMap: parentMap,
      prioritizeAdamicAdar: true,
    );

    final effectiveTarget = targetId ??
        (suggestions.isNotEmpty ? suggestions.first.user.id : null);
    final shortestPath = effectiveTarget != null
        ? _reconstructPath(parentMap, sourceId, effectiveTarget)
        : <String>[];

    sw.stop();
    return TraversalResult(
      algorithm: TraversalAlgorithm.adamicAdar,
      sourceUserId: sourceId,
      targetUserId: effectiveTarget,
      steps: bfsBase.steps,
      suggestions: suggestions,
      shortestPath: shortestPath,
      totalPathCost: shortestPath.length > 1 ? (shortestPath.length - 1).toDouble() : 0,
      executionMicros: sw.elapsedMicroseconds,
      visitedOrder: bfsBase.visitedOrder,
    );
  }

  Map<String, int> _computeHopDistances(String sourceId) {
    final dist = <String, int>{sourceId: 0};
    final q = ListQueue<String>()..add(sourceId);
    while (q.isNotEmpty) {
      final curr = q.removeFirst();
      for (final adj in adjacencyList[curr] ?? const <AdjacencyEntry>[]) {
        if (!dist.containsKey(adj.neighborId)) {
          dist[adj.neighborId] = dist[curr]! + 1;
          q.add(adj.neighborId);
        }
      }
    }
    return dist;
  }

  Map<String, String?> _computeBfsParents(String sourceId) {
    final parent = <String, String?>{sourceId: null};
    final q = ListQueue<String>()..add(sourceId);
    while (q.isNotEmpty) {
      final curr = q.removeFirst();
      for (final adj in adjacencyList[curr] ?? const <AdjacencyEntry>[]) {
        if (!parent.containsKey(adj.neighborId)) {
          parent[adj.neighborId] = curr;
          q.add(adj.neighborId);
        }
      }
    }
    return parent;
  }

  List<String> _reconstructPath(
    Map<String, String?> parent,
    String sourceId,
    String targetId,
  ) {
    if (!parent.containsKey(targetId)) return [];
    final path = <String>[];
    String? curr = targetId;
    final guard = <String>{};
    while (curr != null && guard.add(curr)) {
      path.add(curr);
      if (curr == sourceId) break;
      curr = parent[curr];
    }
    if (path.isEmpty || path.last != sourceId) return [];
    return path.reversed.toList();
  }

  List<FriendSuggestion> _buildSuggestions({
    required String sourceId,
    required Map<String, int> depthMap,
    required Map<String, String?> parentMap,
    Map<String, double>? dijkstraCosts,
    required bool prioritizeAdamicAdar,
  }) {
    final sourceNeighbors = neighborsOf(sourceId);
    final sourceUser = usersById[sourceId];
    final sourceInterests = sourceUser?.interests.toSet() ?? <String>{};
    final suggestions = <FriendSuggestion>[];

    for (final entry in usersById.entries) {
      final candidateId = entry.key;
      if (candidateId == sourceId || sourceNeighbors.contains(candidateId)) {
        continue;
      }
      final hop = depthMap[candidateId];
      if (hop == null) continue; // unreachable component

      final candidateNeighbors = neighborsOf(candidateId);
      final mutualIds = sourceNeighbors.intersection(candidateNeighbors);
      final unionCount = sourceNeighbors.union(candidateNeighbors).length;
      final jaccard = unionCount == 0 ? 0.0 : mutualIds.length / unionCount;

      var adamicAdar = 0.0;
      for (final mId in mutualIds) {
        final deg = degreeOf(mId);
        if (deg > 1) {
          adamicAdar += 1.0 / math.log(deg);
        }
      }

      final mutualUsers = mutualIds
          .map((id) => usersById[id])
          .whereType<GraphUser>()
          .toList();

      final sharedInterestBonus = sourceInterests
              .intersection(entry.value.interests.toSet())
              .length *
          0.15;

      final cost = dijkstraCosts?[candidateId];
      final weightedAffinity = cost != null && cost > 0
          ? (10.0 / cost)
          : (1.0 / hop) + sharedInterestBonus;

      final composite = prioritizeAdamicAdar
          ? (adamicAdar * 2.5) + (jaccard * 3.0) + sharedInterestBonus
          : (mutualUsers.length * 2.0) +
              (adamicAdar * 1.6) +
              (1.0 / hop) +
              sharedInterestBonus;

      suggestions.add(
        FriendSuggestion(
          user: entry.value,
          hopDistance: hop,
          mutualFriends: mutualUsers,
          jaccardScore: jaccard,
          adamicAdarScore: adamicAdar,
          weightedAffinity: weightedAffinity,
          shortestPathIds: _reconstructPath(parentMap, sourceId, candidateId),
          compositeScore: composite,
        ),
      );
    }

    suggestions.sort((a, b) {
      if (prioritizeAdamicAdar) {
        final aa = b.adamicAdarScore.compareTo(a.adamicAdarScore);
        if (aa != 0) return aa;
      }
      if (dijkstraCosts != null) {
        final ca = dijkstraCosts[a.user.id] ?? double.infinity;
        final cb = dijkstraCosts[b.user.id] ?? double.infinity;
        final cmp = ca.compareTo(cb);
        if (cmp != 0) return cmp;
      }
      final hopCmp = a.hopDistance.compareTo(b.hopDistance);
      if (hopCmp != 0) return hopCmp;
      return b.compositeScore.compareTo(a.compositeScore);
    });

    return suggestions;
  }

  String _name(String id) =>
      usersById[id]?.displayName.split(' ').first ?? id.substring(0, 4);

  String _names(Iterable<String> ids) =>
      ids.take(5).map(_name).join(', ') + (ids.length > 5 ? ', …' : '');
}
