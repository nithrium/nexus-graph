import 'package:flutter/material.dart';

import '../../../core/models/graph_models.dart';
import '../../../core/theme/nexus_theme.dart';
import '../../../shared/widgets/nexus_icon.dart';

class SuggestionsPanel extends StatelessWidget {
  final GraphUser? sourceUser;
  final TraversalResult? result;
  final List<GraphEdge> edges;
  final Map<String, GraphUser> usersById;
  final Set<String> ownedNodeIds;
  final ValueChanged<String> onConnectFriend;
  final ValueChanged<GraphEdge> onEditEdge;
  final ValueChanged<String> onDisconnectEdge;
  final ValueChanged<String> onInspectPathTarget;

  const SuggestionsPanel({
    super.key,
    required this.sourceUser,
    required this.result,
    required this.edges,
    required this.usersById,
    required this.ownedNodeIds,
    required this.onConnectFriend,
    required this.onEditEdge,
    required this.onDisconnectEdge,
    required this.onInspectPathTarget,
  });

  @override
  Widget build(BuildContext context) {
    final suggestions = result?.suggestions ?? const <FriendSuggestion>[];
    final sourceId = sourceUser?.id ?? '';
    final canConnectFromSource = ownedNodeIds.contains(sourceId);
    final directEdges = edges
        .where((e) => e.userA == sourceId || e.userB == sourceId)
        .toList();

    return Container(
      decoration: BoxDecoration(
        color: NexusColors.surfaceDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: NexusColors.borderSubtle),
      ),
      child: DefaultTabController(
        length: 2,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
              child: Row(
                children: [
                  const NexusIcon(
                    assetPath: 'assets/icons/icon_mutual.png',
                    size: 38,
                    glowColor: NexusColors.violet,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Connections & Suggestions',
                          style: NexusTheme.display(16),
                        ),
                        Text(
                          sourceUser != null
                              ? 'Active Node: ${sourceUser!.displayName}'
                              : 'Select a source node',
                          style: const TextStyle(
                            color: NexusColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            TabBar(
              indicatorColor: NexusColors.cyan,
              labelColor: NexusColors.cyan,
              unselectedLabelColor: NexusColors.textSecondary,
              labelStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
              tabs: [
                Tab(text: 'Suggestions (${suggestions.length})'),
                Tab(text: 'Direct Friends (${directEdges.length})'),
              ],
            ),
            const Divider(height: 1),
            Expanded(
              child: TabBarView(
                children: [
                  // Tab 1: Ranked Friend Suggestions
                  suggestions.isEmpty
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(24),
                            child: Text(
                              'All reachable users are already directly connected, or no path exists.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: NexusColors.textMuted, fontSize: 13),
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(14),
                          itemCount: suggestions.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final s = suggestions[index];
                            return _SuggestionCard(
                              rank: index + 1,
                              sourceUser: sourceUser,
                              suggestion: s,
                              usersById: usersById,
                              canConnect: canConnectFromSource,
                              onConnect: () => onConnectFriend(s.user.id),
                              onInspectPath: () => onInspectPathTarget(s.user.id),
                            );
                          },
                        ),
                  // Tab 2: Direct 1-Hop Friends
                  directEdges.isEmpty
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(24),
                            child: Text(
                              'No direct connections yet. Use "+ Connect Edge" or connect from Suggestions.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: NexusColors.textMuted, fontSize: 13),
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(14),
                          itemCount: directEdges.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final edge = directEdges[index];
                            final friendId =
                                edge.userA == sourceId ? edge.userB : edge.userA;
                            final friend = usersById[friendId];
                            if (friend == null) return const SizedBox.shrink();
                            final canModifyEdge = ownedNodeIds.contains(edge.userA) ||
                                ownedNodeIds.contains(edge.userB);
                            return _DirectFriendCard(
                              friend: friend,
                              edge: edge,
                              canModify: canModifyEdge,
                              onEdit: () => onEditEdge(edge),
                              onDisconnect: () => onDisconnectEdge(edge.id),
                            );
                          },
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DirectFriendCard extends StatelessWidget {
  final GraphUser friend;
  final GraphEdge edge;
  final bool canModify;
  final VoidCallback onEdit;
  final VoidCallback onDisconnect;

  const _DirectFriendCard({
    required this.friend,
    required this.edge,
    required this.canModify,
    required this.onEdit,
    required this.onDisconnect,
  });

  @override
  Widget build(BuildContext context) {
    final accent = HSLColor.fromAHSL(1, friend.avatarHue.toDouble(), 0.78, 0.56).toColor();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: NexusColors.cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: NexusColors.borderSubtle),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [accent, NexusColors.cardDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(color: accent, width: 1.5),
            ),
            alignment: Alignment.center,
            child: Text(
              friend.initials,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  friend.displayName,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: NexusColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${edge.sharedContext} • Weight ${edge.weight}/10',
                  overflow: TextOverflow.ellipsis,
                  style: NexusTheme.mono(11, color: NexusColors.emerald),
                ),
              ],
            ),
          ),
          if (canModify) ...[
            const SizedBox(width: 8),
            TextButton(
              onPressed: onEdit,
              style: TextButton.styleFrom(
                foregroundColor: NexusColors.cyan,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                minimumSize: Size.zero,
              ),
              child: const Text('Edit', style: TextStyle(fontSize: 11.5)),
            ),
            TextButton(
              onPressed: onDisconnect,
              style: TextButton.styleFrom(
                foregroundColor: NexusColors.rose,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                minimumSize: Size.zero,
              ),
              child: const Text('Remove', style: TextStyle(fontSize: 11.5)),
            ),
          ],
        ],
      ),
    );
  }
}

class _SuggestionCard extends StatelessWidget {
  final int rank;
  final GraphUser? sourceUser;
  final FriendSuggestion suggestion;
  final Map<String, GraphUser> usersById;
  final bool canConnect;
  final VoidCallback onConnect;
  final VoidCallback onInspectPath;

  const _SuggestionCard({
    required this.rank,
    required this.sourceUser,
    required this.suggestion,
    required this.usersById,
    required this.canConnect,
    required this.onConnect,
    required this.onInspectPath,
  });

  @override
  Widget build(BuildContext context) {
    final user = suggestion.user;
    final accent = HSLColor.fromAHSL(1, user.avatarHue.toDouble(), 0.78, 0.56).toColor();
    final isTop = rank == 1;

    final sourceInterests =
        sourceUser?.interests.map((e) => e.toLowerCase()).toSet() ?? const <String>{};
    final sharedInterests = user.interests
        .where((i) => sourceInterests.contains(i.toLowerCase()))
        .toList();

    final mutualNames = suggestion.mutualFriends
        .take(3)
        .map((u) => u.displayName.split(' ').first)
        .join(', ');

    final pathNodes = suggestion.shortestPathIds
        .map((id) => usersById[id]?.displayName.split(' ').first ?? '?')
        .toList();

    return InkWell(
      onTap: onInspectPath,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isTop ? NexusColors.cardElevated : NexusColors.cardDark,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isTop
                ? NexusColors.emerald.withValues(alpha: 0.55)
                : NexusColors.borderSubtle,
            width: isTop ? 1.4 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [accent, NexusColors.cardDark],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    border: Border.all(color: accent, width: 1.5),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    user.initials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                    ),
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              user.displayName,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: NexusColors.textPrimary,
                                fontWeight: FontWeight.w700,
                                fontSize: 14.5,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          _badge(
                            '${suggestion.hopDistance}-Hop',
                            suggestion.hopDistance == 2
                                ? NexusColors.emerald
                                : NexusColors.amber,
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${user.roleTitle} • ${user.community}',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: NexusColors.textSecondary,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
                if (canConnect) ...[
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: onConnect,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: NexusColors.cyan.withValues(alpha: 0.16),
                      foregroundColor: NexusColors.cyan,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      minimumSize: Size.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: BorderSide(color: NexusColors.cyan.withValues(alpha: 0.45)),
                      ),
                    ),
                    child: const Text(
                      '+ Connect',
                      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _metricChip('Mutual', '${suggestion.mutualFriends.length}', NexusColors.cyan),
                _metricChip(
                  'Similarity',
                  '${(suggestion.jaccardScore * 100).toStringAsFixed(0)}%',
                  NexusColors.emerald,
                ),
                _metricChip(
                  'Shared Interests',
                  '${sharedInterests.length}',
                  NexusColors.violet,
                ),
              ],
            ),
            if (user.interests.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 5,
                children: user.interests.take(4).map((tag) {
                  final isShared = sourceInterests.contains(tag.toLowerCase());
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: isShared
                          ? NexusColors.emerald.withValues(alpha: 0.16)
                          : NexusColors.obsidian.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(
                        color: isShared
                            ? NexusColors.emerald.withValues(alpha: 0.5)
                            : NexusColors.borderSubtle,
                      ),
                    ),
                    child: Text(
                      tag,
                      style: TextStyle(
                        color: isShared ? NexusColors.emerald : NexusColors.textSecondary,
                        fontSize: 10.5,
                        fontWeight: isShared ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
            if (mutualNames.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Connected via: $mutualNames${suggestion.mutualFriends.length > 3 ? ' +${suggestion.mutualFriends.length - 3}' : ''}',
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: NexusColors.cyan,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            if (pathNodes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: NexusColors.obsidian.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: NexusColors.borderSubtle.withValues(alpha: 0.7)),
                ),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    for (var i = 0; i < pathNodes.length; i++) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: i == 0
                              ? NexusColors.cyan.withValues(alpha: 0.16)
                              : (i == pathNodes.length - 1
                                  ? NexusColors.emerald.withValues(alpha: 0.16)
                                  : NexusColors.cardElevated),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          pathNodes[i],
                          style: NexusTheme.mono(
                            11,
                            weight: FontWeight.w600,
                            color: i == 0
                                ? NexusColors.cyan
                                : (i == pathNodes.length - 1
                                    ? NexusColors.emerald
                                    : NexusColors.textPrimary),
                          ),
                        ),
                      ),
                      if (i < pathNodes.length - 1)
                        const Text(
                          '→',
                          style: TextStyle(color: NexusColors.textMuted, fontSize: 12),
                        ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _metricChip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: NexusColors.obsidian.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: NexusColors.borderSubtle),
      ),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: '$label ',
              style: const TextStyle(color: NexusColors.textMuted, fontSize: 10.5),
            ),
            TextSpan(
              text: value,
              style: NexusTheme.mono(10.5, weight: FontWeight.w700, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
