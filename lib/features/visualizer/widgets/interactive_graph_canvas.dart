import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../../core/models/graph_models.dart';
import '../../../core/theme/nexus_theme.dart';

class InteractiveGraphCanvas extends StatefulWidget {
  final List<GraphUser> users;
  final List<GraphEdge> edges;
  final String sourceUserId;
  final String? targetUserId;
  final TraversalStep? currentStep;
  final List<String> shortestPath;
  final Set<String> topSuggestionIds;
  final bool pickingTargetMode;
  final bool isFullScreen;
  final VoidCallback? onToggleFullScreen;
  final VoidCallback? onAutoAlign;
  final ValueChanged<String> onNodeSelected;
  final void Function(String userId, double x, double y) onNodeMoved;

  const InteractiveGraphCanvas({
    super.key,
    required this.users,
    required this.edges,
    required this.sourceUserId,
    required this.targetUserId,
    required this.currentStep,
    required this.shortestPath,
    required this.topSuggestionIds,
    required this.pickingTargetMode,
    this.isFullScreen = false,
    this.onToggleFullScreen,
    this.onAutoAlign,
    required this.onNodeSelected,
    required this.onNodeMoved,
  });

  @override
  State<InteractiveGraphCanvas> createState() => _InteractiveGraphCanvasState();
}

class _InteractiveGraphCanvasState extends State<InteractiveGraphCanvas>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  String? _draggingNodeId;
  String? _hoveredNodeId;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  String? _hitTestNode(Offset localPos, Size size) {
    const hitRadius = 26.0;
    for (final user in widget.users.reversed) {
      final center = Offset(user.posX * size.width, user.posY * size.height);
      if ((localPos - center).distance <= hitRadius) {
        return user.id;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        return MouseRegion(
          cursor: _draggingNodeId != null
              ? SystemMouseCursors.grabbing
              : (_hoveredNodeId != null
                  ? SystemMouseCursors.click
                  : SystemMouseCursors.basic),
          onHover: (event) {
            final hit = _hitTestNode(event.localPosition, size);
            if (hit != _hoveredNodeId) {
              setState(() => _hoveredNodeId = hit);
            }
          },
          onExit: (_) => setState(() => _hoveredNodeId = null),
          child: GestureDetector(
            onTapDown: (details) {
              final hit = _hitTestNode(details.localPosition, size);
              if (hit != null) {
                widget.onNodeSelected(hit);
              }
            },
            onPanStart: (details) {
              final hit = _hitTestNode(details.localPosition, size);
              if (hit != null) {
                setState(() => _draggingNodeId = hit);
              }
            },
            onPanUpdate: (details) {
              final id = _draggingNodeId;
              if (id == null) return;
              final nx = (details.localPosition.dx / size.width).clamp(0.08, 0.92);
              final ny = (details.localPosition.dy / size.height).clamp(0.15, 0.85);
              widget.onNodeMoved(id, nx, ny);
            },
            onPanEnd: (_) => setState(() => _draggingNodeId = null),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Subtle generated atmospheric background
                Opacity(
                  opacity: 0.22,
                  child: Image.asset(
                    'assets/images/hero_graph_bg.png',
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
                AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, _) {
                    return CustomPaint(
                      painter: _GraphPainter(
                        users: widget.users,
                        edges: widget.edges,
                        sourceUserId: widget.sourceUserId,
                        targetUserId: widget.targetUserId,
                        hoveredNodeId: _hoveredNodeId,
                        currentStep: widget.currentStep,
                        shortestPath: widget.shortestPath,
                        topSuggestionIds: widget.topSuggestionIds,
                        pulseValue: _pulseController.value,
                      ),
                    );
                  },
                ),
                // Legend overlay
                Positioned(
                  top: 14,
                  left: 14,
                  right: 110,
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: _GraphLegend(pickingTarget: widget.pickingTargetMode),
                  ),
                ),
                // Top-right Auto-Align & Fullscreen View controls
                Positioned(
                  top: 14,
                  right: 14,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.onAutoAlign != null)
                        _canvasIconButton(
                          icon: Icons.auto_fix_high_rounded,
                          tooltip: 'Auto-Align Nodes',
                          onTap: widget.onAutoAlign!,
                        ),
                      if (widget.onToggleFullScreen != null) ...[
                        const SizedBox(width: 8),
                        _canvasIconButton(
                          icon: widget.isFullScreen
                              ? Icons.fullscreen_exit_rounded
                              : Icons.fullscreen_rounded,
                          tooltip: widget.isFullScreen
                              ? 'Exit Full Screen'
                              : 'Full Screen View',
                          onTap: widget.onToggleFullScreen!,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
  Widget _canvasIconButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: NexusColors.obsidian.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(11),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(11),
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: NexusColors.borderSubtle),
            ),
            child: Icon(icon, color: NexusColors.cyan, size: 20),
          ),
        ),
      ),
    );
  }
}

class _GraphLegend extends StatelessWidget {
  final bool pickingTarget;
  const _GraphLegend({required this.pickingTarget});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: NexusColors.obsidian.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: NexusColors.borderSubtle),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _dot(NexusColors.cyan, 'Source'),
          _dot(NexusColors.amber, 'Current'),
          _dot(NexusColors.violet, 'Frontier'),
          _dot(NexusColors.emerald, 'Suggested / Target'),
          if (pickingTarget)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: NexusColors.emerald.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: NexusColors.emerald.withValues(alpha: 0.5)),
              ),
              child: const Text(
                'Click any node to set Target',
                style: TextStyle(
                  color: NexusColors.emerald,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _dot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 6)],
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            color: NexusColors.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _GraphPainter extends CustomPainter {
  final List<GraphUser> users;
  final List<GraphEdge> edges;
  final String sourceUserId;
  final String? targetUserId;
  final String? hoveredNodeId;
  final TraversalStep? currentStep;
  final List<String> shortestPath;
  final Set<String> topSuggestionIds;
  final double pulseValue;

  _GraphPainter({
    required this.users,
    required this.edges,
    required this.sourceUserId,
    required this.targetUserId,
    required this.hoveredNodeId,
    required this.currentStep,
    required this.shortestPath,
    required this.topSuggestionIds,
    required this.pulseValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    _drawGrid(canvas, size);

    final userPositions = <String, Offset>{};
    final userMap = <String, GraphUser>{};
    for (final u in users) {
      userPositions[u.id] = Offset(u.posX * size.width, u.posY * size.height);
      userMap[u.id] = u;
    }

    final visitedIds = currentStep?.visitedIds ?? const <String>{};
    final frontierIds = currentStep?.frontierIds.toSet() ?? const <String>{};
    final currentNodeId = currentStep?.currentNodeId;

    final shortestEdgeKeys = <String>{};
    if (shortestPath.length > 1 && visitedIds.containsAll(shortestPath)) {
      for (var i = 0; i + 1 < shortestPath.length; i++) {
        shortestEdgeKeys.add(GraphEdge.edgeKey(shortestPath[i], shortestPath[i + 1]));
      }
    }

    final discoveredEdges = currentStep?.discoveredEdgeKeys ?? const <String>{};
    final activeEdgeKey = currentStep?.activeEdgeKey;
    final directedMap = <String, List<String>>{};
    for (final d in currentStep?.directedEdges ?? const <String>[]) {
      final parts = d.split('->');
      if (parts.length == 2) {
        directedMap[GraphEdge.edgeKey(parts[0], parts[1])] = parts;
      }
    }

    // 1. Draw Edges
    for (final edge in edges) {
      final p1 = userPositions[edge.userA];
      final p2 = userPositions[edge.userB];
      if (p1 == null || p2 == null) continue;

      final key = edge.canonicalKey;
      final isShortest = shortestEdgeKeys.contains(key);
      final isActive = key == activeEdgeKey;
      final isDiscovered = discoveredEdges.contains(key);
      final isHovered =
          hoveredNodeId != null && (edge.userA == hoveredNodeId || edge.userB == hoveredNodeId);

      Color edgeColor = const Color(0xFF283A5E).withValues(alpha: 0.65);
      double strokeWidth = 1.2 + (edge.weight / 10.0) * 1.4;

      if (isActive) {
        edgeColor = NexusColors.amber;
        strokeWidth = 3.6;
      } else if (isShortest) {
        edgeColor = NexusColors.emerald;
        strokeWidth = 3.2;
      } else if (isDiscovered) {
        edgeColor = NexusColors.cyan.withValues(alpha: 0.72);
        strokeWidth = 2.4;
      } else if (isHovered) {
        edgeColor = NexusColors.violet.withValues(alpha: 0.85);
        strokeWidth = 2.4;
      }

      if (isActive || isShortest) {
        final glowPaint = Paint()
          ..color = edgeColor.withValues(alpha: 0.35)
          ..strokeWidth = strokeWidth + 6
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
        canvas.drawLine(p1, p2, glowPaint);
      }

      final linePaint = Paint()
        ..color = edgeColor
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(p1, p2, linePaint);

      // Animated travelling energy pulse along shortest / active path in exact direction
      if (isShortest || isActive) {
        final dirPair = directedMap[key];
        final fromPos = (isActive &&
                currentStep?.activeFromId != null &&
                userPositions[currentStep!.activeFromId!] != null)
            ? userPositions[currentStep!.activeFromId!]!
            : (dirPair != null && userPositions[dirPair[0]] != null
                ? userPositions[dirPair[0]]!
                : p1);
        final toPos = (isActive &&
                currentStep?.activeToId != null &&
                userPositions[currentStep!.activeToId!] != null)
            ? userPositions[currentStep!.activeToId!]!
            : (dirPair != null && userPositions[dirPair[1]] != null
                ? userPositions[dirPair[1]]!
                : p2);

        final travel = Offset.lerp(fromPos, toPos, pulseValue)!;
        canvas.drawCircle(
          travel,
          4.2,
          Paint()
            ..color = Colors.white
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
        );
        canvas.drawCircle(
          travel,
          2.6,
          Paint()..color = isActive ? NexusColors.amber : NexusColors.emerald,
        );
      }

      // Directional arrowhead for discovered BFS / DFS tree edges
      if (isDiscovered || isActive) {
        final dirPair = directedMap[key];
        if (dirPair != null &&
            userPositions[dirPair[0]] != null &&
            userPositions[dirPair[1]] != null) {
          _drawArrowhead(
            canvas,
            userPositions[dirPair[0]]!,
            userPositions[dirPair[1]]!,
            edgeColor,
          );
        }
      }

      // Weight pill on highlighted or hovered edges
      if (isShortest || isActive || isHovered) {
        final mid = Offset((p1.dx + p2.dx) / 2, (p1.dy + p2.dy) / 2);
        final pillPaint = Paint()..color = NexusColors.obsidian.withValues(alpha: 0.92);
        canvas.drawCircle(mid, 11, pillPaint);
        final borderPaint = Paint()
          ..color = edgeColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4;
        canvas.drawCircle(mid, 11, borderPaint);

        final tp = TextPainter(
          text: TextSpan(
            text: '${edge.weight}',
            style: const TextStyle(
              color: NexusColors.textPrimary,
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, mid - Offset(tp.width / 2, tp.height / 2));
      }
    }

    // 2. Draw Nodes
    for (final user in users) {
      final center = userPositions[user.id]!;
      final isSource = user.id == sourceUserId;
      final isTarget = user.id == targetUserId && visitedIds.contains(user.id);
      final isCurrent = user.id == currentNodeId;
      final isFrontier = frontierIds.contains(user.id);
      final isVisited = visitedIds.contains(user.id);
      final isTopSuggestion =
          topSuggestionIds.contains(user.id) && visitedIds.contains(user.id);
      final isHovered = user.id == hoveredNodeId;

      Color accent = HSLColor.fromAHSL(1, user.avatarHue.toDouble(), 0.78, 0.56).toColor();
      double radius = 18.0;

      if (isSource) {
        accent = NexusColors.cyan;
        radius = 23.0;
      } else if (isCurrent) {
        accent = NexusColors.amber;
        radius = 22.0;
      } else if (isTarget || isTopSuggestion) {
        accent = NexusColors.emerald;
        radius = 21.0;
      } else if (isFrontier) {
        accent = NexusColors.violet;
        radius = 19.5;
      } else if (isVisited) {
        accent = NexusColors.sky;
      }

      // Animated pulse ring for Source, Current, or Target
      if (isSource || isCurrent || isTarget) {
        final waveRadius = radius + 6 + (pulseValue * 14);
        final waveAlpha = (1.0 - pulseValue) * 0.45;
        canvas.drawCircle(
          center,
          waveRadius,
          Paint()
            ..color = accent.withValues(alpha: waveAlpha)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0,
        );
      }

      // Outer glow
      if (isSource || isCurrent || isTarget || isTopSuggestion || isHovered) {
        canvas.drawCircle(
          center,
          radius + 6,
          Paint()
            ..color = accent.withValues(alpha: 0.25)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
        );
      }

      // Node core glass sphere
      final sphereGradient = RadialGradient(
        center: const Alignment(-0.35, -0.35),
        colors: [
          Color.lerp(accent, Colors.white, 0.35)!,
          accent.withValues(alpha: 0.85),
          NexusColors.cardDark,
        ],
        stops: const [0.0, 0.55, 1.0],
      );

      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = sphereGradient.createShader(
            Rect.fromCircle(center: center, radius: radius),
          ),
      );

      // Crisp ring border
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = isHovered ? Colors.white : accent.withValues(alpha: 0.9)
          ..style = PaintingStyle.stroke
          ..strokeWidth = isSource || isCurrent ? 2.6 : 1.6,
      );

      // Initials inside node
      final initialsPainter = TextPainter(
        text: TextSpan(
          text: user.initials,
          style: TextStyle(
            color: Colors.white,
            fontSize: radius * 0.56,
            fontWeight: FontWeight.w700,
            shadows: const [Shadow(color: Colors.black54, blurRadius: 4)],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      initialsPainter.paint(
        canvas,
        center - Offset(initialsPainter.width / 2, initialsPainter.height / 2),
      );

      // Name tag below node
      final firstName = user.displayName.split(' ').first;
      final labelPainter = TextPainter(
        text: TextSpan(
          text: firstName,
          style: TextStyle(
            color: isSource || isCurrent || isTarget || isHovered
                ? NexusColors.textPrimary
                : NexusColors.textSecondary,
            fontSize: 11,
            fontWeight: isSource || isCurrent ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final labelBgRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(center.dx, center.dy + radius + 12),
          width: math.max(labelPainter.width + 10, 34),
          height: 17,
        ),
        const Radius.circular(6),
      );
      canvas.drawRRect(
        labelBgRect,
        Paint()..color = NexusColors.obsidian.withValues(alpha: 0.82),
      );
      labelPainter.paint(
        canvas,
        Offset(
          center.dx - labelPainter.width / 2,
          center.dy + radius + 12 - labelPainter.height / 2,
        ),
      );
    }
  }

  void _drawArrowhead(Canvas canvas, Offset from, Offset to, Color color) {
    final angle = math.atan2(to.dy - from.dy, to.dx - from.dx);
    const nodeStopOffset = 24.0;
    const arrowSize = 9.0;
    final tip = Offset(
      to.dx - math.cos(angle) * nodeStopOffset,
      to.dy - math.sin(angle) * nodeStopOffset,
    );
    final left = Offset(
      tip.dx - arrowSize * math.cos(angle - math.pi / 6),
      tip.dy - arrowSize * math.sin(angle - math.pi / 6),
    );
    final right = Offset(
      tip.dx - arrowSize * math.cos(angle + math.pi / 6),
      tip.dy - arrowSize * math.sin(angle + math.pi / 6),
    );
    final path = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(left.dx, left.dy)
      ..lineTo(right.dx, right.dy)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _drawGrid(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = NexusColors.borderSubtle.withValues(alpha: 0.22)
      ..strokeWidth = 1;
    const step = 42.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GraphPainter oldDelegate) => true;
}
