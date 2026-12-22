import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'usage_panel.dart';

void main() => runApp(const FocusMoveApp());

const focusChannel = MethodChannel('focus_move/usage');

class FocusMoveApp extends StatelessWidget {
  const FocusMoveApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'FocusMove',
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal), useMaterial3: true),
    home: const HomeScreen(),
  );
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selected = 0;
  List<dynamic> routines = [];
  Map<String, dynamic> limits = {};
  List<dynamic> apps = [];
  String? error;

  @override
  void initState() { super.initState(); load(); }

  Future<void> load() async {
    try {
      final data = await focusChannel.invokeMapMethod<String, dynamic>('load');
      final allowed = await focusChannel.invokeMethod<bool>('hasAccess') ?? false;
      final usage = allowed ? await focusChannel.invokeListMethod<dynamic>('todayUsage') ?? [] : <dynamic>[];
      if (!mounted) return;
      setState(() {
        routines = data?['routines'] as List<dynamic>? ?? [];
        limits = Map<String, dynamic>.from(data?['limits'] as Map? ?? {});
        apps = usage;
        error = null;
      });
    } on PlatformException catch (e) {
      if (mounted) setState(() => error = e.message ?? 'Error al cargar datos');
    } on MissingPluginException {
      if (mounted) setState(() => error = 'Funciones disponibles en Android.');
    }
  }

  Future<void> addRoutine() async {
    String name = '';
    TimeOfDay time = const TimeOfDay(hour: 9, minute: 0);
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (ctx) => StatefulBuilder(builder: (ctx, update) => AlertDialog(
        title: const Text('Nueva rutina diaria'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(onChanged: (v) => name = v, decoration: const InputDecoration(labelText: 'Nombre')),
          TextButton(onPressed: () async {
            final picked = await showTimePicker(context: ctx, initialTime: time);
            if (picked != null) update(() => time = picked);
          }, child: Text('Hora: ${time.format(ctx)}')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          FilledButton(onPressed: () {
            if (name.trim().isNotEmpty) Navigator.pop(ctx, {'name': name.trim(), 'minute': time.hour * 60 + time.minute});
          }, child: const Text('Guardar')),
        ],
      )),
    );
    if (result == null) return;
    try {
      final permission = await focusChannel.invokeMethod<bool>('notificationPermission') ?? false;
      await focusChannel.invokeMethod('saveRoutine', result);
      await load();
      if (mounted && !permission) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Rutina guardada. Habilita notificaciones en Android para recibir avisos.')));
    } on PlatformException catch (e) { showError(e); }
  }

  void showError(PlatformException e) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message ?? 'No se pudo guardar.')));
  }

  Future<void> deleteRoutine(int id) async {
    try { await focusChannel.invokeMethod('deleteRoutine', {'id': id}); await load(); }
    on PlatformException catch (e) { showError(e); }
  }

  Future<void> editLimit(String pkg, String label) async {
    int minutes = (limits[pkg] as int?) ?? 30;
    final result = await showDialog<int>(context: context, builder: (ctx) => StatefulBuilder(
      builder: (ctx, update) => AlertDialog(
        title: Text('Límite: $label'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('$minutes minutos diarios'),
          Slider(value: minutes.toDouble(), min: 5, max: 180, divisions: 35,
            onChanged: (v) => update(() => minutes = v.round())),
          const Text('Aviso voluntario al consultar el panel. No bloquea la aplicación.'),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, 0), child: const Text('Quitar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, minutes), child: const Text('Guardar')),
        ],
      ),
    ));
    if (result == null) return;
    try { await focusChannel.invokeMethod('setLimit', {'package': pkg, 'minutes': result}); await load(); }
    on PlatformException catch (e) { showError(e); }
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      const UsagePanel(),
      ListView(children: [
        if (routines.isEmpty) const ListTile(title: Text('Aún no hay rutinas. Pulsa + para crear una.')),
        for (final r in routines) ListTile(
          title: Text(r['name'].toString()),
          subtitle: Text('Diario · ${(r['minute'] ~/ 60).toString().padLeft(2, '0')}:${(r['minute'] % 60).toString().padLeft(2, '0')}'),
          trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => deleteRoutine(r['id'] as int)),
        ),
      ]),
      ListView(padding: const EdgeInsets.all(16), children: [
        const Text('Límites voluntarios', style: TextStyle(fontSize: 22)),
        const Text('Configura avisos de uso. No bloquean aplicaciones; se comprueban al abrir esta pantalla.'),
        TextButton(onPressed: load, child: const Text('Actualizar aplicaciones')),
        if (error != null) Text(error!),
        if (apps.isEmpty) const Text('Activa el acceso de uso en Inicio y actualiza.'),
        for (final app in apps) ListTile(
          title: Text(app['label'].toString()),
          subtitle: Text(limits[app['package']] == null ? 'Sin límite' : ((app['milliseconds'] as num? ?? 0) >= (limits[app['package']] as int) * 60000 ? 'Límite alcanzado · toma una pausa' : '${limits[app['package']]} min diarios')),
          trailing: IconButton(icon: const Icon(Icons.edit), onPressed: () => editLimit(app['package'].toString(), app['label'].toString())),
        ),
        for (final entry in limits.entries.where((e) => !apps.any((a) => a['package'] == e.key)))
          ListTile(title: Text(entry.key), subtitle: Text('${entry.value} min diarios'),
            trailing: IconButton(icon: const Icon(Icons.edit), onPressed: () => editLimit(entry.key, entry.key))),
      ]),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('FocusMove')),
      body: pages[selected],
      floatingActionButton: selected == 1 ? FloatingActionButton(onPressed: addRoutine, child: const Icon(Icons.add) ) : null,
      bottomNavigationBar: NavigationBar(selectedIndex: selected,
        onDestinationSelected: (i) { setState(() => selected = i); if (i == 2) load(); },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard), label: 'Inicio'),
          NavigationDestination(icon: Icon(Icons.calendar_today), label: 'Rutinas'),
          NavigationDestination(icon: Icon(Icons.timer), label: 'Límites'),
        ]),
    );
  }
}
