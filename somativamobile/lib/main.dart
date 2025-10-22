import 'package:flutter/material.dart';
import 'views/registro_ponto_view.dart';
import 'views/historico_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // TODO: Inicialize o Firebase aqui antes de rodar
  runApp(const RegistroPontoApp());
}

class RegistroPontoApp extends StatelessWidget {
  const RegistroPontoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Registro de Ponto',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      routes: {
        '/': (_) => const RegistroPontoView(),
        '/historico': (_) => const HistoricoView(),
      },
    );
  }
}
