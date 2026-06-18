import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';
import '../models/produto.dart';
import '../models/categoria.dart';
import '../models/banner_item.dart';
import '../models/subcategoria.dart';
import '../models/endereco.dart';
import '../models/pedido.dart';

class ApiService {
  static final String _base = AppConfig.apiBaseUrl;
  static final String _farmaciaId = AppConfig.farmaciaId.toString();

  static Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'farmacia-id': _farmaciaId,
      };

  static Future<Map<String, String>> _headersAuth() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token_cliente') ?? '';
    return {
      'Content-Type': 'application/json',
      'farmacia-id': _farmaciaId,
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  // ── Farmácia ────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>?> getFarmacia() async {
    try {
      final res =
          await http.get(Uri.parse('$_base/farmacia'), headers: _headers);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        AppConfig.enderecoFarmacia = data['endereco']?.toString() ?? '';
        AppConfig.numeroFarmacia = data['numero']?.toString() ?? '';
        AppConfig.bairroFarmacia = data['bairro']?.toString() ?? '';
        AppConfig.cidadeFarmacia = data['cidade']?.toString() ?? '';
        AppConfig.estadoFarmacia = data['estado']?.toString() ?? '';
        AppConfig.cepFarmacia = data['cep']?.toString() ?? '';
        AppConfig.telefoneWhatsapp =
            data['telefone_whatsapp']?.toString() ?? '';
        AppConfig.valorMinimoPedido =
            double.tryParse(data['valor_minimo_pedido']?.toString() ?? '0') ??
                0.0;
        AppConfig.raioEntregaKm =
            int.tryParse(data['raio_entrega_km']?.toString() ?? '0') ?? 0;
        final corApi = data['cor_principal']?.toString() ?? '';
        if (corApi.isNotEmpty) AppConfig.corPrimaria = corApi;
        return data;
      }
    } catch (_) {}
    return null;
  }

  // ── Categorias ──────────────────────────────────────────────────────────
  static Future<List<Categoria>> getCategorias() async {
    try {
      final res =
          await http.get(Uri.parse('$_base/categorias'), headers: _headers);
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((e) => Categoria.fromJson(e)).toList();
      }
    } catch (_) {}
    return [];
  }

  // ── Subcategorias ───────────────────────────────────────────────────────
  static Future<List<Subcategoria>> getSubcategorias() async {
    try {
      final res = await http
          .get(Uri.parse('$_base/subcategorias'), headers: _headers);
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((e) => Subcategoria.fromJson(e)).toList();
      }
    } catch (_) {}
    return [];
  }

  static Future<List<Subcategoria>> getSubcategoriasPorCategoria(
      int categoriaId) async {
    try {
      final uri = Uri.parse('$_base/subcategorias')
          .replace(queryParameters: {'categoria_id': categoriaId.toString()});
      final res = await http.get(uri, headers: _headers);
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((e) => Subcategoria.fromJson(e)).toList();
      }
    } catch (_) {}
    return [];
  }

  // ── Banners ─────────────────────────────────────────────────────────────
  static Future<List<BannerItem>> getBanners() async {
    try {
      final res =
          await http.get(Uri.parse('$_base/banners'), headers: _headers);
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((e) => BannerItem.fromJson(e)).toList();
      }
    } catch (_) {}
    return [];
  }

  // ── Produtos ─────────────────────────────────────────────────────────────
  static Future<List<Produto>> getProdutos({
    String? busca,
    int? categoria,
    int? subcategoria,
    bool destaques = false,
    bool ofertas = false,
    String? codigoBarras,
  }) async {
    try {
      final params = <String, String>{};
      if (busca != null && busca.isNotEmpty) params['busca'] = busca;
      if (categoria != null) params['categoria'] = categoria.toString();
      if (subcategoria != null)
        params['subcategoria'] = subcategoria.toString();
      if (destaques) params['destaques'] = '1';
      if (ofertas) params['ofertas'] = '1';
      if (codigoBarras != null && codigoBarras.isNotEmpty)
        params['codigo_barras'] = codigoBarras;
      final uri =
          Uri.parse('$_base/produtos').replace(queryParameters: params);
      final res = await http.get(uri, headers: _headers);
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((e) => Produto.fromJson(e)).toList();
      }
    } catch (_) {}
    return [];
  }

  // ── Auth ─────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>?> login(
      String email, String senha) async {
    try {
      final res = await http.post(
        Uri.parse('$_base/clientes/login'),
        headers: _headers,
        body: jsonEncode({'email': email, 'senha': senha}),
      );
      if (res.statusCode == 200) return jsonDecode(res.body);
    } catch (_) {}
    return null;
  }

  static Future<Map<String, dynamic>?> cadastrar({
    required String nome,
    required String email,
    required String senha,
    String? telefone,
  }) async {
    try {
      final res = await http.post(
        Uri.parse('$_base/clientes'),
        headers: _headers,
        body: jsonEncode({
          'nome': nome,
          'email': email,
          'senha': senha,
          if (telefone != null) 'telefone': telefone
        }),
      );
      if (res.statusCode == 200 || res.statusCode == 201)
        return jsonDecode(res.body);
    } catch (_) {}
    return null;
  }

  static Future<void> salvarSessao(
      String token, Map<String, dynamic> cliente) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token_cliente', token);
    await prefs.setString('nome_cliente', cliente['nome'] ?? '');
    await prefs.setString('email_cliente', cliente['email'] ?? '');
    await prefs.setInt(
        'id_cliente', int.tryParse(cliente['id'].toString()) ?? 0);
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token_cliente');
    await prefs.remove('nome_cliente');
    await prefs.remove('email_cliente');
    await prefs.remove('id_cliente');
  }

  static Future<bool> estaLogado() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getString('token_cliente') ?? '').isNotEmpty;
  }

  static Future<String?> getNomeCliente() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('nome_cliente');
  }

  static Future<String?> getEmailCliente() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('email_cliente');
  }

  // ── Alterar Senha ────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> alterarSenha(
      String senhaAtual, String novaSenha) async {
    try {
      final res = await http.put(
        Uri.parse('$_base/alterar-senha'),
        headers: await _headersAuth(),
        body: jsonEncode(
            {'senha_atual': senhaAtual, 'nova_senha': novaSenha}),
      );
      final body = jsonDecode(res.body);
      if (res.statusCode == 200) return {'sucesso': true};
      return {'erro': body['erro'] ?? 'Erro desconhecido.'};
    } catch (_) {}
    return {'erro': 'Erro de conexão.'};
  }

  // ── Favoritos ────────────────────────────────────────────────────────────
  static Future<List<Produto>> getFavoritos() async {
    try {
      final res = await http.get(Uri.parse('$_base/favoritos'),
          headers: await _headersAuth());
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((e) => Produto.fromJson(e)).toList();
      }
    } catch (_) {}
    return [];
  }

  static Future<void> adicionarFavorito(int produtoId) async {
    try {
      await http.post(Uri.parse('$_base/favoritos/$produtoId'),
          headers: await _headersAuth());
    } catch (_) {}
  }

  static Future<void> removerFavorito(int produtoId) async {
    try {
      await http.delete(Uri.parse('$_base/favoritos/$produtoId'),
          headers: await _headersAuth());
    } catch (_) {}
  }

  // ── Endereços ────────────────────────────────────────────────────────────
  static Future<List<Endereco>> getEnderecos() async {
    try {
      final res = await http.get(Uri.parse('$_base/enderecos'),
          headers: await _headersAuth());
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((e) => Endereco.fromJson(e)).toList();
      }
    } catch (_) {}
    return [];
  }

  static Future<Endereco?> criarEndereco(Map<String, dynamic> dados) async {
    try {
      final res = await http.post(
        Uri.parse('$_base/enderecos'),
        headers: await _headersAuth(),
        body: jsonEncode(dados),
      );
      if (res.statusCode == 201) return Endereco.fromJson(jsonDecode(res.body));
    } catch (_) {}
    return null;
  }

  static Future<Endereco?> editarEndereco(
      int id, Map<String, dynamic> dados) async {
    try {
      final res = await http.put(
        Uri.parse('$_base/enderecos/$id'),
        headers: await _headersAuth(),
        body: jsonEncode(dados),
      );
      if (res.statusCode == 200) return Endereco.fromJson(jsonDecode(res.body));
    } catch (_) {}
    return null;
  }

  static Future<bool> excluirEndereco(int id) async {
    try {
      final res = await http.delete(Uri.parse('$_base/enderecos/$id'),
          headers: await _headersAuth());
      return res.statusCode == 200;
    } catch (_) {}
    return false;
  }

  static Future<bool> definirEnderecoPadrao(int id) async {
    try {
      final res = await http.put(Uri.parse('$_base/enderecos/$id/padrao'),
          headers: await _headersAuth());
      return res.statusCode == 200;
    } catch (_) {}
    return false;
  }

  static Future<Endereco?> getEnderecoPadrao() async {
    final lista = await getEnderecos();
    if (lista.isEmpty) return null;
    try {
      return lista.firstWhere((e) => e.padrao);
    } catch (_) {
      return lista.first;
    }
  }

  // ── CEP Lookup (ViaCEP) ──────────────────────────────────────────────────
  static Future<Map<String, dynamic>?> buscarCep(String cep) async {
    try {
      final limpo = cep.replaceAll(RegExp(r'\D'), '');
      if (limpo.length != 8) return null;
      final res = await http.get(
          Uri.parse('https://viacep.com.br/ws/$limpo/json/'));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['erro'] == true) return null;
        return data;
      }
    } catch (_) {}
    return null;
  }

  // ── Pedidos ───────────────────────────────────────────────────────────────
  static Future<List<Pedido>> getPedidos() async {
    try {
      final res = await http.get(Uri.parse('$_base/pedidos'),
          headers: await _headersAuth());
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data
            .map((e) => Pedido.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  static Future<Pedido?> getPedidoDetalhe(int id) async {
    try {
      final res = await http.get(Uri.parse('$_base/pedidos/$id'),
          headers: await _headersAuth());
      if (res.statusCode == 200) {
        return Pedido.fromJson(jsonDecode(res.body));
      }
    } catch (_) {}
    return null;
  }

  static Future<Map<String, dynamic>?> criarPedido({
    required List<Map<String, dynamic>> itens,
    required String tipoEntrega,
    String endereco = '',
    String observacao = '',
    String formaPagamento = '',
    double? trocoPara,
    double taxaEntrega = 0.0,
  }) async {
    try {
      final body = {
        'itens': itens,
        'tipo_entrega': tipoEntrega,
        'endereco': endereco,
        'observacao': observacao,
        'taxa_entrega': taxaEntrega,
        if (formaPagamento.isNotEmpty) 'forma_pagamento': formaPagamento,
        if (trocoPara != null) 'troco_para': trocoPara,
      };
      final res = await http.post(
        Uri.parse('$_base/pedidos'),
        headers: await _headersAuth(),
        body: jsonEncode(body),
      );
      if (res.statusCode == 201) return jsonDecode(res.body);
      return jsonDecode(res.body);
    } catch (_) {}
    return null;
  }

  // ── Taxas de Entrega ─────────────────────────────────────────────────────
  static Future<Map<String, dynamic>?> getTaxasEntrega() async {
    try {
      final res = await http.get(
          Uri.parse('$_base/taxas-entrega'), headers: _headers);
      if (res.statusCode == 200) return jsonDecode(res.body);
    } catch (_) {}
    return null;
  }

  static Future<Map<String, dynamic>?> calcularTaxaEntrega(
      double lat, double lon) async {
    try {
      final res = await http.post(
        Uri.parse('$_base/taxas-entrega'),
        headers: _headers,
        body: jsonEncode({'lat': lat, 'lon': lon}),
      );
      if (res.statusCode == 200) return jsonDecode(res.body);
      return jsonDecode(res.body);
    } catch (_) {}
    return null;
  }

  // ── Geocodificar endereço via Nominatim (no lado Flutter) ────────────────
  static Future<Map<String, double>?> geocodificarEndereco(
      String endereco) async {
    try {
      final q = Uri.encodeComponent(endereco);
      final url =
          'https://nominatim.openstreetmap.org/search?q=$q&format=json&limit=1';
      final res = await http.get(Uri.parse(url),
          headers: {'User-Agent': 'AppFarmacias/1.0'});
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        if (data.isNotEmpty) {
          return {
            'lat': double.parse(data[0]['lat'].toString()),
            'lon': double.parse(data[0]['lon'].toString()),
          };
        }
      }
    } catch (_) {}
    return null;
  }
}
