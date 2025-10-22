<<<<<<< HEAD
=======
import 'package:firebase_auth/firebase_auth.dart'; //clase modelo do User
>>>>>>> 71a47ef8d9cfc40aaa9ecaf3cd97d83d6dfd9d6a
import 'package:flutter/material.dart';
import 'package:todo_list_firebase/views/login_view.dart';
import 'package:todo_list_firebase/views/tarefas_view.dart';

class AuthView extends StatelessWidget {
  const AuthView({super.key});

  @override
  Widget build(BuildContext context) {
<<<<<<< HEAD
    return StreamBuilder<User?>( //widget de construção de telas a partir de uma tomada de decisão
      //a mudança de tela é determianda pela conexão do usuário ao firebase
      stream: FirebaseAuth.instance.authStateChanges(), //a mudança do status do usuário
      builder: (context, snapshot){
        if(snapshot.hasData){
          //se o snapshot tem dados do usuário, significa que o usuário está logado
          return TarefasView(); // navego par a tela de tarefas
        }
        //Caso Contrário -> não tenho dados do usuário armazenado no cache
        return LoginView(); // joga para tela de login
      }
      );
  }
}
=======
    return StreamBuilder<User?>(
      //a mudança de tela é determianda pela conexão do usuário ao firebase
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          // se o snapshot tem dados do usário, significa que o usuário está logado
          return TarefasView();
        }
        // Caso Contrário
        return LoginView();
      }
    );
  }
}
>>>>>>> 71a47ef8d9cfc40aaa9ecaf3cd97d83d6dfd9d6a
