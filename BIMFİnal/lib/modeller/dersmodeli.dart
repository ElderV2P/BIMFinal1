class DersModeli {
  final String? id;
  final String ad;
  final String kategori;
  final String ogretimUyesi;
  final int kredi;
  final String donem;
  final String aciklama;
  final String? gorselUrl;

  const DersModeli({
    this.id,
    required this.ad,
    required this.kategori,
    required this.ogretimUyesi,
    required this.kredi,
    required this.donem,
    required this.aciklama,
    this.gorselUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'ad': ad,
      'kategori': kategori,
      'ogretim_uyesi': ogretimUyesi,
      'kredi': kredi,
      'donem': donem,
      'aciklama': aciklama,
      'gorsel_url': gorselUrl,
    };
  }

  factory DersModeli.fromMap(String id, Map<String, dynamic> map) {
    return DersModeli(
      id: id,
      ad: map['ad'] as String? ?? '',
      kategori: map['kategori'] as String? ?? '',
      ogretimUyesi: map['ogretim_uyesi'] as String? ?? '',
      kredi: (map['kredi'] as num?)?.toInt() ?? 0,
      donem: map['donem'] as String? ?? '',
      aciklama: map['aciklama'] as String? ?? '',
      gorselUrl: map['gorsel_url'] as String?,
    );
  }

  DersModeli copyWith({
    String? id,
    String? ad,
    String? kategori,
    String? ogretimUyesi,
    int? kredi,
    String? donem,
    String? aciklama,
    String? gorselUrl,
  }) {
    return DersModeli(
      id: id ?? this.id,
      ad: ad ?? this.ad,
      kategori: kategori ?? this.kategori,
      ogretimUyesi: ogretimUyesi ?? this.ogretimUyesi,
      kredi: kredi ?? this.kredi,
      donem: donem ?? this.donem,
      aciklama: aciklama ?? this.aciklama,
      gorselUrl: gorselUrl ?? this.gorselUrl,
    );
  }
}
