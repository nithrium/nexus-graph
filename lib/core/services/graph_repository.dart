import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../config/app_config.dart';
import '../data/seed_graph_data.dart';
import '../models/graph_models.dart';

class GraphLoadPayload {
  final List<GraphUser> users;
  final List<GraphEdge> edges;
  final bool isLiveSupabase;
  final String? errorMessage;

  const GraphLoadPayload({
    required this.users,
    required this.edges,
    required this.isLiveSupabase,
    this.errorMessage,
  });
}

class GraphRepository {
  static const _uuid = Uuid();

  SupabaseClient? get _client =>
      AppConfig.isSupabaseConfigured ? Supabase.instance.client : null;

  User? get currentAuthUser => _client?.auth.currentUser;

  Stream<AuthState> get authStateChanges =>
      _client?.auth.onAuthStateChange ?? const Stream.empty();

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final client = _client;
    if (client == null) return;
    await client.auth.signInWithPassword(email: email, password: password);
  }

  Future<bool> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    final client = _client;
    if (client == null) return true;
    final res = await client.auth.signUp(email: email, password: password);
    return res.session != null;
  }

  Future<void> signOut() async {
    final client = _client;
    if (client == null) return;
    await client.auth.signOut();
  }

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

      return GraphLoadPayload(
        users: users,
        edges: edges,
        isLiveSupabase: true,
      );
    } catch (e) {
      // Never show fake data when Supabase is configured; surface the real error.
      return GraphLoadPayload(
        users: const [],
        edges: const [],
        isLiveSupabase: true,
        errorMessage: 'Failed to load live database: $e',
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
    final cleanHandle =
        '${handle.toLowerCase().replaceAll(RegExp(r'[^a-z0-9_]'), '_')}_${_uuid.v4().substring(0, 4)}';
    final user = GraphUser(
      id: _uuid.v4(),
      ownerId: _client?.auth.currentUser?.id,
      handle: cleanHandle,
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
      final inserted = await client
          .from('graph_users')
          .insert(user.toJson())
          .select()
          .single();
      return GraphUser.fromJson(Map<String, dynamic>.from(inserted));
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
      final inserted = await client.from('friendships').insert({
        'id': edge.id,
        'user_a': edge.userA,
        'user_b': edge.userB,
        'weight': edge.weight,
        'shared_context': edge.sharedContext,
      }).select().single();
      return GraphEdge.fromJson(Map<String, dynamic>.from(inserted));
    }
    return edge;
  }

  Future<void> deleteEdge(String edgeId) async {
    final client = _client;
    if (client != null) {
      await client.from('friendships').delete().eq('id', edgeId);
    }
  }

  Future<GraphEdge> updateEdge({
    required GraphEdge existing,
    required int weight,
    required String sharedContext,
  }) async {
    await deleteEdge(existing.id);
    return createEdge(
      user1: existing.userA,
      user2: existing.userB,
      weight: weight,
      sharedContext: sharedContext,
    );
  }

  Future<GraphUser> updateUser({
    required GraphUser existing,
    required String displayName,
    required String roleTitle,
    required String community,
    required List<String> interests,
  }) async {
    final updated = GraphUser(
      id: existing.id,
      ownerId: existing.ownerId,
      handle: existing.handle,
      displayName: displayName,
      roleTitle: roleTitle,
      community: community,
      interests: interests,
      avatarHue: existing.avatarHue,
      posX: existing.posX,
      posY: existing.posY,
    );

    final client = _client;
    if (client != null) {
      final row = await client
          .from('graph_users')
          .update({
            'display_name': displayName,
            'role_title': roleTitle,
            'community': community,
            'interests': interests,
          })
          .eq('id', existing.id)
          .select()
          .single();
      return GraphUser.fromJson(Map<String, dynamic>.from(row));
    }
    return updated;
  }

  Future<void> deleteUser(String userId) async {
    final client = _client;
    if (client != null) {
      await client.from('graph_users').delete().eq('id', userId);
    }
  }

  Future<GraphUser> claimUser(GraphUser existing) async {
    final uid = _client?.auth.currentUser?.id;
    final updated = GraphUser(
      id: existing.id,
      ownerId: uid,
      handle: existing.handle,
      displayName: existing.displayName,
      roleTitle: existing.roleTitle,
      community: existing.community,
      interests: existing.interests,
      avatarHue: existing.avatarHue,
      posX: existing.posX,
      posY: existing.posY,
    );

    final client = _client;
    if (client != null && uid != null) {
      final row = await client
          .from('graph_users')
          .update({'owner_id': uid})
          .eq('id', existing.id)
          .select()
          .single();
      return GraphUser.fromJson(Map<String, dynamic>.from(row));
    }
    return updated;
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
