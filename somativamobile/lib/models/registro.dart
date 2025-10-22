// lib/models/registro.dart
// Modelo de dados para o sistema de Registro de Ponto

class Registro {
  final String id;
  final String nomeFuncionario;
  final DateTime dataHora;
  final String tipo; // "Entrada" ou "Saída"
  final String? localizacao;
  final String? observacao;

  Registro({
    required this.id,
    required this.nomeFuncionario,
    required this.dataHora,
    required this.tipo,
    this.localizacao,
    this.observacao,
  });

  /// Converte o objeto em Map (para salvar no Firestore)
  Map<String, dynamic> toMap() {
    return {
      'nomeFuncionario': nomeFuncionario,
      'dataHora': dataHora.toIso8601String(),
      'tipo': tipo,
      'localizacao': localizacao ?? '',
      'observacao': observacao ?? '',
    };
  }

  /// Cria um objeto Registro a partir de um Map
  factory Registro.fromMap(String id, Map<String, dynamic> map) {
    DateTime dataHora;

    // Tenta converter o campo dataHora, mesmo se vier como Timestamp (Firestore)
    if (map['dataHora'] is DateTime) {
      dataHora = map['dataHora'];
    } else if (map['dataHora'] is String) {
      dataHora = DateTime.tryParse(map['dataHora']) ?? DateTime.now();
    } else if (map['dataHora'] is Map && map['dataHora']['_seconds'] != null) {
      // Fallback caso venha em formato Timestamp serializado
      dataHora = DateTime.fromMillisecondsSinceEpoch(
          (map['dataHora']['_seconds'] as int) * 1000);
    } else {
      dataHora = DateTime.now();
    }

    return Registro(
      id: id,
      nomeFuncionario: map['nomeFuncionario'] ?? '',
      dataHora: dataHora,
      tipo: map['tipo'] ?? '',
      localizacao: map['localizacao'] ?? '',
      observacao: map['observacao'] ?? '',
    );
  }

  /// Converte o registro em um formato legível (útil para debug)
  @override
  String toString() {
    return 'Registro(id: $id, nomeFuncionario: $nomeFuncionario, dataHora: $dataHora, tipo: $tipo, localizacao: $localizacao, observacao: $observacao)';
  }
}
