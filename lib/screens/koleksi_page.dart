import 'package:flutter/material.dart';
import 'package:jejak_pahlawan/screens/catatan_tab.dart';
import 'package:jejak_pahlawan/screens/era_tab.dart';

class KoleksiPage extends StatefulWidget {
  const KoleksiPage({super.key, required this.refreshSignal});

  final int refreshSignal;

  @override
  State<KoleksiPage> createState() => _KoleksiPageState();
}

class _KoleksiPageState extends State<KoleksiPage> {
  int _versi = 0;

  @override
  void didUpdateWidget(covariant KoleksiPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshSignal != widget.refreshSignal) {
      _versi++;
    }
  }

  void _dataBerubah() => setState(() => _versi++);

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Koleksi'),
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: 'Era'),
              Tab(text: 'Catatan Pahlawan'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            EraTab(versi: _versi, onBerubah: _dataBerubah),
            CatatanTab(versi: _versi, onBerubah: _dataBerubah),
          ],
        ),
      ),
    );
  }
}
