import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/berita_model.dart';
import '../models/komentar_model.dart';
import '../providers/auth_provider.dart';
import '../providers/berita_provider.dart';

class DetailScreen extends StatelessWidget {
  final BeritaModel berita;

  const DetailScreen({super.key, required this.berita});

  @override
  Widget build(BuildContext context) {
    // Consumer untuk memastikan komentar diperbarui real-time saat ada yang baru ditambahkan
    return Consumer<BeritaProvider>(
      builder: (context, beritaProvider, child) {
        // Ambil data berita yang paling up-to-date dari state provider
        final currentBerita = beritaProvider.beritas.firstWhere(
            (b) => b.id == berita.id, 
            orElse: () => berita 
        );

        return Scaffold(
          appBar: AppBar(
            title: Text(currentBerita.judul, maxLines: 1, overflow: TextOverflow.ellipsis),
            backgroundColor: Theme.of(context).primaryColor,
            foregroundColor: Colors.white,
          ),
          body: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              // JUDUL & INFO
              Text(
                currentBerita.judul,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Oleh: ${currentBerita.user.name}',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(fontStyle: FontStyle.italic, color: Colors.grey),
              ),
              const Divider(height: 20),

              // KONTEN
              Text(
                currentBerita.konten,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const Divider(height: 40),

              // BAGIAN KOMENTAR
              Text(
                'Komentar (${currentBerita.komentars.length}):',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 10),
              
              // Form Komentar
              _KomentarForm(beritaId: currentBerita.id),

              // Daftar Komentar (Memutar urutan agar komentar terbaru di atas)
              ...currentBerita.komentars.map((komentar) => _KomentarTile(komentar: komentar)).toList().reversed, 
            ],
          ),
        );
      },
    );
  }
}

class _KomentarForm extends StatefulWidget {
  final int beritaId;
  const _KomentarForm({required this.beritaId});

  @override
  State<_KomentarForm> createState() => _KomentarFormState();
}

class _KomentarFormState extends State<_KomentarForm> {
  final TextEditingController _komentarController = TextEditingController();
  bool _isSending = false;

  void _submitKomentar(BuildContext context) async {
    if (_komentarController.text.isEmpty) return;

    final beritaProvider = Provider.of<BeritaProvider>(context, listen: false);
    
    setState(() => _isSending = true);

    try {
      await beritaProvider.postKomentar(widget.beritaId, _komentarController.text);
      if (mounted) {
        _komentarController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Komentar berhasil ditambahkan!')),
        );
      }
    } catch (e) {
      if (mounted) {
        String errorMessage = e.toString();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                errorMessage.contains('login') 
                ? 'Anda harus login untuk berkomentar.' 
                : 'Gagal Kirim Komentar.'
            ),
          ),
        );
      }
    } finally {
      setState(() => _isSending = false);
    }
  }

  @override
  void dispose() {
    _komentarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    
    // Tampilkan tombol login jika user belum login
    if (!authProvider.isAuthenticated) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 15),
        child: TextButton.icon(
          icon: const Icon(Icons.lock),
          label: const Text('Login untuk menambahkan komentar'),
          onPressed: () => Navigator.pushNamed(context, '/login'),
        ),
      );
    }
    
    // Tampilkan form input jika sudah login
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 15.0),
      child: TextField(
        controller: _komentarController,
        decoration: InputDecoration(
          labelText: 'Tambahkan Komentar...',
          suffixIcon: _isSending
              ? const Padding(padding: EdgeInsets.all(10), child: CircularProgressIndicator())
              : IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: _isSending ? null : () => _submitKomentar(context),
                ),
          border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
        ),
        enabled: !_isSending,
      ),
    );
  }
}

class _KomentarTile extends StatelessWidget {
  final KomentarModel komentar;
  const _KomentarTile({required this.komentar});

  @override
  Widget build(BuildContext context) {
    // Format tanggal menggunakan intl
    final formatter = DateFormat('dd MMM yyyy HH:mm');
    
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const CircleAvatar(
        child: Icon(Icons.person),
      ),
      title: Text(
        komentar.user.name,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
      ),
      subtitle: Text(komentar.isi),
      trailing: Text(
        formatter.format(DateTime.parse(komentar.createdAt)),
        style: const TextStyle(fontSize: 10, color: Colors.grey),
      ),
    );
  }
}