import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/features/app/view/app_screen.dart';
import 'package:mepov/features/auth/view/bloc/auth_bloc.dart';

// ─────────────────────────────────────────────
//  AUTH SCREEN — Login avec écran scindé
//  Gauche: Branding | Droite: Formulaire
// ─────────────────────────────────────────────

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
    );
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
      ),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (_, state) => state is AuthFailure || state is AuthAuthenticated,
      listener: (context, state) {
        if (state is AuthFailure) {
          _showErrorSnackbar(state.error);
        }
      },
      builder: (context, state) {
        if (state is AuthLoading) {
          return _buildLoadingScreen();
        } else if (state is AuthAuthenticated) {
          // Redirection vers AppScreen après authentification réussie
          return AppScreen(user: state.user);
        }
        return _buildSplitScreen();
      },
    );
  }

  // ───────────────────────────────────────────
  //  LOADING SCREEN
  // ───────────────────────────────────────────

  Widget _buildLoadingScreen() {
    return Scaffold(
      backgroundColor: AppColors.bgBase,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildBrandingLogo(),
            const SizedBox(height: AppSpacing.xl),
            const Text(
              'Mepov',
              style: TextStyle(
                fontFamily: 'Sora',
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(AppColors.accent)),
          ],
        ),
      ),
    );
  }

  // ───────────────────────────────────────────
  //  SPLIT SCREEN
  // ───────────────────────────────────────────

  Widget _buildSplitScreen() {
    return Scaffold(
      body: Row(
        children: [
          // ─── PARTIE GAUCHE: BRANDING ───────
          Expanded(flex: 5, child: _buildBrandingPanel()),

          // ─── PARTIE DROITE: LOGIN ──────────
          Expanded(flex: 4, child: _buildLoginPanel()),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────
  //  BRANDING PANEL (GAUCHE)
  // ───────────────────────────────────────────

  Widget _buildBrandingPanel() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0F1117), Color(0xFF1A1F2E), Color(0xFF0F1117)],
        ),
      ),
      child: Stack(
        children: [
          // Background pattern
          Positioned.fill(
            child: Opacity(
              opacity: 0.03,
              child: Image.asset(
                'assets/images/pattern.png',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const SizedBox(),
              ),
            ),
          ),

          // Accent glow
          Positioned(
            top: -200,
            right: -200,
            child: Container(
              width: 500,
              height: 500,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [const Color(0x264F8EF7), Colors.transparent]),
              ),
            ),
          ),

          Positioned(
            bottom: -150,
            left: -150,
            child: Container(
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [const Color(0x1A34C984), Colors.transparent]),
              ),
            ),
          ),

          // Content
          Center(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildBrandingLogo(),
                  const SizedBox(height: AppSpacing.xxl),
                  _buildBrandingText(),
                  const SizedBox(height: AppSpacing.xl),
                  _buildBrandingFeatures(),
                ],
              ),
            ),
          ),

          // Footer
          Positioned(
            bottom: AppSpacing.xxl,
            left: 0,
            right: 0,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                children: [
                  const Text(
                    '© 2026 Mepov. Tous droits réservés.',
                    style: TextStyle(fontFamily: 'Sora', fontSize: 12, color: AppColors.textMuted),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildSocialIcon(Icons.language),
                      const SizedBox(width: AppSpacing.md),
                      _buildSocialIcon(Icons.email_outlined),
                      const SizedBox(width: AppSpacing.md),
                      _buildSocialIcon(Icons.phone_outlined),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBrandingLogo() {
    return SlideTransition(
      position: _slideAnimation,
      child: Container(
        width: 140,
        height: 140,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.accent, Color(0xFF2E5C9A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(35),
          boxShadow: [BoxShadow(color: Color(0x664F8EF7), blurRadius: 40, offset: const Offset(0, 15))],
        ),
        alignment: Alignment.center,
        child: const Text(
          'M',
          style: TextStyle(
            color: Colors.white,
            fontSize: 64,
            fontWeight: FontWeight.w700,
            fontFamily: 'Sora',
            letterSpacing: -2,
          ),
        ),
      ),
    );
  }

  Widget _buildBrandingText() {
    return SlideTransition(
      position: _slideAnimation,
      child: const Column(
        children: [
          Text(
            'Mepov',
            style: TextStyle(
              fontFamily: 'Sora',
              fontSize: 48,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              letterSpacing: -1,
              height: 1.1,
            ),
          ),
          SizedBox(height: AppSpacing.sm),
          Text(
            'Point de vente intelligent',
            style: TextStyle(
              fontFamily: 'Sora',
              fontSize: 18,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBrandingFeatures() {
    return SlideTransition(
      position: _slideAnimation,
      child: const Column(
        children: [
          _FeatureItem(icon: Icons.speed_rounded, text: 'Gestion rapide et intuitive'),
          SizedBox(height: AppSpacing.md),
          _FeatureItem(icon: Icons.security_rounded, text: 'Sécurité des données garantie'),
          SizedBox(height: AppSpacing.md),
          _FeatureItem(icon: Icons.analytics_rounded, text: 'Statistiques en temps réel'),
        ],
      ),
    );
  }

  Widget _buildSocialIcon(IconData icon) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: 18, color: AppColors.textSecondary),
    );
  }

  // ───────────────────────────────────────────
  //  LOGIN PANEL (DROITE)
  // ───────────────────────────────────────────

  Widget _buildLoginPanel() {
    return Container(
      color: AppColors.bgBase,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildWelcomeText(),
                  const SizedBox(height: AppSpacing.h2),
                  _buildLoginForm(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeText() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Bon retour',
          style: TextStyle(fontFamily: 'Sora', fontSize: 32, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Connectez-vous pour accéder à votre espace',
          style: TextStyle(
            fontFamily: 'Sora',
            fontSize: 15,
            fontWeight: FontWeight.w400,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildLoginForm() {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 420),
      padding: const EdgeInsets.all(AppSpacing.xxl),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border),
        boxShadow: [BoxShadow(color: const Color(0x1A000000), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildUsernameField(),
            const SizedBox(height: AppSpacing.lg),
            _buildPasswordField(),
            const SizedBox(height: AppSpacing.xl),
            _buildLoginButton(),
          ],
        ),
      ),
    );
  }

  // ───────────────────────────────────────────
  //  FORM FIELDS
  // ───────────────────────────────────────────

  Widget _buildUsernameField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Nom d\'utilisateur',
          style: TextStyle(fontFamily: 'Sora', fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextFormField(
          controller: _usernameController,
          style: const TextStyle(fontFamily: 'Sora', fontSize: 14, color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'Entrez votre identifiant',
            hintStyle: TextStyle(fontFamily: 'Sora', fontSize: 14, color: AppColors.textMuted),
            prefixIcon: const Icon(Icons.person_outline_rounded, color: AppColors.textSecondary, size: 20),
            filled: true,
            fillColor: AppColors.bgElevated,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.md), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              borderSide: const BorderSide(color: AppColors.accent, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              borderSide: const BorderSide(color: AppColors.danger, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Veuillez entrer votre nom d\'utilisateur';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildPasswordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Mot de passe',
          style: TextStyle(fontFamily: 'Sora', fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextFormField(
          controller: _passwordController,
          obscureText: _obscurePassword,
          style: const TextStyle(fontFamily: 'Sora', fontSize: 14, color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'Entrez votre mot de passe',
            hintStyle: TextStyle(fontFamily: 'Sora', fontSize: 14, color: AppColors.textMuted),
            prefixIcon: const Icon(Icons.lock_outline_rounded, color: AppColors.textSecondary, size: 20),
            suffixIcon: IconButton(
              onPressed: () {
                setState(() => _obscurePassword = !_obscurePassword);
              },
              icon: Icon(
                _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                color: AppColors.textSecondary,
                size: 20,
              ),
            ),
            filled: true,
            fillColor: AppColors.bgElevated,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.md), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              borderSide: const BorderSide(color: AppColors.accent, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              borderSide: const BorderSide(color: AppColors.danger, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Veuillez entrer votre mot de passe';
            }
            return null;
          },
        ),
      ],
    );
  }

  // ───────────────────────────────────────────
  //  LOGIN BUTTON
  // ───────────────────────────────────────────

  Widget _buildLoginButton() {
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (_, state) =>
          state is AuthProcess || state is AuthLoading || state is AuthUnauthicated || state is AuthFailure,
      builder: (context, state) {
        final isLoading = state is AuthProcess || state is AuthLoading;

        return SizedBox(
          height: 52,
          child: FilledButton(
            onPressed: isLoading ? null : _handleLogin,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.white,
              disabledBackgroundColor: AppColors.textMuted,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
              elevation: 0,
            ),
            child: isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Se connecter',
                        style: TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.3,
                        ),
                      ),
                      SizedBox(width: AppSpacing.sm),
                      Icon(Icons.arrow_forward_rounded, size: 18),
                    ],
                  ),
          ),
        );
      },
    );
  }

  // ───────────────────────────────────────────
  //  HELPERS
  // ───────────────────────────────────────────

  void _handleLogin() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthBloc>().add(
        AuthLogin({'username': _usernameController.text, 'password': _passwordController.text}),
      );
    }
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline_rounded, color: AppColors.danger, size: 20),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontFamily: 'Sora', fontSize: 13, color: AppColors.textPrimary),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.bgElevated,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
        margin: const EdgeInsets.all(AppSpacing.lg),
        duration: const Duration(seconds: 4),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  FEATURE ITEM WIDGET
// ─────────────────────────────────────────────

class _FeatureItem extends StatelessWidget {
  const _FeatureItem({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(color: AppColors.accentSoft, borderRadius: BorderRadius.circular(12)),
          alignment: Alignment.center,
          child: Icon(icon, size: 20, color: AppColors.accent),
        ),
        const SizedBox(width: AppSpacing.md),
        Flexible(
          child: Text(
            text,
            style: const TextStyle(
              fontFamily: 'Sora',
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
