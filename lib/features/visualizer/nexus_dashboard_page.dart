import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/data/seed_graph_data.dart';
import '../../core/graph/graph_ds_engine.dart';
import '../../core/models/graph_models.dart';
import '../../core/services/graph_repository.dart';
import '../../core/theme/nexus_theme.dart';
import '../../shared/widgets/nexus_icon.dart';
import '../auth/auth_dialog.dart';
import 'widgets/ds_inspector_sheet.dart';
import 'widgets/graph_studio_dialogs.dart';
import 'widgets/how_friends_connect_dialog.dart';
import 'widgets/interactive_graph_canvas.dart';
import 'widgets/suggestions_panel.dart';

class NexusDashboardPage extends StatefulWidget {
  const NexusDashboardPage({super.key});

  @override
  State<NexusDashboardPage> createState() => _NexusDashboardPageState();
}

class _NexusDashboardPageState extends State<NexusDashboardPage> {
  final _repo = GraphRepository();

  List<GraphUser> _users = [];
  List<GraphEdge> _edges = [];
  late SocialGraphEngine _engine;

  bool _isLoading = true;
  bool _isLiveSupabase = false;
  String? _loadError;
  String _activePresetName = 'Live Cloud Network';

  TraversalAlgorithm _algorithm = TraversalAlgorithm.bfs;
  String _sourceUserId = '';
  String? _targetUserId;
  bool _pickingTargetMode = false;

  TraversalResult? _result;
  int _stepIndex = 0;
  bool _isPlaying = false;
  Timer? _playTimer;
  StreamSubscription<AuthState>? _authSub;

  Set<String> get _ownedNodeIds {
    if (!_isLiveSupabase) {
      return _users.map((u) => u.id).toSet();
    }
    final uid = _repo.currentAuthUser?.id;
    if (uid == null) return const {};
    return _users.where((u) => u.ownerId == uid).map((u) => u.id).toSet();
  }

  @override
  void initState() {
    super.initState();
    _authSub = _repo.authStateChanges.listen((_) {
      if (mounted) setState(() {});
    });
    _loadInitialGraph();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _playTimer?.cancel();
    super.dispose();
  }

  Future<bool> _ensureAuthenticated() async {
    if (!_isLiveSupabase || _repo.currentAuthUser != null) return true;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AuthDialog(repo: _repo),
    );
    if (mounted) setState(() {});
    return ok == true;
  }

  Future<void> _loadInitialGraph() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    final payload = await _repo.loadGraph();
    if (!mounted) return;
    setState(() {
      _users = payload.users.map((u) => GraphUser.fromJson(u.toJson())).toList();
      _edges = List.from(payload.edges);
      _isLiveSupabase = payload.isLiveSupabase;
      _loadError = payload.errorMessage;
      _activePresetName =
          payload.isLiveSupabase ? 'Live Cloud Network' : 'Local DS Sandbox';
      if (!_users.any((u) => u.id == _sourceUserId)) {
        _sourceUserId = _users.isNotEmpty ? _users.first.id : '';
      }
      _isLoading = false;
    });
    if (_users.isNotEmpty) {
      _rebuildAndRunTraversal(autoPlay: true);
    } else {
      _engine = SocialGraphEngine(const [], const []);
    }
  }

  void _loadPreset(GraphTopologyPreset preset) {
    _stopPlayback();
    setState(() {
      _activePresetName = preset.name;
      _users = preset.users.map((u) => GraphUser.fromJson(u.toJson())).toList();
      _edges = List.from(preset.edges);
      _sourceUserId = _users.first.id;
      _targetUserId = null;
    });
    _rebuildAndRunTraversal(autoPlay: true);
  }

  void _rebuildAndRunTraversal({bool autoPlay = false}) {
    if (_users.isEmpty || _sourceUserId.isEmpty) return;
    _stopPlayback();
    _engine = SocialGraphEngine(_users, _edges);
    final res = _engine.runTraversal(
      algorithm: _algorithm,
      sourceUserId: _sourceUserId,
      targetUserId: _targetUserId,
    );
    setState(() {
      _result = res;
      _stepIndex = autoPlay ? 0 : (res.steps.isNotEmpty ? res.steps.length - 1 : 0);
    });

    _repo.logTraversalRun(
      sourceUserId: _sourceUserId,
      targetUserId: _targetUserId,
      algorithm: _algorithm,
      visitedCount: res.visitedOrder.length,
      executionMs: res.executionMicros / 1000.0,
      topSuggestionId:
          res.suggestions.isNotEmpty ? res.suggestions.first.user.id : null,
    );

    if (autoPlay && res.steps.length > 1) {
      _startPlayback();
    }
  }

  void _startPlayback() {
    _playTimer?.cancel();
    setState(() => _isPlaying = true);
    _playTimer = Timer.periodic(const Duration(milliseconds: 520), (timer) {
      final total = _result?.steps.length ?? 0;
      if (_stepIndex + 1 >= total) {
        _stopPlayback();
      } else {
        setState(() => _stepIndex++);
      }
    });
  }

  void _stopPlayback() {
    _playTimer?.cancel();
    if (_isPlaying && mounted) {
      setState(() => _isPlaying = false);
    } else {
      _isPlaying = false;
    }
  }

  Future<void> _handleAddNode() async {
    if (!await _ensureAuthenticated()) return;
    if (!mounted) return;
    final data = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => const AddNodeDialog(),
    );
    if (data == null) return;

    final rnd = math.Random();
    try {
      final created = await _repo.createUser(
        displayName: data['name'] as String,
        handle: (data['name'] as String).toLowerCase(),
        roleTitle: data['role'] as String,
        community: data['community'] as String,
        interests: data['interests'] as List<String>,
        avatarHue: 140 + rnd.nextInt(200),
        posX: 0.25 + rnd.nextDouble() * 0.5,
        posY: 0.25 + rnd.nextDouble() * 0.5,
      );

      setState(() {
        _users.add(created);
        if (_sourceUserId.isEmpty) _sourceUserId = created.id;
      });
      _rebuildAndRunTraversal();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save user: $e')),
        );
      }
    }
  }

  Future<void> _handleDeleteEdge(String edgeId) async {
    try {
      await _repo.deleteEdge(edgeId);
      setState(() {
        _edges.removeWhere((e) => e.id == edgeId);
      });
      _rebuildAndRunTraversal();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to remove edge: $e')),
        );
      }
    }
  }

  Future<void> _handleEditEdge(GraphEdge edge) async {
    final nameA = _engine.usersById[edge.userA]?.displayName ?? 'User A';
    final nameB = _engine.usersById[edge.userB]?.displayName ?? 'User B';
    final data = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => EditEdgeDialog(
        edge: edge,
        userAName: nameA,
        userBName: nameB,
      ),
    );
    if (data == null) return;
    try {
      final updated = await _repo.updateEdge(
        existing: edge,
        weight: data['weight'] as int,
        sharedContext: data['context'] as String,
      );
      setState(() {
        final idx = _edges.indexWhere((e) => e.id == edge.id);
        if (idx != -1) {
          _edges[idx] = updated;
        }
      });
      _rebuildAndRunTraversal();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update edge: $e')),
        );
      }
    }
  }

  Future<void> _handleClaimSourceNode() async {
    if (!await _ensureAuthenticated()) return;
    final user = _engine.usersById[_sourceUserId];
    if (user == null || !mounted) return;
    try {
      final claimed = await _repo.claimUser(user);
      setState(() {
        final idx = _users.indexWhere((u) => u.id == user.id);
        if (idx != -1) _users[idx] = claimed;
      });
      _rebuildAndRunTraversal();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('You now own ${claimed.displayName}!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not claim node: $e')),
        );
      }
    }
  }

  Future<void> _handleEditOrDeleteSourceNode() async {
    if (!await _ensureAuthenticated()) return;
    final user = _engine.usersById[_sourceUserId];
    if (user == null || !mounted) return;
    if (!_ownedNodeIds.contains(user.id)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You can only edit or delete your own node.')),
      );
      return;
    }
    final data = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => EditNodeDialog(user: user),
    );
    if (data == null) return;

    try {
      if (data['action'] == 'delete') {
        await _repo.deleteUser(user.id);
        setState(() {
          _users.removeWhere((u) => u.id == user.id);
          _edges.removeWhere((e) => e.userA == user.id || e.userB == user.id);
          if (_targetUserId == user.id) _targetUserId = null;
          _sourceUserId = _users.isNotEmpty ? _users.first.id : '';
        });
        if (_users.isNotEmpty) {
          _rebuildAndRunTraversal();
        } else {
          setState(() {
            _engine = SocialGraphEngine(const [], const []);
            _result = null;
          });
        }
      } else if (data['action'] == 'update') {
        final updated = await _repo.updateUser(
          existing: user,
          displayName: data['name'] as String,
          roleTitle: data['role'] as String,
          community: data['community'] as String,
          interests: data['interests'] as List<String>,
        );
        setState(() {
          final idx = _users.indexWhere((u) => u.id == user.id);
          if (idx != -1) _users[idx] = updated;
        });
        _rebuildAndRunTraversal();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update node: $e')),
        );
      }
    }
  }

  Future<void> _handleAddEdge({String? presetTargetId}) async {
    if (!await _ensureAuthenticated()) return;
    if (!mounted) return;
    if (_users.length < 2) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: NexusColors.cardElevated,
            content: const Text(
              'Add at least 2 users first (click "+ Add Node" to add a friend) before connecting an edge.',
              style: TextStyle(color: NexusColors.textPrimary),
            ),
            action: SnackBarAction(
              label: '+ Add Node',
              textColor: NexusColors.cyan,
              onPressed: _handleAddNode,
            ),
          ),
        );
      }
      return;
    }
    String? userA;
    String? userB;
    int weight = 8;
    String contextLabel = 'Direct Connection';

    if (presetTargetId != null) {
      userA = _sourceUserId;
      userB = presetTargetId;
    } else {
      final data = await showDialog<Map<String, dynamic>>(
        context: context,
        builder: (_) => AddEdgeDialog(users: _users, initialSourceId: _sourceUserId),
      );
      if (data == null) return;
      userA = data['userA'] as String;
      userB = data['userB'] as String;
      weight = data['weight'] as int;
      contextLabel = data['context'] as String;
    }

    final newKey = GraphEdge.edgeKey(userA, userB);
    if (_edges.any((e) => e.canonicalKey == newKey)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Friendship edge already exists between these users.')),
        );
      }
      return;
    }

    try {
      final created = await _repo.createEdge(
        user1: userA,
        user2: userB,
        weight: weight,
        sharedContext: contextLabel,
      );
      setState(() {
        _edges.add(created);
      });
      _rebuildAndRunTraversal(autoPlay: true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save friendship: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: NexusColors.cyan),
        ),
      );
    }

    final currentStep = (_result != null && _result!.steps.isNotEmpty)
        ? _result!.steps[_stepIndex.clamp(0, _result!.steps.length - 1)]
        : null;
    final topSuggestionIds =
        _result?.suggestions.take(3).map((s) => s.user.id).toSet() ?? <String>{};
    final sourceUser = _engine.usersById[_sourceUserId];
    final isWide = MediaQuery.sizeOf(context).width >= 1120;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(-0.6, -0.8),
            radius: 1.4,
            colors: [
              Color(0xFF0E1B36),
              NexusColors.obsidian,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(),
                if (_loadError != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: NexusColors.rose.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: NexusColors.rose.withValues(alpha: 0.45)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline, color: NexusColors.rose, size: 18),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _loadError!,
                            style: const TextStyle(color: NexusColors.textPrimary, fontSize: 12.5),
                          ),
                        ),
                        TextButton(
                          onPressed: _loadInitialGraph,
                          child: const Text('Retry', style: TextStyle(color: NexusColors.cyan)),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                _buildTelemetryStrip(),
                const SizedBox(height: 12),
                Expanded(
                  child: isWide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              flex: 7,
                              child: _buildVisualizerColumn(currentStep, topSuggestionIds),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              flex: 4,
                              child: SuggestionsPanel(
                                sourceUser: sourceUser,
                                result: _result,
                                edges: _edges,
                                usersById: _engine.usersById,
                                ownedNodeIds: _ownedNodeIds,
                                onConnectFriend: (id) => _handleAddEdge(presetTargetId: id),
                                onEditEdge: _handleEditEdge,
                                onDisconnectEdge: _handleDeleteEdge,
                                onInspectPathTarget: (id) {
                                  setState(() {
                                    _targetUserId = id;
                                    _pickingTargetMode = false;
                                  });
                                  _rebuildAndRunTraversal(autoPlay: true);
                                },
                              ),
                            ),
                          ],
                        )
                      : DefaultTabController(
                          length: 2,
                          child: Column(
                            children: [
                              const TabBar(
                                indicatorColor: NexusColors.cyan,
                                labelColor: NexusColors.cyan,
                                unselectedLabelColor: NexusColors.textSecondary,
                                tabs: [
                                  Tab(text: 'Graph Traversal'),
                                  Tab(text: 'Connections'),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Expanded(
                                child: TabBarView(
                                  children: [
                                    _buildVisualizerColumn(currentStep, topSuggestionIds),
                                    SuggestionsPanel(
                                      sourceUser: sourceUser,
                                      result: _result,
                                      edges: _edges,
                                      usersById: _engine.usersById,
                                      ownedNodeIds: _ownedNodeIds,
                                      onConnectFriend: (id) =>
                                          _handleAddEdge(presetTargetId: id),
                                      onEditEdge: _handleEditEdge,
                                      onDisconnectEdge: _handleDeleteEdge,
                                      onInspectPathTarget: (id) {
                                        setState(() {
                                          _targetUserId = id;
                                          _pickingTargetMode = false;
                                        });
                                        _rebuildAndRunTraversal(autoPlay: true);
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: NexusColors.surfaceDark.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: NexusColors.borderSubtle),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 10,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const NexusIcon(
                assetPath: 'assets/images/nexus_logo.png',
                size: 44,
                glowColor: NexusColors.cyan,
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('NEXUS GRAPH', style: NexusTheme.display(18)),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: (_isLiveSupabase
                                  ? NexusColors.emerald
                                  : NexusColors.cyan)
                              .withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: (_isLiveSupabase
                                    ? NexusColors.emerald
                                    : NexusColors.cyan)
                                .withValues(alpha: 0.45),
                          ),
                        ),
                        child: Text(
                          _isLiveSupabase ? 'LIVE NETWORK' : 'LOCAL DS SANDBOX',
                          style: NexusTheme.mono(
                            10,
                            color: _isLiveSupabase
                                ? NexusColors.emerald
                                : NexusColors.cyan,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Text(
                    'Social Network Friend Suggestion & Graph Traversal Engine',
                    style: TextStyle(color: NexusColors.textSecondary, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (!_isLiveSupabase)
                PopupMenuButton<String>(
                  color: NexusColors.cardDark,
                  onSelected: (val) {
                    if (val == 'default') {
                      _loadPreset(SeedGraphData.defaultNetwork());
                    } else {
                      _loadPreset(SeedGraphData.campusBridgeNetwork());
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: 'default',
                      child: Text('Tech & Research Network (18 Nodes)'),
                    ),
                    PopupMenuItem(
                      value: 'campus',
                      child: Text('Campus Bridge Graph (8 Nodes)'),
                    ),
                  ],
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                    decoration: BoxDecoration(
                      color: NexusColors.cardDark,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: NexusColors.borderSubtle),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.hub_outlined, size: 15, color: NexusColors.cyan),
                        const SizedBox(width: 6),
                        Text(
                          _activePresetName,
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.expand_more, size: 16, color: NexusColors.textSecondary),
                      ],
                    ),
                  ),
                ),
              _actionButton(
                label: 'Sync DB',
                color: NexusColors.sky,
                onTap: _loadInitialGraph,
              ),
              _actionButton(
                label: 'How It Connects',
                color: NexusColors.amber,
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (_) => const HowFriendsConnectDialog(),
                  );
                },
              ),
              _actionButton(
                label: '+ Add Node',
                color: NexusColors.cyan,
                onTap: _handleAddNode,
              ),
              _actionButton(
                label: '+ Connect Edge',
                color: NexusColors.emerald,
                onTap: () => _handleAddEdge(),
              ),
              _actionButton(
                label: 'DS & SQL',
                color: NexusColors.violet,
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (_) => DsInspectorSheet(engine: _engine, users: _users),
                  );
                },
              ),
              if (_isLiveSupabase)
                _actionButton(
                  label: _repo.currentAuthUser == null ? 'Sign In' : 'Sign Out',
                  color: _repo.currentAuthUser == null ? NexusColors.cyan : NexusColors.rose,
                  onTap: () async {
                    if (_repo.currentAuthUser == null) {
                      await showDialog<bool>(
                        context: context,
                        builder: (_) => AuthDialog(repo: _repo),
                      );
                    } else {
                      await _repo.signOut();
                    }
                    if (mounted) setState(() {});
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _actionButton({
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withValues(alpha: 0.14),
        foregroundColor: color,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: color.withValues(alpha: 0.45)),
        ),
      ),
      child: Text(label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
    );
  }

  Widget _buildTelemetryStrip() {
    final components = _engine.countConnectedComponents();
    final execUs = _result?.executionMicros ?? 0;
    final avgDeg = _engine.averageDegree.toStringAsFixed(1);

    return LayoutBuilder(
      builder: (context, constraints) {
        final cards = [
          _metricCard(
            icon: 'assets/icons/icon_mutual.png',
            title: 'Vertices |V|',
            value: '${_engine.vertexCount}',
            subtitle: 'Avg degree $avgDeg',
            color: NexusColors.cyan,
          ),
          _metricCard(
            icon: 'assets/icons/icon_dijkstra.png',
            title: 'Edges |E|',
            value: '${_engine.edgeCount}',
            subtitle: 'Density ${(_engine.graphDensity * 100).toStringAsFixed(1)}%',
            color: NexusColors.emerald,
          ),
          _metricCard(
            icon: 'assets/icons/icon_database.png',
            title: 'Components',
            value: '$components',
            subtitle: _algorithm.complexity,
            color: NexusColors.violet,
          ),
          _metricCard(
            icon: 'assets/icons/icon_analytics.png',
            title: 'Traversal Time',
            value: '$execUs µs',
            subtitle: '${_result?.steps.length ?? 0} discrete steps',
            color: NexusColors.amber,
          ),
        ];

        if (constraints.maxWidth < 760) {
          return Wrap(
            spacing: 10,
            runSpacing: 10,
            children: cards
                .map((c) => SizedBox(width: (constraints.maxWidth - 10) / 2, child: c))
                .toList(),
          );
        }

        return Row(
          children: [
            for (var i = 0; i < cards.length; i++) ...[
              Expanded(child: cards[i]),
              if (i < cards.length - 1) const SizedBox(width: 10),
            ],
          ],
        );
      },
    );
  }

  Widget _metricCard({
    required String icon,
    required String title,
    required String value,
    required String subtitle,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: NexusColors.surfaceDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: NexusColors.borderSubtle),
      ),
      child: Row(
        children: [
          NexusIcon(assetPath: icon, size: 38, glowColor: color, borderRadius: 10),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: NexusColors.textSecondary, fontSize: 11.5),
                ),
                Text(value, style: NexusTheme.display(18, color: NexusColors.textPrimary)),
                Text(
                  subtitle,
                  overflow: TextOverflow.ellipsis,
                  style: NexusTheme.mono(10.5, color: color),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVisualizerColumn(
    TraversalStep? currentStep,
    Set<String> topSuggestionIds,
  ) {
    return Column(
      children: [
        // Algorithm Selector + Source/Target Controls
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: NexusColors.surfaceDark,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: NexusColors.borderSubtle),
          ),
          child: Column(
            children: [
              LayoutBuilder(
                builder: (context, algoConstraints) {
                  final useRow = algoConstraints.maxWidth >= 680;
                  final algoCards = TraversalAlgorithm.values.map((algo) {
                    final selected = _algorithm == algo;
                    final card = InkWell(
                      onTap: () {
                        setState(() => _algorithm = algo);
                        _rebuildAndRunTraversal(autoPlay: true);
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: selected
                              ? NexusColors.cyan.withValues(alpha: 0.14)
                              : NexusColors.cardDark,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected ? NexusColors.cyan : NexusColors.borderSubtle,
                            width: selected ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            NexusIcon(
                              assetPath: algo.iconAsset,
                              size: 30,
                              glowColor: selected ? NexusColors.cyan : NexusColors.violet,
                              borderRadius: 9,
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    algo.label,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: selected
                                          ? NexusColors.textPrimary
                                          : NexusColors.textSecondary,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                    ),
                                  ),
                                  Text(
                                    algo.complexity,
                                    overflow: TextOverflow.ellipsis,
                                    style: NexusTheme.mono(
                                      10,
                                      color: selected
                                          ? NexusColors.cyan
                                          : NexusColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                    return useRow
                        ? Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: algo == TraversalAlgorithm.values.last ? 0 : 8,
                              ),
                              child: card,
                            ),
                          )
                        : SizedBox(width: 195, child: Padding(padding: const EdgeInsets.only(right: 8), child: card));
                  }).toList();

                  if (useRow) {
                    return Row(children: algoCards);
                  }
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(children: algoCards),
                  );
                },
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _users.any((u) => u.id == _sourceUserId)
                          ? _sourceUserId
                          : null,
                      dropdownColor: NexusColors.cardDark,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: 'Source User',
                        isDense: true,
                        filled: true,
                        fillColor: NexusColors.cardDark,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: NexusColors.borderSubtle),
                        ),
                      ),
                      items: _users
                          .map((u) => DropdownMenuItem(
                                value: u.id,
                                child: Text(
                                  '${u.displayName} (${u.community})',
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _sourceUserId = val);
                          _rebuildAndRunTraversal(autoPlay: true);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Builder(
                    builder: (context) {
                      final selectedUser = _engine.usersById[_sourceUserId];
                      final isOwned = _ownedNodeIds.contains(_sourceUserId);
                      final isUnclaimed = _isLiveSupabase &&
                          selectedUser != null &&
                          selectedUser.ownerId == null;

                      if (isOwned) {
                        return ElevatedButton.icon(
                          onPressed: _handleEditOrDeleteSourceNode,
                          icon: const Icon(Icons.edit_outlined, size: 15),
                          label: const Text(
                            'Edit Node',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: NexusColors.cardDark,
                            foregroundColor: NexusColors.amber,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(color: NexusColors.amber.withValues(alpha: 0.45)),
                            ),
                          ),
                        );
                      }

                      if (isUnclaimed) {
                        return ElevatedButton.icon(
                          onPressed: _handleClaimSourceNode,
                          icon: const Icon(Icons.verified_user_outlined, size: 15),
                          label: const Text(
                            'Claim Node',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: NexusColors.cardDark,
                            foregroundColor: NexusColors.emerald,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(color: NexusColors.emerald.withValues(alpha: 0.45)),
                            ),
                          ),
                        );
                      }

                      return ElevatedButton.icon(
                        onPressed: null,
                        icon: const Icon(Icons.lock_outline, size: 15),
                        label: const Text(
                          'Owner Only',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: NexusColors.cardDark,
                          disabledBackgroundColor: NexusColors.cardDark.withValues(alpha: 0.5),
                          disabledForegroundColor: NexusColors.textMuted,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: NexusColors.borderSubtle),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() => _pickingTargetMode = !_pickingTargetMode);
                    },
                    icon: Icon(
                      _pickingTargetMode ? Icons.gps_fixed : Icons.route_outlined,
                      size: 16,
                    ),
                    label: Text(
                      _pickingTargetMode
                          ? 'Click Node...'
                          : (_targetUserId != null
                              ? 'Target: ${_engine.usersById[_targetUserId]?.displayName.split(' ').first ?? ''}'
                              : 'Pick Target'),
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _pickingTargetMode
                          ? NexusColors.emerald.withValues(alpha: 0.22)
                          : NexusColors.cardDark,
                      foregroundColor: _pickingTargetMode
                          ? NexusColors.emerald
                          : NexusColors.textPrimary,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: _pickingTargetMode
                              ? NexusColors.emerald
                              : NexusColors.borderSubtle,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        // Interactive Graph Canvas
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: NexusColors.obsidian,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: NexusColors.borderSubtle),
            ),
            clipBehavior: Clip.antiAlias,
            child: InteractiveGraphCanvas(
              users: _users,
              edges: _edges,
              sourceUserId: _sourceUserId,
              targetUserId: _targetUserId,
              currentStep: currentStep,
              shortestPath: _result?.shortestPath ?? const [],
              topSuggestionIds: topSuggestionIds,
              pickingTargetMode: _pickingTargetMode,
              onNodeSelected: (nodeId) {
                if (_pickingTargetMode) {
                  if (nodeId == _sourceUserId) return;
                  setState(() {
                    _targetUserId = nodeId;
                    _pickingTargetMode = false;
                  });
                } else {
                  setState(() {
                    _sourceUserId = nodeId;
                    if (_targetUserId == nodeId) _targetUserId = null;
                  });
                }
                _rebuildAndRunTraversal(autoPlay: true);
              },
              onNodeMoved: (nodeId, nx, ny) {
                setState(() {
                  final idx = _users.indexWhere((u) => u.id == nodeId);
                  if (idx != -1) {
                    _users[idx].posX = nx;
                    _users[idx].posY = ny;
                  }
                });
              },
            ),
          ),
        ),
        const SizedBox(height: 10),
        // Playback & Data Structure State HUD
        _buildPlaybackHud(currentStep),
      ],
    );
  }

  Widget _buildPlaybackHud(TraversalStep? currentStep) {
    final totalSteps = _result?.steps.length ?? 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: NexusColors.surfaceDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: NexusColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () {
                  if (_isPlaying) {
                    _stopPlayback();
                  } else {
                    if (_stepIndex + 1 >= totalSteps) {
                      setState(() => _stepIndex = 0);
                    }
                    _startPlayback();
                  }
                },
                icon: Icon(
                  _isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
                  color: NexusColors.cyan,
                  size: 30,
                ),
                tooltip: _isPlaying ? 'Pause Traversal' : 'Animate Traversal',
              ),
              IconButton(
                onPressed: _stepIndex > 0
                    ? () {
                        _stopPlayback();
                        setState(() => _stepIndex--);
                      }
                    : null,
                icon: const Icon(Icons.skip_previous_rounded, color: NexusColors.textPrimary),
              ),
              IconButton(
                onPressed: _stepIndex + 1 < totalSteps
                    ? () {
                        _stopPlayback();
                        setState(() => _stepIndex++);
                      }
                    : null,
                icon: const Icon(Icons.skip_next_rounded, color: NexusColors.textPrimary),
              ),
              IconButton(
                onPressed: () {
                  _stopPlayback();
                  setState(() => _stepIndex = 0);
                },
                icon: const Icon(Icons.replay_rounded, size: 20, color: NexusColors.textSecondary),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      currentStep?.description ?? 'Ready to traverse.',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: NexusColors.textPrimary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      currentStep?.structureSnapshot ?? '',
                      overflow: TextOverflow.ellipsis,
                      style: NexusTheme.mono(11, color: NexusColors.violet),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Step ${totalSteps == 0 ? 0 : _stepIndex + 1}/$totalSteps',
                style: NexusTheme.mono(11.5, color: NexusColors.textSecondary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
