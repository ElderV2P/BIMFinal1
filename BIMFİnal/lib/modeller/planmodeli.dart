class PlanModeli {
  final int? id;
  final String dersAdi;
  final String? dersId;
  final String gun;
  final String baslangicSaati;
  final String bitisSaati;
  final String salon;
  final String ogretimUyesi;

  const PlanModeli({
    this.id,
    required this.dersAdi,
    this.dersId,
    required this.gun,
    required this.baslangicSaati,
    required this.bitisSaati,
    this.salon = '',
    this.ogretimUyesi = '',
  });

  static const gunler = [
    'Pazartesi',
    'Salı',
    'Çarşamba',
    'Perşembe',
    'Cuma',
  ];

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ders_adi': dersAdi,
      'ders_id': dersId,
      'gun': gun,
      'baslangic_saati': baslangicSaati,
      'bitis_saati': bitisSaati,
      'salon': salon,
      'ogretim_uyesi': ogretimUyesi,
    };
  }

  factory PlanModeli.fromMap(Map<String, dynamic> map) {
    return PlanModeli(
      id: map['id'] as int?,
      dersAdi: map['ders_adi'] as String,
      dersId: map['ders_id'] as String?,
      gun: map['gun'] as String,
      baslangicSaati: map['baslangic_saati'] as String,
      bitisSaati: map['bitis_saati'] as String,
      salon: map['salon'] as String? ?? '',
      ogretimUyesi: map['ogretim_uyesi'] as String? ?? '',
    );
  }
}
