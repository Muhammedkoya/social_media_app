import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:twitter_clone/pages/home_page.dart';
import 'package:twitter_clone/services/auth/login_or_register.dart';
import 'package:twitter_clone/services/database/database_provider.dart';

class AuthGate extends StatelessWidget {

  final FirebaseAuth _auth = FirebaseAuth.instance;

  AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder(
      stream: _auth.authStateChanges(), 
      builder: (context,snapshot){
          if(snapshot.hasData){
            return HomePage();
          }else{
            return LoginOrRegister();
          }
      }),
    );
  }
}