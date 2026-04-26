import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:ui' as ui;
import 'dart:typed_data';

class AssinaturaPage extends StatefulWidget {
  final String checklistId;

  const AssinaturaPage({super.key, required this.checklistId});

  @override
  State<AssinaturaPage> createState() => _AssinaturaPageState();
}

class _AssinaturaPageState extends State<AssinaturaPage> {
  final List<List<Offset?>> _tracos = [];
  List<Offset?> _tracoAtual = [];
  final _nomeController = TextEditingController();
  bool _carregando = false;
  final GlobalKey _canvasKey = GlobalKey();

  void _iniciarTraco(Offset ponto) {
    setState(() {
      _tracoAtual = [ponto];
      _tracos.add(_tracoAtual);
    });
  }

  void _continuarTraco(Offset ponto) {
    setState(() {
      _tracoAtual.add(ponto);
    });
  }

  void _encerrarTraco() {
    setState(() {
      _tracoAtual.add(null);
    });
  }

  void _limpar() {
    setState(() {
      _tracos.clear();
      _tracoAtual = [];
    });
  }

  Future<Uint8List> _capturarAssinatura() async {
    final boundary = _canvasKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2.0);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  Future<void> _salvar() async {
    if (_nomeController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Digite o nome do responsável')),
      );
      return;
    }
    if (_tracos.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Faça a assinatura antes de salvar')),
      );
      return;
    }

    setState(() { _carregando = true; });

    try {
      final bytes = await _capturarAssinatura();
      final path = '${widget.checklistId}/assinatura_${DateTime.now().millisecondsSinceEpoch}.png';

      await Supabase.instance.client.storage
        .from('midias')
        .uploadBinary(path, bytes);

      final url = Supabase.instance.client.storage
        .from('midias')
        .getPublicUrl(path);

      await Supabase.instance.client.from('assinaturas').insert({
        'checklist_id': widget.checklistId,
        'nome_responsavel': _nomeController.text.trim(),
        'assinatura_url': url,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Checklist finalizado com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.popUntil(context, (route) => route.isFirst);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro: $e')),
      );
    } finally {
      setState(() { _carregando = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Assinatura'),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Nome do responsável',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: _nomeController,
              decoration: InputDecoration(
                hintText: 'Digite o nome completo',
                prefixIcon: const Icon(Icons.person),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 24),
            const Text('Assinatura',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            const Text('Assine no espaço abaixo com o dedo',
              style: TextStyle(color: Colors.grey, fontSize: 13)),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade400),
                borderRadius: BorderRadius.circular(12),
                color: Colors.white,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: RepaintBoundary(
                  key: _canvasKey,
                  child: GestureDetector(
                    onPanStart: (d) => _iniciarTraco(d.localPosition),
                    onPanUpdate: (d) => _continuarTraco(d.localPosition),
                    onPanEnd: (_) => _encerrarTraco(),
                    child: CustomPaint(
                      painter: _AssinaturaPainter(_tracos),
                      child: Container(
                        height: 200,
                        width: double.infinity,
                        color: Colors.transparent,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: _limpar,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Limpar assinatura'),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _carregando ? null : _salvar,
                icon: const Icon(Icons.check_circle),
                label: Text(
                  _carregando ? 'Salvando...' : 'Finalizar e Enviar',
                  style: const TextStyle(fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AssinaturaPainter extends CustomPainter {
  final List<List<Offset?>> tracos;

  _AssinaturaPainter(this.tracos);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = Colors.white,
    );

    final paint = Paint()
      ..color = Colors.black
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (final traco in tracos) {
      for (int i = 0; i < traco.length - 1; i++) {
        if (traco[i] != null && traco[i + 1] != null) {
          canvas.drawLine(traco[i]!, traco[i + 1]!, paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}