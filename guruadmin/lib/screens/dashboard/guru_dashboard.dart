import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/absensi_provider.dart';
import '../../providers/jurnal_provider.dart';
import '../../providers/tugas_provider.dart';
import '../../providers/kelas_provider.dart';

class GuruDashboard extends StatefulWidget {
  const GuruDashboard({super.key});

  @override
  State<GuruDashboard> createState() => _GuruDashboardState();
}

class _GuruDashboardState extends State<GuruDashboard> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final guruId = authProvider.currentUser?.id;
    
    if (guruId != null) {
      await Future.wait([
        Provider.of<AbsensiProvider>(context, listen: false).loadAbsensiByGuru(guruId),
        Provider.of<JurnalProvider>(context, listen: false).loadJurnalByGuru(guruId),
        Provider.of<TugasProvider>(context, listen: false).loadTugasByGuru(guruId),
        Provider.of<KelasProvider>(context, listen: false).loadAllKelas(),
      ]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Guru'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              // TODO: Implement notifications
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildWelcomeCard(user?.nama ?? 'Guru'),
            const SizedBox(height: 16),
            _buildQuickStats(),
            const SizedBox(height: 24),
            _buildQuickActions(),
            const SizedBox(height: 24),
            _buildRecentActivities(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showQuickActionMenu(context),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
    );
  }

  Widget _buildWelcomeCard(String nama) {
    final now = DateTime.now();
    final greeting = now.hour < 12
        ? 'Selamat Pagi'
        : now.hour < 15
            ? 'Selamat Siang'
            : now.hour < 18
                ? 'Selamat Sore'
                : 'Selamat Malam';

    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              greeting,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              nama,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(now),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onPrimaryContainer.withOpacity(0.8),
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStats() {
    return Consumer3<AbsensiProvider, JurnalProvider, TugasProvider>(
      builder: (context, absensiProvider, jurnalProvider, tugasProvider, child) {
        final todayAbsensi = absensiProvider.absensiList
            .where((a) => DateUtils.isSameDay(a.tanggal, DateTime.now()))
            .length;
        
        final todayJurnal = jurnalProvider.jurnalList
            .where((j) => DateUtils.isSameDay(j.tanggal, DateTime.now()))
            .length;
        
        final activeTugas = tugasProvider.tugasList
            .where((t) => !t.isOverdue)
            .length;

        return Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Absensi Hari Ini',
                todayAbsensi.toString(),
                Icons.check_circle_outline,
                Colors.green,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Jurnal Hari Ini',
                todayJurnal.toString(),
                Icons.book_outlined,
                Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Tugas Aktif',
                activeTugas.toString(),
                Icons.assignment_outlined,
                Colors.orange,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Aksi Cepat',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          children: [
            _buildActionButton(
              'Absensi',
              Icons.how_to_reg,
              Colors.green,
              () {
                // TODO: Navigate to absensi
              },
            ),
            _buildActionButton(
              'Jurnal',
              Icons.book,
              Colors.blue,
              () {
                // TODO: Navigate to jurnal
              },
            ),
            _buildActionButton(
              'Penilaian',
              Icons.grade,
              Colors.orange,
              () {
                // TODO: Navigate to penilaian
              },
            ),
            _buildActionButton(
              'Tugas',
              Icons.assignment,
              Colors.purple,
              () {
                // TODO: Navigate to tugas
              },
            ),
            _buildActionButton(
              'Materi',
              Icons.folder,
              Colors.teal,
              () {
                // TODO: Navigate to materi
              },
            ),
            _buildActionButton(
              'Laporan',
              Icons.assessment,
              Colors.red,
              () {
                // TODO: Navigate to laporan
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButton(String label, IconData icon, Color color, VoidCallback onTap) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentActivities() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Aktivitas Terbaru',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        Consumer3<AbsensiProvider, JurnalProvider, TugasProvider>(
          builder: (context, absensiProvider, jurnalProvider, tugasProvider, child) {
            final recentAbsensi = absensiProvider.absensiList.take(2).toList();
            final recentJurnal = jurnalProvider.jurnalList.take(2).toList();

            if (recentAbsensi.isEmpty && recentJurnal.isEmpty) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.inbox_outlined,
                          size: 48,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Belum ada aktivitas',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            return Column(
              children: [
                ...recentAbsensi.map((absensi) => Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.green.withOpacity(0.1),
                          child: const Icon(Icons.check_circle, color: Colors.green),
                        ),
                        title: Text('Absensi ${absensi.mataPelajaran}'),
                        subtitle: Text(DateFormat('dd MMM yyyy, HH:mm').format(absensi.tanggal)),
                        trailing: Text(
                          '${absensi.jumlahHadir} hadir',
                          style: const TextStyle(color: Colors.green),
                        ),
                      ),
                    )),
                ...recentJurnal.map((jurnal) => Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.blue.withOpacity(0.1),
                          child: const Icon(Icons.book, color: Colors.blue),
                        ),
                        title: Text('Jurnal ${jurnal.mataPelajaran}'),
                        subtitle: Text(DateFormat('dd MMM yyyy').format(jurnal.tanggal)),
                        trailing: Text('Pertemuan ${jurnal.pertemuan}'),
                      ),
                    )),
              ],
            );
          },
        ),
      ],
    );
  }

  void _showQuickActionMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.how_to_reg),
              title: const Text('Tambah Absensi'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Navigate to add absensi
              },
            ),
            ListTile(
              leading: const Icon(Icons.book),
              title: const Text('Tambah Jurnal'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Navigate to add jurnal
              },
            ),
            ListTile(
              leading: const Icon(Icons.assignment),
              title: const Text('Tambah Tugas'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Navigate to add tugas
              },
            ),
            ListTile(
              leading: const Icon(Icons.folder),
              title: const Text('Upload Materi'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Navigate to upload materi
              },
            ),
          ],
        ),
      ),
    );
  }
}
