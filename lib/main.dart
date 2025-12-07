import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/berita_provider.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // 1. AuthProvider
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        
        // 2. BeritaProvider (tergantung pada AuthProvider)
        ChangeNotifierProxyProvider<AuthProvider, BeritaProvider>(
          create: (context) => BeritaProvider(context.read<AuthProvider>()), 
          update: (context, auth, previousBerita) => BeritaProvider(auth),
        ),
      ],
      child: MaterialApp(
        title: 'Portal Berita Flutter',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.red),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(elevation: 4, centerTitle: true),
        ),
        
        // Navigasi Utama
        routes: {
          '/': (context) => const HomeScreen(), 
          '/login': (context) => const LoginScreen(),
        },
        initialRoute: '/', // Mulai dari HomeScreen
      ),
    );
  }
}