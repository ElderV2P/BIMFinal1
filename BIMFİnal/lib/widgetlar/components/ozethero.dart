import 'package:flutter/material.dart';

import '../../modeller/ogrencimodeli.dart';

class OzetHero extends StatelessWidget {
  final OgrenciModeli? ogrenci;
  final int toplamDers;
  final int toplamKredi;

  const OzetHero({
    super.key,
    this.ogrenci,
    required this.toplamDers,
    required this.toplamKredi,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.tertiary,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.35),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.waving_hand, color: Colors.amber, size: 24),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Merhaba, ${ogrenci?.adSoyad.split(' ').first ?? 'Öğrenci'}!',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            ogrenci?.bolum ?? 'Akademik Planlama',
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _miniStat(Icons.menu_book, '$toplamDers Ders'),
              const SizedBox(width: 16),
              _miniStat(Icons.star, '$toplamKredi Kredi'),
              const SizedBox(width: 16),
              _miniStat(Icons.badge, ogrenci?.ogrenciNo ?? ''),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniStat(IconData ikon, String metin) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(ikon, color: Colors.white60, size: 16),
        const SizedBox(width: 4),
        Text(metin, style: const TextStyle(color: Colors.white, fontSize: 12)),
      ],
    );
  }
}
