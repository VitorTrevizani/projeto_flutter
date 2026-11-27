
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'calendar_Page.dart';

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  String email = '';
  String senha = '';

  @override
  Widget build(BuildContext context) {
    return Material(
      child: SizedBox(
        width: double.infinity,
        height: double.infinity,
        child: Padding(
          padding: EdgeInsets.all(8.0),
          child: Column(
            children: [

              TextField(
                onChanged: (text) {
                  email = text;
                },
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Email',
                ),
              ),

              SizedBox(height: 10),

              TextField(
                onChanged: (text) {
                  senha = text;
                },
                obscureText: true,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Senha',
                ),
              ),

              SizedBox(height: 50),

              ElevatedButton(
                child: Text('logar'),

                onPressed: () async {
                  try {

                    await FirebaseAuth.instance.signInWithEmailAndPassword(
                      email: email.trim(),
                      password: senha,
                    );

                    if (!mounted) return;

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CalendarPage(),
                      ),
                    );

                  } on FirebaseAuthException catch (e) {

                    String mensagem = 'Erro ao realizar login.';

                    if (e.code == 'user-not-found') {
                      mensagem = 'Usuário não encontrado.';
                    } else if (e.code == 'wrong-password' ||
                               e.code == 'invalid-credential') {
                      mensagem = 'Email ou senha incorretos.';
                    } else if (e.code == 'invalid-email') {
                      mensagem = 'Email inválido.';
                    }

                    if (!mounted) return;

                    showDialog(
                      context: context,
                      builder: (context) {
                        return AlertDialog(
                          title: Text('Login incorreto'),
                          content: Text(mensagem),
                          actions: [
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              child: Text('fechar'),
                            ),
                          ],
                        );
                      },
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
