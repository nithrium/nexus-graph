import 'package:flutter/material.dart';

import '../../../core/theme/nexus_theme.dart';
import '../../../shared/widgets/nexus_icon.dart';

class HowFriendsConnectDialog extends StatelessWidget {
  const HowFriendsConnectDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: NexusColors.surfaceDark,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: NexusColors.borderSubtle),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const NexusIcon(
                      assetPath: 'assets/icons/icon_mutual.png',
                      size: 42,
                      glowColor: NexusColors.cyan,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('How Friends Connect', style: NexusTheme.display(20)),
                          const Text(
                            'Real-time Supabase PostgreSQL + Graph Traversal Flow',
                            style: TextStyle(color: NexusColors.textSecondary, fontSize: 12.5),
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
                const SizedBox(height: 18),
                _stepCard(
                  step: '01',
                  title: 'Join the Network (+ Add Node)',
                  body:
                      'Each user is stored as a real vertex in Supabase `public.graph_users` with their name, role, community, and interests. Click "+ Add Node" to add yourself or a friend.',
                  color: NexusColors.cyan,
                ),
                const SizedBox(height: 10),
                _stepCard(
                  step: '02',
                  title: 'Create a Friendship Edge (+ Connect Edge / + Connect)',
                  body:
                      'When two users connect, an undirected weighted edge `(user_a < user_b, weight 1–10, shared_context)` is inserted into `public.friendships`. Weight represents closeness (1 = acquaintance, 10 = close collaborator).',
                  color: NexusColors.emerald,
                ),
                const SizedBox(height: 10),
                _stepCard(
                  step: '03',
                  title: '2-Hop Mutual Bridge Discovery (BFS & Adamic-Adar)',
                  body:
                      'Starting from your node, BFS scans your 1-hop Direct Friends and then discovers 2-hop Friends-of-Friends (`You → Mutual Friend → Suggested Friend`). Adamic-Adar scores rare mutual bridges higher than hyper-connected hubs.',
                  color: NexusColors.violet,
                ),
                const SizedBox(height: 10),
                _stepCard(
                  step: '04',
                  title: 'Strongest Introduction Path (Dijkstra)',
                  body:
                      'Dijkstra converts each edge weight into traversal cost (`11 - weight`) using a Binary Min-Heap to find the warmest introduction chain between any two people in the network.',
                  color: NexusColors.amber,
                ),
                const SizedBox(height: 18),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: NexusColors.cyan,
                      foregroundColor: NexusColors.obsidian,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Got It', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _stepCard({
    required String step,
    required String title,
    required String body,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: NexusColors.cardDark,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              step,
              style: NexusTheme.mono(12, weight: FontWeight.w700, color: color),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: NexusColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: const TextStyle(
                    color: NexusColors.textSecondary,
                    fontSize: 12,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
