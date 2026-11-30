import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/legal_links.dart';
import '../../core/theme/lga_colors.dart';
import '../../core/utils/input_formatters.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/lga_logo.dart';
import 'auth_controller.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _cpfController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmationController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmation = true;
  bool _acceptedTerms = false;
  bool _showTermsError = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _cpfController.dispose();
    _passwordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (widget.auth.isBusy) {
      return;
    }

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    if (!_acceptedTerms) {
      setState(() => _showTermsError = true);
      return;
    }

    FocusScope.of(context).unfocus();

    final success = await widget.auth.register(
      fullName: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phone: Validators.onlyDigits(_phoneController.text),
      cpf: Validators.onlyDigits(_cpfController.text),
      password: _passwordController.text,
      acceptedTerms: _acceptedTerms,
    );

    if (success && mounted) {
      Navigator.of(context).pop();
    }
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
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 20, 0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      tooltip: 'Voltar',
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: Colors.white,
                      ),
                    ),
                    const Spacer(),
                    const LgaLogo(onDark: true, height: 32),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: ListenableBuilder(
                        listenable: widget.auth,
                        builder: (context, _) {
                          return _RegisterCard(
                            formKey: _formKey,
                            nameController: _nameController,
                            emailController: _emailController,
                            phoneController: _phoneController,
                            cpfController: _cpfController,
                            passwordController: _passwordController,
                            confirmationController: _confirmationController,
                            obscurePassword: _obscurePassword,
                            obscureConfirmation: _obscureConfirmation,
                            isBusy: widget.auth.isBusy,
                            error: widget.auth.error,
                            acceptedTerms: _acceptedTerms,
                            showTermsError: _showTermsError,
                            onAcceptedChanged: (value) {
                              setState(() {
                                _acceptedTerms = value;
                                if (value) {
                                  _showTermsError = false;
                                }
                              });
                            },
                            onTogglePassword: () {
                              setState(
                                () => _obscurePassword = !_obscurePassword,
                              );
                            },
                            onToggleConfirmation: () {
                              setState(
                                () => _obscureConfirmation =
                                    !_obscureConfirmation,
                              );
                            },
                            onSubmit: _submit,
                            onBackToLogin: () => Navigator.of(context).pop(),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RegisterCard extends StatelessWidget {
  const _RegisterCard({
    required this.formKey,
    required this.nameController,
    required this.emailController,
    required this.phoneController,
    required this.cpfController,
    required this.passwordController,
    required this.confirmationController,
    required this.obscurePassword,
    required this.obscureConfirmation,
    required this.isBusy,
    required this.acceptedTerms,
    required this.showTermsError,
    required this.onAcceptedChanged,
    required this.onTogglePassword,
    required this.onToggleConfirmation,
    required this.onSubmit,
    required this.onBackToLogin,
    this.error,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController phoneController;
  final TextEditingController cpfController;
  final TextEditingController passwordController;
  final TextEditingController confirmationController;
  final bool obscurePassword;
  final bool obscureConfirmation;
  final bool isBusy;
  final bool acceptedTerms;
  final bool showTermsError;
  final ValueChanged<bool> onAcceptedChanged;
  final String? error;
  final VoidCallback onTogglePassword;
  final VoidCallback onToggleConfirmation;
  final Future<void> Function() onSubmit;
  final VoidCallback onBackToLogin;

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
              'Criar conta',
              style: TextStyle(
                fontFamily: 'Funnel Sans',
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: LgaColors.neutral900,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Cadastre-se para acompanhar reservas, roteiros e vouchers.',
              style: TextStyle(
                fontFamily: 'Funnel Sans',
                fontSize: 14,
                color: LgaColors.neutral500,
              ),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: nameController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              autofillHints: const <String>[AutofillHints.name],
              decoration: const InputDecoration(
                labelText: 'Nome completo',
                hintText: 'Como no seu documento',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
              validator: Validators.fullName,
            ),
            const SizedBox(height: 16),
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
              validator: Validators.email,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              autofillHints: const <String>[AutofillHints.telephoneNumber],
              inputFormatters: const <TextInputFormatter>[
                PhoneInputFormatter(),
              ],
              decoration: const InputDecoration(
                labelText: 'Telefone',
                hintText: '(11) 99999-0000',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              validator: Validators.phone,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: cpfController,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              inputFormatters: const <TextInputFormatter>[CpfInputFormatter()],
              decoration: const InputDecoration(
                labelText: 'CPF',
                hintText: '000.000.000-00',
                prefixIcon: Icon(Icons.badge_outlined),
              ),
              validator: Validators.cpf,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: passwordController,
              obscureText: obscurePassword,
              textInputAction: TextInputAction.next,
              autofillHints: const <String>[AutofillHints.newPassword],
              decoration: InputDecoration(
                labelText: 'Senha',
                hintText: 'Mínimo de 8 caracteres',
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
              validator: Validators.password,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: confirmationController,
              obscureText: obscureConfirmation,
              textInputAction: TextInputAction.done,
              autofillHints: const <String>[AutofillHints.newPassword],
              onFieldSubmitted: (_) => onSubmit(),
              decoration: InputDecoration(
                labelText: 'Confirmar senha',
                prefixIcon: const Icon(Icons.lock_reset_rounded),
                suffixIcon: IconButton(
                  onPressed: onToggleConfirmation,
                  tooltip: obscureConfirmation
                      ? 'Mostrar confirmação'
                      : 'Ocultar confirmação',
                  icon: Icon(
                    obscureConfirmation
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
              validator: (value) => Validators.passwordConfirmation(
                value,
                passwordController.text,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  value: acceptedTerms,
                  onChanged: isBusy
                      ? null
                      : (value) => onAcceptedChanged(value ?? false),
                  semanticLabel:
                      'Aceito os Termos de Uso e a Política de Privacidade',
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12, left: 4),
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Text(
                          'Li e aceito os ',
                          style: TextStyle(
                            fontFamily: 'Funnel Sans',
                            fontSize: 13,
                            height: 1.4,
                            color: LgaColors.neutral600,
                          ),
                        ),
                        _LegalLink(
                          label: 'Termos de Uso',
                          uri: LegalLinks.termsOfUse,
                        ),
                        const Text(
                          ' e a ',
                          style: TextStyle(
                            fontFamily: 'Funnel Sans',
                            fontSize: 13,
                            height: 1.4,
                            color: LgaColors.neutral600,
                          ),
                        ),
                        _LegalLink(
                          label: 'Política de Privacidade',
                          uri: LegalLinks.privacyPolicy,
                        ),
                        const Text(
                          '.',
                          style: TextStyle(
                            fontFamily: 'Funnel Sans',
                            fontSize: 13,
                            height: 1.4,
                            color: LgaColors.neutral600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (showTermsError)
              Padding(
                padding: const EdgeInsets.only(top: 4, left: 12),
                child: Text(
                  'Para criar a conta, aceite os Termos de Uso e a Política de Privacidade.',
                  style: const TextStyle(
                    fontFamily: 'Funnel Sans',
                    fontSize: 12,
                    height: 1.4,
                    color: LgaColors.error,
                  ),
                ),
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
                  : const Text('Criar conta'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: isBusy ? null : onBackToLogin,
              style: TextButton.styleFrom(
                foregroundColor: LgaColors.brand700,
                textStyle: const TextStyle(
                  fontFamily: 'Funnel Sans',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: const Text('Já tenho conta'),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegalLink extends StatelessWidget {
  const _LegalLink({required this.label, required this.uri});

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
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(
            label,
            style: const TextStyle(
              fontFamily: 'Funnel Sans',
              fontSize: 13,
              height: 1.4,
              fontWeight: FontWeight.w600,
              color: LgaColors.brand700,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ),
    );
  }
}
