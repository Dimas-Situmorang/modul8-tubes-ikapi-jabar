class OrderRecord {
  const OrderRecord({
    this.id,
    required this.judul,
    required this.totalItem,
    required this.waktu,
  });
  final int? id;
  final String judul;
  final int totalItem;
  final String waktu;
  Map<String, Object?> toMap() => {
    'id': id,
    'judul': judul,
    'total_item': totalItem,
    'waktu': waktu,
  };
  factory OrderRecord.fromMap(Map<String, Object?> map) => OrderRecord(
    id: map['id'] as int,
    judul: map['judul'] as String,
    totalItem: map['total_item'] as int,
    waktu: map['waktu'] as String,
  );
}
