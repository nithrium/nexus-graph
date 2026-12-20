import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../config/app_config.dart';
import '../data/seed_graph_data.dart';
import '../models/graph_models.dart';

class GraphLoadPayload {
  final List<GraphUser> users;
  final List<GraphEdge> edges;
  final bool isLiveSupabase;

  const GraphLoadPayload({
    required this.users,
    required this.edges,
    required this.isLiveSupabase,
  });
}

class GraphRepository {
  static const _uuid = Uuid();

  SupabaseClient? get _client =>
      AppConfig.isSupabaseConfigured ? Supabase.instance.client : null;

  Future<GraphLoadPayload> loadGraph() async {
    final client = _client;
    if (client == null) {
      final preset = SeedGraphData.defaultNetwork();
      return GraphLoadPayload(
        users: preset.users,
        edges: preset.edges,
        isLiveSupabase: false,
      );
    }

    try {
      final usersRaw = await client
          .from('graph_users')
          .select()
          .order('created_at', ascending: true);
      final edgesRaw = await client
          .from('friendships')
          .select()
          .order('created_at', ascending: true);

      final users = (usersRaw as List)
          .map((e) => GraphUser.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      final edges = (edgesRaw as List)
          .map((e) => GraphEdge.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      if (users.isEmpty) {
        final preset = SeedGraphData.defaultNetwork();
        return GraphLoadPayload(
          users: preset.users,
          edges: preset.edges,
          isLiveSupabase: true,
        );
      }

      return GraphLoadPayload(
        users: users,
        edges: edges,
        isLiveSupabase: true,
      );
    } catch (_) {
      final preset = SeedGraphData.defaultNetwork();
      return GraphLoadPayload(
        users: preset.users,
        edges: preset.edges,
        isLiveSupabase: false,
      );
    }
  }

  Future<GraphUser> createUser({
    required String displayName,
    required String handle,
    required String roleTitle,
    required String community,
    required List<String> interests,
    required int avatarHue,
    required double posX,
    required double posY,
  }) async {
    final user = GraphUser(
      id: _uuid.v4(),
      handle: handle.toLowerCase().replaceAll(RegExp(r'[^a-z0-9_]'), '_'),
      displayName: displayName,
      roleTitle: roleTitle,
      community: community,
      interests: interests,
      avatarHue: avatarHue,
      posX: posX,
      posY: posY,
    );

    final client = _client;
    if (client != null) {
      try {
        final inserted = await client
            .from('graph_users')
            .insert(user.toJson())
            .select()
            .single();
        return GraphUser.fromJson(Map<String, dynamic>.from(inserted));
      } catch (_) {
        // Fallback to local node if Supabase insert fails
      }
    }
    return user;
  }

  Future<GraphEdge> createEdge({
    required String user1,
    required String user2,
    required int weight,
    required String sharedContext,
  }) async {
    final orderedA = user1.compareTo(user2) <= 0 ? user1 : user2;
    final orderedB = user1.compareTo(user2) <= 0 ? user2 : user1;

    final edge = GraphEdge(
      id: _uuid.v4(),
      userA: orderedA,
      userB: orderedB,
      weight: weight.clamp(1, 10),
      sharedContext: sharedContext,
    );

    final client = _client;
    if (client != null) {
      try {
        final inserted = await client.from('friendships').insert({
          'id': edge.id,
          'user_a': edge.userA,
          'user_b': edge.userB,
          'weight': edge.weight,
          'shared_context': edge.sharedContext,
        }).select().single();
        return GraphEdge.fromJson(Map<String, dynamic>.from(inserted));
      } catch (_) {
        // Fallback to local edge
      }
    }
    return edge;
  }

  Future<void> deleteEdge(String edgeId) async {
    final client = _client;
    if (client != null) {
      try {
        await client.from('friendships').delete().eq('id', edgeId);
      } catch (_) {}
    }
  }

  Future<void> logTraversalRun({
    required String sourceUserId,
    String? targetUserId,
    required TraversalAlgorithm algorithm,
    required int visitedCount,
    required double executionMs,
    String? topSuggestionId,
  }) async {
    final client = _client;
    if (client == null) return;
    try {
      await client.from('traversal_runs').insert({
        'source_user_id': sourceUserId,
        'target_user_id': targetUserId,
        'algorithm': algorithm.shortTag,
        'visited_count': visitedCount,
        'execution_ms': executionMs,
        'top_suggestion_id': topSuggestionId,
      });
    } catch (_) {}
  }
}
