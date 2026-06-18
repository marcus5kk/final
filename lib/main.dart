import 'package:flutter/material.dart';
import 'config/app_config.dart';
import 'providers/favoritos_provider.dart';
import 'services/api_service.dart';
import 'screens/main_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _pronto = false;

  @override
  void initState() {
    super.initState();
    _inicializar();
  }

  Future<void> _inicializar() async {
    await ApiService.getFarmacia();
    final logado = await ApiService.estaLogado();
    if (logado) {
      await FavoritosController.instance.carregarDoServidor();
    }
    if (mounted) setState(() => _pronto = true);
  }

  @override
  Widget build(BuildContext context) {
    final corPrimaria =
        Color(int.parse(AppConfig.corPrimaria.replaceAll('#', '0xFF')));
    final corFundo =
        Color(int.parse(AppConfig.corFundo.replaceAll('#', '0xFF')));

    return MaterialApp(
      title: AppConfig.nomeFarmacia,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: corPrimaria),
        scaffoldBackgroundColor: corFundo,
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: _pronto
          ? const MainScreen()
          : Scaffold(
              backgroundColor: corPrimaria,
              body: const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
    );
  }
}
