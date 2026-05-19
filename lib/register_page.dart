import 'package:flutter/material.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {

  final usuarioController = TextEditingController();
  final senhaController = TextEditingController();
  final confirmarSenhaController = TextEditingController();

  bool mostrarSenha = false;
  bool mostrarConfirmarSenha = false;

  void criarConta() {

    if (usuarioController.text.isEmpty ||
        senhaController.text.isEmpty ||
        confirmarSenhaController.text.isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Preencha todos os campos'),
        ),
      );

      return;
    }

    if (senhaController.text.length < 6) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'A senha precisa ter pelo menos 6 caracteres',
          ),
        ),
      );

      return;
    }

    if (senhaController.text != confirmarSenhaController.text) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('As senhas não coincidem'),
        ),
      );

      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Conta criada com sucesso'),
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      body: Stack(
        children: [

          Positioned.fill(
            child: Image.asset(
              'assets/images/login_bg.jpg',
              fit: BoxFit.cover,
            ),
          ),

          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.65),
            ),
          ),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                child: Container(
                  width: 340,

                  margin: const EdgeInsets.all(18),

                  padding: const EdgeInsets.all(20),

                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.70),

                    borderRadius:
                        BorderRadius.circular(22),

                    border: Border.all(
                      color: Colors.purpleAccent
                          .withOpacity(0.5),
                    ),

                    boxShadow: [
                      BoxShadow(
                        color: Colors.black
                            .withOpacity(0.4),

                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                  ),

                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      Image.asset(
                        'assets/images/logo.png',
                        height: 80,
                      ),

                      const SizedBox(height: 10),

                      const Text(
                        'CRIAR CONTA',

                        style: TextStyle(
                          fontSize: 26,

                          fontWeight:
                              FontWeight.bold,

                          color: Colors.white,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // USUARIO
                      TextField(
                        controller:
                            usuarioController,

                        style: const TextStyle(
                          color: Colors.white,
                        ),

                        decoration: InputDecoration(
                          hintText: 'USUÁRIO',

                          hintStyle:
                              const TextStyle(
                            color: Colors.white54,
                          ),

                          prefixIcon: const Icon(
                            Icons.person,
                            color:
                                Colors.purpleAccent,
                          ),

                          filled: true,

                          fillColor:
                              Colors.black54,

                          border:
                              OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(
                              14,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // SENHA
                      TextField(
                        controller:
                            senhaController,

                        obscureText:
                            !mostrarSenha,

                        style: const TextStyle(
                          color: Colors.white,
                        ),

                        decoration: InputDecoration(
                          hintText: 'SENHA',

                          hintStyle:
                              const TextStyle(
                            color: Colors.white54,
                          ),

                          prefixIcon: const Icon(
                            Icons.lock,
                            color:
                                Colors.purpleAccent,
                          ),

                          suffixIcon: IconButton(
                            onPressed: () {

                              setState(() {
                                mostrarSenha =
                                    !mostrarSenha;
                              });
                            },

                            icon: Icon(
                              mostrarSenha
                                  ? Icons.visibility
                                  : Icons.visibility_off,

                              color:
                                  Colors.white54,
                            ),
                          ),

                          filled: true,

                          fillColor:
                              Colors.black54,

                          border:
                              OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(
                              14,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // CONFIRMAR SENHA
                      TextField(
                        controller:
                            confirmarSenhaController,

                        obscureText:
                            !mostrarConfirmarSenha,

                        style: const TextStyle(
                          color: Colors.white,
                        ),

                        decoration: InputDecoration(
                          hintText:
                              'CONFIRMAR SENHA',

                          hintStyle:
                              const TextStyle(
                            color: Colors.white54,
                          ),

                          prefixIcon: const Icon(
                            Icons.lock_outline,
                            color:
                                Colors.purpleAccent,
                          ),

                          suffixIcon: IconButton(
                            onPressed: () {

                              setState(() {
                                mostrarConfirmarSenha =
                                    !mostrarConfirmarSenha;
                              });
                            },

                            icon: Icon(
                              mostrarConfirmarSenha
                                  ? Icons.visibility
                                  : Icons.visibility_off,

                              color:
                                  Colors.white54,
                            ),
                          ),

                          filled: true,

                          fillColor:
                              Colors.black54,

                          border:
                              OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(
                              14,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 22),

                      // BOTAO
                      SizedBox(
                        width: double.infinity,
                        height: 52,

                        child: ElevatedButton(
                          onPressed: criarConta,

                          style:
                              ElevatedButton.styleFrom(
                            backgroundColor:
                                Colors.purpleAccent,

                            shape:
                                RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(
                                14,
                              ),
                            ),
                          ),

                          child: const Text(
                            'CRIAR CONTA',

                            style: TextStyle(
                              fontSize: 20,

                              fontWeight:
                                  FontWeight.bold,

                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // VOLTAR
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },

                        child: const Text(
                          'VOLTAR LOGIN',

                          style: TextStyle(
                            color:
                                Colors.purpleAccent,

                            fontSize: 15,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
