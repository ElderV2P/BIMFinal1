class KategoriModeli {
  final String ad;
  final String aciklama;
  final String ikonAdi;
  final int dersSayisi;

  const KategoriModeli({
    required this.ad,
    required this.aciklama,
    required this.ikonAdi,
    this.dersSayisi = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'ad': ad,
      'aciklama': aciklama,
      'ikon_adi': ikonAdi,
      'ders_sayisi': dersSayisi,
    };
  }

  factory KategoriModeli.fromMap(Map<String, dynamic> map) {
    return KategoriModeli(
      ad: map['ad'] as String? ?? '',
      aciklama: map['aciklama'] as String? ?? '',
      ikonAdi: map['ikon_adi'] as String? ?? 'school',
      dersSayisi: (map['ders_sayisi'] as num?)?.toInt() ?? 0,
    );
  }
}
