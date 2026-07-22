class KegiatanModel {
  final int id;
  final int jadwalId;
  final String jenis;
  final String judul;
  final String? deskripsi;
  final String? fileMateri;
  final String? deadline;
  final JadwalInfo? jadwalPembelajaran;

  KegiatanModel({
    required this.id,
    required this.jadwalId,
    required this.jenis,
    required this.judul,
    this.deskripsi,
    this.fileMateri,
    this.deadline,
    this.jadwalPembelajaran,
  });

  factory KegiatanModel.fromJson(Map<String, dynamic> json) {
    return KegiatanModel(
      id: json['id'] ?? 0,
      jadwalId: json['jadwal_id'] ?? 0,
      jenis: json['jenis'] ?? '',
      judul: json['judul'] ?? '',
      deskripsi: json['deskripsi'],
      fileMateri: json['file_materi'],
      deadline: json['deadline'],
      jadwalPembelajaran: json['jadwal_pembelajaran'] != null
          ? JadwalInfo.fromJson(json['jadwal_pembelajaran'])
          : null,
    );
  }
}

class JadwalInfo {
  final int id;
  final int pertemuanKe;
  final String tanggal;
  final KelasMini? kelas;

  JadwalInfo({required this.id, required this.pertemuanKe, required this.tanggal, this.kelas});

  factory JadwalInfo.fromJson(Map<String, dynamic> json) {
    return JadwalInfo(
      id: json['id'] ?? 0,
      pertemuanKe: json['pertemuan_ke'] ?? 0,
      tanggal: json['tanggal'] ?? '',
      kelas: json['kelas'] != null ? KelasMini.fromJson(json['kelas']) : null,
    );
  }
}

class KelasMini {
  final String kodeKelas;
  final String namaKelas;
  final DosenMini? dosen;

  KelasMini({required this.kodeKelas, required this.namaKelas, this.dosen});

  factory KelasMini.fromJson(Map<String, dynamic> json) {
    return KelasMini(
      kodeKelas: json['kode_kelas'] ?? '',
      namaKelas: json['nama_kelas'] ?? '',
      dosen: json['dosen'] != null ? DosenMini.fromJson(json['dosen']) : null,
    );
  }
}

class DosenMini {
  final String namaDosen;
  DosenMini({required this.namaDosen});
  factory DosenMini.fromJson(Map<String, dynamic> json) {
    return DosenMini(namaDosen: json['nama_dosen'] ?? '');
  }
}
