import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

class FileDemoPage extends StatefulWidget {
  const FileDemoPage({super.key});

  @override
  State<FileDemoPage> createState() => _FileDemoPageState();
}

class _FileDemoPageState extends State<FileDemoPage> {
  Map<String, dynamic>? _profileData;
  late File _profileFile;

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _ageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initFile();
  }

  Future<void> _initFile() async {
    final dir = await getApplicationDocumentsDirectory();
    _profileFile = File('${dir.path}/profile.json');
    await _loadProfile();
  }

  Future<void> _saveProfile() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final ageText = _ageController.text.trim();

    if (name.isEmpty || email.isEmpty || ageText.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua field harus diisi!')),
      );
      return;
    }

    final age = int.tryParse(ageText);
    if (age == null || age <= 0) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Usia harus berupa angka positif!')),
      );
      return;
    }

    final profile = {'name': name, 'email': email, 'age': age};

    await _profileFile.writeAsString(jsonEncode(profile));
    if (!mounted) return;
    await _loadProfile();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profil berhasil disimpan!')),
    );
  }

  Future<void> _loadProfile() async {
    if (await _profileFile.exists()) {
      try {
        final content = await _profileFile.readAsString();
        final data = jsonDecode(content);
        if (!mounted) return;
        setState(() {
          _profileData = data;
          _nameController.text = data['name'];
          _emailController.text = data['email'];
          _ageController.text = data['age'].toString();
        });
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal membaca data profil.')),
        );
      }
    } else {
      if (!mounted) return;
      setState(() => _profileData = null);
    }
  }

  Future<void> _deleteProfile() async {
    if (await _profileFile.exists()) {
      await _profileFile.delete();
      if (!mounted) return;
      setState(() {
        _profileData = null;
        _nameController.clear();
        _emailController.clear();
        _ageController.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil berhasil dihapus!')),
      );
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak ada file untuk dihapus.')),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('📋 Bab 2: File Demo'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              'Simpan Profil ke file profile.json',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // 🔹 Input Form
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nama',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _ageController,
              decoration: const InputDecoration(
                labelText: 'Usia',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),

            // 🔹 Tombol Aksi (tanpa icon)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: _saveProfile,
                  style: ElevatedButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    minimumSize: const Size(100, 40),
                  ),
                  child: const Text('Simpan',
                      style: TextStyle(fontSize: 14)),
                ),
                ElevatedButton(
                  onPressed: _loadProfile,
                  style: ElevatedButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    minimumSize: const Size(100, 40),
                  ),
                  child: const Text('Tampilkan',
                      style: TextStyle(fontSize: 14)),
                ),
                ElevatedButton(
                  onPressed: _deleteProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    minimumSize: const Size(100, 40),
                  ),
                  child: const Text('Hapus',
                      style: TextStyle(fontSize: 14)),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // 🔹 Tampilan Data Profil
            Expanded(
              child: Center(
                child: _profileData == null
                    ? const Text(
                        'Belum ada data profil tersimpan.',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      )
                    : Card(
                        elevation: 3,
                        margin: const EdgeInsets.all(8),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Nama: ${_profileData!['name']}'),
                              Text('Email: ${_profileData!['email']}'),
                              Text('Usia: ${_profileData!['age']}'),
                            ],
                          ),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
