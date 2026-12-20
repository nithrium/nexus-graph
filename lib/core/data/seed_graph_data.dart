import '../models/graph_models.dart';

class GraphTopologyPreset {
  final String name;
  final String subtitle;
  final List<GraphUser> users;
  final List<GraphEdge> edges;

  const GraphTopologyPreset({
    required this.name,
    required this.subtitle,
    required this.users,
    required this.edges,
  });
}

class SeedGraphData {
  static GraphTopologyPreset defaultNetwork() {
    return GraphTopologyPreset(
      name: 'Tech & Research Network',
      subtitle: '18 nodes • 29 weighted edges • 4 communities',
      users: _defaultUsers(),
      edges: _defaultEdges(),
    );
  }

  static GraphTopologyPreset campusBridgeNetwork() {
    final users = [
      GraphUser(id: 'c1', handle: 'nisha_cs', displayName: 'Nisha Gowda', roleTitle: 'CSE Lead', community: 'CSE Lab', interests: ['DSA', 'Flutter', 'AI'], avatarHue: 190, posX: 0.22, posY: 0.35),
      GraphUser(id: 'c2', handle: 'rahul_ds', displayName: 'Rahul Shetty', roleTitle: 'Algo Club', community: 'CSE Lab', interests: ['Graphs', 'C++', 'CP'], avatarHue: 205, posX: 0.14, posY: 0.56),
      GraphUser(id: 'c3', handle: 'pooja_ml', displayName: 'Pooja Hegde', roleTitle: 'ML Club', community: 'CSE Lab', interests: ['Python', 'DSA', 'Vision'], avatarHue: 260, posX: 0.30, posY: 0.62),
      GraphUser(id: 'c4', handle: 'aditya_bridge', displayName: 'Aditya Rao', roleTitle: 'Hackathon Host', community: 'Bridge Node', interests: ['Product', 'Design', 'DSA'], avatarHue: 45, posX: 0.50, posY: 0.48),
      GraphUser(id: 'c5', handle: 'maya_ux', displayName: 'Maya Kulkarni', roleTitle: 'Design Lead', community: 'Design Studio', interests: ['UI/UX', '3D', 'Motion'], avatarHue: 320, posX: 0.72, posY: 0.32),
      GraphUser(id: 'c6', handle: 'sanjay_web', displayName: 'Sanjay Verma', roleTitle: 'WebGL Dev', community: 'Design Studio', interests: ['Shaders', 'Three.js', 'Flutter'], avatarHue: 165, posX: 0.82, posY: 0.52),
      GraphUser(id: 'c7', handle: 'riya_cloud', displayName: 'Riya Nair', roleTitle: 'Cloud Lead', community: 'Design Studio', interests: ['Supabase', 'Vercel', 'Go'], avatarHue: 145, posX: 0.68, posY: 0.68),
      GraphUser(id: 'c8', handle: 'varun_sec', displayName: 'Varun Bhat', roleTitle: 'CTF Captain', community: 'Cyber Guild', interests: ['Crypto', 'Network', 'Linux'], avatarHue: 15, posX: 0.50, posY: 0.18),
    ];

    final edges = [
      const GraphEdge(id: 'ce1', userA: 'c1', userB: 'c2', weight: 9, sharedContext: 'DSA Lab'),
      const GraphEdge(id: 'ce2', userA: 'c1', userB: 'c3', weight: 8, sharedContext: 'AI Project'),
      const GraphEdge(id: 'ce3', userA: 'c2', userB: 'c3', weight: 7, sharedContext: 'ICPC Team'),
      const GraphEdge(id: 'ce4', userA: 'c1', userB: 'c4', weight: 8, sharedContext: 'Hackathon'),
      const GraphEdge(id: 'ce5', userA: 'c3', userB: 'c4', weight: 6, sharedContext: 'Tech Fest'),
      const GraphEdge(id: 'ce6', userA: 'c4', userB: 'c5', weight: 9, sharedContext: 'Design Sprint'),
      const GraphEdge(id: 'ce7', userA: 'c4', userB: 'c7', weight: 7, sharedContext: 'Infra Team'),
      const GraphEdge(id: 'ce8', userA: 'c5', userB: 'c6', weight: 9, sharedContext: 'Creative Coding'),
      const GraphEdge(id: 'ce9', userA: 'c6', userB: 'c7', weight: 8, sharedContext: 'Deployments'),
      const GraphEdge(id: 'ce10', userA: 'c5', userB: 'c7', weight: 6, sharedContext: 'Portfolio'),
      const GraphEdge(id: 'ce11', userA: 'c4', userB: 'c8', weight: 5, sharedContext: 'Security Audit'),
    ];

    return GraphTopologyPreset(
      name: 'Campus Bridge Graph',
      subtitle: '8 nodes • 11 edges • Articulation Bridge Demo',
      users: users,
      edges: edges,
    );
  }

  static List<GraphUser> _defaultUsers() => [
        GraphUser(id: '00000000-0000-0000-0000-000000000001', handle: 'aarav_k', displayName: 'Aarav Kulkarni', roleTitle: 'Systems Architect', community: 'AI & Systems', interests: ['Graphs', 'Rust', 'Distributed DB'], avatarHue: 190, posX: 0.50, posY: 0.48),
        GraphUser(id: '00000000-0000-0000-0000-000000000002', handle: 'diya_m', displayName: 'Diya Menon', roleTitle: 'ML Research Lead', community: 'AI & Systems', interests: ['GNNs', 'PyTorch', 'NLP'], avatarHue: 265, posX: 0.34, posY: 0.35),
        GraphUser(id: '00000000-0000-0000-0000-000000000003', handle: 'rohan_v', displayName: 'Rohan Verma', roleTitle: 'Flutter Engineer', community: 'Mobile & Design', interests: ['Dart', 'Shaders', 'UX'], avatarHue: 160, posX: 0.65, posY: 0.34),
        GraphUser(id: '00000000-0000-0000-0000-000000000004', handle: 'ananya_s', displayName: 'Ananya Sharma', roleTitle: 'Product Designer', community: 'Mobile & Design', interests: ['Figma', 'Motion', '3D UI'], avatarHue: 320, posX: 0.52, posY: 0.22),
        GraphUser(id: '00000000-0000-0000-0000-000000000005', handle: 'kabir_r', displayName: 'Kabir Rao', roleTitle: 'Backend Lead', community: 'Cloud & Data', interests: ['Postgres', 'Go', 'Kubernetes'], avatarHue: 210, posX: 0.32, posY: 0.62),
        GraphUser(id: '00000000-0000-0000-0000-000000000006', handle: 'meera_n', displayName: 'Meera Nair', roleTitle: 'Data Scientist', community: 'Cloud & Data', interests: ['Graph Theory', 'SQL', 'Python'], avatarHue: 145, posX: 0.66, posY: 0.64),
        GraphUser(id: '00000000-0000-0000-0000-000000000007', handle: 'vikram_b', displayName: 'Vikram Bhat', roleTitle: 'Security Researcher', community: 'Cyber & Infra', interests: ['Zero Trust', 'Crypto', 'Linux'], avatarHue: 35, posX: 0.18, posY: 0.45),
        GraphUser(id: '00000000-0000-0000-0000-000000000008', handle: 'sneha_p', displayName: 'Sneha Patel', roleTitle: 'AI Product Manager', community: 'AI & Systems', interests: ['LLMs', 'Strategy', 'Analytics'], avatarHue: 285, posX: 0.24, posY: 0.20),
        GraphUser(id: '00000000-0000-0000-0000-000000000009', handle: 'arjun_d', displayName: 'Arjun Desai', roleTitle: 'Graphics Programmer', community: 'Mobile & Design', interests: ['WebGL', 'C++', 'Canvas'], avatarHue: 180, posX: 0.80, posY: 0.24),
        GraphUser(id: '00000000-0000-0000-0000-000000000010', handle: 'ishita_g', displayName: 'Ishita Gupta', roleTitle: 'DevOps Engineer', community: 'Cloud & Data', interests: ['Terraform', 'Supabase', 'CI/CD'], avatarHue: 230, posX: 0.20, posY: 0.78),
        GraphUser(id: '00000000-0000-0000-0000-000000000011', handle: 'karthik_j', displayName: 'Karthik Joshi', roleTitle: 'Algorithms Mentor', community: 'AI & Systems', interests: ['Dijkstra', 'Trees', 'CP'], avatarHue: 50, posX: 0.48, posY: 0.82),
        GraphUser(id: '00000000-0000-0000-0000-000000000012', handle: 'priya_i', displayName: 'Priya Iyer', roleTitle: 'UX Researcher', community: 'Mobile & Design', interests: ['Accessibility', 'Design Systems'], avatarHue: 340, posX: 0.78, posY: 0.48),
        GraphUser(id: '00000000-0000-0000-0000-000000000013', handle: 'dev_k', displayName: 'Devansh Kapoor', roleTitle: 'Quant Developer', community: 'Cloud & Data', interests: ['C++', 'Time Series', 'Math'], avatarHue: 195, posX: 0.76, posY: 0.80),
        GraphUser(id: '00000000-0000-0000-0000-000000000014', handle: 'tara_c', displayName: 'Tara Chatterjee', roleTitle: 'Robotics Engineer', community: 'AI & Systems', interests: ['ROS2', 'SLAM', 'Pathfinding'], avatarHue: 120, posX: 0.12, posY: 0.28),
        GraphUser(id: '00000000-0000-0000-0000-000000000015', handle: 'nikhil_t', displayName: 'Nikhil Tiwari', roleTitle: 'Database Internals', community: 'Cloud & Data', interests: ['B-Trees', 'WAL', 'Postgres'], avatarHue: 250, posX: 0.42, posY: 0.72),
        GraphUser(id: '00000000-0000-0000-0000-000000000016', handle: 'zoya_a', displayName: 'Zoya Ahmed', roleTitle: 'Creative Technologist', community: 'Mobile & Design', interests: ['AR', 'Flutter', 'Generative Art'], avatarHue: 300, posX: 0.88, posY: 0.36),
        GraphUser(id: '00000000-0000-0000-0000-000000000017', handle: 'siddharth', displayName: 'Siddharth Hegde', roleTitle: 'Network Analyst', community: 'Cyber & Infra', interests: ['BGP', 'Packet Flow', 'Graph'], avatarHue: 15, posX: 0.10, posY: 0.62),
        GraphUser(id: '00000000-0000-0000-0000-000000000018', handle: 'kavya_l', displayName: 'Kavya Lokesh', roleTitle: 'Full-Stack Lead', community: 'Mobile & Design', interests: ['TypeScript', 'Supabase', 'Vercel'], avatarHue: 170, posX: 0.62, posY: 0.14),
      ];

  static List<GraphEdge> _defaultEdges() => const [
        GraphEdge(id: 'e1', userA: '00000000-0000-0000-0000-000000000001', userB: '00000000-0000-0000-0000-000000000002', weight: 9, sharedContext: 'AI Research Lab'),
        GraphEdge(id: 'e2', userA: '00000000-0000-0000-0000-000000000001', userB: '00000000-0000-0000-0000-000000000003', weight: 8, sharedContext: 'Hackathon Co-Founders'),
        GraphEdge(id: 'e3', userA: '00000000-0000-0000-0000-000000000001', userB: '00000000-0000-0000-0000-000000000005', weight: 7, sharedContext: 'Systems Reading Group'),
        GraphEdge(id: 'e4', userA: '00000000-0000-0000-0000-000000000002', userB: '00000000-0000-0000-0000-000000000004', weight: 6, sharedContext: 'Design x AI Workshop'),
        GraphEdge(id: 'e5', userA: '00000000-0000-0000-0000-000000000002', userB: '00000000-0000-0000-0000-000000000007', weight: 5, sharedContext: 'Security Seminar'),
        GraphEdge(id: 'e6', userA: '00000000-0000-0000-0000-000000000002', userB: '00000000-0000-0000-0000-000000000008', weight: 9, sharedContext: 'ML Product Sync'),
        GraphEdge(id: 'e7', userA: '00000000-0000-0000-0000-000000000003', userB: '00000000-0000-0000-0000-000000000004', weight: 9, sharedContext: 'Flutter Design Team'),
        GraphEdge(id: 'e8', userA: '00000000-0000-0000-0000-000000000003', userB: '00000000-0000-0000-0000-000000000006', weight: 6, sharedContext: 'Data Viz Project'),
        GraphEdge(id: 'e9', userA: '00000000-0000-0000-0000-000000000003', userB: '00000000-0000-0000-0000-000000000009', weight: 8, sharedContext: 'Shader Jam'),
        GraphEdge(id: 'e10', userA: '00000000-0000-0000-0000-000000000003', userB: '00000000-0000-0000-0000-000000000012', weight: 7, sharedContext: 'Mobile Guild'),
        GraphEdge(id: 'e11', userA: '00000000-0000-0000-0000-000000000004', userB: '00000000-0000-0000-0000-000000000008', weight: 7, sharedContext: 'Product Critiques'),
        GraphEdge(id: 'e12', userA: '00000000-0000-0000-0000-000000000004', userB: '00000000-0000-0000-0000-000000000018', weight: 8, sharedContext: 'Web Studio'),
        GraphEdge(id: 'e13', userA: '00000000-0000-0000-0000-000000000005', userB: '00000000-0000-0000-0000-000000000006', weight: 8, sharedContext: 'Analytics Pipeline'),
        GraphEdge(id: 'e14', userA: '00000000-0000-0000-0000-000000000005', userB: '00000000-0000-0000-0000-000000000007', weight: 6, sharedContext: 'Infra Hardening'),
        GraphEdge(id: 'e15', userA: '00000000-0000-0000-0000-000000000005', userB: '00000000-0000-0000-0000-000000000010', weight: 9, sharedContext: 'Cloud Native Ops'),
        GraphEdge(id: 'e16', userA: '00000000-0000-0000-0000-000000000005', userB: '00000000-0000-0000-0000-000000000015', weight: 8, sharedContext: 'Postgres Internals'),
        GraphEdge(id: 'e17', userA: '00000000-0000-0000-0000-000000000006', userB: '00000000-0000-0000-0000-000000000011', weight: 8, sharedContext: 'Graph Theory Club'),
        GraphEdge(id: 'e18', userA: '00000000-0000-0000-0000-000000000006', userB: '00000000-0000-0000-0000-000000000012', weight: 5, sharedContext: 'User Telemetry'),
        GraphEdge(id: 'e19', userA: '00000000-0000-0000-0000-000000000006', userB: '00000000-0000-0000-0000-000000000013', weight: 9, sharedContext: 'Quant Modeling'),
        GraphEdge(id: 'e20', userA: '00000000-0000-0000-0000-000000000007', userB: '00000000-0000-0000-0000-000000000014', weight: 6, sharedContext: 'Embedded Security'),
        GraphEdge(id: 'e21', userA: '00000000-0000-0000-0000-000000000007', userB: '00000000-0000-0000-0000-000000000017', weight: 9, sharedContext: 'Cyber Defense CTF'),
        GraphEdge(id: 'e22', userA: '00000000-0000-0000-0000-000000000008', userB: '00000000-0000-0000-0000-000000000014', weight: 7, sharedContext: 'Autonomous Agents'),
        GraphEdge(id: 'e23', userA: '00000000-0000-0000-0000-000000000009', userB: '00000000-0000-0000-0000-000000000016', weight: 9, sharedContext: 'Generative Shaders'),
        GraphEdge(id: 'e24', userA: '00000000-0000-0000-0000-000000000009', userB: '00000000-0000-0000-0000-000000000018', weight: 6, sharedContext: 'Canvas WebGL'),
        GraphEdge(id: 'e25', userA: '00000000-0000-0000-0000-000000000010', userB: '00000000-0000-0000-0000-000000000015', weight: 7, sharedContext: 'DB Reliability'),
        GraphEdge(id: 'e26', userA: '00000000-0000-0000-0000-000000000010', userB: '00000000-0000-0000-0000-000000000017', weight: 6, sharedContext: 'Network Mesh'),
        GraphEdge(id: 'e27', userA: '00000000-0000-0000-0000-000000000011', userB: '00000000-0000-0000-0000-000000000013', weight: 7, sharedContext: 'Competitive Coding'),
        GraphEdge(id: 'e28', userA: '00000000-0000-0000-0000-000000000011', userB: '00000000-0000-0000-0000-000000000015', weight: 8, sharedContext: 'B-Tree Algorithms'),
        GraphEdge(id: 'e29', userA: '00000000-0000-0000-0000-000000000012', userB: '00000000-0000-0000-0000-000000000016', weight: 8, sharedContext: 'Interactive Art'),
      ];
}
