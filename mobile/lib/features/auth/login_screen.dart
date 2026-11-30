import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/config/legal_links.dart';
import '../../core/theme/lga_colors.dart';
import '../../core/widgets/lga_logo.dart';
import 'auth_controller.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController(
    text: kDebugMode ? 'cliente@lga-viagens.local' : '',
  );
  final _passwordController = TextEditingController(
    text: kDebugMode ? 'Cliente@123456' : '',
  );

  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (widget.auth.isBusy) {
      return;
    }

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    FocusScope.of(context).unfocus();

    await widget.auth.login(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
  }

  Future<void> _openRegister() async {
    widget.auth.clearError();

    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => RegisterScreen(auth: widget.auth),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[LgaColors.brand950, LgaColors.brand700],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 32, 20, 32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: ListenableBuilder(
                  listenable: widget.auth,
                  builder: (context, _) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Center(child: LgaLogo(onDark: true, height: 56)),
                        const SizedBox(height: 20),
                        const Text(
                          'Sua próxima viagem começa aqui.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Funnel Sans',
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: Color(0xCCFFFFFF),
                          ),
                        ),
                        const SizedBox(height: 32),
                        _LoginCard(
                          formKey: _formKey,
                          emailController: _emailController,
                          passwordController: _passwordController,
                          obscurePassword: _obscurePassword,
                          isBusy: widget.auth.isBusy,
                          error: widget.auth.error,
                          onTogglePassword: () {
                            setState(
                              () => _obscurePassword = !_obscurePassword,
                            );
                          },
                          onSubmit: _submit,
                          onOpenRegister: _openRegister,
                        ),
                        if (kDebugMode) ...[
                          const SizedBox(height: 20),
                          const _DebugCredentials(),
                        ],
                        const SizedBox(height: 24),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 4,
                          children: [
                            _LegalFooterLink(
                              label: 'Política de Privacidade',
                              uri: LegalLinks.privacyPolicy,
                            ),
                            _LegalFooterLink(
                              label: 'Termos de Uso',
                              uri: LegalLinks.termsOfUse,
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoginCard extends StatelessWidget {
  const _LoginCard({
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    required this.obscurePassword,
    required this.isBusy,
    required this.onTogglePassword,
    required this.onSubmit,
    required this.onOpenRegister,
    this.error,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool obscurePassword;
  final bool isBusy;
  final String? error;
  final VoidCallback onTogglePassword;
  final Future<void> Function() onSubmit;
  final Future<void> Function() onOpenRegister;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x33001B3D),
            blurRadius: 64,
            offset: Offset(0, 24),
          ),
        ],
      ),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Entrar',
              style: TextStyle(
                fontFamily: 'Funnel Sans',
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: LgaColors.neutral900,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Acesse suas reservas, roteiros e vouchers.',
              style: TextStyle(
                fontFamily: 'Funnel Sans',
                fontSize: 14,
                color: LgaColors.neutral500,
              ),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const <String>[AutofillHints.email],
              decoration: const InputDecoration(
                labelText: 'E-mail',
                hintText: 'seu@email.com',
                prefixIcon: Icon(Icons.mail_outline_rounded),
              ),
              validator: (value) {
                final email = value?.trim() ?? '';

                if (email.isEmpty) {
                  return 'Informe seu e-mail.';
                }

                if (!email.contains('@') || !email.contains('.')) {
                  return 'Informe um e-mail válido.';
                }

                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: passwordController,
              obscureText: obscurePassword,
              textInputAction: TextInputAction.done,
              autofillHints: const <String>[AutofillHints.password],
              onFieldSubmitted: (_) => onSubmit(),
              decoration: InputDecoration(
                labelText: 'Senha',
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                suffixIcon: IconButton(
                  onPressed: onTogglePassword,
                  tooltip: obscurePassword ? 'Mostrar senha' : 'Ocultar senha',
                  icon: Icon(
                    obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
              validator: (value) {
                if ((value ?? '').isEmpty) {
                  return 'Informe sua senha.';
                }

                return null;
              },
            ),
            if (error != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: LgaColors.errorBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFED7D7)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      size: 18,
                      color: LgaColors.error,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        error!,
                        style: const TextStyle(
                          fontFamily: 'Funnel Sans',
                          fontSize: 13,
                          height: 1.4,
                          color: LgaColors.error,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: isBusy ? null : onSubmit,
              child: isBusy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Entrar'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: isBusy ? null : () => onOpenRegister(),
              style: TextButton.styleFrom(
                foregroundColor: LgaColors.brand700,
                textStyle: const TextStyle(
                  fontFamily: 'Funnel Sans',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: const Text('Não tem conta? Cadastre-se'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DebugCredentials extends StatelessWidget {
  const _DebugCredentials();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0x14FFFFFF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x33FFFFFF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.code_rounded, size: 16, color: Colors.white),
              SizedBox(width: 8),
              Text(
                'Ambiente de desenvolvimento',
                style: TextStyle(
                  fontFamily: 'Funnel Sans',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SelectableText(
            'E-mail: cliente@lga-viagens.local\nSenha: Cliente@123456',
            style: const TextStyle(
              fontFamily: 'Funnel Sans',
              fontSize: 12,
              height: 1.6,
              color: Color(0xCCFFFFFF),
            ),
          ),
          const SizedBox(height: 6),
          SelectableText(
            'API: ${AppConfig.apiBaseUrl}',
            style: const TextStyle(
              fontFamily: 'Funnel Sans',
              fontSize: 11,
              color: Color(0x99FFFFFF),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegalFooterLink extends StatelessWidget {
  const _LegalFooterLink({required this.label, required this.uri});

  final String label;
  final Uri uri;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      link: true,
      child: InkWell(
        onTap: () async {
          final opened = await LegalLinks.open(uri);

          if (!opened && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Não foi possível abrir o link. Acesse: $uri'),
              ),
            );
          }
        },
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Text(
            label,
            style: const TextStyle(
              fontFamily: 'Funnel Sans',
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xCCFFFFFF),
              decoration: TextDecoration.underline,
              decorationColor: Color(0xCCFFFFFF),
            ),
          ),
        ),
      ),
    );
  }
}
