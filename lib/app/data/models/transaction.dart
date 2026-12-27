class TransactionItem {
  const TransactionItem({
    required this.id,
    required this.judul,
    required this.jenis,
    required this.nominal,
    required this.tanggal,
    this.catatan,
  });

  final int id;
  final String judul;
  final String jenis;
  final int nominal;
  final DateTime tanggal;
  final String? catatan;

  bool get isIncome => jenis == 'pemasukan';

  factory TransactionItem.fromJson(Map<String, dynamic> json) =>
      TransactionItem(
        id: json['id'] as int,
        judul: json['judul'] as String,
        jenis: json['jenis'] as String,
        nominal: json['nominal'] as int,
        tanggal: DateTime.parse(json['tanggal'] as String),
        catatan: json['catatan'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'judul': judul,
        'jenis': jenis,
        'nominal': nominal,
        'tanggal': tanggal.toIso8601String().split('T').first,
        'catatan': catatan,
      };
}
