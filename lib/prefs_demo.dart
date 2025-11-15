import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';

class PrefsDemoPage extends StatefulWidget {
  const PrefsDemoPage({super.key});

  @override
  State<PrefsDemoPage> createState() => _PrefsDemoPageState();
}

class _PrefsDemoPageState extends State<PrefsDemoPage> {
  final TextEditingController _controller = TextEditingController();
  String _storedText = '';
  String _language = 'Indonesia';
  final List<String> _languages = ['Indonesia', 'English', '日本語'];

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _storedText = prefs.getString('greeting') ?? '';
      _language = prefs.getString('language') ?? 'Indonesia';
    });
  }

  Future<void> _saveText() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('greeting', _controller.text);
    _controller.clear();

    if (!mounted) return;
    await _loadPrefs();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('✅ Teks berhasil disimpan!')),
    );
  }

  Future<void> _changeLanguage(String? value) async {
    if (value == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', value);

    if (!mounted) return;
    setState(() => _language = value);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('🌐 Bahasa diubah ke: $value')),
    );
  }

  // 🔹 Ekspor preferensi ke file JSON
  Future<void> _exportPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final data = {
      'greeting': prefs.getString('greeting') ?? '',
      'language': prefs.getString('language') ?? 'Indonesia',
    };

    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/prefs_export.json');
    await file.writeAsString(jsonEncode(data));

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(' Preferensi diekspor ke: ${file.path}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('📋 Bab 1: Prefs Demo'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
             Navigator.pop(context);
          }
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            //  Pilihan Bahasa
            DropdownButtonFormField<String>(
              value: _language,
              items: _languages
                  .map((lang) => DropdownMenuItem(
                        value: lang,
                        child: Text(lang),
                      ))
                  .toList(),
              onChanged: _changeLanguage,
              decoration: const InputDecoration(labelText: 'Pilih Bahasa'),
            ),
            const SizedBox(height: 16),

            // Input salam
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Tulis salam',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

           //  Tombol simpan
            ElevatedButton(
              onPressed: _saveText,
              child: const Text('Simpan'),
            ),
            const SizedBox(height: 12),

            //  Tombol ekspor
            ElevatedButton(
              onPressed: _exportPrefs,
              child: const Text('Ekspor ke JSON'),
            ),

            const SizedBox(height: 20),
            const Divider(),

            //  Tampilkan hasil
            Text(
              'Tersimpan: ${_storedText.isEmpty ? "(kosong)" : _storedText}',
              style: const TextStyle(fontSize: 16),
            ),
            Text('Bahasa: $_language', style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
