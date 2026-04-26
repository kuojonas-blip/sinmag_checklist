import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import 'assinatura_page.dart';

class ChecklistItensPage extends StatefulWidget {
  final String checklistId;
  final String cliente;
  final String modelo;
  final String tipo;

  const ChecklistItensPage({
    super.key,
    required this.checklistId,
    required this.cliente,
    required this.modelo,
    required this.tipo,
  });

  @override
  State<ChecklistItensPage> createState() => _ChecklistItensPageState();
}

class _ChecklistItensPageState extends State<ChecklistItensPage> {
  final _picker = ImagePicker();

  List<Map<String, dynamic>> get _itensBase {
    switch (widget.tipo) {
      case 'expedicao':
        return [
          {'item': 'Conferência visual', 'resposta': null, 'observacao': '', 'midia_url': null, 'tipo_midia': null},
          {'item': 'Acessórios', 'resposta': null, 'observacao': '', 'midia_url': null, 'tipo_midia': null},
          {'item': 'Embalagem', 'resposta': null, 'observacao': '', 'midia_url': null, 'tipo_midia': null},
          {'item': 'Fotos da máquina', 'resposta': null, 'observacao': '', 'midia_url': null, 'tipo_midia': null, 'foto_obrigatoria': true},
          {'item': 'Foto da etiqueta', 'resposta': null, 'observacao': '', 'midia_url': null, 'tipo_midia': null, 'foto_obrigatoria': true},
          {'item': 'Vídeo da máquina', 'resposta': null, 'observacao': '', 'midia_url': null, 'tipo_midia': null},
          {'item': 'Vídeo funcionamento', 'resposta': null, 'observacao': '', 'midia_url': null, 'tipo_midia': null},
          {'item': 'Foto da embalagem final', 'resposta': null, 'observacao': '', 'midia_url': null, 'tipo_midia': null, 'foto_obrigatoria': true},
        ];
      case 'instalacao':
        return [
          {'item': 'Nivelamento', 'resposta': null, 'observacao': '', 'midia_url': null, 'tipo_midia': null},
          {'item': 'Teste de funcionamento', 'resposta': null, 'observacao': '', 'midia_url': null, 'tipo_midia': null},
          {'item': 'Treinamento realizado', 'resposta': null, 'observacao': '', 'midia_url': null, 'tipo_midia': null},
          {'item': 'Fotos da instalação', 'resposta': null, 'observacao': '', 'midia_url': null, 'tipo_midia': null, 'foto_obrigatoria': true},
          {'item': 'Vídeo da instalação', 'resposta': null, 'observacao': '', 'midia_url': null, 'tipo_midia': null},
          {'item': 'Vídeo funcionamento', 'resposta': null, 'observacao': '', 'midia_url': null, 'tipo_midia': null},
        ];
      case 'fechamento':
        return [
          {'item': 'Espaço 1', 'resposta': null, 'observacao': '', 'midia_url': null, 'tipo_midia': null, 'foto_obrigatoria': true},
          {'item': 'Espaço 2', 'resposta': null, 'observacao': '', 'midia_url': null, 'tipo_midia': null, 'foto_obrigatoria': true},
          {'item': 'Espaço 3', 'resposta': null, 'observacao': '', 'midia_url': null, 'tipo_midia': null, 'foto_obrigatoria': true},
          {'item': 'Espaço 4', 'resposta': null, 'observacao': '', 'midia_url': null, 'tipo_midia': null, 'foto_obrigatoria': true},
          {'item': 'Espaço 5', 'resposta': null, 'observacao': '', 'midia_url': null, 'tipo_midia': null, 'foto_obrigatoria': true},
          {'item': 'Espaço 6', 'resposta': null, 'observacao': '', 'midia_url': null, 'tipo_midia': null, 'foto_obrigatoria': true},
        ];
      default:
        return [
          {'item': 'Confirmar voltagem', 'resposta': null, 'observacao': '', 'midia_url': null, 'tipo_midia': null},
          {'item': 'Instalação tomada', 'resposta': null, 'observacao': '', 'midia_url': null, 'tipo_midia': null},
          {'item': 'Botões funcionando', 'resposta': null, 'observacao': '', 'midia_url': null, 'tipo_midia': null},
          {'item': 'Fios organizados', 'resposta': null, 'observacao': '', 'midia_url': null, 'tipo_midia': null},
          {'item': 'Verificação de avaria', 'resposta': null, 'observacao': '', 'midia_url': null, 'tipo_midia': null},
          {'item': 'Tensão correias', 'resposta': null, 'observacao': '', 'midia_url': null, 'tipo_midia': null},
          {'item': 'Equipamento limpo', 'resposta': null, 'observacao': '', 'midia_url': null, 'tipo_midia': null},
          {'item': 'Manual presente', 'resposta': null, 'observacao': '', 'midia_url': null, 'tipo_midia': null},
          {'item': 'Plaquinha identificação *', 'resposta': null, 'observacao': '', 'midia_url': null, 'tipo_midia': null, 'foto_obrigatoria': true},
        ];
    }
  }

  late List<Map<String, dynamic>> _itens;
  bool _carregando = false;

  @override
  void initState() {
    super.initState();
    _itens = _itensBase;
  }

  Future<void> _capturarMidia(int index, String tipo) async {
    try {
      XFile? arquivo;
      if (tipo == 'foto') {
        arquivo = await _picker.pickImage(source: ImageSource.camera, imageQuality: 70);
      } else {
        arquivo = await _picker.pickVideo(source: ImageSource.camera);
      }
      if (arquivo == null) return;

      final bytes = await arquivo.readAsBytes();
      final ext = tipo == 'foto' ? 'jpg' : 'mp4';
      final path = '${widget.checklistId}/item_${index}_${DateTime.now().millisecondsSinceEpoch}.$ext';

      await Supabase.instance.client.storage
          .from('midias')
          .uploadBinary(path, bytes);

      final url = Supabase.instance.client.storage
          .from('midias')
          .getPublicUrl(path);

      setState(() {
        _itens[index]['midia_url'] = url;
        _itens[index]['tipo_midia'] = tipo;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao capturar: $e')),
        );
      }
    }
  }

  Future<void> _salvar() async {
    for (int i = 0; i < _itens.length; i++) {
      final item = _itens[i];
      if (widget.tipo == 'fechamento') {
        if (item['midia_url'] == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Adicione foto do ${item['item']}')),
          );
          return;
        }
      } else {
        if (item['resposta'] == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Responda o item: ${item['item']}')),
          );
          return;
        }
        if (item['resposta'] == 'Não OK' && (item['observacao'] as String).trim().isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Adicione observação no item: ${item['item']}')),
          );
          return;
        }
        if (item['foto_obrigatoria'] == true && item['midia_url'] == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Foto obrigatória: ${item['item']}')),
          );
          return;
        }
      }
    }

    setState(() { _carregando = true; });

    try {
      final registros = _itens.map((item) => {
        'checklist_id': widget.checklistId,
        'item': item['item'],
        'resposta': widget.tipo == 'fechamento' ? 'OK' : item['resposta'],
        'observacao': item['observacao'],
        'midia_url': item['midia_url'],
        'tipo_midia': item['tipo_midia'],
      }).toList();

      await Supabase.instance.client.from('checklist_itens').insert(registros);
      await Supabase.instance.client.from('checklists').update({
        'status': 'concluido',
        'data_fim': DateTime.now().toIso8601String(),
      }).eq('id', widget.checklistId);

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => AssinaturaPage(checklistId: widget.checklistId),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao salvar: $e')),
      );
    } finally {
      setState(() { _carregando = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.tipo == 'fechamento' ? 'Fechamento do Dia' :
                 widget.tipo == 'expedicao' ? 'Expedição' : 'Instalação',
                style: const TextStyle(fontSize: 16)),
            Text(widget.modelo, style: const TextStyle(fontSize: 12, color: Colors.white70)),
          ],
        ),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          if (widget.cliente.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: const Color(0xFF1565C0).withOpacity(0.1),
              child: Text('Cliente: ${widget.cliente}',
                  style: const TextStyle(fontWeight: FontWeight.w500)),
            ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _itens.length,
              itemBuilder: (context, index) => widget.tipo == 'fechamento'
                  ? _ItemFoto(
                      item: _itens[index],
                      index: index,
                      onCapturarFoto: () => _capturarMidia(index, 'foto'),
                    )
                  : _ItemChecklist(
                      item: _itens[index],
                      index: index,
                      onRespostaChanged: (v) => setState(() { _itens[index]['resposta'] = v; }),
                      onObservacaoChanged: (v) => setState(() { _itens[index]['observacao'] = v; }),
                      onCapturarFoto: () => _capturarMidia(index, 'foto'),
                      onCapturarVideo: () => _capturarMidia(index, 'video'),
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _carregando ? null : _salvar,
                icon: const Icon(Icons.check_circle),
                label: Text(_carregando ? 'Salvando...' : 'Finalizar',
                    style: const TextStyle(fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemFoto extends StatelessWidget {
  final Map<String, dynamic> item;
  final int index;
  final VoidCallback onCapturarFoto;

  const _ItemFoto({
    required this.item,
    required this.index,
    required this.onCapturarFoto,
  });

  @override
  Widget build(BuildContext context) {
    final temFoto = item['midia_url'] != null;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        border: Border.all(color: temFoto ? Colors.green : Colors.grey.shade300, width: 1.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(item['item'],
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                ),
                if (temFoto)
                  const Icon(Icons.check_circle, color: Colors.green, size: 20),
              ],
            ),
            const SizedBox(height: 10),
            if (temFoto)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(item['midia_url'], height: 120, fit: BoxFit.cover),
              ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: onCapturarFoto,
              icon: Icon(temFoto ? Icons.refresh : Icons.camera_alt, size: 16),
              label: Text(temFoto ? 'Trocar foto' : 'Tirar foto'),
              style: OutlinedButton.styleFrom(
                foregroundColor: temFoto ? Colors.green : const Color(0xFF1565C0),
                side: BorderSide(color: temFoto ? Colors.green : const Color(0xFF1565C0)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ItemChecklist extends StatelessWidget {
  final Map<String, dynamic> item;
  final int index;
  final ValueChanged<String?> onRespostaChanged;
  final ValueChanged<String> onObservacaoChanged;
  final VoidCallback onCapturarFoto;
  final VoidCallback onCapturarVideo;

  const _ItemChecklist({
    required this.item,
    required this.index,
    required this.onRespostaChanged,
    required this.onObservacaoChanged,
    required this.onCapturarFoto,
    required this.onCapturarVideo,
  });

  @override
  Widget build(BuildContext context) {
    final resposta = item['resposta'] as String?;
    final temMidia = item['midia_url'] != null;
    final obrigatoria = item['foto_obrigatoria'] == true;

    Color corBorda = Colors.grey.shade300;
    if (resposta == 'OK') corBorda = Colors.green;
    if (resposta == 'Não OK') corBorda = Colors.red;
    if (resposta == 'N/A') corBorda = Colors.orange;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        border: Border.all(color: corBorda, width: 1.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(item['item'],
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                ),
                if (obrigatoria)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text('foto obrigatória',
                        style: TextStyle(fontSize: 10, color: Colors.red)),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _BotaoResposta('OK', resposta, Colors.green, onRespostaChanged),
                const SizedBox(width: 8),
                _BotaoResposta('Não OK', resposta, Colors.red, onRespostaChanged),
                const SizedBox(width: 8),
                _BotaoResposta('N/A', resposta, Colors.orange, onRespostaChanged),
              ],
            ),
            if (resposta == 'Não OK') ...[
              const SizedBox(height: 10),
              TextField(
                onChanged: onObservacaoChanged,
                decoration: InputDecoration(
                  labelText: 'Observação (obrigatória)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  isDense: true,
                ),
                maxLines: 2,
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: onCapturarFoto,
                  icon: Icon(temMidia && item['tipo_midia'] == 'foto'
                      ? Icons.check_circle : Icons.camera_alt, size: 16),
                  label: Text(temMidia && item['tipo_midia'] == 'foto' ? 'Foto OK' : 'Foto'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: temMidia && item['tipo_midia'] == 'foto'
                        ? Colors.green : const Color(0xFF1565C0),
                    side: BorderSide(
                      color: temMidia && item['tipo_midia'] == 'foto'
                          ? Colors.green : const Color(0xFF1565C0),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: onCapturarVideo,
                  icon: Icon(temMidia && item['tipo_midia'] == 'video'
                      ? Icons.check_circle : Icons.videocam, size: 16),
                  label: Text(temMidia && item['tipo_midia'] == 'video' ? 'Vídeo OK' : 'Vídeo'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: temMidia && item['tipo_midia'] == 'video'
                        ? Colors.green : Colors.purple,
                    side: BorderSide(
                      color: temMidia && item['tipo_midia'] == 'video'
                          ? Colors.green : Colors.purple,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BotaoResposta extends StatelessWidget {
  final String texto;
  final String? respostaSelecionada;
  final Color cor;
  final ValueChanged<String?> onChanged;

  const _BotaoResposta(this.texto, this.respostaSelecionada, this.cor, this.onChanged);

  @override
  Widget build(BuildContext context) {
    final selecionado = respostaSelecionada == texto;
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(selecionado ? null : texto),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selecionado ? cor : cor.withOpacity(0.08),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: cor),
          ),
          child: Text(
            texto,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selecionado ? Colors.white : cor,
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}