import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/produto.dart';
import '../models/carrinho_item.dart';

class CarrinhoController {
  CarrinhoController._() {
    _carregarLocalmente();
  }
  static final CarrinhoController instance = CarrinhoController._();

  final ValueNotifier<List<CarrinhoItem>> items = ValueNotifier([]);

  int get totalTipos => items.value.length;
  int get totalItens =>
      items.value.fold(0, (sum, e) => sum + e.quantidade);
  double get subtotal =>
      items.value.fold(0.0, (sum, e) => sum + e.produto.preco * e.quantidade);
  double get total =>
      items.value.fold(0.0, (sum, e) => sum + e.produto.precoAtual * e.quantidade);
  double get economia => subtotal - total;

  void adicionar(Produto produto, {int quantidade = 1}) {
    final lista = List<CarrinhoItem>.from(items.value);
    final idx = lista.indexWhere((e) => e.produto.id == produto.id);
    if (idx >= 0) {
      lista[idx] = lista[idx].copyWith(
          quantidade: lista[idx].quantidade + quantidade);
    } else {
      lista.add(CarrinhoItem(produto: produto, quantidade: quantidade));
    }
    items.value = lista;
    _salvar();
  }

  void aumentar(int produtoId) {
    final lista = List<CarrinhoItem>.from(items.value);
    final idx = lista.indexWhere((e) => e.produto.id == produtoId);
    if (idx >= 0) {
      lista[idx] = lista[idx].copyWith(quantidade: lista[idx].quantidade + 1);
      items.value = lista;
      _salvar();
    }
  }

  void diminuir(int produtoId) {
    final lista = List<CarrinhoItem>.from(items.value);
    final idx = lista.indexWhere((e) => e.produto.id == produtoId);
    if (idx >= 0) {
      if (lista[idx].quantidade > 1) {
        lista[idx] =
            lista[idx].copyWith(quantidade: lista[idx].quantidade - 1);
      } else {
        lista.removeAt(idx);
      }
      items.value = lista;
      _salvar();
    }
  }

  void remover(int produtoId) {
    items.value =
        items.value.where((e) => e.produto.id != produtoId).toList();
    _salvar();
  }

  void limpar() {
    items.value = [];
    _salvar();
  }

  static const _chave = 'carrinho_v1';

  Future<void> _salvar() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(items.value
          .map((item) => {
                'p': {
                  'id': item.produto.id,
                  'nome': item.produto.nome,
                  'descricao': item.produto.descricao,
                  'preco': item.produto.preco,
                  'preco_promocional': item.produto.precoPromocional,
                  'estoque': item.produto.estoque,
                  'imagem': item.produto.imagem,
                  'codigo_barras': item.produto.codigoBarras,
                  'id_categoria': item.produto.idCategoria,
                  'categoria_nome': item.produto.categoriaNome,
                },
                'q': item.quantidade,
              })
          .toList());
      await prefs.setString(_chave, encoded);
    } catch (_) {}
  }

  Future<void> _carregarLocalmente() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_chave);
      if (raw == null || raw.isEmpty) return;
      final List decoded = jsonDecode(raw);
      items.value = decoded
          .map((e) => CarrinhoItem(
                produto: Produto.fromJson(e['p'] as Map<String, dynamic>),
                quantidade: (e['q'] as num).toInt(),
              ))
          .toList();
    } catch (_) {}
  }
}
