import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../config/app_config.dart';
import '../models/endereco.dart';
import 'resumo_compra_screen.dart';

class PagamentoScreen extends StatefulWidget {
  final Endereco endereco;
  final String enderecoFormatado;
  final double taxaEntrega;
  final double distanciaKm;

  const PagamentoScreen({
    super.key,
    required this.endereco,
    required this.enderecoFormatado,
    required this.taxaEntrega,
    required this.distanciaKm,
  });

  @override
  State<PagamentoScreen> createState() => _PagamentoScreenState();
}

class _PagamentoScreenState extends State<PagamentoScreen> {
  String? _formaSelecionada;
  bool _precisaTroco = false;
  final _trocoCtrl = TextEditingController();
  String _trocoErro = '';

  @override
  void dispose() {
    _trocoCtrl.dispose();
    super.dispose();
  }

  String _labelForma(String forma) {
    switch (forma) {
      case 'dinheiro':
        return 'Dinheiro';
      case 'cartao_credito':
        return 'Cartão de Crédito';
      case 'cartao_debito':
        return 'Cartão de Débito';
      case 'pix':
        return 'Pix';
      default:
        return forma;
    }
  }

  IconData _iconForma(String forma) {
    switch (forma) {
      case 'dinheiro':
        return Icons.attach_money;
      case 'cartao_credito':
        return Icons.credit_card;
      case 'cartao_debito':
        return Icons.credit_card_outlined;
      case 'pix':
        return Icons.pix;
      default:
        return Icons.payment;
    }
  }

  void _continuar() {
    if (_formaSelecionada == null) return;

    double? trocoPara;
    if (_formaSelecionada == 'dinheiro' && _precisaTroco) {
      final val = double.tryParse(
          _trocoCtrl.text.replaceAll(',', '.').replaceAll(RegExp(r'[^\d.]'), ''));
      if (val == null || val <= 0) {
        setState(() => _trocoErro = 'Informe um valor válido para o troco.');
        return;
      }
      trocoPara = val;
    }

    final enderecoStr =
        '${widget.endereco.logradouro}, ${widget.endereco.numero}'
        '${widget.endereco.complemento.isNotEmpty ? ", ${widget.endereco.complemento}" : ""}'
        ', ${widget.endereco.bairro}, ${widget.endereco.cidade}/${widget.endereco.estado}'
        ', CEP ${widget.endereco.cep}';

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResumoCompraScreen(
          tipoEntrega: 'entrega',
          enderecoEntrega: enderecoStr,
          taxaEntrega: widget.taxaEntrega,
          formaPagamento: _formaSelecionada!,
          trocoPara: trocoPara,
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
                        'Forma de Pagamento',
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
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Info do endereço e taxa
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: corPrimaria.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: corPrimaria.withOpacity(0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.location_on_outlined,
                                color: corPrimaria, size: 16),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '${widget.endereco.logradouro}, ${widget.endereco.numero} — ${widget.endereco.bairro}',
                                style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF333333)),
                              ),
                            ),
                          ],
                        ),
                        if (widget.distanciaKm > 0) ...[
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.straighten,
                                  color: Colors.grey[500], size: 14),
                              const SizedBox(width: 6),
                              Text(
                                '${widget.distanciaKm.toStringAsFixed(1)} km de distância',
                                style: TextStyle(
                                    fontSize: 12, color: Colors.grey[600]),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.delivery_dining,
                                color: Colors.grey[500], size: 14),
                            const SizedBox(width: 6),
                            Text(
                              widget.taxaEntrega == 0
                                  ? 'Frete grátis'
                                  : 'Taxa de entrega: R\$ ${widget.taxaEntrega.toStringAsFixed(2).replaceAll('.', ',')}',
                              style: TextStyle(
                                fontSize: 12,
                                color: widget.taxaEntrega == 0
                                    ? Colors.green[700]
                                    : Colors.grey[600],
                                fontWeight: widget.taxaEntrega == 0
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  const Text(
                    'Pagamento na Entrega',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF333333)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Escolha como irá pagar ao receber o pedido:',
                    style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 14),

                  _opcaoPagamento('dinheiro', corPrimaria),
                  _opcaoPagamento('cartao_credito', corPrimaria),
                  _opcaoPagamento('cartao_debito', corPrimaria),
                  _opcaoPagamento('pix', corPrimaria),

                  // Troco (só para dinheiro)
                  if (_formaSelecionada == 'dinheiro') ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.grey[200]!),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Text('Precisa de troco?',
                                  style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF333333))),
                              const Spacer(),
                              Switch(
                                value: _precisaTroco,
                                activeColor: corPrimaria,
                                onChanged: (v) => setState(
                                    () => _precisaTroco = v),
                              ),
                            ],
                          ),
                          if (_precisaTroco) ...[
                            const SizedBox(height: 10),
                            TextField(
                              controller: _trocoCtrl,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                    RegExp(r'[\d,.]')),
                              ],
                              decoration: InputDecoration(
                                labelText: 'Troco para R\$',
                                prefixText: 'R\$ ',
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8)),
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 12),
                                errorText: _trocoErro.isNotEmpty ? _trocoErro : null,
                                filled: true,
                                fillColor: Colors.white,
                              ),
                              onChanged: (_) =>
                                  setState(() => _trocoErro = ''),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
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
            onPressed: _formaSelecionada == null ? null : _continuar,
            style: ElevatedButton.styleFrom(
              backgroundColor: corPrimaria,
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.grey[300],
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Continuar',
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ),
      ),
    );
  }

  Widget _opcaoPagamento(String forma, Color corPrimaria) {
    final sel = _formaSelecionada == forma;
    return GestureDetector(
      onTap: () => setState(() {
        _formaSelecionada = forma;
        _trocoErro = '';
        if (forma != 'dinheiro') _precisaTroco = false;
      }),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: sel ? corPrimaria : Colors.grey[200]!,
            width: sel ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: sel
                    ? corPrimaria.withOpacity(0.1)
                    : Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(_iconForma(forma),
                  color: sel ? corPrimaria : Colors.grey[500], size: 22),
            ),
            const SizedBox(width: 12),
            Text(
              _labelForma(forma),
              style: TextStyle(
                fontSize: 15,
                fontWeight: sel ? FontWeight.bold : FontWeight.w500,
                color: sel ? corPrimaria : const Color(0xFF333333),
              ),
            ),
            const Spacer(),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                    color: sel ? corPrimaria : Colors.grey[400]!, width: 2),
                color: sel ? corPrimaria : Colors.transparent,
              ),
              child: sel
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
