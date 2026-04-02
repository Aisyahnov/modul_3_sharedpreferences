import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Multi Tally Counter',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue),
      home: const MyHomePage(title: 'Multi Tally Counter'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;
  int _activeSlot = 1; // Default slot 1 aktif

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  // Memuat slot aktif terakhir dan nilai counternya
  Future<void> _loadState() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _activeSlot = (prefs.getInt('active_slot') ?? 1);
      _counter = (prefs.getInt('counter_$_activeSlot') ?? 0);
    });
  }

  // Mengganti slot aktif
  Future<void> _updateSlot(int newSlot) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _activeSlot = newSlot;
      _counter = (prefs.getInt('counter_$newSlot') ?? 0);
      prefs.setInt('active_slot', newSlot);
    });
  }

  // Menambah counter pada slot yang aktif
  Future<void> _incrementCounter() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _counter++;
      prefs.setInt('counter_$_activeSlot', _counter);
    });
  }

  // Reset counter pada slot yang aktif
  Future<void> _resetCounter() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _counter = 0;
      prefs.setInt('counter_$_activeSlot', 0);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        centerTitle: true,
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          // 1. SegmentedButton untuk memilih slot 1-5
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 1, label: Text('1')),
                ButtonSegment(value: 2, label: Text('2')),
                ButtonSegment(value: 3, label: Text('3')),
                ButtonSegment(value: 4, label: Text('4')),
                ButtonSegment(value: 5, label: Text('5')),
              ],
              selected: {_activeSlot},
              onSelectionChanged: (Set<int> newSelection) {
                _updateSlot(newSelection.first);
              },
            ),
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Slot $_activeSlot:',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                Text(
                  '$_counter',
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        fontSize: 100,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            left: 30,
            bottom: 20,
            child: FloatingActionButton(
              heroTag: 'reset',
              onPressed: _resetCounter,
              backgroundColor: Colors.redAccent,
              child: const Icon(Icons.refresh, size: 30),
            ),
          ),
          Positioned(
            bottom: 20,
            right: 30,
            child: FloatingActionButton(
              heroTag: 'add',
              onPressed: _incrementCounter,
              child: const Icon(Icons.add, size: 40),
            ),
          ),
        ],
      ),
    );
  }
}