import 'package:flutter/material.dart';

import '../../../core/models/graph_models.dart';
import '../../../core/theme/nexus_theme.dart';

class AddNodeDialog extends StatefulWidget {
  const AddNodeDialog({super.key});

  @override
  State<AddNodeDialog> createState() => _AddNodeDialogState();
}

class _AddNodeDialogState extends State<AddNodeDialog> {
  final _nameCtrl = TextEditingController();
  final _roleCtrl = TextEditingController();
  final _interestsCtrl = TextEditingController();
  String _community = 'AI & Systems';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _roleCtrl.dispose();
    _interestsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: NexusColors.surfaceDark,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: NexusColors.borderSubtle),
      ),
      title: Text('Add User Vertex', style: NexusTheme.display(18)),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Display Name',
                hintText: 'e.g. Arjun Rao',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _roleCtrl,
              decoration: const InputDecoration(
                labelText: 'Role / Title',
                hintText: 'e.g. Software Engineer',
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _community,
              dropdownColor: NexusColors.cardDark,
              decoration: const InputDecoration(labelText: 'Community Cluster'),
              items: const [
                DropdownMenuItem(value: 'AI & Systems', child: Text('AI & Systems')),
                DropdownMenuItem(value: 'Mobile & Design', child: Text('Mobile & Design')),
                DropdownMenuItem(value: 'Cloud & Data', child: Text('Cloud & Data')),
                DropdownMenuItem(value: 'Cyber & Infra', child: Text('Cyber & Infra')),
              ],
              onChanged: (v) => setState(() => _community = v ?? 'AI & Systems'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _interestsCtrl,
              decoration: const InputDecoration(
                labelText: 'Interests (comma-separated)',
                hintText: 'e.g. Graphs, Flutter, AI',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: NexusColors.cyan,
            foregroundColor: NexusColors.obsidian,
          ),
          onPressed: () {
            final name = _nameCtrl.text.trim();
            if (name.length < 2) return;
            final interests = _interestsCtrl.text
                .split(',')
                .map((e) => e.trim())
                .where((e) => e.isNotEmpty)
                .toList();
            Navigator.pop(context, {
              'name': name,
              'role': _roleCtrl.text.trim().isEmpty ? 'Member' : _roleCtrl.text.trim(),
              'community': _community,
              'interests': interests,
            });
          },
          child: const Text('Add Vertex', style: TextStyle(fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }
}

class AddEdgeDialog extends StatefulWidget {
  final List<GraphUser> users;
  final String initialSourceId;

  const AddEdgeDialog({
    super.key,
    required this.users,
    required this.initialSourceId,
  });

  @override
  State<AddEdgeDialog> createState() => _AddEdgeDialogState();
}

class _AddEdgeDialogState extends State<AddEdgeDialog> {
  late String _userA;
  late String _userB;
  int _weight = 8;
  final _contextCtrl = TextEditingController(text: 'Hackathon Collaboration');

  @override
  void initState() {
    super.initState();
    _userA = widget.users.any((u) => u.id == widget.initialSourceId)
        ? widget.initialSourceId
        : widget.users.first.id;
    _userB = widget.users.firstWhere((u) => u.id != _userA).id;
  }

  @override
  void dispose() {
    _contextCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: NexusColors.surfaceDark,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: NexusColors.borderSubtle),
      ),
      title: Text('Connect Friendship Edge', style: NexusTheme.display(18)),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _userA,
              dropdownColor: NexusColors.cardDark,
              decoration: const InputDecoration(labelText: 'User A'),
              items: widget.users
                  .map((u) => DropdownMenuItem(value: u.id, child: Text(u.displayName)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _userA = v);
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _userB,
              dropdownColor: NexusColors.cardDark,
              decoration: const InputDecoration(labelText: 'User B'),
              items: widget.users
                  .map((u) => DropdownMenuItem(value: u.id, child: Text(u.displayName)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _userB = v);
              },
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const Text('Interaction Weight:', style: TextStyle(fontSize: 13)),
                const Spacer(),
                Text(
                  '$_weight / 10',
                  style: NexusTheme.mono(13, color: NexusColors.emerald),
                ),
              ],
            ),
            Slider(
              value: _weight.toDouble(),
              min: 1,
              max: 10,
              divisions: 9,
              activeColor: NexusColors.emerald,
              onChanged: (v) => setState(() => _weight = v.round()),
            ),
            TextField(
              controller: _contextCtrl,
              decoration: const InputDecoration(labelText: 'Shared Context'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: NexusColors.emerald,
            foregroundColor: NexusColors.obsidian,
          ),
          onPressed: _userA == _userB
              ? null
              : () {
                  Navigator.pop(context, {
                    'userA': _userA,
                    'userB': _userB,
                    'weight': _weight,
                    'context': _contextCtrl.text.trim().isEmpty
                        ? 'Mutual Connection'
                        : _contextCtrl.text.trim(),
                  });
                },
          child: const Text('Create Edge', style: TextStyle(fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }
}

class EditNodeDialog extends StatefulWidget {
  final GraphUser user;
  const EditNodeDialog({super.key, required this.user});

  @override
  State<EditNodeDialog> createState() => _EditNodeDialogState();
}

class _EditNodeDialogState extends State<EditNodeDialog> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _roleCtrl;
  late final TextEditingController _interestsCtrl;
  late String _community;

  static const _communities = [
    'AI & Systems',
    'Mobile & Design',
    'Cloud & Data',
    'Cyber & Infra',
  ];

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.user.displayName);
    _roleCtrl = TextEditingController(text: widget.user.roleTitle);
    _interestsCtrl = TextEditingController(text: widget.user.interests.join(', '));
    _community = _communities.contains(widget.user.community)
        ? widget.user.community
        : _communities.first;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _roleCtrl.dispose();
    _interestsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: NexusColors.surfaceDark,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: NexusColors.borderSubtle),
      ),
      title: Text('Edit / Delete Node', style: NexusTheme.display(18)),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Display Name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _roleCtrl,
              decoration: const InputDecoration(labelText: 'Role / Title'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _community,
              dropdownColor: NexusColors.cardDark,
              decoration: const InputDecoration(labelText: 'Community Cluster'),
              items: _communities
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _community = v ?? _communities.first),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _interestsCtrl,
              decoration: const InputDecoration(
                labelText: 'Interests (comma-separated)',
                hintText: 'e.g. Graphs, Flutter, AI',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, {'action': 'delete'}),
          style: TextButton.styleFrom(foregroundColor: NexusColors.rose),
          child: const Text('Delete Node', style: TextStyle(fontWeight: FontWeight.w700)),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: NexusColors.cyan,
            foregroundColor: NexusColors.obsidian,
          ),
          onPressed: () {
            final name = _nameCtrl.text.trim();
            if (name.length < 2) return;
            final interests = _interestsCtrl.text
                .split(',')
                .map((e) => e.trim())
                .where((e) => e.isNotEmpty)
                .toList();
            Navigator.pop(context, {
              'action': 'update',
              'name': name,
              'role': _roleCtrl.text.trim().isEmpty ? 'Member' : _roleCtrl.text.trim(),
              'community': _community,
              'interests': interests,
            });
          },
          child: const Text('Save', style: TextStyle(fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }
}

class EditEdgeDialog extends StatefulWidget {
  final GraphEdge edge;
  final String userAName;
  final String userBName;

  const EditEdgeDialog({
    super.key,
    required this.edge,
    required this.userAName,
    required this.userBName,
  });

  @override
  State<EditEdgeDialog> createState() => _EditEdgeDialogState();
}

class _EditEdgeDialogState extends State<EditEdgeDialog> {
  late int _weight;
  late final TextEditingController _contextCtrl;

  @override
  void initState() {
    super.initState();
    _weight = widget.edge.weight;
    _contextCtrl = TextEditingController(text: widget.edge.sharedContext);
  }

  @override
  void dispose() {
    _contextCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: NexusColors.surfaceDark,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: NexusColors.borderSubtle),
      ),
      title: Text('Edit Connection', style: NexusTheme.display(18)),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${widget.userAName} ↔ ${widget.userBName}',
              style: const TextStyle(
                color: NexusColors.cyan,
                fontWeight: FontWeight.w700,
                fontSize: 13.5,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const Text('Interaction Weight:', style: TextStyle(fontSize: 13)),
                const Spacer(),
                Text(
                  '$_weight / 10',
                  style: NexusTheme.mono(13, color: NexusColors.emerald),
                ),
              ],
            ),
            Slider(
              value: _weight.toDouble(),
              min: 1,
              max: 10,
              divisions: 9,
              activeColor: NexusColors.emerald,
              onChanged: (v) => setState(() => _weight = v.round()),
            ),
            TextField(
              controller: _contextCtrl,
              decoration: const InputDecoration(labelText: 'Shared Context'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: NexusColors.emerald,
            foregroundColor: NexusColors.obsidian,
          ),
          onPressed: () {
            Navigator.pop(context, {
              'weight': _weight,
              'context': _contextCtrl.text.trim().isEmpty
                  ? 'Mutual Connection'
                  : _contextCtrl.text.trim(),
            });
          },
          child: const Text('Save Edge', style: TextStyle(fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }
}
