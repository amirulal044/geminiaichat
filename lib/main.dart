// 1. Import paket yang dibutuhkan
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
// Ganti 'nama_proyek_anda' dengan nama proyek Anda yang sebenarnya
import 'chat_screen.dart'; 

// 2. Ubah fungsi main menjadi async
Future<void> main() async {
  // 3. Pastikan Flutter Binding sudah diinisialisasi
  // Baris ini WAJIB ada jika Anda menggunakan async di dalam main()
  WidgetsFlutterBinding.ensureInitialized();

  // 4. Inilah bagian intinya: Inisialisasi Supabase
  // Kode ini dieksekusi SEBELUM runApp()
  await Supabase.initialize(
    // Ganti dengan URL Proyek Supabase Anda
    url: 'https://ubyhqrelnzhgpqpjwlnw.supabase.co', 
    // Ganti dengan Anon Key Proyek Supabase Anda
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVieWhxcmVsbnpoZ3BxcGp3bG53Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjI5NjAyMDEsImV4cCI6MjA3ODUzNjIwMX0.l4Blnu2oZDC83CdFz2bfFMoUR3rTi0Lg9NetLuPcA_o',
  );

  // 5. Setelah inisialisasi selesai, jalankan aplikasi seperti biasa
  runApp(const MyApp());
}

// Helper untuk mengakses client Supabase secara global (opsional tapi praktis)
final supabase = Supabase.instance.client;

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gemini Chat',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      // Langsung arahkan ke ChatScreen
      home: ChatScreen(), 
    );
  }
}