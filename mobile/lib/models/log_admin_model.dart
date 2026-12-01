class LogAdminModel {
  final int? idLog;
  final String idUser;
  final String aktivitas;
  final DateTime tanggalAktivitas;

  LogAdminModel({
    this.idLog,
    required this.idUser,
    required this.aktivitas,
    required this.tanggalAktivitas,
  });

  // Mengubah JSON dari Supabase menjadi Model
  factory LogAdminModel.fromJson(Map<String, dynamic> json) {
    return LogAdminModel(
      idLog: (json['id_log'] as num?)?.toInt(),
      idUser: json['id_user'] as String,
      aktivitas: json['aktivitas'] as String,
      tanggalAktivitas: DateTime.parse(json['tanggal_aktivitas'].toString())
          .toLocal(),
    );
  }

  // Mengubah Model menjadi JSON
  Map<String, dynamic> toJson() {
    return {
      'id_log': idLog,
      'id_user': idUser,
      'aktivitas': aktivitas,
      'tanggal_aktivitas': tanggalAktivitas.toUtc().toIso8601String(),
    };
  }
}
