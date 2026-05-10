import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sorty/theme/app_colors.dart';

const Color _dreamstillOrange = Color(0xFFD4762C);

class AdminConsoleScreen extends StatefulWidget {
  const AdminConsoleScreen({super.key});

  @override
  State<AdminConsoleScreen> createState() => _AdminConsoleScreenState();
}

class _AdminConsoleScreenState extends State<AdminConsoleScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lock_outlined,
                color: _dreamstillOrange, size: 20),
            const SizedBox(width: 8),
            Text(
              'Admin Console',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(49),
          child: Column(
            children: [
              Container(height: 1, color: AppColors.divider),
              TabBar(
                controller: _tabController,
                labelColor: _dreamstillOrange,
                unselectedLabelColor: AppColors.textTertiary,
                indicatorColor: _dreamstillOrange,
                indicatorWeight: 3,
                labelStyle: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                unselectedLabelStyle: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
                tabs: const [
                  Tab(text: 'Events'),
                  Tab(text: 'Challenges'),
                  Tab(text: 'Facts'),
                  Tab(text: 'Metrics'),
                ],
              ),
            ],
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _EventsTab(firestore: _firestore),
          _ChallengesTab(firestore: _firestore),
          _FactsTab(firestore: _firestore),
          _MetricsTab(firestore: _firestore),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Events Tab
// ---------------------------------------------------------------------------

class _EventsTab extends StatelessWidget {
  final FirebaseFirestore firestore;
  const _EventsTab({required this.firestore});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton(
        backgroundColor: _dreamstillOrange,
        onPressed: () => _showEventDialog(context),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: firestore
            .collection('admin_events')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: _dreamstillOrange),
            );
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return _buildEmptyState(
              icon: Icons.event_outlined,
              label: 'No events yet',
            );
          }
          final docs = snapshot.data!.docs;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data()! as Map<String, dynamic>;
              return Dismissible(
                key: Key(doc.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: AppColors.error,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.delete_outline,
                      color: Colors.white, size: 28),
                ),
                confirmDismiss: (_) => _confirmDelete(context, 'event'),
                onDismissed: (_) {
                  doc.reference.delete();
                  _showSnackBar(context, 'Event deleted');
                },
                child: GestureDetector(
                  onTap: () => _showEventDialog(context, doc: doc),
                  child: _buildEventCard(data),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildEventCard(Map<String, dynamic> data) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: _dreamstillOrange.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.event, color: _dreamstillOrange, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        data['name'] ?? '',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.resell.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        data['price'] ?? '',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.resell,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.calendar_today,
                        size: 13, color: AppColors.textTertiary),
                    const SizedBox(width: 4),
                    Text(
                      data['date'] ?? '',
                      style: GoogleFonts.poppins(
                          fontSize: 12, color: AppColors.textTertiary),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined,
                        size: 13, color: AppColors.textTertiary),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        data['location'] ?? '',
                        style: GoogleFonts.poppins(
                            fontSize: 12, color: AppColors.textTertiary),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showEventDialog(BuildContext context, {DocumentSnapshot? doc}) {
    final data =
        doc != null ? doc.data()! as Map<String, dynamic> : <String, dynamic>{};
    final nameCtrl = TextEditingController(text: data['name'] ?? '');
    final dateCtrl = TextEditingController(text: data['date'] ?? '');
    final locationCtrl = TextEditingController(text: data['location'] ?? '');
    final descCtrl = TextEditingController(text: data['description'] ?? '');
    final priceCtrl = TextEditingController(text: data['price'] ?? '');
    final isEdit = doc != null;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          isEdit ? 'Edit Event' : 'Add Event',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildField(nameCtrl, 'Name'),
              _buildField(dateCtrl, 'Date (e.g. Jun 14, 2026)'),
              _buildField(locationCtrl, 'Location'),
              _buildField(descCtrl, 'Description', maxLines: 3),
              _buildField(priceCtrl, 'Price'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel',
                style: GoogleFonts.poppins(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _dreamstillOrange,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              final payload = {
                'name': nameCtrl.text.trim(),
                'date': dateCtrl.text.trim(),
                'location': locationCtrl.text.trim(),
                'description': descCtrl.text.trim(),
                'price': priceCtrl.text.trim(),
                'createdAt': FieldValue.serverTimestamp(),
              };
              if (isEdit) {
                doc.reference.update(payload);
              } else {
                firestore.collection('admin_events').add(payload);
              }
              Navigator.pop(ctx);
              _showSnackBar(
                  context, isEdit ? 'Event updated' : 'Event added');
            },
            child: Text(isEdit ? 'Save' : 'Add',
                style: GoogleFonts.poppins(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Challenges Tab
// ---------------------------------------------------------------------------

class _ChallengesTab extends StatelessWidget {
  final FirebaseFirestore firestore;
  const _ChallengesTab({required this.firestore});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton(
        backgroundColor: _dreamstillOrange,
        onPressed: () => _showChallengeDialog(context),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: firestore.collection('admin_challenges').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: _dreamstillOrange),
            );
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return _buildEmptyState(
              icon: Icons.flag_outlined,
              label: 'No challenges yet',
            );
          }
          final docs = snapshot.data!.docs;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data()! as Map<String, dynamic>;
              return Dismissible(
                key: Key(doc.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: AppColors.error,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.delete_outline,
                      color: Colors.white, size: 28),
                ),
                confirmDismiss: (_) => _confirmDelete(context, 'challenge'),
                onDismissed: (_) {
                  doc.reference.delete();
                  _showSnackBar(context, 'Challenge deleted');
                },
                child: GestureDetector(
                  onTap: () => _showChallengeDialog(context, doc: doc),
                  child: _buildChallengeCard(data),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildChallengeCard(Map<String, dynamic> data) {
    final isActive = data['isActive'] == true;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isActive
            ? Border.all(color: AppColors.resell.withValues(alpha: 0.4))
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.flag, color: AppColors.primary, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data['title'] ?? '',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.track_changes,
                        size: 13, color: AppColors.textTertiary),
                    const SizedBox(width: 4),
                    Text(
                      'Target: ${data['target'] ?? 0}',
                      style: GoogleFonts.poppins(
                          fontSize: 12, color: AppColors.textTertiary),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: _dreamstillOrange.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '+${data['rewardPoints'] ?? 0} pts',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: _dreamstillOrange,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isActive
                  ? AppColors.resell.withValues(alpha: 0.12)
                  : AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              isActive ? 'Active' : 'Inactive',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isActive ? AppColors.resell : AppColors.textTertiary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showChallengeDialog(BuildContext context, {DocumentSnapshot? doc}) {
    final data =
        doc != null ? doc.data()! as Map<String, dynamic> : <String, dynamic>{};
    final titleCtrl = TextEditingController(text: data['title'] ?? '');
    final descCtrl = TextEditingController(text: data['description'] ?? '');
    final targetCtrl =
        TextEditingController(text: '${data['target'] ?? ''}');
    final pointsCtrl =
        TextEditingController(text: '${data['rewardPoints'] ?? ''}');
    bool isActive = data['isActive'] == true;
    final isEdit = doc != null;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            isEdit ? 'Edit Challenge' : 'Add Challenge',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildField(titleCtrl, 'Title'),
                _buildField(descCtrl, 'Description', maxLines: 3),
                _buildField(targetCtrl, 'Target count',
                    keyboard: TextInputType.number),
                _buildField(pointsCtrl, 'Reward points',
                    keyboard: TextInputType.number),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text('Active',
                        style: GoogleFonts.poppins(
                            fontSize: 14, color: AppColors.textSecondary)),
                    const Spacer(),
                    Switch(
                      value: isActive,
                      activeTrackColor: _dreamstillOrange,
                      onChanged: (v) => setDialogState(() => isActive = v),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Cancel',
                  style: GoogleFonts.poppins(color: AppColors.textSecondary)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _dreamstillOrange,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                final payload = {
                  'title': titleCtrl.text.trim(),
                  'description': descCtrl.text.trim(),
                  'target': int.tryParse(targetCtrl.text.trim()) ?? 0,
                  'rewardPoints': int.tryParse(pointsCtrl.text.trim()) ?? 0,
                  'isActive': isActive,
                };
                if (isEdit) {
                  doc.reference.update(payload);
                } else {
                  firestore.collection('admin_challenges').add(payload);
                }
                Navigator.pop(ctx);
                _showSnackBar(
                    context, isEdit ? 'Challenge updated' : 'Challenge added');
              },
              child: Text(isEdit ? 'Save' : 'Add',
                  style: GoogleFonts.poppins(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Facts Tab
// ---------------------------------------------------------------------------

class _FactsTab extends StatelessWidget {
  final FirebaseFirestore firestore;
  const _FactsTab({required this.firestore});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton(
        backgroundColor: _dreamstillOrange,
        onPressed: () => _showFactDialog(context),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: firestore
            .collection('admin_facts')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: _dreamstillOrange),
            );
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return _buildEmptyState(
              icon: Icons.lightbulb_outline,
              label: 'No facts yet',
            );
          }
          final docs = snapshot.data!.docs;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data()! as Map<String, dynamic>;
              return Dismissible(
                key: Key(doc.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: AppColors.error,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.delete_outline,
                      color: Colors.white, size: 28),
                ),
                confirmDismiss: (_) => _confirmDelete(context, 'fact'),
                onDismissed: (_) {
                  doc.reference.delete();
                  _showSnackBar(context, 'Fact deleted');
                },
                child: GestureDetector(
                  onTap: () => _showFactDialog(context, doc: doc),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppColors.donate.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.lightbulb_outline,
                              color: AppColors.donate, size: 22),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            data['text'] ?? '',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: AppColors.textPrimary,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showFactDialog(BuildContext context, {DocumentSnapshot? doc}) {
    final data =
        doc != null ? doc.data()! as Map<String, dynamic> : <String, dynamic>{};
    final textCtrl = TextEditingController(text: data['text'] ?? '');
    final isEdit = doc != null;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          isEdit ? 'Edit Fact' : 'Add Fact',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        content: _buildField(textCtrl, 'Textile industry fact', maxLines: 4),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel',
                style: GoogleFonts.poppins(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _dreamstillOrange,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              final payload = {
                'text': textCtrl.text.trim(),
                'createdAt': FieldValue.serverTimestamp(),
              };
              if (isEdit) {
                doc.reference.update(payload);
              } else {
                firestore.collection('admin_facts').add(payload);
              }
              Navigator.pop(ctx);
              _showSnackBar(context, isEdit ? 'Fact updated' : 'Fact added');
            },
            child: Text(isEdit ? 'Save' : 'Add',
                style: GoogleFonts.poppins(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Metrics Tab
// ---------------------------------------------------------------------------

class _MetricsTab extends StatefulWidget {
  final FirebaseFirestore firestore;
  const _MetricsTab({required this.firestore});

  @override
  State<_MetricsTab> createState() => _MetricsTabState();
}

class _MetricsTabState extends State<_MetricsTab> {
  static const _defaultMetrics = [
    {'key': 'total_sorted', 'label': 'Total Clothes Sorted', 'value': 0},
    {'key': 'items_diverted', 'label': 'Items Diverted from Landfill', 'value': 0},
    {'key': 'total_users', 'label': 'Total Users', 'value': 0},
    {'key': 'co2_saved', 'label': 'CO\u2082 Saved (kg)', 'value': 0},
  ];

  final Map<String, TextEditingController> _controllers = {};
  bool _initialised = false;

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: widget.firestore.collection('admin_metrics').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !_initialised) {
          return const Center(
            child: CircularProgressIndicator(color: _dreamstillOrange),
          );
        }

        final docs = snapshot.data?.docs ?? [];
        final existing = {
          for (final d in docs) (d.data()! as Map<String, dynamic>)['key']: d
        };

        if (!_initialised) {
          for (final m in _defaultMetrics) {
            final key = m['key'] as String;
            final docData = existing[key]?.data() as Map<String, dynamic>?;
            final value = docData?['value'] ?? m['value'];
            _controllers[key] = TextEditingController(text: '$value');
          }
          _initialised = true;
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFF9A44), _dreamstillOrange],
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: _dreamstillOrange.withValues(alpha: 0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(Icons.bar_chart_rounded,
                      color: Colors.white, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Platform Metrics',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Update values and save individually',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ..._defaultMetrics.map((m) {
              final key = m['key'] as String;
              final label = m['label'] as String;
              final docRef = existing[key]?.reference;
              return _buildMetricCard(key, label, docRef);
            }),
          ],
        );
      },
    );
  }

  Widget _buildMetricCard(
      String key, String label, DocumentReference? docRef) {
    final icons = {
      'total_sorted': Icons.checkroom,
      'items_diverted': Icons.delete_sweep_outlined,
      'total_users': Icons.people_outline,
      'co2_saved': Icons.eco_outlined,
    };
    final colors = {
      'total_sorted': AppColors.primary,
      'items_diverted': AppColors.accent,
      'total_users': AppColors.donate,
      'co2_saved': AppColors.resell,
    };
    final iconData = icons[key] ?? Icons.analytics_outlined;
    final color = colors[key] ?? _dreamstillOrange;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(iconData, color: color, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _controllers[key],
                  keyboardType: TextInputType.number,
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(
                        color: color.withValues(alpha: 0.5),
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            height: 40,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => _saveMetric(key, label, docRef),
              child: Text('Save',
                  style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  void _saveMetric(String key, String label, DocumentReference? docRef) {
    final value = int.tryParse(_controllers[key]?.text.trim() ?? '') ?? 0;
    final payload = {'key': key, 'label': label, 'value': value};
    if (docRef != null) {
      docRef.update(payload);
    } else {
      widget.firestore.collection('admin_metrics').add(payload);
    }
    if (!mounted) return;
    _showSnackBar(context, '$label updated');
  }
}

// ---------------------------------------------------------------------------
// Shared helpers
// ---------------------------------------------------------------------------

Widget _buildEmptyState({required IconData icon, required String label}) {
  return Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: _dreamstillOrange.withValues(alpha: 0.08),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 48, color: _dreamstillOrange),
        ),
        const SizedBox(height: 16),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppColors.textTertiary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Tap + to create one',
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: AppColors.textTertiary,
          ),
        ),
      ],
    ),
  );
}

Widget _buildField(
  TextEditingController controller,
  String hint, {
  int maxLines = 1,
  TextInputType keyboard = TextInputType.text,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboard,
      style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textPrimary),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.poppins(
          fontSize: 14,
          color: AppColors.textTertiary,
        ),
        filled: true,
        fillColor: AppColors.surfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _dreamstillOrange, width: 2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    ),
  );
}

Future<bool?> _confirmDelete(BuildContext context, String itemType) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        'Delete $itemType?',
        style: GoogleFonts.poppins(
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      content: Text(
        'This action cannot be undone.',
        style: GoogleFonts.poppins(
          fontSize: 14,
          color: AppColors.textSecondary,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text('Cancel',
              style: GoogleFonts.poppins(color: AppColors.textSecondary)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.error,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text('Delete',
              style: GoogleFonts.poppins(color: Colors.white)),
        ),
      ],
    ),
  );
}

void _showSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message, style: GoogleFonts.poppins()),
      backgroundColor: _dreamstillOrange,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}
