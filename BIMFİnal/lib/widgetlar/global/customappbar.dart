import 'package:flutter/material.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String baslik;
  final List<Widget>? aksiyonlar;
  final bool geriButonuGoster;

  const CustomAppBar({
    super.key,
    required this.baslik,
    this.aksiyonlar,
    this.geriButonuGoster = false,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(
        baslik,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      centerTitle: true,
      automaticallyImplyLeading: geriButonuGoster,
      actions: aksiyonlar,
      elevation: 2,
    );
  }
}
