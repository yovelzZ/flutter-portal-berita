import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/berita_model.dart';
import '../providers/auth_provider.dart';
import '../providers/berita_provider.dart';
import 'detail_screen.dart'; 

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Panggil fetchBeritas saat pertama kali dimuat
      Provider.of<BeritaProvider>(context, listen: false).fetchBeritas();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final beritaProvider = Provider.of<BeritaProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("📰 Portal Berita", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          if (authProvider.isAuthenticated)
            TextButton(
              onPressed: authProvider.logout,
              child: const Text('Logout', style: TextStyle(color: Colors.white)),
            )
          else
            IconButton(
              icon: const Icon(Icons.login), 
              onPressed: () => Navigator.pushNamed(context, '/login'),
            )
        ],
      ),
      body: beritaProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: beritaProvider.fetchBeritas,
              child: ListView.builder(
                padding: const EdgeInsets.all(12.0),
                itemCount: beritaProvider.beritas.length,
                itemBuilder: (context, index) {
                  final berita = beritaProvider.beritas[index];
                  return BeritaCard(berita: berita);
                },
              ),
            ),
    );
  }
}

// Widget terpisah untuk tampilan kartu berita
class BeritaCard extends StatelessWidget {
  final BeritaModel berita;

  const BeritaCard({required this.berita, super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        onTap: () {
          // Navigasi ke halaman detail
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetailScreen(berita: berita),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                berita.judul,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Text(
                'Ditulis oleh: ${berita.user.name}',
                style: TextStyle(fontSize: 12, color: Colors.grey[600], fontStyle: FontStyle.italic),
              ),
              const SizedBox(height: 8),
              Text(
                berita.konten,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.comment, size: 14, color: Theme.of(context).primaryColor),
                  const SizedBox(width: 4),
                  Text(
                    '${berita.komentars.length} Komentar',
                    style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}