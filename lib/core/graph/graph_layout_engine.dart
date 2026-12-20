import 'dart:math' as math;

import '../models/graph_models.dart';

/// Force-directed + minimum-separation layout engine that prevents overlapping
/// nodes and keeps all vertices and labels comfortably inside canvas bounds.
class GraphLayoutEngine {
  static void autoAlign(List<GraphUser> users, List<GraphEdge> edges) {
    final n = users.length;
    if (n == 0) return;
    if (n == 1) {
      users[0].posX = 0.50;
      users[0].posY = 0.50;
      return;
    }

    // Seed initial positions on an evenly spaced circle if nodes are stacked
    final seenPositions = <String>{};
    var hasCollision = false;
    for (var i = 0; i < n; i++) {
      final key =
          '${users[i].posX.toStringAsFixed(2)}:${users[i].posY.toStringAsFixed(2)}';
      if (!seenPositions.add(key)) {
        hasCollision = true;
        break;
      }
    }
    if (hasCollision || n <= 12) {
      for (var i = 0; i < n; i++) {
        final angle = (2 * math.pi * i) / n - (math.pi / 2);
        final rx = n <= 4 ? 0.26 : 0.34;
        final ry = n <= 4 ? 0.24 : 0.30;
        users[i].posX = 0.50 + rx * math.cos(angle);
        users[i].posY = 0.50 + ry * math.sin(angle);
      }
    }

    final indexById = <String, int>{
      for (var i = 0; i < n; i++) users[i].id: i,
    };

    const minSeparation = 0.16;
    const iterations = 140;

    for (var iter = 0; iter < iterations; iter++) {
      final dx = List<double>.filled(n, 0.0);
      final dy = List<double>.filled(n, 0.0);

      // 1. Pairwise Coulomb repulsion (keeps all nodes cleanly separated)
      for (var i = 0; i < n; i++) {
        for (var j = i + 1; j < n; j++) {
          var vx = users[i].posX - users[j].posX;
          var vy = users[i].posY - users[j].posY;
          var dist = math.sqrt(vx * vx + vy * vy);
          if (dist < 0.001) {
            vx = 0.01 * (i + 1);
            vy = 0.01 * (j + 1);
            dist = math.sqrt(vx * vx + vy * vy);
          }

          final repulse = (minSeparation * minSeparation) / (dist * dist);
          final force = math.min(repulse * 0.028, 0.06);
          final fx = (vx / dist) * force;
          final fy = (vy / dist) * force;

          dx[i] += fx;
          dy[i] += fy;
          dx[j] -= fx;
          dy[j] -= fy;
        }
      }

      // 2. Spring attraction along edges (keeps connected friends nicely grouped)
      for (final edge in edges) {
        final i = indexById[edge.userA];
        final j = indexById[edge.userB];
        if (i == null || j == null) continue;

        final vx = users[j].posX - users[i].posX;
        final vy = users[j].posY - users[i].posY;
        final dist = math.sqrt(vx * vx + vy * vy);
        if (dist < 0.001) continue;

        const idealDist = 0.24;
        final pull = (dist - idealDist) * 0.06;
        final fx = (vx / dist) * pull;
        final fy = (vy / dist) * pull;

        dx[i] += fx;
        dy[i] += fy;
        dx[j] -= fx;
        dy[j] -= fy;
      }

      // 3. Gentle centering gravity + clamp inside safe label margins
      for (var i = 0; i < n; i++) {
        dx[i] += (0.50 - users[i].posX) * 0.015;
        dy[i] += (0.50 - users[i].posY) * 0.015;

        users[i].posX = (users[i].posX + dx[i]).clamp(0.10, 0.90);
        users[i].posY = (users[i].posY + dy[i]).clamp(0.18, 0.84);
      }
    }

    // 4. Final hard separation pass so no two nodes ever overlap
    for (var pass = 0; pass < 12; pass++) {
      for (var i = 0; i < n; i++) {
        for (var j = i + 1; j < n; j++) {
          var vx = users[i].posX - users[j].posX;
          var vy = users[i].posY - users[j].posY;
          var dist = math.sqrt(vx * vx + vy * vy);
          if (dist < minSeparation) {
            if (dist < 0.0001) {
              vx = 0.05;
              vy = 0.03;
              dist = math.sqrt(vx * vx + vy * vy);
            }
            final push = (minSeparation - dist) * 0.55;
            final px = (vx / dist) * push;
            final py = (vy / dist) * push;
            users[i].posX = (users[i].posX + px).clamp(0.10, 0.90);
            users[i].posY = (users[i].posY + py).clamp(0.18, 0.84);
            users[j].posX = (users[j].posX - px).clamp(0.10, 0.90);
            users[j].posY = (users[j].posY - py).clamp(0.18, 0.84);
          }
        }
      }
    }
  }
}
