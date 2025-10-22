import 'package:flutter/material.dart';
import '../models/registro.dart';

class DetalhesRegistroView extends StatelessWidget {
  final Registro registro;
  const DetalhesRegistroView({super.key, required this.registro});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detalhes do Registro')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              registro.tipo,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: registro.tipo == 'Entrada' ? Colors.green : Colors.red,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Funcionário: ${registro.nomeFuncionario}',
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              'Data e Hora: ${registro.dataHora.toString().substring(0, 19)}',
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              'Localização: ${registro.localizacao}',
              style: const TextStyle(fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}
