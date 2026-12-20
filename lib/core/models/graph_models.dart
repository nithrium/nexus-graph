enum TraversalAlgorithm {
  bfs,
  dfs,
  dijkstra,
  adamicAdar,
}

extension TraversalAlgorithmMeta on TraversalAlgorithm {
  String get label {
    switch (this) {
      case TraversalAlgorithm.bfs:
        return 'BFS (Level-Order)';
      case TraversalAlgorithm.dfs:
        return 'DFS (Depth-First)';
      case TraversalAlgorithm.dijkstra:
        return "Dijkstra's Path";
      case TraversalAlgorithm.adamicAdar:
        return 'Adamic-Adar Rank';
    }
  }

  String get shortTag {
    switch (this) {
      case TraversalAlgorithm.bfs:
        return 'BFS';
      case TraversalAlgorithm.dfs:
        return 'DFS';
      case TraversalAlgorithm.dijkstra:
        return 'DIJKSTRA';
      case TraversalAlgorithm.adamicAdar:
        return 'ADAMIC_ADAR';
    }
  }

  String get complexity {
    switch (this) {
      case TraversalAlgorithm.bfs:
        return 'O(V + E)';
      case TraversalAlgorithm.dfs:
        return 'O(V + E)';
      case TraversalAlgorithm.dijkstra:
        return 'O((V + E) log V)';
      case TraversalAlgorithm.adamicAdar:
        return 'O(V · d²)';
    }
  }

  String get dataStructure {
    switch (this) {
      case TraversalAlgorithm.bfs:
        return 'FIFO Queue + Adjacency List';
      case TraversalAlgorithm.dfs:
        return 'LIFO Stack + Adjacency List';
      case TraversalAlgorithm.dijkstra:
        return 'Binary Min-Heap + Edge Weights';
      case TraversalAlgorithm.adamicAdar:
        return '2-Hop Neighbor Sets + Log Degree';
    }
  }

  String get iconAsset {
    switch (this) {
      case TraversalAlgorithm.bfs:
        return 'assets/icons/icon_bfs.png';
      case TraversalAlgorithm.dfs:
        return 'assets/icons/icon_dfs.png';
      case TraversalAlgorithm.dijkstra:
        return 'assets/icons/icon_dijkstra.png';
      case TraversalAlgorithm.adamicAdar:
        return 'assets/icons/icon_mutual.png';
    }
  }
}

class GraphUser {
  final String id;
  final String? ownerId;
  final String handle;
  final String displayName;
  final String roleTitle;
  final String community;
  final List<String> interests;
  final int avatarHue;
  double posX;
  double posY;

  GraphUser({
    required this.id,
    this.ownerId,
    required this.handle,
    required this.displayName,
    required this.roleTitle,
    required this.community,
    required this.interests,
    required this.avatarHue,
    required this.posX,
    required this.posY,
  });

  String get initials {
    final parts = displayName.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return displayName.isNotEmpty ? displayName[0].toUpperCase() : '?';
  }

  factory GraphUser.fromJson(Map<String, dynamic> json) {
    final rawInterests = json['interests'];
    return GraphUser(
      id: json['id'] as String,
      ownerId: json['owner_id'] as String?,
      handle: (json['handle'] ?? '') as String,
      displayName: (json['display_name'] ?? 'Unknown') as String,
      roleTitle: (json['role_title'] ?? 'Member') as String,
      community: (json['community'] ?? 'Core Network') as String,
      interests: rawInterests is List
          ? rawInterests.map((e) => e.toString()).toList()
          : const [],
      avatarHue: (json['avatar_hue'] as num?)?.toInt() ?? 190,
      posX: (json['pos_x'] as num?)?.toDouble() ?? 0.5,
      posY: (json['pos_y'] as num?)?.toDouble() ?? 0.5,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        if (ownerId != null) 'owner_id': ownerId,
        'handle': handle,
        'display_name': displayName,
        'role_title': roleTitle,
        'community': community,
        'interests': interests,
        'avatar_hue': avatarHue,
        'pos_x': posX,
        'pos_y': posY,
      };
}

class GraphEdge {
  final String id;
  final String userA;
  final String userB;
  final int weight;
  final String sharedContext;

  const GraphEdge({
    required this.id,
    required this.userA,
    required this.userB,
    required this.weight,
    this.sharedContext = 'Mutual Connection',
  });

  String get canonicalKey =>
      userA.compareTo(userB) <= 0 ? '$userA::$userB' : '$userB::$userA';

  static String edgeKey(String u, String v) =>
      u.compareTo(v) <= 0 ? '$u::$v' : '$v::$u';

  factory GraphEdge.fromJson(Map<String, dynamic> json) {
    return GraphEdge(
      id: json['id'] as String,
      userA: json['user_a'] as String,
      userB: json['user_b'] as String,
      weight: (json['weight'] as num?)?.toInt() ?? 5,
      sharedContext: (json['shared_context'] ?? 'Mutual Connection') as String,
    );
  }
}

class TraversalStep {
  final int stepIndex;
  final String currentNodeId;
  final List<String> frontierIds;
  final Set<String> visitedIds;
  final Set<String> discoveredEdgeKeys;
  final List<String> directedEdges;
  final String? activeEdgeKey;
  final String? activeFromId;
  final String? activeToId;
  final String description;
  final String structureSnapshot;

  const TraversalStep({
    required this.stepIndex,
    required this.currentNodeId,
    required this.frontierIds,
    required this.visitedIds,
    required this.discoveredEdgeKeys,
    this.directedEdges = const [],
    required this.activeEdgeKey,
    this.activeFromId,
    this.activeToId,
    required this.description,
    required this.structureSnapshot,
  });
}

class FriendSuggestion {
  final GraphUser user;
  final int hopDistance;
  final List<GraphUser> mutualFriends;
  final double jaccardScore;
  final double adamicAdarScore;
  final double weightedAffinity;
  final List<String> shortestPathIds;
  final double compositeScore;

  const FriendSuggestion({
    required this.user,
    required this.hopDistance,
    required this.mutualFriends,
    required this.jaccardScore,
    required this.adamicAdarScore,
    required this.weightedAffinity,
    required this.shortestPathIds,
    required this.compositeScore,
  });
}

class TraversalResult {
  final TraversalAlgorithm algorithm;
  final String sourceUserId;
  final String? targetUserId;
  final List<TraversalStep> steps;
  final List<FriendSuggestion> suggestions;
  final List<String> shortestPath;
  final double totalPathCost;
  final int executionMicros;
  final List<String> visitedOrder;

  const TraversalResult({
    required this.algorithm,
    required this.sourceUserId,
    this.targetUserId,
    required this.steps,
    required this.suggestions,
    required this.shortestPath,
    required this.totalPathCost,
    required this.executionMicros,
    required this.visitedOrder,
  });
}
