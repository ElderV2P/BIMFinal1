import 'package:flutter/material.dart';

class StatCard extends StatelessWidget {
  final String baslik;
  final String deger;
  final IconData ikon;
  final Color? renk;

  const StatCard({
    super.key,
    required this.baslik,
    required this.deger,
    required this.ikon,
    this.renk,
  });

  @override
  Widget build(BuildContext context) {
    final cardRenk = renk ?? Theme.of(context).colorScheme.primary;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [cardRenk, cardRenk.withValues(alpha: 0.75)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: cardRenk.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(ikon, color: Colors.white70, size: 22),
            const Spacer(),
            Text(
              deger,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              baslik,
              style: const TextStyle(color: Colors.white70, fontSize: 11),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
