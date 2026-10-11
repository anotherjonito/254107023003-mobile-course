import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Profil Mahasiswa',
      debugShowCheckedModeBanner: false,
      home: ProfilMahasiswa(),
    );
  }
}

class ProfilMahasiswa extends StatelessWidget {
  const ProfilMahasiswa({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil Mahasiswa')),
      body: const SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.person, size: 64),
                SizedBox(height: 16),
                Text('Joni Yoga Kusuma', style: TextStyle(fontSize: 24)),
                SizedBox(height: 8),
                Text('NIM: 254107023003'),
                Text('Pemrograman Mobile - Minggu 1'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
