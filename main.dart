import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const ErtmsApp());

class Requirement {
  final String subset, chapter, id, title, text, explanation, keyPoint;
  const Requirement({
    required this.subset,
    required this.chapter,
    required this.id,
    required this.title,
    required this.text,
    required this.explanation,
    required this.keyPoint,
  });
}

// Illustrative learning cards only. Replace these with licensed/authorized
// standards content before distributing the app.
const requirements = <Requirement>[
  Requirement(
    subset: 'Subset-026',
    chapter: 'Chapter 3 · Principles',
    id: 'DEMO-001',
    title: 'Train position reporting',
    text: 'Illustrative placeholder: a train reports position-related information to the ETCS trackside system.',
    explanation: 'Study which information is reported, when it is sent, and how the system uses it. Refer to the applicable official specification for exact wording and conditions.',
    keyPoint: 'Understand the trigger, reported data, and system response.',
  ),
  Requirement(
    subset: 'Subset-026',
    chapter: 'Chapter 4 · Modes',
    id: 'DEMO-002',
    title: 'ETCS operating modes',
    text: 'Illustrative placeholder: ETCS behaviour depends on the active operating mode and the conditions for mode transition.',
    explanation: 'For each mode, learn the driver interface, supervision behaviour, transition triggers, and any restrictions. Verify details against the official Subset.',
    keyPoint: 'Mode, entry conditions, transition, and supervision.',
  ),
  Requirement(
    subset: 'Subset-026',
    chapter: 'Chapter 5 · Supervision',
    id: 'DEMO-003',
    title: 'Speed supervision',
    text: 'Illustrative placeholder: ETCS supervises train speed against applicable speed limits and braking-related targets.',
    explanation: 'A useful study approach is to identify the target, permitted speed profile, warning/intervention thresholds, and the conditions that affect supervision.',
    keyPoint: 'Know the target and what causes warning or intervention.',
  ),
  Requirement(
    subset: 'Subset-026',
    chapter: 'Chapter 6 · Movement Authority',
    id: 'DEMO-004',
    title: 'Movement Authority',
    text: 'Illustrative placeholder: Movement Authority defines the limit up to which the train is permitted to proceed under ETCS supervision.',
    explanation: 'Study how the authority is received, displayed, supervised, extended, and terminated. The exact rules depend on the specification and operational context.',
    keyPoint: 'Authority limit, supervision, and extension conditions.',
  ),
];

class ErtmsApp extends StatelessWidget {
  const ErtmsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ERTMS Swipe Learning',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0D1119),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF56B4FF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const FeedScreen(),
    );
  }
}

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  final PageController _controller = PageController();
  Set<String> _saved = {};
  int _index = 0;
  bool _showExplanation = false;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _saved = (prefs.getStringList('saved_requirements') ?? []).toSet());
  }

  Future<void> _toggleSaved(String id) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      if (_saved.contains(id)) {
        _saved.remove(id);
      } else {
        _saved.add(id);
      }
    });
    await prefs.setStringList('saved_requirements', _saved.toList());
  }

  void _openSearch() {
    showSearch(
      context: context,
      delegate: RequirementSearchDelegate(
        onSelect: (index) {
          _controller.jumpToPage(index);
          setState(() {
            _index = index;
            _showExplanation = false;
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = requirements[_index];
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D1119),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ERTMS SWIPE LEARNING', style: TextStyle(fontSize: 13, letterSpacing: 1.3, fontWeight: FontWeight.bold)),
            Text('One requirement at a time', style: TextStyle(fontSize: 11, color: Colors.white54)),
          ],
        ),
        actions: [
          IconButton(tooltip: 'Search', onPressed: _openSearch, icon: const Icon(Icons.search)),
          IconButton(
            tooltip: 'Saved requirements',
            onPressed: () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => SavedScreen(saved: _saved, onOpen: (i) {
                Navigator.pop(context);
                _controller.jumpToPage(i);
                setState(() => _index = i);
              }),
            )),
            icon: const Icon(Icons.bookmark_outline),
          ),
        ],
      ),
      body: PageView.builder(
        controller: _controller,
        scrollDirection: Axis.vertical,
        itemCount: requirements.length,
        onPageChanged: (i) => setState(() {
          _index = i;
          _showExplanation = false;
        }),
        itemBuilder: (context, i) => RequirementCard(
          requirement: requirements[i],
          saved: _saved.contains(requirements[i].id),
          showExplanation: _showExplanation,
          onSave: () => _toggleSaved(requirements[i].id),
          onToggleExplanation: () => setState(() => _showExplanation = !_showExplanation),
          index: i,
          total: requirements.length,
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 7, 20, 12),
          child: Row(
            children: [
              const Icon(Icons.swipe_up, color: Color(0xFF56B4FF), size: 20),
              const SizedBox(width: 8),
              const Text('Swipe up for next requirement', style: TextStyle(color: Colors.white60, fontSize: 12)),
              const Spacer(),
              Text('${_index + 1} / ${requirements.length}', style: const TextStyle(color: Colors.white54, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}

class RequirementCard extends StatelessWidget {
  final Requirement requirement;
  final bool saved, showExplanation;
  final VoidCallback onSave, onToggleExplanation;
  final int index, total;

  const RequirementCard({
    super.key,
    required this.requirement,
    required this.saved,
    required this.showExplanation,
    required this.onSave,
    required this.onToggleExplanation,
    required this.index,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1B2638), Color(0xFF121A27)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: const Color(0xFF2B3A50)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                const Icon(Icons.train, color: Color(0xFF56B4FF)),
                const SizedBox(width: 10),
                Text(requirement.subset, style: const TextStyle(color: Color(0xFF8BCBFF), fontWeight: FontWeight.bold)),
                const Spacer(),
                Text(requirement.chapter, style: const TextStyle(color: Colors.white54, fontSize: 11)),
              ]),
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(color: const Color(0xFF263C57), borderRadius: BorderRadius.circular(10)),
                child: Text(requirement.id, style: const TextStyle(color: Color(0xFFB6DCFF), fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 16),
              Text(requirement.title, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, height: 1.15)),
              const SizedBox(height: 22),
              const Text('REQUIREMENT · DEMO TEXT', style: TextStyle(color: Color(0xFF56B4FF), letterSpacing: 1.2, fontSize: 11, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Text(requirement.text, style: const TextStyle(fontSize: 16, height: 1.55, color: Color(0xFFE1E7F0))),
              const SizedBox(height: 18),
              if (showExplanation) ...[
                const Divider(color: Color(0xFF35445A)),
                const Text('ENGINEERING EXPLANATION', style: TextStyle(color: Color(0xFF56B4FF), letterSpacing: 1.1, fontSize: 11, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Text(requirement.explanation, style: const TextStyle(fontSize: 14, height: 1.5)),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: const Color(0xFF263C57), borderRadius: BorderRadius.circular(14)),
                  child: Text('KEY POINT\n${requirement.keyPoint}', style: const TextStyle(height: 1.5, color: Color(0xFFB6DCFF))),
                ),
              ],
              const Spacer(),
              Row(children: [
                OutlinedButton.icon(
                  onPressed: onToggleExplanation,
                  icon: Icon(showExplanation ? Icons.expand_less : Icons.menu_book),
                  label: Text(showExplanation ? 'Hide explanation' : 'Explain'),
                ),
                const Spacer(),
                IconButton(
                  tooltip: saved ? 'Remove bookmark' : 'Bookmark',
                  onPressed: onSave,
                  icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border, color: saved ? const Color(0xFF56B4FF) : Colors.white70),
                ),
              ]),
              const SizedBox(height: 6),
              Text('Swipe vertically to move through the feed  ·  ${index + 1}/$total', style: const TextStyle(color: Colors.white38, fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }
}

class SavedScreen extends StatelessWidget {
  final Set<String> saved;
  final ValueChanged<int> onOpen;
  const SavedScreen({super.key, required this.saved, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final indices = requirements.asMap().entries.where((e) => saved.contains(e.value.id)).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Saved requirements')),
      body: indices.isEmpty
          ? const Center(child: Text('No bookmarks yet. Save a card from the feed.'))
          : ListView.builder(
              itemCount: indices.length,
              itemBuilder: (context, i) {
                final entry = indices[i];
                return ListTile(
                  leading: const Icon(Icons.bookmark, color: Color(0xFF56B4FF)),
                  title: Text(entry.value.title),
                  subtitle: Text('${entry.value.subset} · ${entry.value.id}'),
                  onTap: () => onOpen(entry.key),
                );
              },
            ),
    );
  }
}

class RequirementSearchDelegate extends SearchDelegate<void> {
  final ValueChanged<int> onSelect;
  RequirementSearchDelegate({required this.onSelect});

  @override
  String get searchFieldLabel => 'Search requirement, subset, keyword…';

  @override
  List<Widget>? buildActions(BuildContext context) => [
    IconButton(onPressed: () => query = '', icon: const Icon(Icons.clear)),
  ];

  @override
  Widget? buildLeading(BuildContext context) => IconButton(
    onPressed: () => close(context, null),
    icon: const Icon(Icons.arrow_back),
  );

  @override
  Widget buildResults(BuildContext context) => _results();

  @override
  Widget buildSuggestions(BuildContext context) => _results();

  Widget _results() {
    final matches = requirements.asMap().entries.where((entry) {
      final r = entry.value;
      final q = query.toLowerCase();
      return r.title.toLowerCase().contains(q) ||
          r.id.toLowerCase().contains(q) ||
          r.subset.toLowerCase().contains(q) ||
          r.text.toLowerCase().contains(q) ||
          r.explanation.toLowerCase().contains(q);
    }).toList();
    return ListView(
      children: matches.map((entry) => ListTile(
        title: Text(entry.value.title),
        subtitle: Text('${entry.value.subset} · ${entry.value.id}'),
        onTap: () {
          onSelect(entry.key);
          close(context, null);
        },
      )).toList(),
    );
  }
}
