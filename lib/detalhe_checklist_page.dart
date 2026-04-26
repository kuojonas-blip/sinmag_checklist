import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DetalheChecklistPage extends StatefulWidget {
  final Map<String, dynamic> checklist;

  const DetalheChecklistPage({super.key, required this.checklist});

  @override
  State<DetalheChecklistPage> createState() => _DetalheChecklistPageState();
}

class _DetalheChecklistPageState extends State<DetalheChecklistPage> {
  List<Map<String, dynamic>> _itens = [];
  List<Map<String, dynamic>> _fotos = [];
  List<Map<String, dynamic>> _assinaturas = [];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final id = widget.checklist['id'];

      final itens = await Supabase.instance.client
          .from('checklist_itens')
          .select()
          .eq('checklist_id', id)
          .order('created_at');

      final fotos = await Supabase.instance.client
          .from('fotos')
          .select()
          .eq('checklist_id', id);

      final assinaturas = await Supabase.instance.client
          .from('assinaturas')
          .select()
          .eq('checklist_id', id);

      setState(() {
        _itens = List<Map<String, dynamic>>.from(itens);
        _fotos = List<Map<String, dynamic>>.from(fotos);
        _assinaturas = List<Map<String, dynamic>>.from(assinaturas);
        _carregando = false;
      });
    } catch (e) {
      setState(() { _carregando = false; });
    }
  }

  String _formatarData(String? dataStr) {
    if (dataStr == null) return '-';
    final data = DateTime.parse(dataStr).toLocal();
    return '${data.day.toString().padLeft(2,'0')}/${data.month.toString().padLeft(2,'0')}/${data.year} ${data.hour.toString().padLeft(2,'0')}:${data.minute.toString().padLeft(2,'0')}';
  }

  Color _corResposta(String? resposta) {
    if (resposta == 'OK') return Colors.green;
    if (resposta == 'Não OK') return Colors.red;
    if (resposta == 'N/A') return Colors.orange;
    return Colors.grey;
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.checklist;
    final status = c['status'] ?? 'em_andamento';
    final concluido = status == 'concluido';

    return Scaffold(
      appBar: AppBar(
        title: Text(c['modelo'] ?? 'Checklist'),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
      ),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _secao('Dados do equipamento', [
                    _linha('Cliente', c['cliente']),
                    _linha('Modelo', c['modelo']),
                    _linha('Nº série', c['numero_serie']),
                    _linha('Voltagem', c['voltagem']),
                    _linha('Corrente', c['corrente']),
                    _linha('NR12', c['nr12'] == true ? 'Sim' : 'Não'),
                    _linha('Data', _formatarData(c['created_at'])),
                    _linha('Status', concluido ? 'Concluído' : 'Em andamento'),
                  ]),
                  const SizedBox(height: 16),

                  if (_itens.isNotEmpty) ...[
                    const Text('Itens do checklist',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    ..._itens.map((item) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(color: _corResposta(item['resposta']).withOpacity(0.4)),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(item['item'] ?? '',
                                    style: const TextStyle(fontWeight: FontWeight.w500)),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: _corResposta(item['resposta']).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: _corResposta(item['resposta'])),
                                ),
                                child: Text(
                                  item['resposta'] ?? '-',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: _corResposta(item['resposta']),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (item['observacao'] != null && item['observacao'].toString().isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text('Obs: ${item['observacao']}',
                                style: const TextStyle(color: Colors.grey, fontSize: 13)),
                          ],
                          if (item['midia_url'] != null) ...[
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                item['midia_url'],
                                height: 120,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  height: 120,
                                  color: Colors.grey.shade200,
                                  child: const Center(child: Icon(Icons.broken_image)),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    )),
                    const SizedBox(height: 16),
                  ],

                  if (_assinaturas.isNotEmpty) ...[
                    const Text('Assinatura',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    ..._assinaturas.map((ass) => Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(ass['nome_responsavel'] ?? '',
                              style: const TextStyle(fontWeight: FontWeight.w500)),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              ass['assinatura_url'],
                              height: 100,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => const Text('Erro ao carregar assinatura'),
                            ),
                          ),
                        ],
                      ),
                    )),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _secao(String titulo, List<Widget> filhos) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          ...filhos,
        ],
      ),
    );
  }

  Widget _linha(String label, String? valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          ),
          Expanded(
            child: Text(valor ?? '-',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}