import 'package:flutter/material.dart';

import 'db/database_helper.dart';
import 'models/order_record.dart';

void main() => runApp(const IkapiApp());

class IkapiApp extends StatelessWidget {
  const IkapiApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'IKAPI Jawa Barat',
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff27664d)),
    ),
    home: const StoreHome(),
  );
}

class StoreHome extends StatefulWidget {
  const StoreHome({super.key});
  @override
  State<StoreHome> createState() => _StoreHomeState();
}

class _StoreHomeState extends State<StoreHome> {
  int tab = 0;
  final books = const [
    'Cerita dari Priangan',
    'Ruang Kota Berkelanjutan',
    'Kisah di Tatar Sunda',
  ];
  Future<void> order(String title) async {
    await DatabaseHelper.instance.create(
      OrderRecord(
        judul: title,
        totalItem: 1,
        waktu: DateTime.now().toIso8601String(),
      ),
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pesanan tersimpan di perangkat.')),
      );
      setState(() => tab = 1);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(tab == 0 ? 'IKAPI Jawa Barat' : 'Riwayat Pesanan'),
    ),
    body: tab == 0
        ? ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Katalog Buku',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const Text('Katalog demonstrasi penerbit Jawa Barat'),
              const SizedBox(height: 12),
              for (final book in books)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.menu_book),
                    title: Text(book),
                    subtitle: const Text('IKAPI Jawa Barat'),
                    trailing: FilledButton(
                      onPressed: () => order(book),
                      child: const Text('Pesan'),
                    ),
                  ),
                ),
            ],
          )
        : const HistoryPage(),
    bottomNavigationBar: NavigationBar(
      selectedIndex: tab,
      onDestinationSelected: (v) => setState(() => tab = v),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.menu_book_outlined),
          label: 'Katalog',
        ),
        NavigationDestination(
          icon: Icon(Icons.receipt_long_outlined),
          label: 'Pesanan',
        ),
      ],
    ),
  );
}

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});
  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late Future<List<OrderRecord>> rows;
  @override
  void initState() {
    super.initState();
    rows = DatabaseHelper.instance.readAll();
  }

  void reload() => setState(() => rows = DatabaseHelper.instance.readAll());
  Future<void> edit(OrderRecord row) async {
    final c = TextEditingController(text: '${row.totalItem}');
    final n = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ubah jumlah pesanan'),
        content: TextField(
          controller: c,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Jumlah'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, int.tryParse(c.text)),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (n != null && n > 0) {
      await DatabaseHelper.instance.updateCount(row.id!, n);
      reload();
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<OrderRecord>>(
    future: rows,
    builder: (context, snapshot) {
      if (!snapshot.hasData)
        return const Center(child: CircularProgressIndicator());
      final data = snapshot.data!;
      if (data.isEmpty) return const Center(child: Text('Belum ada pesanan.'));
      return ListView.builder(
        itemCount: data.length,
        itemBuilder: (context, index) {
          final row = data[index];
          return Dismissible(
            key: ValueKey(row.id),
            direction: DismissDirection.endToStart,
            background: Container(
              color: Colors.red.shade100,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              child: const Icon(Icons.delete_outline),
            ),
            onDismissed: (_) async {
              await DatabaseHelper.instance.delete(row.id!);
              reload();
            },
            child: Card(
              child: ListTile(
                onTap: () => edit(row),
                title: Text(row.judul),
                subtitle: Text(
                  row.waktu.replaceFirst('T', ' ').substring(0, 19),
                ),
                trailing: Text('${row.totalItem} item'),
              ),
            ),
          );
        },
      );
    },
  );
}
