import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../config/app_config_helpers.dart';
import '../providers/carrinho_provider.dart';
import '../models/carrinho_item.dart';
import '../services/api_service.dart';
import '../providers/app_nav.dart';

class ResumoCompraScreen extends StatefulWidget {
  final String tipoEntrega;
  final String enderecoEntrega;
  final double taxaEntrega;
  final String formaPagamento;
  final double? trocoPara;

  const ResumoCompraScreen({
    super.key,
    required this.tipoEntrega,
    this.enderecoEntrega = '',
    this.taxaEntrega = 0.0,
    this.formaPagamento = '',
    this.trocoPara,
  });

  @override
  State<ResumoCompraScreen> createState() => _ResumoCompraScreenState();
}

class _ResumoCompraScreenState extends State<ResumoCompraScreen> {
  bool _enviando = false;

  String get _formaPagamentoLabel {
    switch (widget.formaPagamento) {
      case 'dinheiro':
        return 'Dinheiro';
      case 'cartao_credito':
        return 'Cartão de Crédito';
      case 'cartao_debito':
        return 'Cartão de Débito';
      case 'pix':
        return 'Pix';
      default:
        return widget.formaPagamento;
    }
  }

  Future<void> _confirmarPedido() async {
    setState(() => _enviando = true);

    final c = CarrinhoController.instance;
    final itens = c.items.value
        .map((i) => {
              'id_produto': i.produto.id,
              'quantidade': i.quantidade,
            })
        .toList();

    final resultado = await ApiService.criarPedido(
      itens: itens,
      tipoEntrega: widget.tipoEntrega,
      endereco: widget.enderecoEntrega,
      observacao: '',
      formaPagamento: widget.formaPagamento,
      trocoPara: widget.trocoPara,
      taxaEntrega: widget.taxaEntrega,
    );

    if (!mounted) return;
    setState(() => _enviando = false);

    if (resultado != null && resultado['id_pedido'] != null) {
      final token = resultado['token']?.toString() ?? '';
      c.limpar();
      _mostrarSucesso(token);
    } else {
      final erro = resultado?['erro'] ?? 'Erro ao realizar pedido.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(erro), backgroundColor: Colors.red[700]),
      );
    }
  }

  void _mostrarSucesso(String token) {
    final corPrimaria =
        Color(int.parse(AppConfig.corPrimaria.replaceAll('#', '0xFF')));
    AppNav.refreshPedidos();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle, color: corPrimaria, size: 64),
            const SizedBox(height: 16),
            const Text(
              'Pedido realizado!',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF222222)),
            ),
            if (token.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Código: #$token',
                style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w600),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              widget.tipoEntrega == 'retirada'
                  ? 'Aguarde a confirmação da farmácia. Retire seu pedido no endereço da loja.'
                  : 'Aguarde a confirmação da farmácia. Seu pedido será entregue no endereço informado.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.grey[600]),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).popUntil((r) => r.isFirst);
              AppNav.goTo(3);
            },
            child: Text('Ver Meus Pedidos',
                style: TextStyle(
                    color: corPrimaria, fontWeight: FontWeight.bold)),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).popUntil((r) => r.isFirst);
            },
            child: const Text('Voltar ao Início',
                style: TextStyle(color: Colors.grey)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final corPrimaria =
        Color(int.parse(AppConfig.corPrimaria.replaceAll('#', '0xFF')));
    final c = CarrinhoController.instance;
    final items = c.items.value;
    final endFarmacia = farmaciaEnderecoCompleto;
    final totalProdutos = c.total;
    final totalFinal = totalProdutos + widget.taxaEntrega;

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
                      icon:
                          const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const Expanded(
                      child: Text(
                        'Resumo do Pedido',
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
                  _secao('Entrega'),
                  _cartaoInfo(
                    icon: widget.tipoEntrega == 'retirada'
                        ? Icons.store_outlined
                        : Icons.home_outlined,
                    texto: widget.tipoEntrega == 'retirada'
                        ? 'Retirada na Loja'
                        : 'Entrega no Endereço',
                    corPrimaria: corPrimaria,
                  ),
                  if (widget.tipoEntrega == 'retirada' &&
                      endFarmacia.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    _cartaoInfo(
                      icon: Icons.location_on_outlined,
                      texto: endFarmacia,
                      corPrimaria: corPrimaria,
                    ),
                  ],
                  if (widget.tipoEntrega == 'entrega' &&
                      widget.enderecoEntrega.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    _cartaoInfo(
                      icon: Icons.location_on_outlined,
                      texto: widget.enderecoEntrega,
                      corPrimaria: corPrimaria,
                    ),
                  ],

                  if (widget.formaPagamento.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _secao('Pagamento'),
                    _cartaoInfo(
                      icon: Icons.payment,
                      texto: _formaPagamentoLabel,
                      corPrimaria: corPrimaria,
                    ),
                    if (widget.trocoPara != null) ...[
                      const SizedBox(height: 4),
                      _cartaoInfo(
                        icon: Icons.attach_money,
                        texto:
                            'Troco para R\$ ${widget.trocoPara!.toStringAsFixed(2).replaceAll('.', ',')}',
                        corPrimaria: corPrimaria,
                      ),
                    ],
                  ],

                  const SizedBox(height: 16),
                  _secao('Itens do Pedido'),
                  ...items.map((item) => _itemCard(item, corPrimaria)),

                  const SizedBox(height: 16),
                  _secao('Resumo de Valores'),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 6,
                            offset: const Offset(0, 2))
                      ],
                    ),
                    child: Column(
                      children: [
                        _linhaValor('Subtotal', c.subtotal),
                        if (c.economia > 0.01)
                          _linhaValor('Você economiza', c.economia,
                              cor: Colors.green[700]!),
                        if (widget.taxaEntrega > 0)
                          _linhaValor(
                              'Taxa de entrega', widget.taxaEntrega),
                        if (widget.taxaEntrega == 0 &&
                            widget.tipoEntrega == 'entrega')
                          _linhaValor('Taxa de entrega', 0,
                              textoEspecial: 'Grátis',
                              cor: Colors.green[700]!),
                        const Divider(height: 20),
                        _linhaValor('Total', totalFinal, bold: true),
                      ],
                    ),
                  ),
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
            onPressed: _enviando ? null : _confirmarPedido,
            style: ElevatedButton.styleFrom(
              backgroundColor: corPrimaria,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: _enviando
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2.5),
                  )
                : const Text(
                    'Confirmar Pedido',
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _secao(String titulo) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(titulo,
            style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF444444))),
      );

  Widget _cartaoInfo(
      {required IconData icon,
      required String texto,
      required Color corPrimaria}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 4,
              offset: const Offset(0, 1))
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: corPrimaria, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(texto,
                style: const TextStyle(
                    fontSize: 13, color: Color(0xFF333333))),
          ),
        ],
      ),
    );
  }

  Widget _itemCard(CarrinhoItem item, Color corPrimaria) {
    final p = item.produto;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 4,
              offset: const Offset(0, 1))
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.nome,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(
                    'Qtd: ${item.quantidade}  ×  R\$ ${p.precoAtual.toStringAsFixed(2).replaceAll('.', ',')}',
                    style: TextStyle(
                        fontSize: 12, color: Colors.grey[600])),
              ],
            ),
          ),
          Text(
            'R\$ ${(p.precoAtual * item.quantidade).toStringAsFixed(2).replaceAll('.', ',')}',
            style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: corPrimaria),
          ),
        ],
      ),
    );
  }

  Widget _linhaValor(String label, double valor,
      {bool bold = false, Color? cor, String? textoEspecial}) {
    final style = TextStyle(
      fontSize: bold ? 16 : 14,
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
      color: cor ?? (bold ? const Color(0xFF222222) : Colors.grey[700]),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          textoEspecial != null
              ? Text(textoEspecial, style: style)
              : Text(
                  'R\$ ${valor.toStringAsFixed(2).replaceAll('.', ',')}',
                  style: style),
        ],
      ),
    );
  }
}
