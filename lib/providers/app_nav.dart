class AppNav {
  static void Function(int)? _switchTab;
  static void Function()? _pedidosRefresh;

  static void register(void Function(int) fn) => _switchTab = fn;
  static void registerPedidosRefresh(void Function() fn) =>
      _pedidosRefresh = fn;

  static void goTo(int index) => _switchTab?.call(index);
  static void goHome() => _switchTab?.call(0);
  static void refreshPedidos() => _pedidosRefresh?.call();
}
