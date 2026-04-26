import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'novo_checklist.dart';
import 'historico_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://utkefkjmvogvnhgkkmby.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InV0a2Vma2ptdm9ndm5oZ2trbWJ5Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzcxNDA1MzEsImV4cCI6MjA5MjcxNjUzMX0.e0sdEpE-cencRSyDBHYqjfoOPmohLs5RQHmJTQ03fRk',
  );

  runApp(const SinmagApp());
}

class SinmagApp extends StatelessWidget {
  const SinmagApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SINMAG Checklist',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1565C0)),
        useMaterial3: true,
      ),
      home: const LoginPage(),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  bool _carregando = false;
  String? _erro;

  Future<void> _login() async {
    setState(() { _carregando = true; _erro = null; });
    try {
      await Supabase.instance.client.auth.signInWithPassword(
        email: _emailController.text.trim(),
        password: _senhaController.text.trim(),
      );
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MenuPage()),
        );
      }
    } on AuthException catch (e) {
      setState(() { _erro = e.message; });
    } catch (e) {
      setState(() { _erro = e.toString(); });
    } finally {
      setState(() { _carregando = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1565C0),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.fact_check, size: 72, color: Colors.white),
              const SizedBox(height: 12),
              const Text('SINMAG', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
              const Text('Checklist Técnico', style: TextStyle(fontSize: 16, color: Colors.white70)),
              const SizedBox(height: 48),
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      TextField(
                        controller: _emailController,
                        decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email)),
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _senhaController,
                        decoration: const InputDecoration(labelText: 'Senha', prefixIcon: Icon(Icons.lock)),
                        obscureText: true,
                      ),
                      if (_erro != null) ...[
                        const SizedBox(height: 12),
                        Text(_erro!, style: const TextStyle(color: Colors.red)),
                      ],
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _carregando ? null : _login,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1565C0),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: _carregando
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text('Entrar', style: TextStyle(fontSize: 16)),
                        ),
                      ),
                    ],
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

class MenuPage extends StatelessWidget {
  const MenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('SINMAG Checklist'),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await Supabase.instance.client.auth.signOut();
              if (context.mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                );
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Olá, ${user?.email ?? 'Técnico'}!',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text('Selecione o tipo de checklist',
              style: TextStyle(fontSize: 15, color: Colors.grey)),
            const SizedBox(height: 24),
            const Text('NOVO CHECKLIST',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey, letterSpacing: 1)),
            const SizedBox(height: 12),
            _MenuCard(
              icone: Icons.local_shipping,
              titulo: 'Expedição',
              subtitulo: 'Conferência antes de sair da fábrica',
              cor: const Color(0xFF1565C0),
              onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const NovoChecklistPage(tipo: 'expedicao'))),
            ),
            const SizedBox(height: 12),
            _MenuCard(
              icone: Icons.build,
              titulo: 'Instalação',
              subtitulo: 'Checklist na instalação do cliente',
              cor: const Color(0xFF6A1B9A),
              onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const NovoChecklistPage(tipo: 'instalacao'))),
            ),
            const SizedBox(height: 12),
            _MenuCard(
              icone: Icons.cleaning_services,
              titulo: 'Fechamento do dia',
              subtitulo: 'Fotos dos espaços ao final do dia',
              cor: const Color(0xFF00695C),
              onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const NovoChecklistPage(tipo: 'fechamento'))),
            ),
            const SizedBox(height: 24),
            const Text('RELATÓRIOS',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey, letterSpacing: 1)),
            const SizedBox(height: 12),
            _MenuCard(
              icone: Icons.history,
              titulo: 'Histórico',
              subtitulo: 'Ver checklists anteriores',
              cor: const Color(0xFF2E7D32),
              onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const HistoricoPage())),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final IconData icone;
  final String titulo;
  final String subtitulo;
  final Color cor;
  final VoidCallback onTap;

  const _MenuCard({
    required this.icone,
    required this.titulo,
    required this.subtitulo,
    required this.cor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: cor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icone, color: Colors.white, size: 40),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                Text(subtitulo, style: const TextStyle(fontSize: 13, color: Colors.white70)),
              ],
            ),
            const Spacer(),
            const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 16),
          ],
        ),
      ),
    );
  }
}