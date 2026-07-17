import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final nimController = TextEditingController();
  final namaController = TextEditingController();

  final box = Hive.box('mahasiswaBox');

  bool isEdit = false;
  int selectedIndex = -1;

  void simpanData() {
    String nim = nimController.text.trim();
    String nama = namaController.text.trim();

    if (nim.isEmpty || nama.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('NIM dan Nama wajib diisi!')),
      );
      return;
    }

    Map<String, dynamic> data = {'nim': nim, 'nama': nama};

    if (isEdit) {
      box.putAt(selectedIndex, data);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Data berhasil diupdate!')));
    } else {
      box.add(data);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Data berhasil disimpan!')));
    }

    clearForm();
    setState(() {}); //refresh UI setelah simpan atau update data
  }

  void editData(int index) {
    var data = box.getAt(index);

    nimController.text = data['nim'];
    namaController.text = data['nama'];

    isEdit = true;
    selectedIndex = index;

    setState(() {});
  }

  void hapusData(int index) {
    showDialog(context) {
      return AlertDialog(
        title: const Text('Konfirmasi'),
        content: const Text('Yakin ingin menghapus data?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              box.deleteAt(index);
              Navigator.pop(context);
              setState(() {});

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Data berhasil dihapus!')),
              ); //refresh UI setelah hapus data
            },
            child: const Text('Hapus'),
          ),
        ],
      );
    }
  }

  void clearForm() {
    nimController.clear();
    namaController.clear();

    isEdit = false;
    selectedIndex = -1;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('CRUD Hive Mahasiswa')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nimController,
              decoration: const InputDecoration(
                labelText: 'NIM',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 10), //jarak antara kotak

            TextField(
              controller: namaController,
              decoration: const InputDecoration(
                labelText: 'Nama',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 10), //jarak antara kotak

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: simpanData,
                child: Text(isEdit ? 'Update' : 'Simpan'),
              ),
            ),

            const SizedBox(height: 20), //jarak antara tombol dan list

            Expanded(
              child: ValueListenableBuilder(
                valueListenable: box.listenable(),
                builder: (context, value, child) {
                  if (box.isEmpty) {
                    return const Center(
                      child: Text('Belum ada data mahasiswa.'),
                    );
                  }

                  return ListView.builder(
                    itemCount: box.length,
                    itemBuilder: (context, index) {
                      var data = box.getAt(index);
                      return Card(
                        child: ListTile(
                          title: Text(data['nim']),
                          subtitle: Text(data['nama']),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: () {
                                  editData(index);
                                },
                                icon: const Icon(Icons.edit),
                              ),
                              IconButton(
                                onPressed: () {
                                  hapusData(index);
                                },
                                icon: const Icon(Icons.delete),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
