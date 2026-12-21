import 'package:material_ui/material_ui.dart';

void main() {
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
                        border: Border.all(color: const Color(0xFFC69A42), width: 3),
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

  static const _destinations = <NavigationDestination>[
    NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
    NavigationDestination(icon: Icon(Icons.event_outlined), selectedIcon: Icon(Icons.event), label: 'Events'),
    NavigationDestination(icon: Icon(Icons.people_outline), selectedIcon: Icon(Icons.people), label: 'Members'),
    NavigationDestination(icon: Icon(Icons.notifications_outlined), selectedIcon: Icon(Icons.notifications), label: 'Notifications'),
    NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
  ];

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
            ? const Text('Vasavi Connect', style: TextStyle(fontWeight: FontWeight.w800))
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
                    child: const Text('VM', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 10),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Vasavi Connect', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                      Text('Sri Vasavi Mata Organization · Manikonda', style: TextStyle(fontSize: 10, color: Colors.black54)),
                    ],
                  ),
                ],
              ),
        actions: [
          if (!compact)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: TextButton.icon(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminPage())),
                icon: const Icon(Icons.admin_panel_settings_outlined),
                label: const Text('Admin preview'),
              ),
            ),
          IconButton(
            tooltip: 'Open login UI',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginPage())),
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
              content: const Text('DEMO MODE — Synthetic data only. Login and payments are not active.'),
              actions: [
                TextButton(onPressed: () => setState(() => _demoMode = false), child: const Text('Dismiss')),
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
                          child: Icon(Icons.temple_hindu_outlined, size: 30, color: Color(0xFF7A1E32)),
                        ),
                        destinations: const [
                          NavigationRailDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: Text('Home')),
                          NavigationRailDestination(icon: Icon(Icons.event_outlined), selectedIcon: Icon(Icons.event), label: Text('Events')),
                          NavigationRailDestination(icon: Icon(Icons.people_outline), selectedIcon: Icon(Icons.people), label: Text('Members')),
                          NavigationRailDestination(icon: Icon(Icons.notifications_outlined), selectedIcon: Icon(Icons.notifications), label: Text('Notifications')),
                          NavigationRailDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: Text('Profile')),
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
                      child: Text('Sri Vasavi Mata Organization', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  ListTile(leading: const Icon(Icons.admin_panel_settings), title: const Text('Admin preview'), onTap: () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminPage()));
                  }),
                  ListTile(leading: const Icon(Icons.volunteer_activism), title: const Text('Donations'), onTap: () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const DonationsPage()));
                  }),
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
                  gradient: const LinearGradient(colors: [Color(0xFF7A1E32), Color(0xFFA43B4F)]),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Namaste, Demo Member', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                    SizedBox(height: 6),
                    Text('Welcome to the Sri Vasavi Mata Organization community', style: TextStyle(color: Colors.white70)),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              LayoutBuilder(builder: (context, constraints) {
                final count = constraints.maxWidth < 600 ? 2 : constraints.maxWidth < 900 ? 3 : 4;
                final cardWidth = (constraints.maxWidth - (count - 1) * 12) / count;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    SizedBox(width: cardWidth, child: _ShortcutCard(icon: Icons.people, title: 'Member Directory', subtitle: 'Browse members', color: Colors.indigo, onTap: () => onNavigate(2))),
                    SizedBox(width: cardWidth, child: _ShortcutCard(icon: Icons.event, title: 'Upcoming Events', subtitle: 'View calendar', color: Colors.orange, onTap: () => onNavigate(1))),
                    SizedBox(width: cardWidth, child: _ShortcutCard(icon: Icons.volunteer_activism, title: 'Donations', subtitle: 'Demo campaigns', color: Colors.green, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DonationsPage())))),
                    SizedBox(width: cardWidth, child: _ShortcutCard(icon: Icons.campaign, title: 'Announcements', subtitle: 'Latest updates', color: Colors.teal, onTap: () => onNavigate(3))),
                  ],
                );
              }),
              const SizedBox(height: 24),
              Text('Community highlights', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              if (width < 800)
                const Column(children: [_EventPreview(), SizedBox(height: 12), _CelebrationPreview()])
              else
                const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: _EventPreview()),
                  SizedBox(width: 16),
                  Expanded(child: _CelebrationPreview()),
                ]),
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
  const _ContactInfo({required this.icon, required this.title, required this.value});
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
            Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w600))),
          ],
        ),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 14, color: Colors.black54)),
      ],
    );
  }
}

class _ShortcutCard extends StatelessWidget {
  const _ShortcutCard({required this.icon, required this.title, required this.subtitle, required this.color, required this.onTap});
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
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            CircleAvatar(backgroundColor: color.withValues(alpha: 0.12), foregroundColor: color, child: Icon(icon)),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.black54)),
          ]),
        ),
      ),
    );
  }
}

class _EventPreview extends StatelessWidget {
  const _EventPreview();
  @override
  Widget build(BuildContext context) {
    return Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Upcoming events', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      const SizedBox(height: 14),
      _InfoRow(icon: Icons.calendar_month, title: 'Community Seva Day', subtitle: '18 January · 8:00 AM'),
      const Divider(),
      _InfoRow(icon: Icons.location_on, title: 'Vasavi Mata Celebration', subtitle: '25 January · Community Hall'),
    ])));
  }
}

class _CelebrationPreview extends StatelessWidget {
  const _CelebrationPreview();
  @override
  Widget build(BuildContext context) {
    return Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Birthdays & anniversaries', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      const SizedBox(height: 14),
      _InfoRow(icon: Icons.cake, title: 'R. Sharma', subtitle: 'Birthday · 22 January'),
      const Divider(),
      _InfoRow(icon: Icons.favorite, title: 'Anil & Lakshmi', subtitle: 'Anniversary · 24 January'),
    ])));
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.title, required this.subtitle});
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      CircleAvatar(radius: 20, backgroundColor: const Color(0xFFF1E7E9), foregroundColor: const Color(0xFF7A1E32), child: Icon(icon, size: 20)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w600)), Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.black54))])),
    ]);
  }
}

class EventsPage extends StatelessWidget {
  const EventsPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const _SimpleListPage(title: 'Events', icon: Icons.event, items: [
      ('Community Seva Day', '18 January · 8:00 AM · Manikonda'),
      ('Vasavi Mata Celebration', '25 January · 6:00 PM · Community Hall'),
      ('Family Cultural Meet', '2 February · 10:30 AM · Manikonda'),
    ]);
  }
}

class MembersPage extends StatelessWidget {
  const MembersPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const _SimpleListPage(title: 'Member Directory', icon: Icons.people, items: [
      ('Ravi Sharma · FM-001', 'Approved member · Demonstration record'),
      ('Lakshmi Rao · FM-002', 'Approved member · Demonstration record'),
      ('Anil Kumar · FM-003', 'Approved member · Demonstration record'),
    ]);
  }
}

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const _SimpleListPage(title: 'Notifications', icon: Icons.notifications, items: [
      ('Seva Day reminder', 'Synthetic announcement · 12 January'),
      ('Directory update', 'Approved-member information is protected'),
      ('Welcome to Vasavi Connect', 'This app is in demonstration mode'),
    ]);
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context) {
    return Center(child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 700), child: Card(child: Padding(padding: const EdgeInsets.all(24), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const CircleAvatar(radius: 38, backgroundColor: Color(0xFF7A1E32), child: Text('RM', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold))),
      const SizedBox(height: 16),
      const Text('Ravi Sharma', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      const Text('Demo approved member · Family ID FM-001'),
      const SizedBox(height: 20),
      const Divider(),
      SwitchListTile(value: true, onChanged: null, title: const Text('Birthday greeting consent'), subtitle: const Text('Demonstration preference'), contentPadding: EdgeInsets.zero),
      SwitchListTile(value: false, onChanged: null, title: const Text('Phone number visibility'), subtitle: const Text('Visible only to authorized members'), contentPadding: EdgeInsets.zero),
    ]))))));
  }
}

class _SimpleListPage extends StatelessWidget {
  const _SimpleListPage({required this.title, required this.icon, required this.items});
  final String title;
  final IconData icon;
  final List<(String, String)> items;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(padding: const EdgeInsets.all(20), child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 900), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
      const SizedBox(height: 16),
      ...items.map((item) => Card(margin: const EdgeInsets.only(bottom: 10), child: ListTile(leading: CircleAvatar(backgroundColor: const Color(0xFFF1E7E9), foregroundColor: const Color(0xFF7A1E32), child: Icon(icon)), title: Text(item.$1, style: const TextStyle(fontWeight: FontWeight.w600)), subtitle: Text(item.$2), trailing: const Icon(Icons.chevron_right)))),
    ]))));
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();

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
                      const Icon(Icons.lock_outline, size: 52, color: Color(0xFF7A1E32)),
                      const SizedBox(height: 12),
                      const Text(
                        'Sign in to Vasavi Connect',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Demo UI — authentication is not connected',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.black54),
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        decoration: const InputDecoration(labelText: 'Email or phone'),
                        validator: (value) => value == null || value.trim().isEmpty
                            ? 'Please enter your email or phone'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        obscureText: true,
                        decoration: const InputDecoration(labelText: 'Password'),
                        validator: (value) => value == null || value.length < 6
                            ? 'Use at least 6 characters'
                            : null,
                      ),
                      const SizedBox(height: 18),
                      FilledButton(
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Demo only — no login was performed')),
                            );
                          }
                        },
                        child: const Text('Continue'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const RegistrationPage()),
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
  bool _consent = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registration · UI preview')),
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
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      const Text('Demonstration form — no information is submitted'),
                      const SizedBox(height: 20),
                      TextFormField(
                        decoration: const InputDecoration(labelText: 'Full name'),
                        validator: (value) => value == null || value.trim().length < 3
                            ? 'Enter your full name'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        decoration: const InputDecoration(labelText: 'Mobile number'),
                        keyboardType: TextInputType.phone,
                        validator: (value) => value == null || value.trim().length < 10
                            ? 'Enter a valid mobile number'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        decoration: const InputDecoration(labelText: 'Membership type'),
                        items: const [
                          DropdownMenuItem(value: 'individual', child: Text('Individual')),
                          DropdownMenuItem(value: 'family', child: Text('Family')),
                        ],
                        onChanged: (_) {},
                      ),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _consent,
                        onChanged: (value) => setState(() => _consent = value ?? false),
                        title: const Text(
                          'I consent to the use of my supplied information for membership review.',
                        ),
                      ),
                      const SizedBox(height: 10),
                      FilledButton(
                        onPressed: () {
                          if (!_consent) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Consent is required')),
                            );
                          } else if (_formKey.currentState!.validate()) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Demo form complete — no application submitted')),
                            );
                          }
                        },
                        child: const Text('Submit demo application'),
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
                    Icon(Icons.volunteer_activism, size: 48, color: Color(0xFF7A1E32)),
                    SizedBox(height: 12),
                    Text(
                      'Donation module placeholder',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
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

class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin dashboard preview')),
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 900),
            child: Column(
              children: [
                Text(
                  'Authorized admin features require real authentication and backend approval.',
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _AdminCard(title: 'Membership queue', value: '3 demo'),
                    _AdminCard(title: 'Events', value: '2 scheduled'),
                    _AdminCard(title: 'Announcements', value: '1 draft'),
                    _AdminCard(title: 'Audit log', value: '0 records'),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AdminCard extends StatelessWidget {
  const _AdminCard({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 210,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
