import 'package:flutter/material.dart';

import '../modeller/dersmodeli.dart';
import '../modeller/planmodeli.dart';
import '../servisler/firebaseservice.dart';
import '../servisler/sqliteservice.dart';
import '../widgetlar/components/custombutton.dart';
import '../widgetlar/global/customappbar.dart';
import '../widgetlar/global/custombottomnavbar.dart';

class ProgramEkrani extends StatefulWidget {
  const ProgramEkrani({super.key});

  @override
  State<ProgramEkrani> createState() => _ProgramEkraniState();
}

class _ProgramEkraniState extends State<ProgramEkrani> {
  int _seciliGunIndex = 0;
  List<PlanModeli> _planlar = [];
  bool _yukleniyor = true;

  @override
  void initState() {
    super.initState();
    _planlariYukle();
  }

  Future<void> _planlariYukle() async {
    setState(() => _yukleniyor = true);
    final planlar = await SqliteService.planlariGetir();
    setState(() {
      _planlar = planlar;
      _yukleniyor = false;
    });
  }

  Future<void> _planEkleDialog() async {
    final dersler = await FirebaseService.dersleriGetir();
    final offline = dersler.isEmpty
        ? await SqliteService.onbellektenDersleriGetir()
        : dersler;

    if (!mounted) return;

    String seciliDers = offline.isNotEmpty ? offline.first.ad : '';
    String seciliGun = PlanModeli.gunler[_seciliGunIndex];
    final baslangicCtrl = TextEditingController(text: '09:00');
    final bitisCtrl = TextEditingController(text: '11:00');
    final salonCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Derse Ekle'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (offline.isNotEmpty)
                DropdownButtonFormField<String>(
                  value: seciliDers,
                  decoration: const InputDecoration(labelText: 'Ders'),
                  items: offline
                      .map((d) => DropdownMenuItem(value: d.ad, child: Text(d.ad)))
                      .toList(),
                  onChanged: (v) => seciliDers = v!,
                ),
              DropdownButtonFormField<String>(
                value: seciliGun,
                decoration: const InputDecoration(labelText: 'Gün'),
                items: PlanModeli.gunler
                    .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                    .toList(),
                onChanged: (v) => seciliGun = v!,
              ),
              TextField(
                controller: baslangicCtrl,
                decoration: const InputDecoration(labelText: 'Başlangıç (09:00)'),
              ),
              TextField(
                controller: bitisCtrl,
                decoration: const InputDecoration(labelText: 'Bitiş (11:00)'),
              ),
              TextField(
                controller: salonCtrl,
                decoration: const InputDecoration(labelText: 'Salon'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('İptal')),
          ElevatedButton(
            onPressed: () async {
              DersModeli? ders;
              for (final d in offline) {
                if (d.ad == seciliDers) {
                  ders = d;
                  break;
                }
              }
              await SqliteService.planEkle(PlanModeli(
                dersAdi: seciliDers,
                dersId: ders?.id,
                gun: seciliGun,
                baslangicSaati: baslangicCtrl.text,
                bitisSaati: bitisCtrl.text,
                salon: salonCtrl.text,
                ogretimUyesi: ders?.ogretimUyesi ?? '',
              ));
              if (ctx.mounted) Navigator.pop(ctx);
              _planlariYukle();
            },
            child: const Text('Ekle'),
          ),
        ],
      ),
    );
  }

  List<PlanModeli> _gunPlanlari(String gun) {
    return _planlar.where((p) => p.gun == gun).toList()
      ..sort((a, b) => a.baslangicSaati.compareTo(b.baslangicSaati));
  }

  @override
  Widget build(BuildContext context) {
    final seciliGun = PlanModeli.gunler[_seciliGunIndex];
    final gunPlanlari = _gunPlanlari(seciliGun);

    return Scaffold(
      appBar: const CustomAppBar(baslik: 'Akademik Planlama'),
      body: _yukleniyor
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                SizedBox(
                  height: 48,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    itemCount: PlanModeli.gunler.length,
                    itemBuilder: (_, i) {
                      final secili = i == _seciliGunIndex;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ChoiceChip(
                          label: Text(PlanModeli.gunler[i]),
                          selected: secili,
                          onSelected: (_) => setState(() => _seciliGunIndex = i),
                        ),
                      );
                    },
                  ),
                ),
                Expanded(
                  child: gunPlanlari.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.event_busy, size: 64, color: Colors.grey.shade400),
                              const SizedBox(height: 12),
                              Text('$seciliGun günü ders yok'),
                              const SizedBox(height: 16),
                              CustomButton(
                                metin: 'Ders Ekle',
                                ikon: Icons.add,
                                onPressed: _planEkleDialog,
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: gunPlanlari.length,
                          itemBuilder: (_, i) {
                            final plan = gunPlanlari[i];
                            return _planKarti(plan);
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _planEkleDialog,
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        seciliIndex: 1,
        onTap: (index) {
          if (index == 0) Navigator.pushReplacementNamed(context, '/ana');
          if (index == 2) Navigator.pushNamed(context, '/istatistikler');
          if (index == 3) Navigator.pushNamed(context, '/ders-ekle');
        },
      ),
    );
  }

  Widget _planKarti(PlanModeli plan) {
    return Dismissible(
      key: ValueKey(plan.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) async {
        if (plan.id != null) await SqliteService.planSil(plan.id!);
        _planlariYukle();
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: IntrinsicHeight(
          child: Row(
            children: [
              Container(
                width: 6,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plan.dersAdi,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      if (plan.ogretimUyesi.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(plan.ogretimUyesi, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.access_time, size: 16, color: Colors.grey.shade600),
                          const SizedBox(width: 4),
                          Text('${plan.baslangicSaati} - ${plan.bitisSaati}'),
                          if (plan.salon.isNotEmpty) ...[
                            const SizedBox(width: 16),
                            Icon(Icons.room, size: 16, color: Colors.grey.shade600),
                            const SizedBox(width: 4),
                            Text(plan.salon),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
