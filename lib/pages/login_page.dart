import 'package:flutter/material.dart';
import 'package:sabores_do_campo/_comum/meu_snackbar.dart';
import 'package:sabores_do_campo/_comum/minhas_cores.dart';
import 'package:sabores_do_campo/componentes/decoracao.dart';
import 'package:sabores_do_campo/services/autenticacao_servico.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool queroEntrar = true;
  final _formkey = GlobalKey<FormState>();

  final TextEditingController _emmailcontroller = TextEditingController();
  final TextEditingController _senhacontroller = TextEditingController();
  final TextEditingController _nomecontroller = TextEditingController();

  final AutenticacaoServico _autenticServico = AutenticacaoServico();

  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MinhasCores.primary,
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [MinhasCores.begeEscuro, MinhasCores.begeTopoGradiente],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formkey,
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Image.asset("assets/images/logo.png", height: 180),
                      const SizedBox(height: 32),
                      TextFormField(
                        controller: _emmailcontroller,
                        decoration: getAuthenticationInputDecoration("E-mail"),
                        validator: (String? value) {
                          if (value == null) {
                            return "O e-mail não pode ser vazio.";
                          }
                          if (value.length < 5) {
                            return "O e-mail é muito curto.";
                          }
                          if (!value.contains("@")) {
                            return "O e-mail não é valido";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _senhacontroller,
                        decoration: getAuthenticationInputDecoration("Senha"),
                        obscureText: true,
                        validator: (String? value) {
                          if (value == null || value.isEmpty) {
                            return "Por favor preencha corretamente.";
                          }
                          if (value.length < 8) {
                            return "A Senha deve ter no mínimo 8 caracteres.";
                          }
                          return null;
                        },
                      ),
                      Visibility(
                        visible: !queroEntrar,
                        child: Column(
                          children: [
                            const SizedBox(height: 8),
                            TextFormField(
                              decoration: getAuthenticationInputDecoration(
                                "Confirme sua Senha",
                              ),
                              obscureText: true,
                              validator: (String? value) {
                                if (value == null) {
                                  return "Confirmação de Senha não pode ser vazio.";
                                }
                                if (value.length < 8) {
                                  return "Confirmação de Senha é muito curto.";
                                }
                                if (value != _senhacontroller.text) {
                                  return "As senhas não coincidem.";
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _nomecontroller,
                              decoration: getAuthenticationInputDecoration(
                                "Nome",
                              ),
                              validator: (String? value) {
                                if (value == null || value.isEmpty) {
                                  return "O Nome não pode ser vazio.";
                                }
                                if (value.length < 5) {
                                  return "O Nome é muito curto.";
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                      ElevatedButton.icon(
                        onPressed: _isLoading
                            ? null
                            : () {
                                botaoPrincipalClicado();
                              },
                        icon: _isLoading
                            ? Container(
                                width: 24,
                                height: 24,
                                padding: const EdgeInsets.all(2.0),
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 3,
                                ),
                              )
                            : (queroEntrar
                                  ? Icon(Icons.login)
                                  : Icon(Icons.person_add)),
                        label: Text((queroEntrar) ? "Entrar" : "Cadastrar"),
                      ),
                      Divider(),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            queroEntrar = !queroEntrar;
                          });
                        },
                        child: Text(
                          (queroEntrar)
                              ? "Faça seu Cadastro!"
                              : "Já possui cadastro? Entrar",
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

  Future<void> botaoPrincipalClicado() async {
    if (_formkey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      String nome = _nomecontroller.text;
      String email = _emmailcontroller.text;
      String senha = _senhacontroller.text;

      String? erro;

      try {
        if (queroEntrar) {
          debugPrint("----------------Entrada Validada!");
          erro = await _autenticServico.logarUsuario(
            email: email,
            senha: senha,
          );
        } else {
          debugPrint("-------------------Cadastro Valido");
          erro = await _autenticServico.cadastrarUsuario(
            email: email,
            senha: senha,
            nome: nome,
          );
          if (erro == null) {
            if (!mounted) return;
            mostrarSnacbar(
              context: context,
              texto: "Cadastro efetuado com sucesso!",
              isErro: false,
            );
            setState(() {
              queroEntrar = true;
            });
          }
        }
        if (erro != null) {
          if (!mounted) return;
          mostrarSnacbar(context: context, texto: erro);
        }
      } catch (e) {
        if (!mounted) return;
        mostrarSnacbar(
          context: context,
          texto: "Ocorreu um erro inesperado: $e",
        );
      }
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } else {
      debugPrint("Form Inválido!");
    }
  }
}
