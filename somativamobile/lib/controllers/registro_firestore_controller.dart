// lib/controllers/registro_firestore_controller.dart
// Controller para gerenciar o relacionamento entre o modelo Movie e o Firestore
// (Coleção "usuarios" -> subcoleção "filmes_favoritos")

import 'dart:io';

import 'package:cine_favorite/models/movie.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class RegistroFirestoreController {
  // Atributos: instâncias do Firebase
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  // Pegar o usuário logado
  User? get usuarioAtual => _auth.currentUser;

  // STREAM: lista de filmes favoritos do usuário (ou lista vazia se não logado)
  Stream<List<Movie>> getFilmesFavoritos() {
    if (usuarioAtual == null) return Stream.value([]);
    return _db
        .collection('usuarios')
        .doc(usuarioAtual!.uid)
        .collection('filmes_favoritos')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Movie.fromMap(doc.data())).toList());
  }

  // ADICIONAR filme aos favoritos
  // movieData é o mapa vindo da API TMDb (ou similar)
  Future<void> adicionarFilmeFavorito(Map<String, dynamic> movieData) async {
    if (usuarioAtual == null) {
      throw Exception('Usuário não autenticado.');
    }

    try {
      // Se houver poster_path, baixar e salvar localmente; senão salvar sem poster local
      String? localPosterPath;
      final posterPath = movieData['poster_path'];
      if (posterPath != null && posterPath.toString().isNotEmpty) {
        final imagemUrl = 'https://image.tmdb.org/t/p/w500$posterPath';
        final responseImg = await http.get(Uri.parse(imagemUrl));
        if (responseImg.statusCode == 200) {
          final imgDir = await getApplicationDocumentsDirectory();
          final file = File('${imgDir.path}/${movieData["id"]}.jpg');
          await file.writeAsBytes(responseImg.bodyBytes);
          localPosterPath = file.path;
        }
      }

      // Criar objeto Movie
      final movie = Movie(
        id: movieData['id'],
        title: movieData['title'] ?? movieData['name'] ?? 'Sem título',
        posterPath: localPosterPath ?? (movieData['poster_path'] ?? ''),
        // Você pode incluir outros campos do Movie aqui (ex: overview, releaseDate, rating)
      );

      // Salvar no Firestore usando o ID do filme como doc id
      await _db
          .collection('usuarios')
          .doc(usuarioAtual!.uid)
          .collection('filmes_favoritos')
          .doc(movie.id.toString())
          .set(movie.toMap());
    } catch (e, st) {
      // Log simples de erro (adicione solução de logging se desejar)
      print('Erro ao adicionar filme favorito: $e');
      print(st);
      rethrow;
    }
  }

  // DELETAR filme dos favoritos (e remover imagem local)
  Future<void> deletarFilmeFavorito(int movieId) async {
    if (usuarioAtual == null) return;

    try {
      await _db
          .collection('usuarios')
          .doc(usuarioAtual!.uid)
          .collection('filmes_favoritos')
          .doc(movieId.toString())
          .delete();
    } catch (e) {
      print('Erro ao deletar documento no Firestore: $e');
      // continuar para tentar deletar arquivo local mesmo se o Firestore falhar
    }

    try {
      final docDir = await getApplicationDocumentsDirectory();
      final file = File('${docDir.path}/$movieId.jpg');
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      print('Erro ao deletar imagem local: $e');
    }
  }

  // ATUALIZAR rating/avaliação do filme
  Future<void> atualizarAvaliacaoFilme(int movieId, double rating) async {
    if (usuarioAtual == null) return;
    try {
      await _db
          .collection('usuarios')
          .doc(usuarioAtual!.uid)
          .collection('filmes_favoritos')
          .doc(movieId.toString())
          .update({'rating': rating});
    } catch (e) {
      print('Erro ao atualizar rating: $e');
      rethrow;
    }
  }
}
