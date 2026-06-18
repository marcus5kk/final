import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../models/endereco.dart';
import '../services/api_service.dart';
import 'meus_enderecos_screen.dart';
import 'pagamento_screen.dart';

class SelecionarEnderecoScreen extends StatefulWidget {
  const SelecionarEnderecoScreen({super.key});

  @override
  State<SelecionarEnderecoScreen> createState() =>
      _SelecionarEnderecoScreenState();
}

class _SelecionarEnderecoScreenState
    extends State<SelecionarEnderecoScreen> {
  List<Endereco> _enderecos = [];
  int? _selecionadoId;
  bool _carregando = true;
  bool _calculando = false;
  String _erro = '';

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    setState(() { _carregando = true; _erro = ''; });
    final lista = await ApiService.getEnderecos();
    if (!mounted) return;
    int? padrao;
    for (final e in lista) {
      if (e.padrao) { padrao = e.id; break; }
    }
    padrao ??= lista.isNotEmpty ? lista.first.id : null;
    setState(() {
      _enderecos = lista;
      _selecionadoId = padrao;
      _carregando = false;
    });
  }

  Future<void> _continuar() async {
    if (_selecionadoId == null) {
      setState(() => _erro = 'Selecione um endereço.');
      return;
    }
    final corPrimaria =
        Color(int.parse(AppConfig.corPrimaria.replaceAll('#', '0xFF')));
    final endereco = _enderecos.firstWhere((e) => e.id == _selecionadoId);
    setState(() { _calculando = true; _erro = ''; });

    final endStr = '${endereco.logradouro}, ${endereco.numero}, ${endereco.bairro}, ${endereco.cidade}, ${endereco.estado}, Brasil';
    final geo = await ApiService.geocodificarEndereco(endStr);

    if (!mounted) return;

    if (geo == null) {
      setState(() {
        _calculando = false;
        _erro = 'Não foi possível localizar o endereço. Tente novamente ou use um endereço mais detalhado.';
      });
      return;
    }

    final result = await ApiService.calcularTaxaEntrega(geo['lat']!, geo['lon']!);

    if (!mounted) return;
    setState(() => _calculando = false);

    if (result == null) {
      setState(() => _erro = 'Erro ao calcular taxa de entrega. Tente novamente.');
      return;
    }

    if (result['dentro_raio'] == false) {
      final raioMax = result['raio_maximo'] ?? AppConfig.raioEntregaKm;
      final dist = result['distancia_km'] != null
          ? ' (${(result['distancia_km'] as num).toStringAsFixed(1)} km)'
          : '';
      setState(() => _erro = 'Endereço fora da área de entrega$dist. Raio máximo: $raioMax km.');
      return;
    }

    final taxa = (result['taxa'] as num?)?.toDouble() ?? 0.0;
    final distancia = (result['distancia_km'] as num?)?.toDouble() ?? 0.0;
    final tempoMin = (result['tempo_min'] as num?)?.toInt() ?? 0;
    final tempoMax = (result['tempo_max'] as num?)?.toInt() ?? 0;
    final enderecoFormatado = '$endStr';

    if (!mounted) return;

    // Mostrar tempo estimado de entrega antes de prosseguir
    if (tempoMin > 0 || tempoMax > 0) {
      final tempoStr = tempoMax > 0
          ? '$tempoMin–$tempoMax min'
          : '$tempoMin min';
      final continuar = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          title: const Text('Tempo estimado de entrega'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.access_time, color: corPrimaria, size: 20),
                  const SizedBox(width: 8),
                  Text(tempoStr,
                      style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: corPrimaria)),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Taxa de entrega: ${taxa == 0 ? "Grátis" : "R\$ ${taxa.toStringAsFixed(2).replaceAll('.', ',')}"}',
                style: const TextStyle(fontSize: 14, color: Color(0xFF444444)),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Voltar')),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(
                  backgroundColor: corPrimaria,
                  foregroundColor: Colors.white),
              child: const Text('Continuar'),
            ),
          ],
        ),
      );
      if (continuar != true || !mounted) return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PagamentoScreen(
          endereco: endereco,
          enderecoFormatado: enderecoFormatado,
          taxaEntrega: taxa,
          distanciaKm: distancia,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final corPrimaria =
        Color(int.parse(AppConfig.corPrimaria.replaceAll('#', '0xFF')));

    return Scaffold(
      body: Column(
        children: [
          Container(
            color: corPrimaria,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const Expanded(
                      child: Text(
                        'Endereço de Entrega',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: _carregando
                ? const Center(child: CircularProgressIndicator())
                : _enderecos.isEmpty
                    ? _telaSemEnderecos(corPrimaria)
                    : _telaComEnderecos(corPrimaria),
          ),
        ],
      ),
    );
  }

  Widget _telaSemEnderecos(Color corPrimaria) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
                color: corPrimaria.withOpacity(0.08), shape: BoxShape.circle),
            child: Icon(Icons.location_off_outlined,
                size: 38, color: corPrimaria.withOpacity(0.5)),
          ),
          const SizedBox(height: 20),
          const Text('Nenhum endereço cadastrado',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333))),
          const SizedBox(height: 10),
          Text(
            'Cadastre um endereço para continuar com a entrega.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
          ),
          const SizedBox(height: 28),
          ElevatedButton.icon(
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) =>
                        const MeusEnderecosScreen(abrirFormulario: true)),
              );
              _carregar();
            },
            icon: const Icon(Icons.add_location_alt_outlined),
            label: const Text('Cadastrar Endereço'),
            style: ElevatedButton.styleFrom(
              backgroundColor: corPrimaria,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _telaComEnderecos(Color corPrimaria) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            children: [
              if (_erro.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline,
                          color: Colors.red, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(_erro,
                            style: const TextStyle(
                                fontSize: 13, color: Colors.red)),
                      ),
                    ],
                  ),
                ),
              ..._enderecos.map((e) => _cardEndereco(e, corPrimaria)),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            const MeusEnderecosScreen(abrirFormulario: true)),
                  );
                  _carregar();
                },
                icon: Icon(Icons.add_location_alt_outlined, color: corPrimaria),
                label: Text('Adicionar outro endereço',
                    style: TextStyle(color: corPrimaria)),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 12,
                  offset: const Offset(0, -4))
            ],
          ),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _calculando ? null : _continuar,
              style: ElevatedButton.styleFrom(
                backgroundColor: corPrimaria,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: _calculando
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2.5))
                  : const Text('Continuar',
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _cardEndereco(Endereco e, Color corPrimaria) {
    final selecionado = e.id == _selecionadoId;
    return GestureDetector(
      onTap: () => setState(() { _selecionadoId = e.id; _erro = ''; }),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selecionado ? corPrimaria : Colors.grey[200]!,
            width: selecionado ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 4,
                offset: const Offset(0, 1))
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                    color: selecionado ? corPrimaria : Colors.grey[400]!,
                    width: 2),
                color: selecionado ? corPrimaria : Colors.transparent,
              ),
              child: selecionado
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${e.logradouro}, ${e.numero}',
                          style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF222222)),
                        ),
                      ),
                      if (e.padrao)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: corPrimaria,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text('Padrão',
                              style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${e.bairro} — ${e.cidade}/${e.estado}',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  if (e.cep.isNotEmpty)
                    Text('CEP ${e.cep}',
                        style:
                            TextStyle(fontSize: 11, color: Colors.grey[500])),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
