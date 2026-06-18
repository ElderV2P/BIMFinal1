import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  final String metin;
  final VoidCallback? onPressed;
  final IconData? ikon;
  final bool yukleniyor;
  final Color? arkaPlanRengi;

  const CustomButton({
    super.key,
    required this.metin,
    this.onPressed,
    this.ikon,
    this.yukleniyor = false,
    this.arkaPlanRengi,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton.icon(
        onPressed: yukleniyor ? null : onPressed,
        icon: yukleniyor
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
            : Icon(ikon ?? Icons.check),
        label: Text(metin),
        style: ElevatedButton.styleFrom(
          backgroundColor: arkaPlanRengi ?? Theme.of(context).colorScheme.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}
