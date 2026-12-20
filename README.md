# 🌐 Nexus Graph - Social Network Friend Suggestion & Graph Traversal Engine

<p align="center">
  <b>An interactive, production-ready Data Structures &amp; Graph Traversal web application engineered to compute, visualize, and rank social network friend suggestions in real time.</b>
</p>

<p align="center">
  <a href="https://nexus-graph.duckdns.org"><b>🌐 Live Website: nexus-graph.duckdns.org</b></a> •
  <a href="https://nexus-graph-rho.vercel.app"><b>▲ Vercel Mirror</b></a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Live-nexus--graph.duckdns.org-00E5FF?logo=googlechrome" alt="Live Website"/>
  <img src="https://img.shields.io/badge/Framework-Flutter%20v3.38.5-blue?logo=flutter" alt="Flutter"/>
  <img src="https://img.shields.io/badge/Language-Dart%20v3.10-0175C2?logo=dart" alt="Dart"/>
  <img src="https://img.shields.io/badge/Backend-Supabase-3ECF8E?logo=supabase" alt="Supabase"/>
  <img src="https://img.shields.io/badge/Deploy-Vercel-000000?logo=vercel" alt="Vercel"/>
  <img src="https://img.shields.io/badge/License-MIT-yellow" alt="License"/>
</p>

---

## 📌 Table of Contents
- [About the Project](#-about-the-project)
- [Key Problem & Solution](#-key-problem--solution)
- [Core Features](#-core-features)
- [Technology Stack](#-technology-stack)
- [System Architecture](#-system-architecture)
- [Project Structure](#-project-structure)
- [Getting Started](#-getting-started)
- [Supabase SQL Schema Setup](#-supabase-sql-schema-setup)
- [Deploying to Vercel](#-deploying-to-vercel)
- [Security & Data Integrity](#-security--data-integrity)
- [Future Enhancements](#-future-enhancements)
- [Contributing](#-contributing)
- [License](#-license)
- [Project Details & Team](#-project-details--team)

---

## 📖 About the Project

**Nexus Graph** is a Data Structures (DS) &amp; Algorithms web application built with **Flutter Web (Dart)** and **Supabase PostgreSQL**. It models a live social network as an undirected, weighted graph $G = (V, E)$ and demonstrates how classical graph traversal and link-prediction algorithms power modern "People You May Know" recommendation engines.

Instead of treating friend recommendations as a black box, Nexus Graph provides **transparent, step-by-step algorithmic observability**:
- Models users as vertices and friendships as canonical weighted edges.
- Executes **Breadth-First Search (BFS)**, **Depth-First Search (DFS)**, **Dijkstra's Shortest Path**, and **Adamic-Adar Index** in real time.
- Animates the **FIFO Queue**, **LIFO Stack**, and **Binary Min-Heap** frontier states directly on an interactive 2D graph canvas.
- Ranks friend suggestions by hop distance, mutual friends, Jaccard similarity, and Adamic-Adar score.
- Syncs graph mutations and traversal telemetry to **Supabase PostgreSQL** (with seamless local DS sandbox fallback).

---

## 🎯 Key Problem & Solution

| Graph &amp; DS Challenge | Nexus Graph Solution |
| :--- | :--- |
| **Opaque Friend Recommendations** | **Step-by-Step Traversal Playback:** Play, pause, and step through Queue, Stack, and Min-Heap states node by node. |
| **Equal Weighting of Hyper-Hubs** | **Adamic-Adar &amp; Jaccard Scoring:** Weights rare mutual friends ($1 / \ln(\deg(w))$) higher than overly connected hubs. |
| **Ignoring Relationship Strength** | **Dijkstra's Weighted Affinity Path:** Uses a custom Binary Min-Heap with edge cost $11 - w$ to find the strongest introduction path. |
| **Duplicate Undirected Edges in SQL** | **Canonical Edge Constraint:** Enforces `user_a < user_b` and `UNIQUE(user_a, user_b)` in `supabase_schema.sql`. |
| **Static Textbook Diagrams** | **Interactive Graph Studio:** Drag nodes, switch topologies, add new users/edges, and inspect live Adjacency Lists &amp; Matrices. |

---

## ✨ Core Features

### 🔍 1. Multi-Algorithm Graph Traversal Engine
- **Breadth-First Search (BFS) — `O(V + E)`:** Uses a FIFO Queue to discover 2-hop and $k$-hop friend candidates in strict level-order, guaranteeing minimum hop distance.
- **Depth-First Search (DFS) — `O(V + E)`:** Uses an explicit LIFO Stack to explore deep community chains and detect connected components.
- **Dijkstra's Algorithm — `O((V + E) log V)`:** Powered by a custom `MinHeap<T>` priority queue to compute optimal weighted introduction paths between any source and target user.
- **Adamic-Adar &amp; Jaccard Link Prediction:** Combines mutual neighbor counts, union-intersection ratios, and inverse-log degree weighting to rank the strongest friend suggestions.

### 🎨 2. Interactive Obsidian Graph Canvas &amp; Custom 3D UI
- **Custom 3D Glassmorphic Assets:** Features bespoke 3D icons (`icon_bfs`, `icon_dfs`, `icon_dijkstra`, `icon_mutual`, `icon_database`, `icon_analytics`) and atmospheric constellation artwork in `assets/`.
- **Live Node Dragging &amp; Hit-Testing:** Drag any vertex on the canvas to reorganize clusters, click to switch the Source user, or toggle Target Picking mode to inspect shortest paths.
- **Animated Traversal Playback HUD:** Step forward, step backward, replay, or auto-animate every discovery step while watching the live Queue/Stack/Min-Heap snapshot update.

### 🧮 3. Live Data Structures &amp; SQL Inspector
- **Adjacency List Viewer:** Inspect every vertex's sorted neighbor list and edge weights in real time.
- **Adjacency Matrix Heatmap:** View the live $N \times N$ symmetric weight matrix across all users.
- **Complexity &amp; Recursive CTE Reference:** Compare time/space complexities alongside the PostgreSQL `WITH RECURSIVE` BFS query.

### 🗄️ 4. Single-File Supabase PostgreSQL Backend (`supabase_schema.sql`)
- **Normalized Graph Tables:** `graph_users` (vertices), `friendships` (canonical undirected weighted edges), and `traversal_runs` (execution telemetry).
- **Server-Side Recursive CTE RPC:** Includes `suggest_friends_bfs(p_source_id, p_max_depth)` for SQL-level graph traversal.
- **Pre-Seeded Network:** Ships with an 18-node, 29-edge realistic tech &amp; research social network.

---

## 🧰 Technology Stack

| Component | Technology | Version / Description |
| :--- | :--- | :--- |
| **Web Framework** | [Flutter Web](https://flutter.dev/) | 3.38.5 (Channel Stable) |
| **Language** | [Dart](https://dart.dev/) | 3.10.4 |
| **Graph Engine** | Custom Dart DS Library | Adjacency List, Adjacency Matrix, FIFO Queue, LIFO Stack, Binary Min-Heap |
| **Backend &amp; DB** | [Supabase](https://supabase.com/) | PostgreSQL 17, Row-Level Security (RLS), Recursive CTE RPCs |
| **Typography** | [Google Fonts](https://pub.dev/packages/google_fonts) | Space Grotesk, Inter, JetBrains Mono |
| **Hosting &amp; CI/CD** | [Vercel](https://vercel.com/) | Automated Flutter Web release build (`vercel.json`) |

---

## 🏗️ System Architecture

```text
┌──────────────────────────────────────────────────────────────────────────────────┐
│                             PRESENTATION LAYER (UI/UX)                           │
│  • Interactive Graph Canvas (CustomPainter)  • Step-by-Step Playback HUD         │
│  • Ranked Friend Suggestions Panel           • Adjacency List & Matrix Inspector │
│  • Graph Studio Dialogs (Add Node / Edge)    • Custom 3D Glassmorphic Icons       │
└────────────────────────────────────────┬─────────────────────────────────────────┘
                                         │
                                         ▼
┌──────────────────────────────────────────────────────────────────────────────────┐
│                      DATA STRUCTURES & ALGORITHMS ENGINE                         │
│  • SocialGraphEngine (Adjacency List + Matrix)  • Binary Min-Heap Priority Queue │
│  • BFS (FIFO Queue) & DFS (LIFO Stack)          • Dijkstra Weighted Shortest Path│
│  • Adamic-Adar Index & Jaccard Similarity       • Connected Components Counter   │
└───────────────────────┬──────────────────────────────────┬───────────────────────┘
                        │                                  │
                        ▼                                  ▼
┌───────────────────────────────────────┐  ┌───────────────────────────────────────┐
│      LOCAL DS SANDBOX FALLBACK        │  │       SUPABASE CLOUD POSTGRESQL       │
│  • 18-Node Tech & Research Preset     │  │  • graph_users & friendships tables   │
│  • 8-Node Campus Bridge Preset        │  │  • Canonical user_a < user_b edges    │
│  • Zero-config instant interactivity  │  │  • suggest_friends_bfs() Recursive CTE│
└───────────────────────────────────────┘  └───────────────────────────────────────┘
```

---

## 📂 Project Structure

```text
nexus-graph/
├── assets/
│   ├── icons/                 # Custom 3D glassmorphic algorithm & telemetry icons
│   └── images/                # 3D Nexus Graph logo & atmospheric constellation backdrop
├── lib/
│   ├── core/
│   │   ├── config/            # AppConfig (SUPABASE_URL & SUPABASE_ANON_KEY dart-defines)
│   │   ├── data/              # SeedGraphData & preset network topologies
│   │   ├── graph/             # SocialGraphEngine, MinHeap, BFS, DFS, Dijkstra, Adamic-Adar
│   │   ├── models/            # GraphUser, GraphEdge, TraversalStep, FriendSuggestion
│   │   ├── services/          # GraphRepository (Supabase + local sandbox fallback)
│   │   └── theme/             # NexusColors & NexusTheme (Obsidian + Cyan/Violet)
│   ├── features/
│   │   └── visualizer/
│   │       ├── nexus_dashboard_page.dart
│   │       └── widgets/       # InteractiveGraphCanvas, SuggestionsPanel, DsInspectorSheet
│   ├── shared/
│   │   └── widgets/           # NexusIcon 3D asset renderer
│   └── main.dart              # App entry point & conditional Supabase initialization
├── test/
│   └── widget_test.dart       # Unit tests for BFS, DFS, Dijkstra, and MinHeap
├── web/                       # Web shell, dark splash loader, manifest, icons
├── supabase_schema.sql        # Single-file PostgreSQL schema, RLS, RPC, and seed data
├── vercel.json                # Vercel Flutter Web build & SPA rewrite configuration
├── pubspec.yaml               # Dependencies and asset manifest
└── README.md                  # Project documentation
```

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (`>= 3.38.0`)
- [Dart SDK](https://dart.dev/get-started) (`>= 3.10.0`)
- Chrome or any modern browser for Flutter Web

### 1. Clone the Repository
```bash
git clone https://github.com/nithrium/nexus-graph.git
cd nexus-graph
```

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Run Locally
```bash
# Run in Local DS Sandbox mode (zero setup required)
flutter run -d chrome

# Or connect to your Supabase project
flutter run -d chrome \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_SUPABASE_ANON_KEY
```

### 4. Run Unit Tests &amp; Release Build
```bash
flutter analyze
flutter test
flutter build web --release
```

---

## 🗄️ Supabase SQL Schema Setup

1. Open your [Supabase Dashboard](https://supabase.com/dashboard) and navigate to **SQL Editor**.
2. Copy the entire contents of [`supabase_schema.sql`](supabase_schema.sql) and click **Run**.
3. This single file creates:
   - `public.graph_users` (vertices)
   - `public.friendships` (undirected weighted edges with `user_a < user_b` canonical check)
   - `public.traversal_runs` (algorithm telemetry log)
   - Row-Level Security (RLS) policies &amp; indexes
   - `public.suggest_friends_bfs(uuid, integer)` Recursive CTE function
   - 18 realistic user nodes &amp; 29 weighted friendships

---

## ▲ Deploying to Vercel

This repository includes a pre-configured `vercel.json` that clones Flutter `stable` and builds the release web bundle:
1. Import `nithrium/nexus-graph` into [Vercel](https://vercel.com/new).
2. *(Optional)* Add `SUPABASE_URL` and `SUPABASE_ANON_KEY` under **Project Settings → Environment Variables**.
3. Deploy — Vercel automatically builds `build/web` and serves the SPA.

---

## 🔒 Security &amp; Data Integrity

- **Canonical Undirected Edges:** `CHECK (user_a <> user_b)` and `CHECK (user_a < user_b)` prevent self-loops and duplicate bidirectional rows in PostgreSQL.
- **Row-Level Security (RLS):** Enabled on all exposed `public` tables with explicit `GRANT` permissions and `SECURITY INVOKER` on RPC functions.
- **Zero Hardcoded Secrets:** Supabase credentials are injected strictly at build time via `--dart-define`.

---

## 🔮 Future Enhancements

- Community detection via Louvain / Girvan-Newman modularity clustering.
- Force-directed spring physics simulation (`Fruchterman-Reingold`) auto-layout toggle.
- Real-time collaborative graph editing using Supabase Realtime Postgres Changes.

---

## 🤝 Contributing

Contributions are welcome! Feel free to open an issue or submit a pull request for new graph algorithms or visualization modes.

---

## 📄 License

This project is licensed under the MIT License.

---

## 👥 Project Details &amp; Team

- **Live Production Website:** [https://nexus-graph.duckdns.org](https://nexus-graph.duckdns.org) ([Vercel Mirror](https://nexus-graph-rho.vercel.app))
- **Author:** Nitin Mahadev B K ([`nithrium`](https://github.com/nithrium))
- **Institution:** Vidyavardhaka College of Engineering (VVCE) — Computer Science &amp; Engineering
- **Subject:** Data Structures (DS) — Social Network Friend Suggestion &amp; Graph Traversal
