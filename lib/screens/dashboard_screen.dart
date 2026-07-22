import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../config/api_config.dart';
import '../models/jadwal_model.dart';
import '../widgets/status_badge.dart';
import '../main.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<JadwalModel> _jadwalList = [];
  List<dynamic> _tugasPending = [];
  String _userName = '';
  String _userNim = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      _userName = await AuthService.getUserName();
      _userNim = await AuthService.getUserNim();

      final jadwalRes = await ApiService.get(ApiConfig.jadwalEndpoint);
      final kegiatanRes = await ApiService.get(ApiConfig.kegiatanEndpoint);

      final jadwalData = (jadwalRes['data'] as List)
          .map((j) => JadwalModel.fromJson(j))
          .toList();

      final today = DateTime.now().toIso8601String().substring(0, 10);
      final jadwalHariIni = jadwalData.where((j) => j.tanggal == today).toList();

      final tugasData = (kegiatanRes['data'] as List)
          .where((k) => k['jenis'] == 'Tugas' && k['deadline'] != null)
          .where((k) => DateTime.parse(k['deadline']).isAfter(DateTime.now()))
          .toList();

      if (mounted) {
        setState(() {
          _jadwalList = jadwalHariIni;
          _tugasPending = tugasData;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        await AuthService.logout();
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/login');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? const Center(child: CircularProgressIndicator(color: Color(0xFF204a82)))
        : RefreshIndicator(
            onRefresh: _loadData,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _buildProfileWidget(),
                const SizedBox(height: 20),
                _buildJadwalHariIni(),
                const SizedBox(height: 20),
                _buildTugasPending(),
                const SizedBox(height: 20),
                _buildAksesCepat(),
              ],
            ),
          );
  }

  Widget _buildProfileWidget() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: const Color(0xFFE8F0FE),
            child: Text(
              _userName.isNotEmpty ? _userName[0].toUpperCase() : 'U',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: Color(0xFF204a82),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _userName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1e293b),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'NIM: $_userNim',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF94a3b8)),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFECFDF5),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.circle, size: 8, color: Color(0xFF10B981)),
                SizedBox(width: 4),
                Text(
                  'Aktif',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF10B981),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJadwalHariIni() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.calendar_today, color: Color(0xFF3B82F6), size: 20),
              const SizedBox(width: 8),
              const Text(
                'Jadwal Kuliah Hari Ini',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1b3f75),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_jadwalList.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(Icons.event_busy, size: 40, color: Color(0xFFcbd5e1)),
                    SizedBox(height: 8),
                    Text(
                      'Tidak ada jadwal kuliah hari ini',
                      style: TextStyle(color: Color(0xFF94a3b8)),
                    ),
                  ],
                ),
              ),
            )
          else
            ..._jadwalList.map((j) => _buildJadwalItem(j)),
        ],
      ),
    );
  }

  Widget _buildJadwalItem(JadwalModel j) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  j.kelas?.kodeKelas ?? '-',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF204a82),
                    fontSize: 14,
                  ),
                ),
                Text(
                  j.kelas?.matakuliah?.namaMk ?? '-',
                  style: const TextStyle(color: Color(0xFF475569), fontSize: 13),
                ),
                Text(
                  j.kelas?.dosen?.namaDosen ?? '-',
                  style: const TextStyle(color: Color(0xFF94a3b8), fontSize: 12),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${j.jamMulai.substring(0, 5)} - ${j.jamSelesai.substring(0, 5)}',
                style: const TextStyle(fontSize: 12, color: Color(0xFF475569)),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  j.ruangan,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTugasPending() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.assignment, color: Color(0xFFF59E0B), size: 20),
              const SizedBox(width: 8),
              const Text(
                'Tugas Aktif & Deadline',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1b3f75),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_tugasPending.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(Icons.check_circle_outline, size: 40, color: Color(0xFFcbd5e1)),
                    SizedBox(height: 8),
                    Text(
                      'Tidak ada tugas aktif',
                      style: TextStyle(color: Color(0xFF94a3b8)),
                    ),
                  ],
                ),
              ),
            )
          else
            ..._tugasPending.map((t) => _buildTugasItem(t)),
        ],
      ),
    );
  }

  Widget _buildTugasItem(dynamic t) {
    final deadline = DateTime.parse(t['deadline']);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t['judul'] ?? '-',
                  style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1e293b), fontSize: 14),
                ),
                Text(
                  'Deadline: ${deadline.day}-${deadline.month}-${deadline.year} ${deadline.hour.toString().padLeft(2, '0')}:${deadline.minute.toString().padLeft(2, '0')}',
                  style: const TextStyle(color: Color(0xFFEF4444), fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          const StatusBadge(text: 'Belum Dikumpul', color: Color(0xFFF59E0B)),
        ],
      ),
    );
  }

  Widget _buildAksesCepat() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.link, color: Color(0xFF3B82F6), size: 20),
              const SizedBox(width: 8),
              const Text(
                'Akses Cepat',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1b3f75),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildAksesButton(Icons.calendar_today, 'Jadwal Kuliah Lengkap', const Color(0xFF204a82), 1),
          const SizedBox(height: 8),
          _buildAksesButton(Icons.book, 'Materi & Tugas Kuliah', const Color(0xFFF59E0B), 2),
          const SizedBox(height: 8),
          _buildAksesButton(Icons.history, 'Riwayat Kehadiran Saya', const Color(0xFF10B981), 3),
        ],
      ),
    );
  }

  Widget _buildAksesButton(IconData icon, String label, Color color, int index) {
    return InkWell(
      onTap: () {
        final mainState = context.findAncestorStateOfType<MainScreenState>();
        mainState?.setCurrentIndex(index);
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFe2e8f0)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 12),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF334155),
              ),
            ),
          ],
        ),
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: const Color(0xFFF1F5F9)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.03),
          blurRadius: 10,
          offset: const Offset(0, 2),
        ),
      ],
    );
  }
}
