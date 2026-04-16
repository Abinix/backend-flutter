import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../utils/colors.dart';
import 'register_screen.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  final _email = TextEditingController(text: 'demo@taskflow.com');
  final _pass  = TextEditingController(text: 'demo123');
  final _form  = GlobalKey<FormState>();
  bool _obscure = true;
  late AnimationController _ac;
  late Animation<Offset> _slide;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ac = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _slide = Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ac, curve: Curves.easeOut));
    _fade = CurvedAnimation(parent: _ac, curve: Curves.easeOut);
    _ac.forward();
  }

  @override
  void dispose() { _ac.dispose(); _email.dispose(); _pass.dispose(); super.dispose(); }

  Future<void> _login() async {
    if (!_form.currentState!.validate()) return;
    final ok = await context.read<AuthProvider>().login(_email.text.trim(), _pass.text);
    if (ok && mounted) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [kPrimary, kSecondary],
          ),
        ),
        child: SafeArea(
          child: Column(children: [
            const SizedBox(height: 48),
            FadeTransition(
              opacity: _fade,
              child: const Column(children: [
                Icon(Icons.task_alt, size: 60, color: Colors.white),
                SizedBox(height: 10),
                Text('Taskflow', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Colors.white)),
                Text('Masuk ke akun kamu', style: TextStyle(color: Colors.white70)),
              ]),
            ),
            const SizedBox(height: 36),
            Expanded(
              child: SlideTransition(
                position: _slide,
                child: FadeTransition(
                  opacity: _fade,
                  child: Container(
                    decoration: const BoxDecoration(
                      color: kBg,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(28), topRight: Radius.circular(28)),
                    ),
                    padding: const EdgeInsets.all(24),
                    child: SingleChildScrollView(
                      child: Form(
                        key: _form,
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Text('Login', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          // Info akun demo
                          Container(
                            padding: const EdgeInsets.all(10),
                            margin: const EdgeInsets.only(bottom: 16, top: 4),
                            decoration: BoxDecoration(
                              color: kPrimary.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: kPrimary.withOpacity(0.2)),
                            ),
                            child: const Row(children: [
                              Icon(Icons.info_outline, size: 16, color: kPrimary),
                              SizedBox(width: 8),
                              Expanded(child: Text(
                                'Akun demo sudah terisi. Langsung klik Masuk!',
                                style: TextStyle(fontSize: 12, color: kPrimary),
                              )),
                            ]),
                          ),
                          // Error
                          Consumer<AuthProvider>(builder: (_, a, __) =>
                            a.status == Status.error
                              ? Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: kDanger.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: kDanger.withOpacity(0.3)),
                                  ),
                                  child: Row(children: [
                                    const Icon(Icons.error_outline, color: kDanger, size: 16),
                                    const SizedBox(width: 8),
                                    Expanded(child: Text(a.error, style: const TextStyle(color: kDanger, fontSize: 13))),
                                  ]))
                              : const SizedBox.shrink(),
                          ),
                          TextFormField(
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email_outlined)),
                            validator: (v) => v!.isEmpty ? 'Email wajib diisi' : null,
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _pass,
                            obscureText: _obscure,
                            decoration: InputDecoration(
                              labelText: 'Password',
                              prefixIcon: const Icon(Icons.lock_outlined),
                              suffixIcon: IconButton(
                                icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                                onPressed: () => setState(() => _obscure = !_obscure),
                              ),
                            ),
                            validator: (v) => v!.isEmpty ? 'Password wajib diisi' : null,
                          ),
                          const SizedBox(height: 24),
                          Consumer<AuthProvider>(builder: (_, a, __) =>
                            ElevatedButton(
                              onPressed: a.status == Status.loading ? null : _login,
                              child: a.status == Status.loading
                                ? const SizedBox(height: 20, width: 20,
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                : const Text('Masuk', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                            const Text('Belum punya akun? '),
                            GestureDetector(
                              onTap: () {
                                context.read<AuthProvider>().reset();
                                Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen()));
                              },
                              child: const Text('Daftar', style: TextStyle(color: kPrimary, fontWeight: FontWeight.bold)),
                            ),
                          ]),
                        ]),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
