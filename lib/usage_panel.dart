import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class UsagePanel extends StatefulWidget {
  const UsagePanel({super.key});
  @override
  State<UsagePanel> createState() => _UsagePanelState();
}

class _UsagePanelState extends State<UsagePanel> with WidgetsBindingObserver {
  static const channel = MethodChannel('focus_move/usage');
  bool? access;
  bool loading = true;
  String? error;
  List<dynamic> rows = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) refresh();
  }

  Future<void> refresh() async {
    try {
      final allowed = await channel.invokeMethod<bool>('hasAccess') ?? false;
      final data = allowed
          ? await channel.invokeListMethod<dynamic>('todayUsage') ?? []
          : <dynamic>[];
      if (!mounted) return;
      setState(() { access = allowed; rows = data; loading = false; error = null; });
    } on PlatformException catch (e) {
      if (mounted) setState(() { loading = false; error = e.message ?? 'No se pudo leer el uso.'; });
    } on MissingPluginException {
      if (mounted) setState(() { loading = false; error = 'Disponible en Android.'; });
    }
  }

  Future<void> openSettings() async {
    try {
      await channel.invokeMethod<void>('openSettings');
    } on PlatformException {
      if (mounted) setState(() => error = 'No se pudieron abrir los ajustes.');
    } on MissingPluginException {
      if (mounted) setState(() => error = 'Disponible en Android.');
    }
  }

  String duration(int ms) {
    final minutes = ms ~/ 60000;
    return '${minutes ~/ 60} h ${minutes % 60} min';
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (error != null) return Center(child: Column(mainAxisSize: MainAxisSize.min,
      children: [Text(error!), TextButton(onPressed: refresh, child: const Text('Reintentar'))]));
    if (access != true) return Center(child: Padding(padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('Para mostrar el uso de aplicaciones, activa el acceso de uso en los ajustes de Android.', textAlign: TextAlign.center),
        const SizedBox(height: 16),
        FilledButton(onPressed: openSettings, child: const Text('Abrir ajustes')),
        TextButton(onPressed: refresh, child: const Text('Comprobar permiso')),
      ])));
    final total = rows.fold<int>(0, (sum, row) => sum + ((row['milliseconds'] as num?)?.toInt() ?? 0));
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text('Uso de hoy', style: Theme.of(context).textTheme.headlineSmall),
      Text(duration(total), style: Theme.of(context).textTheme.headlineMedium),
      const Text('Datos aproximados de Android. Pueden incluir intervalos anteriores a medianoche.'),
      TextButton(onPressed: refresh, child: const Text('Actualizar')),
      if (rows.isEmpty) const Text('No hay datos de uso disponibles.'),
      for (final row in rows)
        ListTile(title: Text(row['label']?.toString() ?? ''),
          subtitle: Text(row['package']?.toString() ?? ''),
          trailing: Text(duration((row['milliseconds'] as num?)?.toInt() ?? 0))),
    ]);
  }
}
