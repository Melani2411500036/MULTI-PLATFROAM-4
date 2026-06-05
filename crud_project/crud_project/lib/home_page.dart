import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final Box box = Hive.box('mahasiswa');

  final TextEditingController nimController =
      TextEditingController();

  final TextEditingController namaController =
      TextEditingController();

  bool isEdit = false;
  int? selectedIndex;

  void simpanData() {
    if (nimController.text.isEmpty ||
        namaController.text.isEmpty) {
      return;
    }

    box.add({
      'nim': nimController.text,
      'nama': namaController.text,
    });

    nimController.clear();
    namaController.clear();

    setState(() {});
  }

  void editData(int index) {
    final data = box.getAt(index);

    nimController.text = data['nim'];
    namaController.text = data['nama'];

    setState(() {
      isEdit = true;
      selectedIndex = index;
    });
  }

  void updateData() {
    if (selectedIndex == null) return;

    box.putAt(selectedIndex!, {
      'nim': nimController.text,
      'nama': namaController.text,
    });

    nimController.clear();
    namaController.clear();

    setState(() {
      isEdit = false;
      selectedIndex = null;
    });
  }

  void hapusData(int index) {
    box.deleteAt(index);

    setState(() {});
  }

  @override
  void dispose() {
    nimController.dispose();
    namaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Data Mahasiswa"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nimController,
              decoration: const InputDecoration(
                labelText: "NIM",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: namaController,
              decoration: const InputDecoration(
                labelText: "Nama",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed:
                    isEdit ? updateData : simpanData,
                child: Text(
                  isEdit ? "Update" : "Simpan",
                ),
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: ValueListenableBuilder(
                valueListenable: box.listenable(),
                builder: (context, Box box, _) {
                  if (box.isEmpty) {
                    return const Center(
                      child: Text(
                        "Belum ada data mahasiswa",
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: box.length,
                    itemBuilder: (context, index) {
                      final data = box.getAt(index);

                      return Card(
                        margin:
                            const EdgeInsets.only(
                          bottom: 10,
                        ),
                        child: ListTile(
                          title: Text(
                            data['nama'],
                          ),
                          subtitle: Text(
                            data['nim'],
                          ),
                          trailing: Row(
                            mainAxisSize:
                                MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: () =>
                                    editData(index),
                                icon: const Icon(
                                  Icons.edit,
                                ),
                              ),
                              IconButton(
                                onPressed: () =>
                                    hapusData(index),
                                icon: const Icon(
                                  Icons.delete,
                                ),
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