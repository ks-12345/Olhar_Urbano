
import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../widgets/privacy_notice.dart';

class AuthScreen extends StatefulWidget {
  AuthScreen({super.key, AuthService? authService})
      : authService = authService ?? AuthService();

  final AuthService authService;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  late final AuthService _authService = widget.authService;
  final _formKey = GlobalKey<FormState>();

  final _nomeController = TextEditingController();
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  final _confirmarSenhaController = TextEditingController();

  bool _modoCadastro = false;
  bool _mostrarSenha = false;
  bool _carregando = false;

  @override
  void dispose() {
    _nomeController.dispose();
    _emailController.dispose();
    _senhaController.dispose();
    _confirmarSenhaController.dispose();
    super.dispose();
  }

  void _mensagem(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(texto),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _tratarErro(Object erro) {
    if (erro.toString().contains('email-already-in-use')) {
      return 'Este e-mail já está cadastrado.';
    }
    if (erro.toString().contains('invalid-email')) {
      return 'Informe um e-mail válido.';
    }
    if (erro.toString().contains('weak-password')) {
      return 'A senha precisa ter pelo menos 6 caracteres.';
    }
    if (erro.toString().contains('user-not-found') ||
        erro.toString().contains('wrong-password') ||
        erro.toString().contains('invalid-credential')) {
      return 'E-mail ou senha incorretos.';
    }
    if (erro.toString().contains('network-request-failed')) {
      return 'Verifique sua conexão com a internet.';
    }

    return 'Não foi possível concluir. Tente novamente.';
  }

  Future<void> _autenticar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _carregando = true);

    try {
      if (_modoCadastro) {
        await _authService.cadastrar(
          nome: _nomeController.text,
          email: _emailController.text,
          senha: _senhaController.text,
        );

        if (!mounted) return;
        _mensagem('Conta criada com sucesso!');
      } else {
        await _authService.login(
          email: _emailController.text,
          senha: _senhaController.text,
        );

        if (!mounted) return;
        _mensagem('Login realizado com sucesso!');
      }

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      _mensagem(_tratarErro(e));
    } finally {
      if (mounted) {
        setState(() => _carregando = false);
      }
    }
  }

  Future<void> _recuperarSenha() async {
    final emailController = TextEditingController(
      text: _emailController.text,
    );

    final email = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Recuperar senha'),
          content: TextField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Seu e-mail',
              prefixIcon: Icon(Icons.email_outlined),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  emailController.text.trim(),
                );
              },
              child: const Text('Enviar'),
            ),
          ],
        );
      },
    );

    emailController.dispose();

    if (email == null || email.isEmpty) return;

    try {
      await _authService.recuperarSenha(email);

      if (!mounted) return;
      _mensagem('Se o e-mail estiver cadastrado, você receberá '
          'as instruções para redefinir a senha.');
    } catch (e) {
      if (!mounted) return;
      _mensagem(_tratarErro(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F7F6),
        title: const Text('Sua conta'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // LOGO
                    Center(
                      child: Container(
                        width: 75,
                        height: 75,
                        decoration: BoxDecoration(
                          color: const Color(0xFF176B5B),
                          borderRadius: BorderRadius.circular(23),
                        ),
                        child: const Icon(
                          Icons.location_city,
                          color: Colors.white,
                          size: 40,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'OLHAR URBANO',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF176B5B),
                        letterSpacing: 1.5,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      _modoCadastro
                          ? 'Faça parte da transformação da sua cidade.'
                          : 'Entre para participar e melhorar sua cidade.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 32),

                    // TÍTULO
                    Text(
                      _modoCadastro
                          ? 'Criar uma conta'
                          : 'Bem-vindo de volta!',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF18332E),
                      ),
                    ),

                    const SizedBox(height: 22),

                    // NOME
                    if (_modoCadastro) ...[
                      TextFormField(
                        controller: _nomeController,
                        textCapitalization: TextCapitalization.words,
                        decoration: _decoracao(
                          'Nome completo',
                          Icons.person_outline,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().length < 3) {
                            return 'Informe seu nome completo.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                    ],

                    // EMAIL
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: _decoracao(
                        'E-mail',
                        Icons.email_outlined,
                      ),
                      validator: (value) {
                        if (value == null ||
                            !RegExp(r'^[^@]+@[^@]+\.[^@]+$')
                                .hasMatch(value.trim())) {
                          return 'Informe um e-mail válido.';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    // SENHA
                    TextFormField(
                      controller: _senhaController,
                      obscureText: !_mostrarSenha,
                      decoration: _decoracao(
                        'Senha',
                        Icons.lock_outline,
                      ).copyWith(
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              _mostrarSenha = !_mostrarSenha;
                            });
                          },
                          icon: Icon(
                            _mostrarSenha
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.length < 6) {
                          return 'A senha deve ter pelo menos 6 caracteres.';
                        }
                        return null;
                      },
                    ),

                    // CONFIRMAR SENHA
                    if (_modoCadastro) ...[
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _confirmarSenhaController,
                        obscureText: !_mostrarSenha,
                        decoration: _decoracao(
                          'Confirmar senha',
                          Icons.lock_outline,
                        ),
                        validator: (value) {
                          if (value != _senhaController.text) {
                            return 'As senhas não coincidem.';
                          }
                          return null;
                        },
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: () => showPrivacyNotice(context),
                          icon: const Icon(Icons.privacy_tip_outlined),
                          label: const Text('Uso e privacidade'),
                        ),
                      ),
                    ],

                    // ESQUECI A SENHA
                    if (!_modoCadastro)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _recuperarSenha,
                          child: const Text(
                            'Esqueci minha senha',
                            style: TextStyle(
                              color: Color(0xFF176B5B),
                            ),
                          ),
                        ),
                      ),

                    const SizedBox(height: 20),

                    // BOTÃO PRINCIPAL
                    SizedBox(
                      height: 53,
                      child: ElevatedButton(
                        onPressed: _carregando ? null : _autenticar,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF176B5B),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: _carregando
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : Text(
                                _modoCadastro
                                    ? 'Criar minha conta'
                                    : 'Entrar',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ALTERNAR LOGIN/CADASTRO
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          _modoCadastro
                              ? 'Já possui uma conta?'
                              : 'Ainda não possui uma conta?',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 13,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _modoCadastro = !_modoCadastro;
                              _formKey.currentState?.reset();
                            });
                          },
                          child: Text(
                            _modoCadastro ? 'Entrar' : 'Cadastre-se',
                            style: const TextStyle(
                              color: Color(0xFF176B5B),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Sua cidade é de todos. Participe!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _decoracao(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(
        icon,
        color: const Color(0xFF176B5B),
      ),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Color(0xFFE2E8E5),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Color(0xFF176B5B),
          width: 1.5,
        ),
      ),
    );
  }
}
