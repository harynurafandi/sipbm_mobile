import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../config/api_config.dart';
import '../models/kegiatan_model.dart';
import '../widgets/status_badge.dart';

class KegiatanScreen extends StatefulWidget {
  const KegiatanScreen({super.key});

  @override
  State<KegiatanScreen> createState() => _KegiatanScreenState();
}

class _KegiatanScreenState extends State<KegiatanScreen> {
  List<KegiatanModel> _kegiatans = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final res = await ApiService.get(ApiConfig.kegiatanEndpoint);
      if (mounted) {
        setState(() {
          _kegiatans = (res['data'] as List).map((k) => KegiatanModel.fromJson(k)).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        await AuthService.logout();
        if (mounted) Navigator.pushReplacementNamed(context, '/login');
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
                const Text(
                  'Materi & Tugas Kuliah Saya',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF1b3f75)),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Lihat dan unduh file materi kuliah, petunjuk tugas.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF94a3b8)),
                ),
                const SizedBox(height: 20),
                _buildStats(),
                const SizedBox(height: 20),
                _buildList(),
              ],
            ),
          );
  }

  Widget _buildStats() {
    final materi = _kegiatans.where((k) => k.jenis == 'Materi').length;
    final tugas = _kegiatans.where((k) => k.jenis == 'Tugas').length;

    return Row(
      children: [
        _buildStatCard(Icons.description, const Color(0xFF204a82), '${_kegiatans.length}', 'Total'),
        const SizedBox(width: 12),
        _buildStatCard(Icons.book, const Color(0xFF0EA5E9), '$materi', 'Materi'),
        const SizedBox(width: 12),
        _buildStatCard(Icons.assignment, const Color(0xFFF59E0B), '$tugas', 'Tugas'),
      ],
    );
  }

  Widget _buildStatCard(IconData icon, Color color, String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: _cardDecoration(),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF1e293b))),
                Text(label, style: const TextStyle(fontSize: 10, color: Color(0xFF94a3b8))),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList() {
    if (_kegiatans.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(40),
        decoration: _cardDecoration(),
        child: const Column(
          children: [
            Icon(Icons.inbox_outlined, size: 48, color: Color(0xFFcbd5e1)),
            SizedBox(height: 12),
            Text('Belum ada materi atau tugas', style: TextStyle(color: Color(0xFF94a3b8))),
          ],
        ),
      );
    }

    return Column(
      children: _kegiatans.map((k) => _buildKegiatanItem(k)).toList(),
    );
  }

  Widget _buildKegiatanItem(KegiatanModel k) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pertemuan Ke-${k.jadwalPembelajaran?.pertemuanKe ?? '-'}',
                      style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF204a82), fontSize: 14),
                    ),
                    Text(
                      k.jadwalPembelajaran?.kelas?.namaKelas ?? '-',
                      style: const TextStyle(color: Color(0xFF94a3b8), fontSize: 11),
                    ),
                  ],
                ),
              ),
              StatusBadge.jenis(k.jenis),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            k.judul,
            style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1e293b), fontSize: 15),
          ),
          if (k.deskripsi != null && k.deskripsi!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              k.deskripsi!,
              style: const TextStyle(color: Color(0xFF64748b), fontSize: 13),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              if (k.fileMateri != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.download, size: 14, color: Color(0xFF475569)),
                      SizedBox(width: 4),
                      Text('Unduh File', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
                    ],
                  ),
                )
              else
                const Text('Tidak ada lampiran', style: TextStyle(fontSize: 12, color: Color(0xFF94a3b8))),
              const Spacer(),
              if (k.jenis == 'Tugas' && k.deadline != null)
                Text(
                  'Deadline: ${k.deadline!.substring(0, 16).replaceAll('T', ' ')}',
                  style: const TextStyle(fontSize: 12, color: Color(0xFFEF4444), fontWeight: FontWeight.w600),
                ),
            ],
          ),
        ],
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: const Color(0xFFF1F5F9)),
      boxShadow: [
        BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 2)),
      ],
    );
  }
}
