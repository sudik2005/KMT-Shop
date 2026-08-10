import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../providers/auth_provider.dart';
import '../widgets/liquid_glass_container.dart';
import '../widgets/liquid_toast.dart';
import 'signup_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _usernameController;
  late final TextEditingController _passwordController;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    // Pre-fill demo test credentials
    _usernameController =
        TextEditingController(text: AppConstants.demoUsername);
    _passwordController =
        TextEditingController(text: AppConstants.demoPassword);
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submitLogin() async {
    if (_formKey.currentState?.validate() ?? false) {
      FocusScope.of(context).unfocus();
      final success = await ref.read(authProvider.notifier).login(
            _usernameController.text.trim(),
            _passwordController.text.trim(),
          );

      if (!success && mounted) {
        final errorMsg = ref.read(authProvider).errorMessage;
        if (errorMsg != null) {
          LiquidToast.show(
            context,
            title: 'LOGIN FAILED',
            message: errorMsg,
            icon: Icons.error_outline_rounded,
            iconColor: const Color(0xFFFF6B6B),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(-1.0, -1.0),
          radius: 1.6,
          colors: [
            Color(0xFF0F0F16),
            Color(0xFF14141E),
            Color(0xFF0A0A0D),
          ],
          stops: [0.0, 0.5, 1.0],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Brand Logo Glass Badge Header
                    Center(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 140,
                            height: 140,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFFD4AF37).withOpacity(0.15),
                            ),
                          ),
                          LiquidGlassContainer(
                            borderRadius: 28,
                            padding: const EdgeInsets.all(20),
                            child: const Icon(
                              Icons.shopping_bag_rounded,
                              size: 44,
                              color: Color(0xFFD4AF37),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Welcome back',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Sign in to continue',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF9E9EA8),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 28),

                    // Demo Credentials Info Box
                    LiquidGlassContainer(
                      borderRadius: 16,
                      padding: const EdgeInsets.all(12),
                      color: const Color(0xFF161622).withOpacity(0.8),
                      border: Border.all(
                        color: const Color(0xFFD4AF37).withOpacity(0.35),
                      ),
                      child: Row(
                        children: const [
                          Icon(
                            Icons.info_outline_rounded,
                            size: 18,
                            color: Color(0xFFD4AF37),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Demo Credentials (Pre-filled):',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFD4AF37),
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'User: Kidus | Pass: 83r5^_',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF9E9EA8),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Username Input Field Glass Well
                    const Text(
                      'Username',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    LiquidGlassContainer(
                      borderRadius: 16,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: TextFormField(
                        controller: _usernameController,
                        enabled: !authState.isLoading,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Username',
                          hintStyle: TextStyle(color: Color(0xFF8C8C9A)),
                          prefixIcon: Icon(
                            Icons.person_outline_rounded,
                            color: Color(0xFFD4AF37),
                            size: 20,
                          ),
                          border: InputBorder.none,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Username is required';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Password Input Field Glass Well
                    const Text(
                      'Password',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    LiquidGlassContainer(
                      borderRadius: 16,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: TextFormField(
                        controller: _passwordController,
                        enabled: !authState.isLoading,
                        obscureText: _obscurePassword,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Password',
                          hintStyle: const TextStyle(color: Color(0xFF8C8C9A)),
                          prefixIcon: const Icon(
                            Icons.lock_outline_rounded,
                            color: Color(0xFFD4AF37),
                            size: 20,
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: const Color(0xFF8C8C9A),
                              size: 20,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                          border: InputBorder.none,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Password is required';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Forgot Password Action Link
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          LiquidToast.show(
                            context,
                            title: 'DEMO CREDENTIALS',
                            message: 'Use demo username: Kidus / 83r5^_',
                            icon: Icons.key_rounded,
                          );
                        },
                        child: const Text(
                          'Forgot Password?',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFD4AF37),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Error Banner if present
                    if (authState.errorMessage != null) ...[
                      LiquidGlassContainer(
                        borderRadius: 14,
                        padding: const EdgeInsets.all(12),
                        color: const Color(0xFF2A1A1A).withOpacity(0.8),
                        border: Border.all(color: const Color(0xFFFF6B6B).withOpacity(0.4)),
                        child: Text(
                          authState.errorMessage!,
                          style: const TextStyle(
                            color: Color(0xFFFF6B6B),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Gold Luxury Sign In Button
                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: authState.isLoading ? null : _submitLogin,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD4AF37),
                          foregroundColor: const Color(0xFF0F0F14),
                          disabledBackgroundColor:
                              const Color(0xFFD4AF37).withOpacity(0.5),
                          elevation: 8,
                          shadowColor: const Color(0xFFD4AF37).withOpacity(0.4),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: authState.isLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Color(0xFF0F0F14),
                                ),
                              )
                            : const Text(
                                'Sign In',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // OAuth Divider Line
                    Row(
                      children: [
                        Expanded(
                          child: Divider(
                            color: const Color(0xFFD4AF37).withOpacity(0.2),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            'OR CONTINUE WITH',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF9E9EA8),
                              letterSpacing: 1.0,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Divider(
                            color: const Color(0xFFD4AF37).withOpacity(0.2),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Social Auth Buttons (Google & Apple)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        LiquidGlassContainer(
                          borderRadius: 30,
                          padding: const EdgeInsets.all(12),
                          onTap: () => _submitLogin(),
                          child: const Icon(
                            Icons.g_mobiledata_rounded,
                            size: 32,
                            color: Color(0xFFD4AF37),
                          ),
                        ),
                        const SizedBox(width: 16),
                        LiquidGlassContainer(
                          borderRadius: 30,
                          padding: const EdgeInsets.all(12),
                          onTap: () => _submitLogin(),
                          child: const Icon(
                            Icons.apple_rounded,
                            size: 28,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Sign Up Footer Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          "Don't have an account? ",
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF9E9EA8),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const SignupScreen(),
                              ),
                            );
                          },
                          child: const Text(
                            'Sign Up',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFD4AF37),
                            ),
                          ),
                        ),
                      ],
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
}
