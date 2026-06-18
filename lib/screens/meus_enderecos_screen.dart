import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../config/app_config.dart';
import '../models/endereco.dart';
import '../services/api_service.dart';

class MeusEnderecosScreen extends StatefulWidget {
  final bool abrirFormulario;
  const MeusEnderecosScreen(
      {super.key, this.abrirFormulario = false});

  @override
  State<MeusEnderecosScreen> createState() => _MeusEnderecosScreenState();
}

class _MeusEnderecosScreenState extends State<MeusEnderecosScreen> {
  List<Endereco> _enderecos = [];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
    if (widget.abrirFormulario) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _abrirFormulario());
    }
  }

  Future<void> _carregar() async {
    setState(() => _carregando = true);
    final lista = await ApiService.getEnderecos();
    if (mounted) setState(() { _enderecos = lista; _carregando = false; });
  }

  void _abrirFormulario([Endereco? endereco]) {
    final corPrimaria =
        Color(int.parse(AppConfig.corPrimaria.replaceAll('#', '0xFF')));
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _FormularioEndereco(
        corPrimaria: corPrimaria,
        endereco: endereco,
        onSalvo: (_) {
          Navigator.of(context).pop(); // fecha o bottom sheet
          if (widget.abrirFormulario) {
            // Aberto a partir do fluxo de checkout: volta para a tela anterior
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) Navigator.of(context).pop();
            });
          } else {
            _carregar();
          }
        },
      ),
    );
  }

  Future<void> _excluir(Endereco e) async {
    final confirma = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text('Excluir endereço'),
        content: Text(
            'Deseja remover o endereço ${e.cep} — ${e.logradouro}, ${e.numero}?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Excluir',
                  style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirma == true) {
      final ok = await ApiService.excluirEndereco(e.id);
      if (ok) _carregar();
    }
  }

  Future<void> _definirPadrao(Endereco e) async {
    await ApiService.definirEnderecoPadrao(e.id);
    _carregar();
  }

  @override
  Widget build(BuildContext context) {
    final corPrimaria =
        Color(int.parse(AppConfig.corPrimaria.replaceAll('#', '0xFF')));

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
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
                      icon: const Icon(Icons.arrow_back,
                          color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const Expanded(
                      child: Text('Meus Endereços',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold)),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add, color: Colors.white),
                      onPressed: () => _abrirFormulario(),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (!_carregando) ...[
            Padding(
              padding:
                  const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: Row(
                children: [
                  Text('Veja abaixo seus endereços',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[700])),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => _abrirFormulario(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: corPrimaria,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.add, color: Colors.white, size: 16),
                          SizedBox(width: 4),
                          Text('Adicionar',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          Expanded(
            child: _carregando
                ? const Center(child: CircularProgressIndicator())
                : _enderecos.isEmpty
                    ? _telaSemEnderecos(corPrimaria)
                    : _listaEnderecos(corPrimaria),
          ),
        ],
      ),
    );
  }

  Widget _telaSemEnderecos(Color corPrimaria) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
                color: corPrimaria.withOpacity(0.08),
                shape: BoxShape.circle),
            child: Icon(Icons.location_off_outlined,
                size: 38, color: corPrimaria.withOpacity(0.5)),
          ),
          const SizedBox(height: 20),
          const Text('Você não tem endereços cadastrados',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333))),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => _abrirFormulario(),
            child: Text('Clique aqui para cadastrar',
                style: TextStyle(
                    fontSize: 13,
                    color: corPrimaria,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                    decorationColor: corPrimaria)),
          ),
        ],
      ),
    );
  }

  Widget _listaEnderecos(Color corPrimaria) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _enderecos.length,
      itemBuilder: (_, i) {
        final e = _enderecos[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: e.padrao
                ? Border.all(color: corPrimaria, width: 1.5)
                : null,
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 6,
                  offset: const Offset(0, 2))
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: e.padrao
                      ? corPrimaria.withOpacity(0.08)
                      : Colors.grey[50],
                  borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(12)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.location_on,
                        color: e.padrao ? corPrimaria : Colors.grey,
                        size: 16),
                    const SizedBox(width: 6),
                    Text(
                      'CEP ${e.cep}',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: e.padrao
                              ? corPrimaria
                              : const Color(0xFF222222)),
                    ),
                    if (e.padrao) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: corPrimaria,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text('Padrão',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${e.logradouro}, ${e.numero}${e.complemento.isNotEmpty ? ' — ${e.complemento}' : ''}',
                      style: const TextStyle(
                          fontSize: 13, color: Color(0xFF333333)),
                    ),
                    const SizedBox(height: 2),
                    Text('${e.bairro} — ${e.cidade}/${e.estado}',
                        style:
                            const TextStyle(fontSize: 12, color: Colors.grey)),
                    if (e.referencia.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text('Ref: ${e.referencia}',
                          style: const TextStyle(
                              fontSize: 11, color: Colors.grey)),
                    ],
                  ],
                ),
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Row(
                  children: [
                    TextButton.icon(
                      onPressed: () => _abrirFormulario(e),
                      icon: const Icon(Icons.edit_outlined, size: 15),
                      label: const Text('Editar', style: TextStyle(fontSize: 12)),
                      style: TextButton.styleFrom(
                          foregroundColor: Colors.grey[700]),
                    ),
                    if (!e.padrao) ...[
                      TextButton.icon(
                        onPressed: () => _excluir(e),
                        icon: const Icon(Icons.delete_outline, size: 15),
                        label: const Text('Excluir',
                            style: TextStyle(fontSize: 12)),
                        style: TextButton.styleFrom(
                            foregroundColor: Colors.red[400]),
                      ),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: () => _definirPadrao(e),
                        icon: Icon(Icons.star_border,
                            size: 15, color: corPrimaria),
                        label: Text('Definir padrão',
                            style: TextStyle(
                                fontSize: 12, color: corPrimaria)),
                        style:
                            TextButton.styleFrom(foregroundColor: corPrimaria),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Formulário de Endereço ─────────────────────────────────────────────────
class _FormularioEndereco extends StatefulWidget {
  final Color corPrimaria;
  final Endereco? endereco;
  final void Function(Endereco) onSalvo;

  const _FormularioEndereco({
    required this.corPrimaria,
    this.endereco,
    required this.onSalvo,
  });

  @override
  State<_FormularioEndereco> createState() => _FormularioEnderecoState();
}

class _FormularioEnderecoState extends State<_FormularioEndereco> {
  final _cepCtrl          = TextEditingController();
  final _logradouroCtrl   = TextEditingController();
  final _numeroCtrl       = TextEditingController();
  final _complementoCtrl  = TextEditingController();
  final _bairroCtrl       = TextEditingController();
  final _cidadeCtrl       = TextEditingController();
  final _estadoCtrl       = TextEditingController();
  final _referenciaCtrl   = TextEditingController();

  bool _salvando   = false;
  bool _buscandoCep = false;
  bool _buscandoGps = false;
  String _erro     = '';

  @override
  void initState() {
    super.initState();
    final e = widget.endereco;
    if (e != null) {
      _cepCtrl.text         = e.cep;
      _logradouroCtrl.text  = e.logradouro;
      _numeroCtrl.text      = e.numero;
      _complementoCtrl.text = e.complemento;
      _bairroCtrl.text      = e.bairro;
      _cidadeCtrl.text      = e.cidade;
      _estadoCtrl.text      = e.estado;
      _referenciaCtrl.text  = e.referencia;
    }
  }

  @override
  void dispose() {
    _cepCtrl.dispose(); _logradouroCtrl.dispose(); _numeroCtrl.dispose();
    _complementoCtrl.dispose(); _bairroCtrl.dispose(); _cidadeCtrl.dispose();
    _estadoCtrl.dispose(); _referenciaCtrl.dispose();
    super.dispose();
  }

  Future<void> _buscarCep() async {
    final cep = _cepCtrl.text.replaceAll(RegExp(r'\D'), '');
    if (cep.length != 8) {
      setState(() => _erro = 'CEP inválido. Digite 8 dígitos.');
      return;
    }
    setState(() { _buscandoCep = true; _erro = ''; });
    final data = await ApiService.buscarCep(cep);
    setState(() => _buscandoCep = false);
    if (data == null) {
      setState(() => _erro = 'CEP não encontrado.');
      return;
    }
    setState(() {
      _logradouroCtrl.text = data['logradouro'] ?? '';
      _bairroCtrl.text     = data['bairro'] ?? '';
      _cidadeCtrl.text     = data['localidade'] ?? '';
      _estadoCtrl.text     = data['uf'] ?? '';
    });
  }

  Future<void> _usarLocalizacao() async {
    setState(() { _buscandoGps = true; _erro = ''; });
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _buscandoGps = false;
          _erro = 'Serviço de localização desativado.';
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _buscandoGps = false;
            _erro = 'Permissão de localização negada.';
          });
          return;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _buscandoGps = false;
          _erro = 'Permissão de localização negada permanentemente. Verifique as configurações.';
        });
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);

      final url =
          'https://nominatim.openstreetmap.org/reverse?lat=${pos.latitude}&lon=${pos.longitude}&format=json&accept-language=pt-BR';
      final res = await http.get(Uri.parse(url),
          headers: {'User-Agent': 'AppFarmacias/1.0'});

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final address = data['address'] ?? {};
        final cep = (address['postcode'] ?? '')
            .toString()
            .replaceAll(RegExp(r'\D'), '');
        setState(() {
          _buscandoGps = false;
          if (cep.isNotEmpty) _cepCtrl.text = cep;
          _logradouroCtrl.text = address['road'] ?? '';
          _bairroCtrl.text     = address['suburb'] ?? address['neighbourhood'] ?? '';
          _cidadeCtrl.text     = address['city'] ?? address['town'] ?? address['village'] ?? '';
          _estadoCtrl.text     = _ufParaSigla(address['state'] ?? '');
        });
      } else {
        setState(() { _buscandoGps = false; _erro = 'Não foi possível obter o endereço.'; });
      }
    } catch (e) {
      setState(() { _buscandoGps = false; _erro = 'Erro ao obter localização.'; });
    }
  }

  String _ufParaSigla(String estado) {
    const Map<String, String> mapa = {
      'Acre': 'AC', 'Alagoas': 'AL', 'Amapá': 'AP', 'Amazonas': 'AM',
      'Bahia': 'BA', 'Ceará': 'CE', 'Distrito Federal': 'DF', 'Espírito Santo': 'ES',
      'Goiás': 'GO', 'Maranhão': 'MA', 'Mato Grosso': 'MT', 'Mato Grosso do Sul': 'MS',
      'Minas Gerais': 'MG', 'Pará': 'PA', 'Paraíba': 'PB', 'Paraná': 'PR',
      'Pernambuco': 'PE', 'Piauí': 'PI', 'Rio de Janeiro': 'RJ', 'Rio Grande do Norte': 'RN',
      'Rio Grande do Sul': 'RS', 'Rondônia': 'RO', 'Roraima': 'RR', 'Santa Catarina': 'SC',
      'São Paulo': 'SP', 'Sergipe': 'SE', 'Tocantins': 'TO',
    };
    if (estado.length == 2) return estado.toUpperCase();
    return mapa[estado] ?? estado;
  }

  Future<void> _salvar() async {
    final cep        = _cepCtrl.text.trim();
    final logradouro = _logradouroCtrl.text.trim();
    final numero     = _numeroCtrl.text.trim();
    final bairro     = _bairroCtrl.text.trim();
    final cidade     = _cidadeCtrl.text.trim();
    final estado     = _estadoCtrl.text.trim();

    if (cep.isEmpty || logradouro.isEmpty || numero.isEmpty ||
        bairro.isEmpty || cidade.isEmpty || estado.isEmpty) {
      setState(() => _erro = 'Preencha todos os campos obrigatórios (*).');
      return;
    }

    setState(() { _salvando = true; _erro = ''; });

    final dados = {
      'cep': cep,
      'logradouro': logradouro,
      'numero': numero,
      'complemento': _complementoCtrl.text.trim(),
      'bairro': bairro,
      'cidade': cidade,
      'estado': estado,
      'referencia': _referenciaCtrl.text.trim(),
    };

    Endereco? resultado;
    if (widget.endereco != null) {
      resultado = await ApiService.editarEndereco(widget.endereco!.id, dados);
    } else {
      resultado = await ApiService.criarEndereco(dados);
    }

    if (!mounted) return;
    setState(() => _salvando = false);

    if (resultado != null) {
      widget.onSalvo(resultado);
    } else {
      setState(() => _erro = 'Erro ao salvar endereço. Tente novamente.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final cor = widget.corPrimaria;
    final isEdicao = widget.endereco != null;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isEdicao ? 'Editar Endereço' : 'Endereço',
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Insira seu endereço',
                        style: TextStyle(
                            fontSize: 13, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _buscandoGps ? null : _usarLocalizacao,
                  icon: _buscandoGps
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.my_location, size: 16),
                  label: const Text('Usar localização',
                      style: TextStyle(fontSize: 12)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // CEP
            Row(
              children: [
                Expanded(
                  child: _campo('CEP *', _cepCtrl,
                      tipo: TextInputType.number,
                      formatters: [FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(8)]),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _buscandoCep ? null : _buscarCep,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: cor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    child: _buscandoCep
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.search, size: 20),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _campo('Endereço (Logradouro) *', _logradouroCtrl),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                    flex: 2,
                    child: _campo('Número *', _numeroCtrl,
                        tipo: TextInputType.text)),
                const SizedBox(width: 10),
                Expanded(
                    flex: 3,
                    child: _campo('Complemento', _complementoCtrl)),
              ],
            ),
            const SizedBox(height: 12),
            _campo('Bairro *', _bairroCtrl),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(flex: 3, child: _campo('Cidade *', _cidadeCtrl)),
                const SizedBox(width: 10),
                Expanded(
                  flex: 1,
                  child: _campo('UF *', _estadoCtrl,
                      formatters: [UpperCaseTextFormatter(),
                          LengthLimitingTextInputFormatter(2)]),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _campo('Referência', _referenciaCtrl),
            if (_erro.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: Colors.red[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red[200]!)),
                child: Text(_erro,
                    style: const TextStyle(color: Colors.red, fontSize: 13)),
              ),
            ],
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.grey[700],
                      side: BorderSide(color: Colors.grey[300]!),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Cancelar'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: _salvando ? null : _salvar,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: cor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    child: _salvando
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2))
                        : Text(
                            isEdicao ? 'Salvar alterações' : 'Criar endereço',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 15)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _campo(
    String label,
    TextEditingController ctrl, {
    TextInputType tipo = TextInputType.text,
    List<TextInputFormatter>? formatters,
  }) {
    return TextField(
      controller: ctrl,
      keyboardType: tipo,
      inputFormatters: formatters,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    );
  }
}

class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    return newValue.copyWith(text: newValue.text.toUpperCase());
  }
}
