import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../models/pedido.dart';
import '../providers/carrinho_provider.dart';
import '../providers/app_nav.dart';
import '../services/api_service.dart';
import '../utils/dialog_utils.dart';
import '../widgets/cart_icon_badge.dart';
import 'carrinho_screen.dart';

class PedidosScreen extends StatefulWidget {
  const PedidosScreen({super.key});

  @override
  State<PedidosScreen> createState() => _PedidosScreenState();
}

class _PedidosScreenState extends State<PedidosScreen> {
  bool _verificado = false;
  bool _logado = false;
  bool _carregando = false;
  List<Pedido> _pedidos = [];

  @override
  void initState() {
    super.initState();
    AppNav.registerPedidosRefresh(_carregarPedidos);
    _verificar();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _verificar();
  }

  Future<void> _verificar() async {
    final logado = await ApiService.estaLogado();
    if (mounted) {
      setState(() {
        _verificado = true;
        _logado = logado;
      });
      if (logado) _carregarPedidos();
    }
  }

  Future<void> _carregarPedidos() async {
    if (!mounted) return;
    final logado = await ApiService.estaLogado();
    if (!logado) {
      setState(() {
        _logado = false;
        _verificado = true;
      });
      return;
    }
    setState(() => _carregando = true);
    final lista = await ApiService.getPedidos();
    if (mounted) {
      setState(() {
        _logado = true;
        _pedidos = lista;
        _carregando = false;
      });
    }
  }

  void _abrirCarrinho() {
    if (CarrinhoController.instance.totalTipos == 0) {
      DialogUtils.mostrarCarrinhoVazio(context);
    } else {
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => const CarrinhoScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final corPrimaria =
        Color(int.parse(AppConfig.corPrimaria.replaceAll('#', '0xFF')));

    return Column(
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
                    onPressed: () => AppNav.goHome(),
                  ),
                  const Expanded(
                    child: Text(
                      'Meus Pedidos',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  CartIconBadge(onTap: _abrirCarrinho),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: !_verificado
              ? const Center(child: CircularProgressIndicator())
              : !_logado
                  ? _telaLoginRequerido(corPrimaria)
                  : _telaPedidos(corPrimaria),
        ),
      ],
    );
  }

  Widget _telaLoginRequerido(Color corPrimaria) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: corPrimaria.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.lock_outline,
                  size: 42, color: corPrimaria.withOpacity(0.6)),
            ),
            const SizedBox(height: 24),
            const Text(
              'Acesso restrito',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF222222)),
            ),
            const SizedBox(height: 12),
            Text(
              'Você precisa estar logado para visualizar seus pedidos.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 14, color: Colors.grey[600], height: 1.5),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => AppNav.goTo(4),
                icon: const Icon(Icons.login, size: 18),
                label: const Text('Fazer login',
                    style: TextStyle(
                        fontSize: 15, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: corPrimaria,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _telaPedidos(Color corPrimaria) {
    if (_carregando) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_pedidos.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long_outlined,
                size: 64, color: corPrimaria.withOpacity(0.35)),
            const SizedBox(height: 16),
            const Text('Nenhum pedido ainda',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF333333))),
            const SizedBox(height: 8),
            Text('Seus pedidos aparecerão aqui.',
                style: TextStyle(fontSize: 13, color: Colors.grey[600])),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _carregarPedidos,
      color: corPrimaria,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _pedidos.length,
        itemBuilder: (context, i) =>
            _cardPedido(context, _pedidos[i], corPrimaria),
      ),
    );
  }

  Widget _cardPedido(
      BuildContext context, Pedido pedido, Color corPrimaria) {
    final statusColor = _corStatus(pedido.status);
    return GestureDetector(
      onTap: () => _abrirDetalhe(context, pedido, corPrimaria),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 8,
                offset: const Offset(0, 2))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  pedido.token.isNotEmpty
                      ? '#${pedido.token}'
                      : '#${pedido.id}',
                  style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF222222)),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    pedido.statusLabel,
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: statusColor),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  pedido.tipoEntrega == 'retirada'
                      ? Icons.store_outlined
                      : Icons.home_outlined,
                  size: 14,
                  color: Colors.grey[500],
                ),
                const SizedBox(width: 4),
                Text(
                  pedido.tipoEntrega == 'retirada'
                      ? 'Retirada na Loja'
                      : 'Entrega no Endereço',
                  style:
                      TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                const Spacer(),
                Text(
                  '${pedido.createdAt.day.toString().padLeft(2, '0')}/${pedido.createdAt.month.toString().padLeft(2, '0')}/${pedido.createdAt.year}',
                  style:
                      TextStyle(fontSize: 12, color: Colors.grey[500]),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total',
                  style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                ),
                Text(
                  'R\$ ${pedido.total.toStringAsFixed(2).replaceAll('.', ',')}',
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: corPrimaria),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  'Toque para ver detalhes',
                  style:
                      TextStyle(fontSize: 11, color: Colors.grey[400]),
                ),
                const SizedBox(width: 4),
                Icon(Icons.arrow_forward_ios,
                    size: 10, color: Colors.grey[400]),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _abrirDetalhe(
      BuildContext context, Pedido pedido, Color corPrimaria) async {
    final completo = await ApiService.getPedidoDetalhe(pedido.id);
    if (!context.mounted) return;
    final p = completo ?? pedido;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.75,
        maxChildSize: 0.95,
        minChildSize: 0.4,
        builder: (_, ctrl) => _detalheSheet(p, corPrimaria, ctrl),
      ),
    );
  }

  Widget _detalheSheet(
      Pedido p, Color corPrimaria, ScrollController ctrl) {
    final statusColor = _corStatus(p.status);
    return Padding(
      padding: const EdgeInsets.all(20),
      child: ListView(
        controller: ctrl,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2)),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                p.token.isNotEmpty ? '#${p.token}' : '#${p.id}',
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  p.statusLabel,
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: statusColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _linhaDetalhe('Tipo de Entrega',
              p.tipoEntrega == 'retirada' ? 'Retirada na Loja' : 'Entrega no Endereço'),
          if (p.tipoEntrega == 'entrega' && p.endereco.isNotEmpty)
            _linhaDetalhe('Endereço', p.endereco),
          _linhaDetalhe(
            'Data',
            '${p.createdAt.day.toString().padLeft(2, '0')}/${p.createdAt.month.toString().padLeft(2, '0')}/${p.createdAt.year} ${p.createdAt.hour.toString().padLeft(2, '0')}:${p.createdAt.minute.toString().padLeft(2, '0')}',
          ),
          if (p.formaPagamento != null && p.formaPagamento!.isNotEmpty)
            _linhaDetalhe('Forma de Pagamento', p.formaPagamentoLabel),
          if (p.trocoPara != null)
            _linhaDetalhe('Troco para',
                'R\$ ${p.trocoPara!.toStringAsFixed(2).replaceAll('.', ',')}'),
          if (p.taxaEntrega > 0)
            _linhaDetalhe('Taxa de Entrega',
                'R\$ ${p.taxaEntrega.toStringAsFixed(2).replaceAll('.', ',')}'),
          if (p.observacao != null && p.observacao!.isNotEmpty)
            _linhaDetalhe('Observação', p.observacao!),
          const Divider(height: 24),
          if (p.itens.isNotEmpty) ...[
            const Text('Itens do Pedido',
                style:
                    TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            ...p.itens.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.nome,
                                style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600)),
                            Text('Qtd: ${item.quantidade}',
                                style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600])),
                          ],
                        ),
                      ),
                      Text(
                        'R\$ ${(item.precoUnit * item.quantidade).toStringAsFixed(2).replaceAll('.', ',')}',
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: corPrimaria),
                      ),
                    ],
                  ),
                )),
            const Divider(height: 20),
          ],
          if (p.taxaEntrega > 0) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Subtotal produtos',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600])),
                Text(
                  'R\$ ${(p.total - p.taxaEntrega).toStringAsFixed(2).replaceAll('.', ',')}',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Taxa de entrega',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600])),
                Text(
                  'R\$ ${p.taxaEntrega.toStringAsFixed(2).replaceAll('.', ',')}',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
              ],
            ),
            const SizedBox(height: 4),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total',
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),
              Text(
                'R\$ ${p.total.toStringAsFixed(2).replaceAll('.', ',')}',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: corPrimaria),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _linhaDetalhe(String label, String valor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text(label,
                style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500)),
          ),
          Expanded(
            child: Text(valor,
                style: const TextStyle(
                    fontSize: 13, color: Color(0xFF222222))),
          ),
        ],
      ),
    );
  }

  Color _corStatus(String status) {
    switch (status) {
      case 'pendente':
        return const Color(0xFFD97706);
      case 'confirmado':
        return const Color(0xFF2563EB);
      case 'em_preparo':
        return const Color(0xFF7C3AED);
      case 'saiu_entrega':
        return const Color(0xFF0891B2);
      case 'entregue':
        return const Color(0xFF16A34A);
      case 'cancelado':
        return const Color(0xFFDC2626);
      default:
        return Colors.grey;
    }
  }
}
