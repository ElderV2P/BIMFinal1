import 'package:flutter/material.dart';

import '../../modeller/dersmodeli.dart';

class CustomCard extends StatelessWidget {
  final DersModeli ders;
  final VoidCallback? onTap;

  const CustomCard({
    super.key,
    required this.ders,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              _gorselAlani(context),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ders.ad,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ders.ogretimUyesi,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _etiket(context, ders.kategori, Icons.category),
                        const SizedBox(width: 8),
                        _etiket(context, '${ders.kredi} Kredi', Icons.star),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }

  Widget _gorselAlani(BuildContext context) {
    if (ders.gorselUrl != null && ders.gorselUrl!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          ders.gorselUrl!,
          width: 64,
          height: 64,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _varsayilanIkon(context),
        ),
      );
    }
    return _varsayilanIkon(context);
  }

  Widget _varsayilanIkon(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        Icons.menu_book,
        color: Theme.of(context).colorScheme.primary,
        size: 32,
      ),
    );
  }

  Widget _etiket(BuildContext context, String metin, IconData ikon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ikon, size: 14),
          const SizedBox(width: 4),
          Text(metin, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}
