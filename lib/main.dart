import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

const ink = Color(0xFF141414);
const purple = Color(0xFFB29EFF);
const sage = Color(0xFFC6D7C6);
const lime = Color(0xFFF1FFA8);
const coral = Color(0xFFFF6868);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CampusAbroad',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: purple, brightness: Brightness.dark)
            .copyWith(primary: purple, onPrimary: ink, surface: ink, onSurface: Colors.white),
        scaffoldBackgroundColor: ink,
        appBarTheme: const AppBarTheme(
          backgroundColor: ink,
          surfaceTintColor: Colors.transparent,
          titleTextStyle: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        navigationBarTheme: const NavigationBarThemeData(
          backgroundColor: ink,
          indicatorColor: Color(0xFF2E2A45),
        ),
      ),
      home: const LoginScreen(),
    );
  }
}

// ---------------- SAMPLE DATA (all fictional; replace with a backend later) ----

class Opportunity {
  const Opportunity({
    required this.title,
    required this.org,
    required this.location,
    required this.country,
    required this.type,
    required this.deadline,
    required this.about,
    required this.prerequisites,
    required this.steps,
  });

  final String title, org, location, country, type, about;
  final DateTime deadline;
  final List<String> prerequisites, steps;
}

final opportunities = <Opportunity>[
  Opportunity(
    title: 'Software Engineering Intern',
    org: 'Sakura Systems (sample)',
    location: 'Tokyo',
    country: 'Japan',
    type: 'Internship',
    deadline: DateTime(2027, 1, 20),
    about: '3-month summer internship on a backend team.',
    prerequisites: ['2nd or 3rd year B.Tech', 'Java or Python', 'Data structures', 'Git'],
    steps: ['Prepare a one-page resume', 'Submit the online form', 'Coding test', 'Video interview'],
  ),
  Opportunity(
    title: 'AI Research Assistant',
    org: 'Rhine ML Lab (sample)',
    location: 'Munich',
    country: 'Germany',
    type: 'Research Lab',
    deadline: DateTime(2027, 2, 5),
    about: '6-month research position in computer vision.',
    prerequisites: ['Python and PyTorch', 'Linear algebra and probability', 'One ML project'],
    steps: ['Read two recent lab papers', 'Email CV and statement of interest', 'Technical discussion'],
  ),
  Opportunity(
    title: 'Junior Web Developer',
    org: 'Maple Apps (sample)',
    location: 'Toronto',
    country: 'Canada',
    type: 'Job',
    deadline: DateTime(2027, 1, 8),
    about: 'Entry-level full-stack role for final-year students.',
    prerequisites: ['HTML, CSS, JavaScript', 'React', 'REST APIs', 'Portfolio'],
    steps: ['Apply with resume and portfolio', 'Take-home task', 'Two interviews', 'Work permit process'],
  ),
  Opportunity(
    title: 'Data Analyst Intern',
    org: 'Harbour Analytics (sample)',
    location: 'Singapore',
    country: 'Singapore',
    type: 'Internship',
    deadline: DateTime(2027, 3, 1),
    about: '10-week internship building dashboards and reports.',
    prerequisites: ['SQL', 'Excel', 'Python (pandas)', 'Basic statistics'],
    steps: ['Submit resume online', 'SQL assessment', 'Case interview'],
  ),
];

const roadmaps = <String, List<String>>{
  'Software Developer': [
    'Learn one language well (Java, Python or C++)',
    'Data structures and algorithms',
    'Git and GitHub',
    'Databases and SQL',
    'Build two projects',
    'Practise mock interviews',
  ],
  'AI / ML Researcher': [
    'Python, NumPy, pandas',
    'Linear algebra, calculus, probability',
    'Core machine learning',
    'Deep learning with PyTorch',
    'Reproduce one research paper',
    'Write up your results',
  ],
  'Web Developer': [
    'HTML, CSS, JavaScript',
    'A framework such as React',
    'Backend and REST APIs',
    'Databases',
    'Deploy a portfolio site',
  ],
  'Data Analyst': [
    'Excel',
    'SQL',
    'Python or R',
    'Statistics basics',
    'Power BI or Tableau',
    'Publish a case study',
  ],
};

const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
String fmt(DateTime d) => '${d.day} ${months[d.month - 1]} ${d.year}';

// ---------------- APP SHELL (holds in-memory state) ----------------

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, this.email});

  final String? email; // null means guest

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int tab = 0;
  String exploreType = 'All';
  int exploreVisit = 0; // bumping this re-applies the chosen category
  bool alertsSeen = false;
  final saved = <Opportunity>{};
  final applied = <Opportunity>{};
  final done = <String>{}; // completed roadmap steps

  void open(Opportunity o) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailScreen(
          item: o,
          isSaved: saved.contains(o),
          isApplied: applied.contains(o),
          onSave: (value) => setState(() => value ? saved.add(o) : saved.remove(o)),
          onApplied: () => setState(() => applied.add(o)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const titles = ['Home', 'Explore', 'Alerts', 'Roadmaps', 'My List'];
    final pages = [
      DashboardScreen(
        done: done,
        onOpen: open,
        onContinue: () => setState(() => tab = 3),
        onCategory: (type) => setState(() {
          exploreType = type;
          exploreVisit++;
          tab = 1;
        }),
      ),
      ExploreScreen(key: ValueKey(exploreVisit), initialType: exploreType, onOpen: open),
      AlertsScreen(onOpen: open),
      RoadmapScreen(
        done: done,
        onToggle: (key, value) => setState(() => value ? done.add(key) : done.remove(key)),
      ),
      MyListScreen(saved: saved, applied: applied, onOpen: open),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[tab]),
        actions: [
          IconButton(
            tooltip: widget.email == null ? 'Exit guest mode' : 'Log out ${widget.email}',
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const LoginScreen()),
            ),
          ),
        ],
      ),
      body: IndexedStack(index: tab, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() {
          tab = i;
          if (i == 2) alertsSeen = true;
        }),
        destinations: [
          const NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          const NavigationDestination(icon: Icon(Icons.search), label: 'Explore'),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: !alertsSeen,
              label: Text('${opportunities.length}'),
              child: const Icon(Icons.notifications_outlined),
            ),
            label: 'Alerts',
          ),
          const NavigationDestination(icon: Icon(Icons.map_outlined), label: 'Roadmaps'),
          const NavigationDestination(icon: Icon(Icons.bookmark_outline), label: 'My List'),
        ],
      ),
    );
  }
}

// ---------------- LOGIN (demo only: no real authentication) ----------------

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final formKey = GlobalKey<FormState>();
  final email = TextEditingController();
  final password = TextEditingController();
  bool hidden = true;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  void enter(String? user) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => HomeShell(email: user)),
    );
  }

  void logIn() {
    if (formKey.currentState!.validate()) enter(email.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.public, size: 72, color: purple),
                  const SizedBox(height: 8),
                  Text(
                    'CampusAbroad',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 32),
                  TextFormField(
                    controller: email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch((v ?? '').trim())
                        ? null
                        : 'Enter a valid email',
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: password,
                    obscureText: hidden,
                    onFieldSubmitted: (_) => logIn(),
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.lock_outline),
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: Icon(hidden ? Icons.visibility : Icons.visibility_off),
                        onPressed: () => setState(() => hidden = !hidden),
                      ),
                    ),
                    validator: (v) => (v ?? '').length >= 6 ? null : 'At least 6 characters',
                  ),
                  const SizedBox(height: 24),
                  FilledButton(onPressed: logIn, child: const Text('Log in')),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () => enter(null),
                    child: const Text('Continue as guest'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------- SCREENS ----------------

class ColorTile extends StatelessWidget {
  const ColorTile({
    super.key,
    required this.color,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final Color color;
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(backgroundColor: ink, child: Icon(icon, color: Colors.white)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(color: ink, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(subtitle, style: const TextStyle(color: ink)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

IconData typeIcon(String type) => switch (type) {
      'Job' => Icons.work_outline,
      'Research Lab' => Icons.science_outlined,
      _ => Icons.school_outlined,
    };

Color typeColor(String type) => switch (type) {
      'Job' => lime,
      'Research Lab' => purple,
      _ => sage,
    };

class OpportunityCard extends StatelessWidget {
  const OpportunityCard({super.key, required this.item, required this.onTap});

  final Opportunity item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ColorTile(
      color: typeColor(item.type),
      icon: typeIcon(item.type),
      title: item.title,
      subtitle: '${item.org}\n${item.location}, ${item.country}\nApply by ${fmt(item.deadline)}',
      onTap: onTap,
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 10),
      child: Text(text, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
    );
  }
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.done,
    required this.onOpen,
    required this.onContinue,
    required this.onCategory,
  });

  final Set<String> done;
  final void Function(Opportunity) onOpen;
  final VoidCallback onContinue;
  final void Function(String) onCategory;

  int completed(String name) => roadmaps[name]!.where((s) => done.contains('$name|$s')).length;

  double progress(String name) => completed(name) / roadmaps[name]!.length;

  @override
  Widget build(BuildContext context) {
    // Feature the roadmap the student is furthest along in.
    final current = roadmaps.keys.reduce((a, b) => progress(b) > progress(a) ? b : a);
    final started = completed(current) > 0;
    final today = DateUtils.dateOnly(DateTime.now());
    final closing = opportunities.where((o) => !o.deadline.isBefore(today)).toList()
      ..sort((a, b) => a.deadline.compareTo(b.deadline));

    return ListView(
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: purple, borderRadius: BorderRadius.circular(28)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                  child: Text(
                    started ? 'In progress' : 'Start here',
                    style: const TextStyle(color: ink, fontSize: 12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '$current roadmap',
                style: const TextStyle(color: ink, fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              LinearProgressIndicator(
                value: progress(current),
                minHeight: 8,
                color: ink,
                backgroundColor: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: ink,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: onContinue,
                icon: const Icon(Icons.play_arrow),
                label: Text(started ? 'Continue roadmap' : 'Start roadmap'),
              ),
            ],
          ),
        ),
        const SectionTitle('Browse by type'),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 11),
          child: Row(
            children: [
              for (final t in ['Internship', 'Job', 'Research Lab'])
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: Material(
                    color: typeColor(t),
                    borderRadius: BorderRadius.circular(24),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => onCategory(t),
                      child: Container(
                        width: 140,
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              backgroundColor: Colors.white70,
                              child: Icon(typeIcon(t), color: ink),
                            ),
                            const SizedBox(height: 20),
                            Text(t, style: const TextStyle(color: ink, fontSize: 16)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SectionTitle('Closing soon'),
        for (final o in closing.take(3))
          ColorTile(
            color: coral,
            icon: Icons.timer_outlined,
            title: o.title,
            subtitle: '${o.country} · ${o.deadline.difference(today).inDays} days left',
            onTap: () => onOpen(o),
          ),
      ],
    );
  }
}

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key, required this.onOpen, this.initialType = 'All'});

  final String initialType;

  final void Function(Opportunity) onOpen;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  String query = '';
  late String type = widget.initialType;

  @override
  Widget build(BuildContext context) {
    final results = opportunities.where((o) {
      final text = '${o.title} ${o.org} ${o.location} ${o.country} ${o.prerequisites.join(' ')}';
      return (type == 'All' || o.type == type) &&
          text.toLowerCase().contains(query.trim().toLowerCase());
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            style: const TextStyle(color: ink),
            cursorColor: ink,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              prefixIcon: const Icon(Icons.search, color: ink),
              hintText: 'Search role, country or skill',
              hintStyle: const TextStyle(color: Colors.black45),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(32),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (v) => setState(() => query = v),
          ),
        ),
        Wrap(
          spacing: 8,
          children: [
            for (final t in ['All', 'Internship', 'Job', 'Research Lab'])
              ChoiceChip(
                label: Text(t),
                selected: type == t,
                onSelected: (_) => setState(() => type = t),
              ),
          ],
        ),
        Expanded(
          child: results.isEmpty
              ? const Center(child: Text('No matches. Try another search.'))
              : ListView(
                  children: [
                    for (final o in results)
                      OpportunityCard(item: o, onTap: () => widget.onOpen(o)),
                  ],
                ),
        ),
      ],
    );
  }
}

class DetailScreen extends StatefulWidget {
  const DetailScreen({
    super.key,
    required this.item,
    required this.isSaved,
    required this.isApplied,
    required this.onSave,
    required this.onApplied,
  });

  final Opportunity item;
  final bool isSaved, isApplied;
  final void Function(bool) onSave;
  final VoidCallback onApplied;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late bool saved = widget.isSaved;
  late bool applied = widget.isApplied;

  Widget heading(String text) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 8),
        child: Text(text, style: Theme.of(context).textTheme.titleMedium),
      );

  @override
  Widget build(BuildContext context) {
    final o = widget.item;
    return Scaffold(
      appBar: AppBar(
        title: Text(o.type),
        actions: [
          IconButton(
            tooltip: 'Save',
            icon: Icon(saved ? Icons.bookmark : Icons.bookmark_outline),
            onPressed: () {
              setState(() => saved = !saved);
              widget.onSave(saved);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(o.title, style: Theme.of(context).textTheme.headlineSmall),
          Text('${o.org} · ${o.location}, ${o.country}'),
          Text('Apply by ${fmt(o.deadline)}'),
          heading('About'),
          Text(o.about),
          heading('Prerequisites'),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [for (final p in o.prerequisites) Chip(label: Text(p))],
          ),
          heading('How to apply'),
          for (var i = 0; i < o.steps.length; i++)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(child: Text('${i + 1}')),
              title: Text(o.steps[i]),
            ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: applied
                ? null
                : () {
                    setState(() => applied = true);
                    widget.onApplied();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Demo only: marked as applied, nothing was sent.')),
                    );
                  },
            child: Text(applied ? 'Applied (demo)' : 'Apply now'),
          ),
        ],
      ),
    );
  }
}

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key, required this.onOpen});

  final void Function(Opportunity) onOpen;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        for (final o in opportunities)
          ListTile(
            leading: const CircleAvatar(child: Icon(Icons.campaign_outlined)),
            title: Text('New ${o.type.toLowerCase()} in ${o.country}'),
            subtitle: Text('${o.title} · closes ${fmt(o.deadline)}'),
            onTap: () => onOpen(o),
          ),
      ],
    );
  }
}

class RoadmapScreen extends StatelessWidget {
  const RoadmapScreen({super.key, required this.done, required this.onToggle});

  final Set<String> done;
  final void Function(String, bool) onToggle;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        for (final entry in roadmaps.entries)
          ExpansionTile(
            title: Text(entry.key),
            subtitle: Text(
              '${entry.value.where((s) => done.contains('${entry.key}|$s')).length} of ${entry.value.length} done',
            ),
            children: [
              for (final step in entry.value)
                CheckboxListTile(
                  title: Text(step),
                  value: done.contains('${entry.key}|$step'),
                  onChanged: (v) => onToggle('${entry.key}|$step', v ?? false),
                ),
            ],
          ),
      ],
    );
  }
}

class MyListScreen extends StatelessWidget {
  const MyListScreen({
    super.key,
    required this.saved,
    required this.applied,
    required this.onOpen,
  });

  final Set<Opportunity> saved, applied;
  final void Function(Opportunity) onOpen;

  @override
  Widget build(BuildContext context) {
    if (saved.isEmpty && applied.isEmpty) {
      return const Center(child: Text('Saved and applied items appear here.'));
    }
    return ListView(
      children: [
        for (final section in {'Applied': applied, 'Saved': saved}.entries)
          if (section.value.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(section.key, style: Theme.of(context).textTheme.titleMedium),
            ),
            for (final o in section.value)
              OpportunityCard(item: o, onTap: () => onOpen(o)),
          ],
      ],
    );
  }
}
