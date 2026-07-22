class JadwalModel {
  final int id;
  final int kelasId;
  final int pertemuanKe;
  final String tanggal;
  final String jamMulai;
  final String jamSelesai;
  final String ruangan;
  final String? topikMateri;
  final String status;
  final String? catatan;
  final KelasInfo? kelas;

  JadwalModel({
    required this.id,
    required this.kelasId,
    required this.pertemuanKe,
    required this.tanggal,
    required this.jamMulai,
    required this.jamSelesai,
    required this.ruangan,
    this.topikMateri,
    required this.status,
    this.catatan,
    this.kelas,
  });

  factory JadwalModel.fromJson(Map<String, dynamic> json) {
    return JadwalModel(
      id: json['id'] ?? 0,
      kelasId: json['kelas_id'] ?? 0,
      pertemuanKe: json['pertemuan_ke'] ?? 0,
      tanggal: json['tanggal'] ?? '',
      jamMulai: json['jam_mulai'] ?? '',
      jamSelesai: json['jam_selesai'] ?? '',
      ruangan: json['ruangan'] ?? '',
      topikMateri: json['topik_materi'],
      status: json['status'] ?? '',
      catatan: json['catatan'],
      kelas: json['kelas'] != null ? KelasInfo.fromJson(json['kelas']) : null,
    );
  }
}

class KelasInfo {
  final int id;
  final String kodeKelas;
  final String namaKelas;
  final MatakuliahInfo? matakuliah;
  final DosenInfo? dosen;

  KelasInfo({
    required this.id,
    required this.kodeKelas,
    required this.namaKelas,
    this.matakuliah,
    this.dosen,
  });

  factory KelasInfo.fromJson(Map<String, dynamic> json) {
    return KelasInfo(
      id: json['id'] ?? 0,
      kodeKelas: json['kode_kelas'] ?? '',
      namaKelas: json['nama_kelas'] ?? '',
      matakuliah: json['matakuliah'] != null ? MatakuliahInfo.fromJson(json['matakuliah']) : null,
      dosen: json['dosen'] != null ? DosenInfo.fromJson(json['dosen']) : null,
    );
  }
}

class MatakuliahInfo {
  final int id;
  final String kodeMk;
  final String namaMk;
  final int sks;

  MatakuliahInfo({required this.id, required this.kodeMk, required this.namaMk, required this.sks});

  factory MatakuliahInfo.fromJson(Map<String, dynamic> json) {
    return MatakuliahInfo(
      id: json['id'] ?? 0,
      kodeMk: json['kode_mk'] ?? '',
      namaMk: json['nama_mk'] ?? '',
      sks: json['sks'] ?? 0,
    );
  }
}

class DosenInfo {
  final int id;
  final String namaDosen;

  DosenInfo({required this.id, required this.namaDosen});

  factory DosenInfo.fromJson(Map<String, dynamic> json) {
    return DosenInfo(
      id: json['id'] ?? 0,
      namaDosen: json['nama_dosen'] ?? '',
    );
  }
}
