import 'package:flutter/material.dart';
import '../controllers/registro_firestore_controller.dart';
import '../models/registro.dart';
import 'detalhes_registro_view.dart';

class HistoricoView extends StatelessWidget {
  const HistoricoView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = RegistroFirestoreController();

    return Scaffold(
      appBar: AppBar(title: const Text('Histórico de Pontos')),
      body: StreamBuilder<List<Registro>>(
        stream: controller.getRegistros(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final registros = snapshot.data ?? [];
          if (registros.isEmpty) {
            return const Center(child: Text('Nenhum ponto registrado ainda.'));
          }

          return ListView.builder(
            itemCount: registros.length,
            itemBuilder: (context, index) {
              final r = registros[index];
              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  leading: Icon(
                    r.tipo == 'Entrada' ? Icons.login : Icons.logout,
                    color: r.tipo == 'Entrada' ? Colors.green : Colors.red,
                  ),
                  title: Text(r.tipo),
                  subtitle: Text(
                    '${r.dataHora.toString().substring(0, 16)}\n${r.localizacao}',
                  ),
                  isThreeLine: true,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetalhesRegistroView(registro: r),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
