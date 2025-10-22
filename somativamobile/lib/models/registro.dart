// classe para modelagem de dados do registro de usuário

class Registro {
    String uid;
    String email;
    String nome;
    DateTime dataCriacao;

   Registro({
     required this.uid,
     required this.email,
     required this.nome,
     required this.dataCriacao,
   });

   // Método para converter um mapa em um objeto Registro
   factory Registro.fromMap(Map<String, dynamic> map) {
     return Registro(
       uid: map['uid'],
       email: map['email'],
       nome: map['nome'],
       dataCriacao: (map['dataCriacao'] as Timestamp).toDate(),
     );
   }

   // Método para converter um objeto Registro em um mapa

   //toMap => OBJ => JSON
   Map<String, dynamic> toMap() {
     return {
       'uid': uid,
       'email': email,
       'nome': nome,
       'dataCriacao': dataCriacao,
     };

     //fromMap => factory Json => OBJ
     factory Registro.fromJson(Map<String, dynamic> json) {
       return Registro(
         uid: json['uid'],
         email: json['email'],
         nome: json['nome'],
         dataCriacao: DateTime.parse(json['dataCriacao']),
       );
     }
   }
}

    
