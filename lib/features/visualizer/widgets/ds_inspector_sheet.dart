import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/graph/graph_ds_engine.dart';
import '../../../core/models/graph_models.dart';
import '../../../core/theme/nexus_theme.dart';
import '../../../shared/widgets/nexus_icon.dart';

class DsInspectorSheet extends StatelessWidget {
  final SocialGraphEngine engine;
  final List<GraphUser> users;

  const DsInspectorSheet({
    super.key,
    required this.engine,
    required this.users,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: NexusColors.surfaceDark,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: NexusColors.borderSubtle),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 920, maxHeight: 680),
        child: DefaultTabController(
          length: 3,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 18, 16, 12),
                child: Row(
                  children: [
                    const NexusIcon(
                      assetPath: 'assets/icons/icon_database.png',
                      size: 40,
                      glowColor: NexusColors.emerald,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Data Structures & PostgreSQL Inspector',
                            style: NexusTheme.display(18),
                          ),
                          const Text(
                            'Live Adjacency List, Adjacency Matrix, and Supabase Recursive CTE SQL',
                            style: TextStyle(color: NexusColors.textSecondary, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close, color: NexusColors.textSecondary),
                    ),
                  ],
                ),
              ),
              const TabBar(
                indicatorColor: NexusColors.cyan,
                labelColor: NexusColors.cyan,
                unselectedLabelColor: NexusColors.textSecondary,
                tabs: [
                  Tab(text: 'Adjacency List'),
                  Tab(text: 'Adjacency Matrix'),
                  Tab(text: 'Complexity & SQL'),
                ],
              ),
              const Divider(height: 1),
              Expanded(
                child: TabBarView(
                  children: [
                    _AdjacencyListTab(engine: engine, users: users),
                    _AdjacencyMatrixTab(engine: engine, users: users),
                    const _SqlAndComplexityTab(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdjacencyListTab extends StatelessWidget {
  final SocialGraphEngine engine;
  final List<GraphUser> users;

  const _AdjacencyListTab({required this.engine, required this.users});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(18),
      itemCount: users.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final u = users[index];
        final entries = engine.adjacencyList[u.id] ?? const <AdjacencyEntry>[];
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: NexusColors.cardDark,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: NexusColors.borderSubtle),
          ),
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: NexusColors.cyan.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${u.displayName} (deg=${entries.length})',
                  style: NexusTheme.mono(12, weight: FontWeight.w700, color: NexusColors.cyan),
                ),
              ),
              const Text('→', style: TextStyle(color: NexusColors.textMuted)),
              ...entries.map((e) {
                final nbr = engine.usersById[e.neighborId];
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: NexusColors.obsidian,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: NexusColors.borderSubtle),
                  ),
                  child: Text(
                    '${nbr?.displayName.split(' ').first ?? e.neighborId} (w=${e.weight})',
                    style: NexusTheme.mono(11.5, color: NexusColors.textPrimary),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}

class _AdjacencyMatrixTab extends StatelessWidget {
  final SocialGraphEngine engine;
  final List<GraphUser> users;

  const _AdjacencyMatrixTab({required this.engine, required this.users});

  @override
  Widget build(BuildContext context) {
    final matrix = engine.buildAdjacencyMatrix(users);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const SizedBox(width: 96),
                ...users.map(
                  (u) => SizedBox(
                    width: 34,
                    child: Center(
                      child: Text(
                        u.initials,
                        style: NexusTheme.mono(10.5, color: NexusColors.cyan),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ...List.generate(users.length, (i) {
              return Row(
                children: [
                  SizedBox(
                    width: 96,
                    child: Text(
                      users[i].displayName.split(' ').first,
                      overflow: TextOverflow.ellipsis,
                      style: NexusTheme.mono(11, color: NexusColors.textSecondary),
                    ),
                  ),
                  ...List.generate(users.length, (j) {
                    final w = matrix[i][j];
                    return Container(
                      width: 32,
                      height: 28,
                      margin: const EdgeInsets.all(1),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: w > 0
                            ? NexusColors.emerald.withValues(alpha: 0.14 + (w / 14))
                            : NexusColors.obsidian,
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(
                          color: w > 0
                              ? NexusColors.emerald.withValues(alpha: 0.4)
                              : NexusColors.borderSubtle.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Text(
                        '$w',
                        style: NexusTheme.mono(
                          10.5,
                          color: w > 0 ? NexusColors.textPrimary : NexusColors.textMuted,
                        ),
                      ),
                    );
                  }),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _SqlAndComplexityTab extends StatelessWidget {
  const _SqlAndComplexityTab();

  static const _sqlSnippet = '''-- Recursive CTE BFS Friend Suggestion RPC in supabase_schema.sql
with recursive undirected_edges as (
  select user_a as src, user_b as dst from public.friendships
  union all
  select user_b as src, user_a as dst from public.friendships
),
bfs_traversal as (
  select p_source_id as node_id, 0 as depth, array[p_source_id] as path
  union all
  select e.dst, b.depth + 1, b.path || e.dst
  from bfs_traversal b
  join undirected_edges e on e.src = b.node_id
  where b.depth < 2 and not (e.dst = any(b.path))
)
select * from bfs_traversal where depth > 1;''';

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        _complexityRow('BFS (FIFO Queue)', 'O(V + E)', 'O(V)', 'Guarantees minimum-hop friend discovery'),
        _complexityRow('DFS (LIFO Stack)', 'O(V + E)', 'O(V)', 'Explores deep community chains & components'),
        _complexityRow("Dijkstra (Binary Min-Heap)", 'O((V + E) log V)', 'O(V)', 'Finds strongest weighted affinity path'),
        _complexityRow('Adamic-Adar Index', 'O(V · d²)', 'O(V)', 'Weights rare mutual friends higher than hubs'),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Supabase PostgreSQL Recursive CTE', style: NexusTheme.display(14)),
            TextButton.icon(
              onPressed: () {
                Clipboard.setData(const ClipboardData(text: _sqlSnippet));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('SQL snippet copied to clipboard')),
                );
              },
              icon: const Icon(Icons.copy, size: 15, color: NexusColors.cyan),
              label: const Text('Copy SQL', style: TextStyle(color: NexusColors.cyan)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: NexusColors.obsidian,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: NexusColors.borderSubtle),
          ),
          child: SelectableText(
            _sqlSnippet,
            style: NexusTheme.mono(12, color: NexusColors.emerald),
          ),
        ),
      ],
    );
  }

  Widget _complexityRow(String algo, String time, String space, String note) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: NexusColors.cardDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: NexusColors.borderSubtle),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(algo, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          ),
          Expanded(
            flex: 2,
            child: Text('Time: $time', style: NexusTheme.mono(11.5, color: NexusColors.cyan)),
          ),
          Expanded(
            flex: 1,
            child: Text('Space: $space', style: NexusTheme.mono(11.5, color: NexusColors.violet)),
          ),
          Expanded(
            flex: 4,
            child: Text(note, style: const TextStyle(color: NexusColors.textSecondary, fontSize: 12)),
          ),
        ],
      ),
    );
  }
}
