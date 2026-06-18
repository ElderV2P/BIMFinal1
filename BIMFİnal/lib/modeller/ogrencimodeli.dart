class OgrenciModeli {
  final int? id;
  final String ogrenciNo;
  final String adSoyad;
  final String email;
  final String bolum;
  final String? fotoYolu;

  const OgrenciModeli({
    this.id,
    required this.ogrenciNo,
    required this.adSoyad,
    required this.email,
    required this.bolum,
    this.fotoYolu,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ogrenci_no': ogrenciNo,
      'ad_soyad': adSoyad,
      'email': email,
      'bolum': bolum,
      'foto_yolu': fotoYolu,
    };
  }

  factory OgrenciModeli.fromMap(Map<String, dynamic> map) {
    return OgrenciModeli(
      id: map['id'] as int?,
      ogrenciNo: map['ogrenci_no'] as String,
      adSoyad: map['ad_soyad'] as String,
      email: map['email'] as String,
      bolum: map['bolum'] as String,
      fotoYolu: map['foto_yolu'] as String?,
    );
  }

  OgrenciModeli copyWith({
    int? id,
    String? ogrenciNo,
    String? adSoyad,
    String? email,
    String? bolum,
    String? fotoYolu,
  }) {
    return OgrenciModeli(
      id: id ?? this.id,
      ogrenciNo: ogrenciNo ?? this.ogrenciNo,
      adSoyad: adSoyad ?? this.adSoyad,
      email: email ?? this.email,
      bolum: bolum ?? this.bolum,
      fotoYolu: fotoYolu ?? this.fotoYolu,
    );
  }
}
