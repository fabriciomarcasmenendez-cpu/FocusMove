import 'package:flutter/material.dart';

void main() => runApp(const FocusMoveApp());

class FocusMoveApp extends StatelessWidget {
  const FocusMoveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FocusMove',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selected = 0;
  final routines = <String>[];

  void addRoutine() {
    final controller = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Nueva rutina'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Nombre de la rutina'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancelar')),
          FilledButton(onPressed: () {
            final name = controller.text.trim();
            if (name.isNotEmpty) {
              setState(() => routines.add(name));
              Navigator.pop(dialogContext);
            }
          }, child: const Text('Guardar')),
        ],
      ),
    ).then((_) => controller.dispose());
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      const Center(child: Padding(
        padding: EdgeInsets.all(24),
        child: Text('Bienvenido a FocusMove. Aquí podrás consultar tu tiempo de pantalla.', textAlign: TextAlign.center),
      )),
      ListView(children: [
        for (final routine in routines) ListTile(title: Text(routine)),
        if (routines.isEmpty) const ListTile(title: Text('Aún no hay rutinas.')),
      ]),
      const Center(child: Text('Los límites de uso estarán disponibles próximamente.')),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('FocusMove')),
      body: pages[selected],
      floatingActionButton: selected == 1
          ? FloatingActionButton(onPressed: addRoutine, child: const Icon(Icons.add))
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected,
        onDestinationSelected: (index) => setState(() => selected = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard), label: 'Inicio'),
          NavigationDestination(icon: Icon(Icons.calendar_today), label: 'Rutinas'),
          NavigationDestination(icon: Icon(Icons.timer), label: 'Límites'),
        ],
      ),
    );
  }
}
