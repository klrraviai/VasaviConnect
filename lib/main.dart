import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

bool _supabaseInitialized = false;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  const supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );
  const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  final supabaseKey = supabasePublishableKey.isNotEmpty
      ? supabasePublishableKey
      : supabaseAnonKey;

  if (supabaseUrl.isNotEmpty && supabaseKey.isNotEmpty) {
    await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseKey);
    _supabaseInitialized = true;
  }

  runApp(const VasaviConnectApp());
}

class VasaviConnectApp extends StatelessWidget {
  const VasaviConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    const maroon = Color(0xFF7A1E32);

    return MaterialApp(
      title: 'Vasavi Connect – Manikonda',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: maroon,
          primary: maroon,
          secondary: const Color(0xFFC69A42),
        ),
        scaffoldBackgroundColor: const Color(0xFFF8F5F1),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: maroon,
          elevation: 0,
          surfaceTintColor: Colors.white,
        ),
        cardTheme: const CardThemeData(
          color: Colors.white,
          surfaceTintColor: Colors.white,
        ),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      home: const WelcomePage(),
    );
  }
}

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF7A1E32), Color(0xFF4A1020)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 112,
                      height: 112,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFFC69A42),
                          width: 3,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        'VM',
                        style: TextStyle(
                          color: Color(0xFF7A1E32),
                          fontSize: 36,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    const Text(
                      'Vasavi Connect',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Sri Vasavi Mata Organization · Manikonda',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'A secure community prototype for members, families, events and trust administration.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white, height: 1.5),
                    ),
                    const SizedBox(height: 28),
                    SizedBox(
                      width: 220,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFC69A42),
                          foregroundColor: const Color(0xFF351018),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        onPressed: () => Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => const AppShell()),
                        ),
                        child: const Text('Enter demo app'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Demonstration mode · Synthetic data only',
                      style: TextStyle(color: Colors.white60, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;
  bool _demoMode = true;
  StreamSubscription<AuthState>? _authSubscription;

  static const _destinations = <NavigationDestination>[
    NavigationDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home),
      label: 'Home',
    ),
    NavigationDestination(
      icon: Icon(Icons.event_outlined),
      selectedIcon: Icon(Icons.event),
      label: 'Events',
    ),
    NavigationDestination(
      icon: Icon(Icons.people_outline),
      selectedIcon: Icon(Icons.people),
      label: 'Members',
    ),
    NavigationDestination(
      icon: Icon(Icons.notifications_outlined),
      selectedIcon: Icon(Icons.notifications),
      label: 'Notifications',
    ),
    NavigationDestination(
      icon: Icon(Icons.person_outline),
      selectedIcon: Icon(Icons.person),
      label: 'Profile',
    ),
  ];

  @override
  void initState() {
    super.initState();
    if (_supabaseInitialized) {
      _demoMode = Supabase.instance.client.auth.currentSession == null;
      _authSubscription = Supabase.instance.client.auth.onAuthStateChange
          .listen((data) {
            if (mounted) setState(() => _demoMode = data.session == null);
            if (mounted && data.event == AuthChangeEvent.passwordRecovery) {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ChangePasswordPage(recoveryMode: true),
                ),
              );
            }
          });
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 700;

    final pages = <Widget>[
      DashboardPage(onNavigate: _selectPage),
      const EventsPage(),
      const MembersPage(),
      const NotificationsPage(),
      const ProfilePage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: compact
            ? const Text(
                'Vasavi Connect',
                style: TextStyle(fontWeight: FontWeight.w800),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: const BoxDecoration(
                      color: Color(0xFF7A1E32),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'VM',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Vasavi Connect',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        'Sri Vasavi Mata Organization · Manikonda',
                        style: TextStyle(fontSize: 10, color: Colors.black54),
                      ),
                    ],
                  ),
                ],
              ),
        actions: [
          if (!compact)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: TextButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AdminPage()),
                ),
                icon: const Icon(Icons.admin_panel_settings_outlined),
                label: const Text('Admin preview'),
              ),
            ),
          IconButton(
            tooltip: 'Open login UI',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const LoginPage()),
            ),
            icon: const Icon(Icons.login),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          if (_demoMode)
            MaterialBanner(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              content: const Text(
                'DEMO MODE — Synthetic data only. Login and payments are not active.',
              ),
              actions: [
                TextButton(
                  onPressed: () => setState(() => _demoMode = false),
                  child: const Text('Dismiss'),
                ),
              ],
            ),
          Expanded(
            child: compact
                ? pages[_selectedIndex]
                : Row(
                    children: [
                      NavigationRail(
                        selectedIndex: _selectedIndex,
                        onDestinationSelected: _selectPage,
                        labelType: NavigationRailLabelType.all,
                        leading: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Icon(
                            Icons.temple_hindu_outlined,
                            size: 30,
                            color: Color(0xFF7A1E32),
                          ),
                        ),
                        destinations: const [
                          NavigationRailDestination(
                            icon: Icon(Icons.home_outlined),
                            selectedIcon: Icon(Icons.home),
                            label: Text('Home'),
                          ),
                          NavigationRailDestination(
                            icon: Icon(Icons.event_outlined),
                            selectedIcon: Icon(Icons.event),
                            label: Text('Events'),
                          ),
                          NavigationRailDestination(
                            icon: Icon(Icons.people_outline),
                            selectedIcon: Icon(Icons.people),
                            label: Text('Members'),
                          ),
                          NavigationRailDestination(
                            icon: Icon(Icons.notifications_outlined),
                            selectedIcon: Icon(Icons.notifications),
                            label: Text('Notifications'),
                          ),
                          NavigationRailDestination(
                            icon: Icon(Icons.person_outline),
                            selectedIcon: Icon(Icons.person),
                            label: Text('Profile'),
                          ),
                        ],
                      ),
                      const VerticalDivider(width: 1),
                      Expanded(child: pages[_selectedIndex]),
                    ],
                  ),
          ),
        ],
      ),
      bottomNavigationBar: compact
          ? NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: _selectPage,
              destinations: _destinations,
            )
          : null,
      drawer: compact
          ? Drawer(
              child: ListView(
                children: [
                  const DrawerHeader(
                    decoration: BoxDecoration(color: Color(0xFF7A1E32)),
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      child: Text(
                        'Sri Vasavi Mata Organization',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.admin_panel_settings),
                    title: const Text('Admin preview'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AdminPage()),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.volunteer_activism),
                    title: const Text('Donations'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const DonationsPage(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            )
          : null,
    );
  }

  void _selectPage(int index) => setState(() => _selectedIndex = index);
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, required this.onNavigate});
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF7A1E32), Color(0xFFA43B4F)],
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Namaste, Demo Member',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Welcome to the Sri Vasavi Mata Organization community',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  final count = constraints.maxWidth < 600
                      ? 2
                      : constraints.maxWidth < 900
                      ? 3
                      : 4;
                  final cardWidth =
                      (constraints.maxWidth - (count - 1) * 12) / count;
                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      SizedBox(
                        width: cardWidth,
                        child: _ShortcutCard(
                          icon: Icons.people,
                          title: 'Member Directory',
                          subtitle: 'Browse members',
                          color: Colors.indigo,
                          onTap: () => onNavigate(2),
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: _ShortcutCard(
                          icon: Icons.event,
                          title: 'Upcoming Events',
                          subtitle: 'View calendar',
                          color: Colors.orange,
                          onTap: () => onNavigate(1),
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: _ShortcutCard(
                          icon: Icons.volunteer_activism,
                          title: 'Donations',
                          subtitle: 'Demo campaigns',
                          color: Colors.green,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const DonationsPage(),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: _ShortcutCard(
                          icon: Icons.campaign,
                          title: 'Announcements',
                          subtitle: 'Latest updates',
                          color: Colors.teal,
                          onTap: () => onNavigate(3),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
              Text(
                'Community highlights',
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              if (width < 800)
                const Column(
                  children: [
                    _EventPreview(),
                    SizedBox(height: 12),
                    _CelebrationPreview(),
                  ],
                )
              else
                const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _EventPreview()),
                    SizedBox(width: 16),
                    Expanded(child: _CelebrationPreview()),
                  ],
                ),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final itemWidth = constraints.maxWidth < 600
                          ? constraints.maxWidth
                          : (constraints.maxWidth - 32) / 3;
                      return Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        children: [
                          SizedBox(
                            width: itemWidth,
                            child: const _ContactInfo(
                              icon: Icons.location_on_outlined,
                              title: 'Address',
                              value: 'Manikonda, Hyderabad, Telangana · DEMO ADDRESS',
                            ),
                          ),
                          SizedBox(
                            width: itemWidth,
                            child: const _ContactInfo(
                              icon: Icons.phone_outlined,
                              title: 'Phone',
                              value: 'Add organization phone · DEMO',
                            ),
                          ),
                          SizedBox(
                            width: itemWidth,
                            child: const _ContactInfo(
                              icon: Icons.email_outlined,
                              title: 'Email',
                              value: 'Add organization email · DEMO',
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContactInfo extends StatelessWidget {
  const _ContactInfo({
    required this.icon,
    required this.title,
    required this.value,
  });
  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: const Color(0xFFF1E7E9),
              foregroundColor: const Color(0xFF7A1E32),
              child: Icon(icon, size: 16),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 14, color: Colors.black54),
        ),
      ],
    );
  }
}

class _ShortcutCard extends StatelessWidget {
  const _ShortcutCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: color.withValues(alpha: 0.12),
                foregroundColor: color,
                child: Icon(icon),
              ),
              const SizedBox(height: 12),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EventPreview extends StatelessWidget {
  const _EventPreview();
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Upcoming events',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 14),
            _InfoRow(
              icon: Icons.calendar_month,
              title: 'Community Seva Day',
              subtitle: '18 January · 8:00 AM',
            ),
            const Divider(),
            _InfoRow(
              icon: Icons.location_on,
              title: 'Vasavi Mata Celebration',
              subtitle: '25 January · Community Hall',
            ),
          ],
        ),
      ),
    );
  }
}

class _CelebrationPreview extends StatelessWidget {
  const _CelebrationPreview();
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Birthdays & anniversaries',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 14),
            _InfoRow(
              icon: Icons.cake,
              title: 'R. Sharma',
              subtitle: 'Birthday · 22 January',
            ),
            const Divider(),
            _InfoRow(
              icon: Icons.favorite,
              title: 'Anil & Lakshmi',
              subtitle: 'Anniversary · 24 January',
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: const Color(0xFFF1E7E9),
          foregroundColor: const Color(0xFF7A1E32),
          child: Icon(icon, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class EventsPage extends StatefulWidget {
  const EventsPage({super.key});

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  final _events = <Map<String, dynamic>>[];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    if (!_supabaseInitialized ||
        Supabase.instance.client.auth.currentUser == null) {
      _events.addAll([
        {
          'title': 'Community Seva Day',
          'details': '18 January · 8:00 AM · Manikonda',
        },
        {
          'title': 'Vasavi Mata Celebration',
          'details': '25 January · 6:00 PM · Community Hall',
        },
        {
          'title': 'Family Cultural Meet',
          'details': '2 February · 10:30 AM · Manikonda',
        },
      ]);
      if (mounted) setState(() {});
      return;
    }

    setState(() => _loading = true);
    try {
      final rows = await Supabase.instance.client
          .from('events')
          .select('id,title,description,location,starts_at,ends_at,published')
          .eq('published', true)
          .order('starts_at');
      if (!mounted) return;
      setState(() {
        _events
          ..clear()
          ..addAll(
            rows.map(
              (row) => {
                ...Map<String, dynamic>.from(row),
                'details': '${row['starts_at']} · ${row['location']}',
              },
            ),
          );
      });
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not load events: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin =
        _supabaseInitialized &&
        Supabase.instance.client.auth.currentUser != null;
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              onPressed: _showAddEvent,
              icon: const Icon(Icons.add),
              label: const Text('Add event'),
            )
          : null,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _SimpleListPage(
              title: 'Events${isAdmin ? '' : ' · Demo'}',
              icon: Icons.event,
              items: _events
                  .map(
                    (event) => (
                      event['title']?.toString() ?? 'Event',
                      event['details']?.toString() ??
                          event['description']?.toString() ??
                          '',
                    ),
                  )
                  .toList(),
            ),
    );
  }

  Future<void> _showAddEvent() async {
    if (!_supabaseInitialized ||
        Supabase.instance.client.auth.currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sign in with an authorized event role to add events'),
        ),
      );
      return;
    }
    final titleController = TextEditingController();
    final locationController = TextEditingController();
    final descriptionController = TextEditingController();
    final startController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final event = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Create event'),
        content: SizedBox(
          width: 440,
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: titleController,
                    decoration: const InputDecoration(labelText: 'Title'),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Enter a title' : null,
                  ),
                  TextFormField(
                    controller: descriptionController,
                    decoration: const InputDecoration(labelText: 'Description'),
                  ),
                  TextFormField(
                    controller: locationController,
                    decoration: const InputDecoration(labelText: 'Location'),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Enter a location'
                        : null,
                  ),
                  TextFormField(
                    controller: startController,
                    decoration: const InputDecoration(
                      labelText: 'Start date/time (ISO 8601)',
                      hintText: '2027-01-18T08:00:00Z',
                    ),
                    validator: (v) =>
                        v == null || DateTime.tryParse(v.trim()) == null
                        ? 'Enter a valid ISO date/time'
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState?.validate() != true) return;
              Navigator.pop(dialogContext, {
                'title': titleController.text.trim(),
                'description': descriptionController.text.trim(),
                'location': locationController.text.trim(),
                'starts_at': DateTime.parse(startController.text.trim())
                    .toUtc()
                    .toIso8601String(),
              });
            },
            child: const Text('Save event'),
          ),
        ],
      ),
    );
    if (event == null || !mounted) return;

    try {
      final organization = await Supabase.instance.client
          .from('organizations')
          .select('id')
          .eq('slug', 'manikonda')
          .single();
      await Supabase.instance.client.from('events').insert({
        ...event,
        'organization_id': organization['id'],
        'created_by': Supabase.instance.client.auth.currentUser!.id,
        'published': false,
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Event saved as draft; authorized staff can publish it',
          ),
        ),
      );
      await _loadEvents();
    } on PostgrestException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }
}

class MembersPage extends StatefulWidget {
  const MembersPage({super.key});

  @override
  State<MembersPage> createState() => _MembersPageState();
}

class _MembersPageState extends State<MembersPage> {
  final _members = <Map<String, dynamic>>[];
  String _search = '';
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadMembers();
  }

  Future<void> _loadMembers() async {
    if (!_supabaseInitialized ||
        Supabase.instance.client.auth.currentUser == null) {
      _members.addAll([
        {
          'name': 'Ravi Sharma',
          'family': 'FM-001',
          'status': 'Approved',
          'phone': 'Hidden',
        },
        {
          'name': 'Lakshmi Rao',
          'family': 'FM-002',
          'status': 'Approved',
          'phone': 'Hidden',
        },
        {
          'name': 'Anil Kumar',
          'family': 'FM-003',
          'status': 'Pending',
          'phone': 'Hidden',
        },
      ]);
      if (mounted) setState(() {});
      return;
    }

    setState(() => _loading = true);
    try {
      final rows = await Supabase.instance.client
          .from('user_profiles')
          .select('id,full_name,status')
          .eq('status', 'approved')
          .order('full_name');
      if (!mounted) return;
      setState(() {
        _members
          ..clear()
          ..addAll(
            rows.map(
              (row) => {
                'id': row['id'],
                'name': row['full_name'] ?? 'Member',
                'family': 'Member',
                'status': 'Approved',
                'phone': 'Private',
              },
            ),
          );
      });
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not load directory: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final demoMode =
        !_supabaseInitialized ||
        Supabase.instance.client.auth.currentUser == null;
    final filtered = _members.where((member) {
      final query = _search.toLowerCase();
      return member['name']!.toLowerCase().contains(query) ||
          member['family']!.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: demoMode
          ? FloatingActionButton.extended(
              onPressed: _showAddMember,
              icon: const Icon(Icons.person_add),
              label: const Text('Add demo member'),
            )
          : null,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Member Directory',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        demoMode
                            ? 'Synthetic records · Members must be approved before directory access'
                            : 'Approved member directory · Contact details are private',
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        onChanged: (value) => setState(() => _search = value),
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.search),
                          hintText: 'Search name or family ID',
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (filtered.isEmpty)
                        const Card(
                          child: ListTile(
                            title: Text('No members found'),
                            subtitle: Text('Try another name or family ID'),
                          ),
                        )
                      else
                        ...filtered.map(
                          (member) => Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: const Color(0xFFF1E7E9),
                                foregroundColor: const Color(0xFF7A1E32),
                                child: Text(
                                  member['name']!
                                      .split(' ')
                                      .map((part) => part[0])
                                      .take(2)
                                      .join(),
                                ),
                              ),
                              title: Text(
                                member['name']!,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                '${member['family']} · ${member['phone']}',
                              ),
                              trailing: Chip(
                                label: Text(member['status']!),
                                backgroundColor: member['status'] == 'Approved'
                                    ? Colors.green.shade50
                                    : Colors.orange.shade50,
                              ),
                              onTap: () => _showMemberDetails(member),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Future<void> _showAddMember() async {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<Map<String, String>>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add demonstration member'),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'Full name'),
                    validator: (value) =>
                        value == null || value.trim().length < 3
                        ? 'Enter a full name'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: phoneController,
                    decoration: const InputDecoration(
                      labelText: 'Mobile number',
                    ),
                    keyboardType: TextInputType.phone,
                    validator: (value) =>
                        value == null || !isValidIndianMobile(value)
                        ? 'Enter a valid 10-digit mobile number'
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState?.validate() != true) return;
              Navigator.pop(dialogContext, {
                'name': nameController.text.trim(),
                'phone': phoneController.text.trim(),
              });
            },
            child: const Text('Add member'),
          ),
        ],
      ),
    );

    if (!mounted || result == null) return;
    setState(() {
      _members.insert(0, {
        'name': result['name']!,
        'family': 'FM-${(_members.length + 1).toString().padLeft(3, '0')}',
        'status': 'Pending',
        'phone': result['phone']!,
      });
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Member added as pending for review')),
    );
  }

  void _showMemberDetails(Map<String, dynamic> member) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              member['name']!,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('Family ID: ${member['family']}'),
            Text('Mobile: ${member['phone']}'),
            Text('Status: ${member['status']}'),
            const SizedBox(height: 16),
            if (member['status'] == 'Pending')
              FilledButton.icon(
                onPressed: () {
                  setState(() => member['status'] = 'Approved');
                  Navigator.pop(sheetContext);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Member approved')),
                  );
                },
                icon: const Icon(Icons.check),
                label: const Text('Approve member'),
              ),
          ],
        ),
      ),
    );
  }
}

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  final _notifications = <(String, String)>[
    ('Seva Day reminder', 'Synthetic announcement · 12 January'),
    ('Directory update', 'Approved-member information is protected'),
    ('Welcome to Vasavi Connect', 'This app is in demonstration mode'),
  ];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadAnnouncements();
  }

  Future<void> _loadAnnouncements() async {
    if (!_supabaseInitialized ||
        Supabase.instance.client.auth.currentUser == null) {
      return;
    }

    setState(() => _loading = true);
    try {
      final rows = await Supabase.instance.client
          .from('announcements')
          .select('title,body,published_at')
          .eq('published', true)
          .order('published_at', ascending: false);
      if (!mounted) return;
      setState(() {
        _notifications
          ..clear()
          ..addAll(
            rows.map(
              (row) => (
                row['title']?.toString() ?? 'Announcement',
                row['body']?.toString() ?? '',
              ),
            ),
          );
        if (_notifications.isEmpty) {
          _notifications.add((
            'No announcements',
            'Check back for organization updates',
          ));
        }
      });
    } on PostgrestException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _loading
        ? const Center(child: CircularProgressIndicator())
        : _SimpleListPage(
            title: 'Notifications',
            icon: Icons.notifications,
            items: _notifications,
          );
  }
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _birthdayGreetings = true;
  bool _phoneVisible = false;
  bool _emailNotifications = true;
  bool _loading = false;
  String _fullName = 'Ravi Sharma';

  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _familyNameController = TextEditingController();
  final _familyMemberController = TextEditingController();
  String _familyId = '';
  String _familyRecordId = '';
  String _applicationId = '';
  String _applicationStatus = 'submitted';

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _familyNameController.dispose();
    _familyMemberController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    if (!_supabaseInitialized ||
        Supabase.instance.client.auth.currentUser == null) return;

    final client = Supabase.instance.client;
    final user = client.auth.currentUser!;
    setState(() => _loading = true);
    try {
      final profile = await client
          .from('user_profiles')
          .select('full_name,phone')
          .eq('id', user.id)
          .maybeSingle();
      final preferences = await client
          .from('privacy_preferences')
          .select('show_phone,birthday_greetings,email_notifications')
          .eq('user_id', user.id)
          .maybeSingle();
      final familyMember = await client
          .from('family_members')
          .select('id,family_id,full_name,relationship,is_adult')
          .eq('user_id', user.id)
          .maybeSingle();
      Map<String, dynamic>? family;
      if (familyMember != null) {
        family = await client
            .from('families')
            .select('id,family_id,family_name')
            .eq('id', familyMember['family_id'])
            .maybeSingle();
      }
      final application = await client
          .from('membership_applications')
          .select('id,status,rejection_reason')
          .eq('applicant_id', user.id)
          .maybeSingle();

      if (!mounted) return;
      setState(() {
        _fullName = (profile?['full_name'] as String?)?.trim().isNotEmpty == true
            ? profile!['full_name'] as String
            : user.email ?? 'Member';
        _fullNameController.text = _fullName;
        _phoneController.text = profile?['phone']?.toString() ?? '';
        _emailController.text = user.email ?? '';
        if (preferences != null) {
          _phoneVisible = preferences['show_phone'] as bool? ?? false;
          _birthdayGreetings = preferences['birthday_greetings'] as bool? ?? false;
          _emailNotifications = preferences['email_notifications'] as bool? ?? true;
        }
        if (family != null) {
          _familyRecordId = family['id'].toString();
          _familyId = family['family_id']?.toString() ?? '';
          _familyNameController.text = family['family_name']?.toString() ?? '';
        }
        if (familyMember != null) {
          _familyMemberController.text = familyMember['full_name']?.toString() ?? '';
        }
        if (application != null) {
          _applicationId = application['id'].toString();
          _applicationStatus = application['status']?.toString() ?? 'submitted';
        }
      });
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not load profile settings: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _savePreferences() async {
    if (!_supabaseInitialized ||
        Supabase.instance.client.auth.currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Demo preferences are not saved to a server'),
        ),
      );
      return;
    }
    final user = Supabase.instance.client.auth.currentUser!;
    try {
      await Supabase.instance.client.from('privacy_preferences').upsert({
        'user_id': user.id,
        'show_phone': _phoneVisible,
        'birthday_greetings': _birthdayGreetings,
        'email_notifications': _emailNotifications,
      }, onConflict: 'user_id');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Privacy preferences saved')),
        );
      }
    } on PostgrestException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  Future<void> _updateProfile() async {
    if (!_supabaseInitialized ||
        Supabase.instance.client.auth.currentUser == null) return;
    final user = Supabase.instance.client.auth.currentUser!;
    try {
      await Supabase.instance.client.from('user_profiles').update({
        'full_name': _fullNameController.text.trim(),
        'phone': _phoneController.text.trim(),
      }).eq('id', user.id);

      final newEmail = _emailController.text.trim();
      if (newEmail.isNotEmpty && newEmail != user.email) {
        await Supabase.instance.client.auth.updateUser(UserAttributes(email: newEmail));
      }
    } on AuthException catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
    } on PostgrestException catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  Future<void> _updateFamily() async {
    if (!_supabaseInitialized ||
        Supabase.instance.client.auth.currentUser == null) return;
    final user = Supabase.instance.client.auth.currentUser!;
    if (_familyRecordId.isEmpty) return;
    try {
      await Supabase.instance.client.from('families').update({
        'family_name': _familyNameController.text.trim(),
      }).eq('id', _familyRecordId);
      await Supabase.instance.client.from('family_members').update({
        'full_name': _familyMemberController.text.trim(),
        'relationship': 'Self',
      }).eq('user_id', user.id);
    } on PostgrestException catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  Future<void> _submitApplication() async {
    if (!_supabaseInitialized ||
        Supabase.instance.client.auth.currentUser == null || _applicationId.isEmpty) return;
    try {
      await Supabase.instance.client.from('membership_applications').update({
        'status': 'draft',
      }).eq('id', _applicationId).eq('applicant_id', Supabase.instance.client.auth.currentUser!.id);
      if (!mounted) return;
      setState(() {
        _applicationStatus = 'draft';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Application withdrawn and kept as draft')),
      );
    } on PostgrestException catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  Future<void> _saveProfile() async {
    final client = Supabase.instance.client;
    final user = client.auth.currentUser;
    if (user == null) return;

    if (_fullNameController.text.trim().length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid full name')),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      await client.from('user_profiles').update({
        'full_name': _fullNameController.text.trim(),
        'phone': _phoneController.text.trim(),
      }).eq('id', user.id);

      final newEmail = _emailController.text.trim();
      if (newEmail.isNotEmpty && newEmail != user.email) {
        await client.auth.updateUser(UserAttributes(email: newEmail));
      }

      if (_familyRecordId.isNotEmpty) {
        await client.from('families').update({
          'family_name': _familyNameController.text.trim(),
        }).eq('id', _familyRecordId);
        await client.from('family_members').update({
          'full_name': _familyMemberController.text.trim(),
          'relationship': 'Self',
        }).eq('user_id', user.id);
      }

      await client.from('privacy_preferences').upsert({
        'user_id': user.id,
        'show_phone': _phoneVisible,
        'birthday_greetings': _birthdayGreetings,
        'email_notifications': _emailNotifications,
      }, onConflict: 'user_id');

      if (!mounted) return;
      setState(() => _fullName = _fullNameController.text.trim());
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile and account details saved')),
      );
    } on AuthException catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
    } on PostgrestException catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _changePassword() async {
    await showDialog<void>(
      context: context,
      builder: (_) => const ChangePasswordPage(recoveryMode: false),
    );
  }

  Future<void> _submitSupportRequest() async {
    final client = Supabase.instance.client;
    final user = client.auth.currentUser;
    if (user == null) return;
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Request account assistance'),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'Describe the issue',
            hintText: 'Family correction, application correction, or account issue',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, controller.text.trim()), child: const Text('Submit')),
        ],
      ),
    );
    controller.dispose();
    if (result == null || result.isEmpty) return;

    try {
      final profile = await client.from('user_profiles').select('organization_id').eq('id', user.id).maybeSingle();
      await client.from('account_support_requests').insert({
        'organization_id': profile!['organization_id'],
        'user_id': user.id,
        'request_type': 'member_edit_assistance',
        'message': result,
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Account assistance request submitted')),
      );
    } on PostgrestException catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CircleAvatar(
                    radius: 38,
                    backgroundColor: Color(0xFF7A1E32),
                    child: Text(
                      'RM',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_loading) const LinearProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    _fullName,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    _supabaseInitialized &&
                            Supabase.instance.client.auth.currentUser != null
                        ? 'Authenticated account · Membership status: $_applicationStatus'
                        : 'Demo approved member · Family ID FM-001',
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _fullNameController,
                    decoration: const InputDecoration(labelText: 'Full name'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _phoneController,
                    decoration: const InputDecoration(labelText: 'Mobile number'),
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _emailController,
                    decoration: const InputDecoration(labelText: 'Email address'),
                    keyboardType: TextInputType.emailAddress,
                  ),
                  if (_familyRecordId.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: _familyNameController,
                      decoration: const InputDecoration(labelText: 'Family name'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _familyMemberController,
                      decoration: const InputDecoration(labelText: 'Primary member name'),
                    ),
                    const SizedBox(height: 8),
                    Text('Family ID: $_familyId'),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    'Application status: $_applicationStatus',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  if (_applicationStatus == 'submitted')
                    FilledButton(
                      onPressed: _submitApplication,
                      child: const Text('Withdraw application'),
                    ),
                  if (_applicationStatus == 'under_review')
                    const Text(
                      'Your application is under review by the admin.',
                      style: TextStyle(color: Colors.orange),
                    ),
                  if (_applicationStatus == 'rejected')
                    const Text(
                      'Your application has been rejected.',
                      style: TextStyle(color: Colors.red),
                    ),
                  const SizedBox(height: 20),
                  const Divider(),
                  SwitchListTile(
                    value: _birthdayGreetings,
                    onChanged: (value) =>
                        setState(() => _birthdayGreetings = value),
                    title: const Text('Birthday greeting consent'),
                    subtitle: const Text('Allow synthetic birthday greetings'),
                    contentPadding: EdgeInsets.zero,
                  ),
                  SwitchListTile(
                    value: _phoneVisible,
                    onChanged: (value) => setState(() => _phoneVisible = value),
                    title: const Text('Phone number visibility'),
                    subtitle: const Text('Visible only to authorized members'),
                    contentPadding: EdgeInsets.zero,
                  ),
                  SwitchListTile(
                    value: _emailNotifications,
                    onChanged: (value) =>
                        setState(() => _emailNotifications = value),
                    title: const Text('Email notifications'),
                    subtitle: const Text('Receive community announcements'),
                    contentPadding: EdgeInsets.zero,
                  ),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    onPressed: _saveProfile,
                    icon: const Icon(Icons.save_outlined),
                    label: const Text('Save changes'),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _changePassword,
                    child: const Text('Change password'),
                  ),
                  TextButton(
                    onPressed: _submitSupportRequest,
                    child: const Text('Request account assistance'),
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

class _SimpleListPage extends StatelessWidget {
  const _SimpleListPage({
    required this.title,
    required this.icon,
    required this.items,
  });
  final String title;
  final IconData icon;
  final List<(String, String)> items;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ...items.map(
                (item) => Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFFF1E7E9),
                      foregroundColor: const Color(0xFF7A1E32),
                      child: Icon(icon),
                    ),
                    title: Text(
                      item.$1,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(item.$2),
                    trailing: const Icon(Icons.chevron_right),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;

  @override
  dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_supabaseInitialized) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Backend not configured. Add the development Supabase values to continue.',
          ),
        ),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      await Supabase.instance.client.auth.signInWithPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Signed in successfully')));
      Navigator.pop(context);
    } on AuthException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to sign in. Check network and configuration.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resetPassword() async {
    final email = _emailController.text.trim();
    if (!isValidEmail(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a valid email before resetting password'),
        ),
      );
      return;
    }
    if (!_supabaseInitialized) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Backend not configured')));
      return;
    }

    try {
      await Supabase.instance.client.auth.resetPasswordForEmail(
        email,
        redirectTo: Uri.base.origin,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password reset email sent')),
      );
    } on AuthException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  Future<void> _sendEmailOtp() async {
    final email = _emailController.text.trim();
    if (!isValidEmail(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid email first')),
      );
      return;
    }
    if (!_supabaseInitialized) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Backend not configured')));
      return;
    }

    setState(() => _loading = true);
    try {
      await Supabase.instance.client.auth.signInWithOtp(
        email: email,
        shouldCreateUser: false,
      );
      if (!mounted) return;

      final codeController = TextEditingController();
      final verified = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Enter email OTP'),
          content: TextField(
            controller: codeController,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: const InputDecoration(
              labelText: '6-digit code',
              counterText: '',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (!RegExp(r'^\d{6}$').hasMatch(codeController.text.trim())) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(
                      content: Text('Enter the complete 6-digit code'),
                    ),
                  );
                  return;
                }
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Verify'),
            ),
          ],
        ),
      );

      if (verified == true) {
        await Supabase.instance.client.auth.verifyOTP(
          email: email,
          token: codeController.text.trim(),
          type: OtpType.email,
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Signed in successfully with email OTP'),
          ),
        );
        Navigator.pop(context);
      }
      codeController.dispose();
    } on AuthException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Member login · UI preview')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(
                        Icons.lock_outline,
                        size: 52,
                        color: Color(0xFF7A1E32),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Sign in to Vasavi Connect',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Demo UI — authentication is not connected',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.black54),
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _emailController,
                        decoration: const InputDecoration(labelText: 'Email'),
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) =>
                            value == null || !isValidEmail(value)
                            ? 'Please enter a valid email'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Password',
                        ),
                        validator: (value) =>
                            value == null || !isStrongPassword(value)
                            ? 'Use 8+ characters with uppercase, lowercase and a number'
                            : null,
                      ),
                      const SizedBox(height: 18),
                      FilledButton(
                        onPressed: _loading ? null : _continue,
                        child: _loading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Continue'),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: TextButton(
                              onPressed: _loading ? null : _resetPassword,
                              child: const Text('Forgot password'),
                            ),
                          ),
                          Expanded(
                            child: TextButton(
                              onPressed: _loading ? null : _sendEmailOtp,
                              child: const Text('Email sign-in OTP'),
                            ),
                          ),
                        ],
                      ),
                      TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const RegistrationPage(),
                          ),
                        ),
                        child: const Text('Register as a member'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key});

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _consent = false;
  bool _loading = false;
  String _membershipType = 'individual';

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_consent) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Consent is required')));
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    if (!_supabaseInitialized) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Backend not configured. Add the development Supabase values to continue.',
          ),
        ),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      final authResponse = await Supabase.instance.client.auth.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        data: {
          'full_name': _nameController.text.trim(),
          'phone': _phoneController.text.trim(),
          'membership_type': _membershipType,
        },
      );

      final user = authResponse.user;
      if (user == null) {
        throw const AuthException(
          'Unable to create account. Please try again.',
        );
      }

      if (!mounted) return;
      final confirmationRequired = authResponse.session == null;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            confirmationRequired
                ? 'Account created. Verify your email; your membership application is pending review.'
                : 'Registration submitted for membership review',
          ),
        ),
      );
      Navigator.pop(context);
    } on AuthException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    } on PostgrestException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Member registration')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Community membership application',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Account details are submitted securely to Supabase',
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Full name',
                        ),
                        validator: (value) =>
                            value == null || value.trim().length < 3
                            ? 'Enter your full name'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _phoneController,
                        decoration: const InputDecoration(
                          labelText: 'Mobile number',
                        ),
                        keyboardType: TextInputType.phone,
                        validator: (value) =>
                            value == null || !isValidIndianMobile(value)
                            ? 'Enter a valid 10-digit mobile number'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _emailController,
                        decoration: const InputDecoration(labelText: 'Email'),
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) =>
                            value == null || !isValidEmail(value)
                            ? 'Please enter a valid email'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Password',
                        ),
                        validator: (value) =>
                            value == null || !isStrongPassword(value)
                            ? 'Use 8+ characters with uppercase, lowercase and a number'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: _membershipType,
                        decoration: const InputDecoration(
                          labelText: 'Membership type',
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'individual',
                            child: Text('Individual'),
                          ),
                          DropdownMenuItem(
                            value: 'family',
                            child: Text('Family'),
                          ),
                        ],
                        onChanged: (value) => setState(
                          () => _membershipType = value ?? 'individual',
                        ),
                      ),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _consent,
                        onChanged: (value) =>
                            setState(() => _consent = value ?? false),
                        title: const Text(
                          'I consent to the use of my information for membership review.',
                        ),
                      ),
                      const SizedBox(height: 10),
                      FilledButton(
                        onPressed: _loading ? null : _submit,
                        child: _loading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Submit application'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DonationsPage extends StatelessWidget {
  const DonationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Donations · Demo')),
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 700),
            child: Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.volunteer_activism,
                      size: 48,
                      color: Color(0xFF7A1E32),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Donation module placeholder',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'No campaign, payment gateway or financial records are active in this phase.',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  final _applications = <Map<String, dynamic>>[];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadApplications();
  }

  Future<void> _loadApplications() async {
    if (!_supabaseInitialized ||
        Supabase.instance.client.auth.currentUser == null) {
      return;
    }

    setState(() => _loading = true);
    try {
      final rows = await Supabase.instance.client
          .from('membership_applications')
          .select('id,status,submitted_at,applicant_id')
          .inFilter('status', ['draft', 'submitted', 'under_review'])
          .order('submitted_at');
      if (!mounted) return;
      setState(() {
        _applications
          ..clear()
          ..addAll(rows.map((row) => Map<String, dynamic>.from(row)));
      });
    } on PostgrestException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _review(String applicationId, bool approved) async {
    try {
      await Supabase.instance.client.rpc(
        'approve_membership_application',
        params: {
          'application_id': applicationId,
          'approved': approved,
          'rejection_note': approved ? null : 'Application review rejected',
        },
      );
      await _loadApplications();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(approved ? 'Member approved' : 'Member rejected'),
        ),
      );
    } on PostgrestException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final notSignedIn =
        !_supabaseInitialized ||
        Supabase.instance.client.auth.currentUser == null;

    return Scaffold(
      appBar: AppBar(title: const Text('Admin dashboard')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (notSignedIn)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Sign in with an authorized account to review memberships.',
                      ),
                    ),
                  ),
                if (_loading)
                  const LinearProgressIndicator()
                else if (!notSignedIn)
                  Text(
                    'Membership queue · ${_applications.length} pending',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                const SizedBox(height: 12),
                ..._applications.map(
                  (application) => Card(
                    child: ListTile(
                      title: Text(
                        'Application ${application['applicant_id'].toString().substring(0, 8)}',
                      ),
                      subtitle: Text('Status: ${application['status']}'),
                      trailing: Wrap(
                        spacing: 8,
                        children: [
                          TextButton(
                            onPressed: () =>
                                _review(application['id'].toString(), false),
                            child: const Text('Reject'),
                          ),
                          FilledButton(
                            onPressed: () =>
                                _review(application['id'].toString(), true),
                            child: const Text('Approve'),
                          ),
                        ],
                      ),
                    ),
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

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key, this.recoveryMode = false});
  final bool recoveryMode;

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _loading = false;

  @override
  dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) throw AuthException('User not authenticated');

      await Supabase.instance.client.auth.updateUser(
        user.id,
        password: _passwordController.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Password changed successfully')),
        );
        Navigator.pop(context);
      }
    } on AuthException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to change password')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.recoveryMode
        ? 'Set a new password'
        : 'Change your password';
    final subtitle = widget.recoveryMode
        ? 'Enter a new password for your account'
        : 'Keep your account secure';

    return Scaffold(
      appBar: AppBar(title: const Text('Password management')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        subtitle,
                        style: const TextStyle(color: Colors.black54),
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'New password',
                        ),
                        validator: (value) =>
                            value == null || value.isEmpty
                            ? 'Enter a new password'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _confirmController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Confirm password',
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Confirm your password';
                          }
                          if (value != _passwordController.text.trim()) {
                            return 'Passwords do not match';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                      FilledButton(
                        onPressed: _loading ? null : _submit,
                        child: _loading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Continue'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}