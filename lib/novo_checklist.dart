import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'checklist_itens.dart';

class NovoChecklistPage extends StatefulWidget {
  final String tipo;

  const NovoChecklistPage({super.key, required this.tipo});

  @override
  State<NovoChecklistPage> createState() => _NovoChecklistPageState();
}

class _NovoChecklistPageState extends State<NovoChecklistPage> {
  final _clienteController = TextEditingController();
  final _modeloController = TextEditingController();
  final _serieController = TextEditingController();
  final _correnteController = TextEditingController();
  final _voltagemController = TextEditingController();
  final _pedidoController = TextEditingController();
  final _localController = TextEditingController();
  bool _nr12 = false;
  bool _carregando = false;
  String? _erro;

  String get _titulo {
    switch (widget.tipo) {
      case 'expedicao': return 'Expedição';
      case 'instalacao': return 'Instalação';
      case 'fechamento': return 'Fechamento do Dia';
      default: return 'Checklist';
    }
  }

  Future<void> _continuar() async {
    if (widget.tipo != 'fechamento' && _clienteController.text.trim().isEmpty) {
      setState(() { _erro = 'Preencha o nome do cliente'; });
      return;
    }

    setState(() { _carregando = true; _erro = null; });

    try {
      final usuario = Supabase.instance.client.auth.currentUser!;
      final response = await Supabase.instance.client
        .from('checklists')
        .insert({
          'usuario_id': usuario.id,
          'cliente': _clienteController.text.trim(),
          'modelo': _modeloController.text.trim(),
          'numero_serie': _serieController.text.trim(),
          'nr12': _nr12,
          'corrente': _correnteController.text.trim(),
          'voltagem': _voltagemController.text.trim(),
          'tipo': widget.tipo,
        })
        .select()
        .single();

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ChecklistItensPage(
              checklistId: response['id'],
              cliente: _clienteController.text.trim(),
              modelo: _modeloController.text.trim().isEmpty ? _titulo : _modeloController.text.trim(),
              tipo: widget.tipo,
            ),
          ),
        );
      }
    } catch (e) {
      setState(() { _erro = 'Erro ao salvar: $e'; });
    } finally {
      setState(() { _carregando = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titulo),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Dados — $_titulo',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),

            if (widget.tipo == 'expedicao') ...[
              _campo(_pedidoController, 'Número do pedido', Icons.receipt),
              const SizedBox(height: 16),
              _campo(_clienteController, 'Cliente *', Icons.business),
              const SizedBox(height: 16),
              _campo(_modeloController, 'Máquina', Icons.precision_manufacturing),
              const SizedBox(height: 16),
              _campo(_serieController, 'Nº de série', Icons.tag),
            ],

            if (widget.tipo == 'instalacao') ...[
              _campo(_clienteController, 'Cliente *', Icons.business),
              const SizedBox(height: 16),
              _campo(_localController, 'Local', Icons.location_on),
              const SizedBox(height: 16),
              _campo(_voltagemController, 'Voltagem (V)', Icons.power),
              const SizedBox(height: 16),
              _campo(_modeloController, 'Modelo do equipamento', Icons.precision_manufacturing),
              const SizedBox(height: 16),
              _campo(_serieController, 'Nº de série', Icons.tag),
            ],

            if (widget.tipo == 'fechamento') ...[
              _campo(_clienteController, 'Responsável', Icons.person),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Tire fotos dos 6 espaços mostrando que estão limpos e organizados',
                  style: TextStyle(color: Colors.blue, fontSize: 13),
                ),
              ),
            ],

            if (widget.tipo != 'fechamento' && widget.tipo != 'instalacao') ...[
              const SizedBox(height: 16),
              _campo(_voltagemController, 'Voltagem (V)', Icons.power),
              const SizedBox(height: 16),
              _campo(_correnteController, 'Corrente (A)', Icons.electric_bolt),
              const SizedBox(height: 20),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SwitchListTile(
                  title: const Text('Conforme NR12'),
                  subtitle: const Text('Norma de segurança em máquinas'),
                  value: _nr12,
                  onChanged: (v) => setState(() { _nr12 = v; }),
                  activeColor: const Color(0xFF1565C0),
                ),
              ),
            ],

            if (_erro != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red, size: 20),
                    const SizedBox(width: 8),
                    Expanded(child: Text(_erro!, style: const TextStyle(color: Colors.red))),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _carregando ? null : _continuar,
                icon: const Icon(Icons.arrow_forward),
                label: Text(
                  widget.tipo == 'fechamento' ? 'Ir para fotos' : 'Continuar para o Checklist',
                  style: const TextStyle(fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1565C0),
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

  Widget _campo(TextEditingController ctrl, String label, IconData icone) {
    return TextField(
      controller: ctrl,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icone),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}