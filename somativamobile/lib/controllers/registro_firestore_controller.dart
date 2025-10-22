// lib/controllers/registro_firestore_controller.dart
// Controller para gerenciar registros de ponto entre o app e o Firestore.
// Coleção: "usuarios" -> subcoleção: "registros_ponto"

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/registro.dart';

class RegistroFirestoreController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? get usuarioAtual => _auth.currentUser;

  String get _basePath {
    final uid = usuarioAtual?.uid;
    if (uid == null) throw Exception('Usuário não autenticado.');
    return 'usuarios/$uid/registros_ponto';
  }

  /// Stream com todos os registros do usuário ordenados por dataHora desc
  Stream<List<Registro>> getRegistros() {
    if (usuarioAtual == null) return Stream.value([]);
    return _db
        .collection(_basePath)
        .orderBy('dataHora', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => _docToRegistro(d.id, d.data())).toList());
  }

  /// Recupera registros entre um intervalo de datas (inclusive)
  Stream<List<Registro>> getRegistrosPorPeriodo(DateTime inicio, DateTime fim) {
    if (usuarioAtual == null) return Stream.value([]);
    final startTs = Timestamp.fromDate(
        DateTime(inicio.year, inicio.month, inicio.day, 0, 0, 0));
    final endTs = Timestamp.fromDate(
        DateTime(fim.year, fim.month, fim.day, 23, 59, 59, 999));
    return _db
        .collection(_basePath)
        .where('dataHora', isGreaterThanOrEqualTo: startTs)
        .where('dataHora', isLessThanOrEqualTo: endTs)
        .orderBy('dataHora', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => _docToRegistro(d.id, d.data())).toList());
  }

  /// Recupera registros de um dia específico
  Stream<List<Registro>> getRegistrosDoDia(DateTime dia) {
    final inicio = DateTime(dia.year, dia.month, dia.day);
    final fim = DateTime(dia.year, dia.month, dia.day, 23, 59, 59, 999);
    return getRegistrosPorPeriodo(inicio, fim);
  }

  /// Adiciona um registro. Se registro.id for vazio, gera um ID automático.
  Future<void> adicionarRegistro(Registro registro) async {
    if (usuarioAtual == null) throw Exception('Usuário não autenticado.');
    try {
      final docRef = (registro.id.isEmpty)
          ? _db.collection(_basePath).doc()
          : _db.collection(_basePath).doc(registro.id);

      final data = _registroToMap(registro);
      await docRef.set(data);
    } catch (e) {
      // Lançar para a UI tratar se necessário
      rethrow;
    }
  }

  /// Atualiza um registro existente (por id)
  Future<void> atualizarRegistro(Registro registro) async {
    if (usuarioAtual == null) throw Exception('Usuário não autenticado.');
    if (registro.id.isEmpty) throw Exception('ID do registro é obrigatório para atualizar.');
    try {
      final docRef = _db.collection(_basePath).doc(registro.id);
      final data = _registroToMap(registro);
      await docRef.update(data);
    } catch (e) {
      rethrow;
    }
  }

  /// Deleta um registro por id
  Future<void> deletarRegistro(String registroId) async {
    if (usuarioAtual == null) throw Exception('Usuário não autenticado.');
    if (registroId.isEmpty) return;
    try {
      await _db.collection(_basePath).doc(registroId).delete();
    } catch (e) {
      rethrow;
    }
  }

  /// Contagem de pontos em um dia (útil para validar dupla batida, etc.)
  Future<int> contarPontosNoDia(DateTime dia) async {
    if (usuarioAtual == null) return 0;
    final inicio = Timestamp.fromDate(DateTime(dia.year, dia.month, dia.day, 0, 0));
    final fim = Timestamp.fromDate(DateTime(dia.year, dia.month, dia.day, 23, 59, 59, 999));
    final snap = await _db
        .collection(_basePath)
        .where('dataHora', isGreaterThanOrEqualTo: inicio)
        .where('dataHora', isLessThanOrEqualTo: fim)
        .get();
    return snap.docs.length;
  }

  // -----------------------
  // Helpers para conversão
  // -----------------------

  Map<String, dynamic> _registroToMap(Registro r) {
    return {
      'nomeFuncionario': r.nomeFuncionario,
      // Armazenamos DateTime como Timestamp no Firestore
      'dataHora': Timestamp.fromDate(r.dataHora),
      'tipo': r.tipo,
      'localizacao': r.localizacao ?? '',
      'observacao': r.observacao ?? '',
      // não gravamos 'id' pois usamos o docId; porém manteremos caso queira armazenar redundância
      'createdBy': usuarioAtual?.uid ?? '',
    };
  }

  Registro _docToRegistro(String docId, Map<String, dynamic> map) {
    final ts = map['dataHora'];
    DateTime dataHora;
    if (ts is Timestamp) {
      dataHora = ts.toDate();
    } else if (ts is Map && ts['_seconds'] != null) {
      // fallback para estruturas inesperadas
      dataHora = DateTime.fromMillisecondsSinceEpoch((ts['_seconds'] as int) * 1000);
    } else {
      dataHora = DateTime.tryParse(map['dataHora']?.toString() ?? '') ?? DateTime.now();
    }

    return Registro(
      id: docId,
      nomeFuncionario: map['nomeFuncionario'] ?? '',
      dataHora: dataHora,
      tipo: map['tipo'] ?? '',
      localizacao: map['localizacao'] ?? '',
      observacao: map['observacao'] ?? '',
    );
  }
}
