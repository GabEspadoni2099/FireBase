import 'package:flutter/material.dart';
import '../controllers/registro_firestore_controller.dart';
import '../models/registro.dart';
import 'historico_view.dart';

class RegistroPontoView extends StatefulWidget {
  const RegistroPontoView({super.key});

  @override
  State<RegistroPontoView> createState() => _RegistroPontoViewState();
}

class _RegistroPontoViewState extends State<RegistroPontoView> {
  final _controller = RegistroFirestoreController();
  bool _registrando = false;

  Future<void> _baterPonto(String tipo) async {
    setState(() => _registrando = true);
    try {
      final registro = Registro(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        nomeFuncionario: 'Usuário Exemplo', // substitua pelo nome do usuário autenticado
        dataHora: DateTime.now(),
        tipo: tipo,
        localizacao: 'Escritório Central', // pode ser dinâmico (geolocalização)
      );
      await _controller.adicionarRegistro(registro);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ponto de $tipo registrado com sucesso!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao registrar ponto: $e')),
      );
    } finally {
      setState(() => _registrando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registro de Ponto'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HistoricoView()),
              );
            },
          )
        ],
      ),
      body: Center(
        child: _registrando
            ? const CircularProgressIndicator()
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.access_time, size: 100, color: Colors.blueGrey),
                  const SizedBox(height: 20),
                  const Text(
                    'Bater Ponto',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 40),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.login),
                    label: const Text('Registrar Entrada'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                    ),
                    onPressed: () => _baterPonto('Entrada'),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.logout),
                    label: const Text('Registrar Saída'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                    ),
                    onPressed: () => _baterPonto('Saída'),
                  ),
                ],
              ),
      ),
    );
  }
}
