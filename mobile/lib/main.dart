// TestApp1 – Kryss og bolle mot datamaskinen + NFC-fane (pladsholder).
// Version 261220b: Første version med to faner (Spil, NFC). Spilleren er X og starter.
// Vanskelighedsgrader: Let (tilfældig), Middel (70 % minimax), Svær (full minimax).
// Tekster på dansk. Ingen backend.
import 'dart:math';

import 'package:flutter/material.dart';

void main() => runApp(const TestApp1());

const appVersion = '261220b';
const appNavn = 'Kryss og bolle';

const blaa = Color(0xFF1F5F8B);
const blaaMoerk = Color(0xFF123D5C);
const orange = Color(0xFFC25A10);
const groen = Color(0xFF1B6E2F);
const roed = Color(0xFFA51E1E);
const tekst = Color(0xFF16232E);
const svag = Color(0xFF5B6670);
const linje = Color(0xFFC9D3DB);
const vind = Color(0xFFDFF0E2);

class TestApp1 extends StatelessWidget {
  const TestApp1({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appNavn,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: blaa, primary: blaa),
        scaffoldBackgroundColor: const Color(0xFFF4F3EF),
      ),
      home: const Forside(),
    );
  }
}

class Forside extends StatelessWidget {
  const Forside({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: blaa,
          foregroundColor: Colors.white,
          title: Text('$appNavn  v$appVersion'),
          bottom: const TabBar(
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Color(0xFFDCE9F2),
            tabs: [Tab(text: 'Spil'), Tab(text: 'NFC')],
          ),
        ),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFDCE9F2), Color(0xFFF4F3EF)],
            ),
          ),
          child: const TabBarView(children: [SpilFane(), NfcFane()]),
        ),
      ),
    );
  }
}

// ---------------- spil ----------------

const _linjer = <List<int>>[
  [0, 1, 2], [3, 4, 5], [6, 7, 8],
  [0, 3, 6], [1, 4, 7], [2, 5, 8],
  [0, 4, 8], [2, 4, 6],
];

String? _vinner(List<String> b) {
  for (final l in _linjer) {
    final a = b[l[0]];
    if (a.isNotEmpty && a == b[l[1]] && a == b[l[2]]) return a;
  }
  return b.every((f) => f.isNotEmpty) ? 'uafgjort' : null;
}

/// Full minimax. Computeren er 'O' og maksimerer; spilleren 'X' minimerer.
int _minimax(List<String> b, bool erMeg) {
  final u = _vinner(b);
  if (u != null) {
    final fyldt = b.where((f) => f.isNotEmpty).length;
    if (u == 'O') return 10 - fyldt;
    if (u == 'X') return fyldt - 10;
    return 0;
  }
  int? bedste;
  for (var i = 0; i < antal; i++) {
    if (b[i].isNotEmpty) continue;
    b[i] = erMeg ? 'O' : 'X';
    final poeng = _minimax(b, !erMeg);
    b[i] = '';
    if (bedste == null || (erMeg ? poeng > bedste : poeng < bedste)) bedste = poeng;
  }
  return bedste ?? 0;
}

int _computerTraek(List<String> b, String nivaa, Random tilfaeldig) {
  final ledige = <int>[for (var i = 0; i < 9; i++) if (b[i].isEmpty) i];
  if (ledige.isEmpty) return -1;
  if (nivaa == 'Lett') return ledige[tilfaeldig.nextInt(ledige.length)];
  final kopi = [...b];
  var smart = ledige.first, bedste = -1000;
  for (final i in ledige) {
    kopi[i] = 'O';
    final poeng = _minimax(kopi, false);
    kopi[i] = '';
    if (poeng > bedste) {
      bedste = poeng;
      smart = i;
    }
  }
  if (nivaa == 'Middel' && tilfaeldig.nextDouble() < 0.3) {
    return ledige[tilfaeldig.nextInt(ledige.length)];
  }
  return smart;
}

class SpilFane extends StatefulWidget {
  const SpilFane({super.key});

  @override
  State<SpilFane> createState() => _SpilFaneState();
}

class _SpilFaneState extends State<SpilFane> {
  List<String> _brett = List.filled(9, '');
  bool _ferdig = false, _vent = false;
  String _nivaa = 'Svær';
  final Random _tilfaeldig = Random();
  int _x = 0, _o = 0, _u = 0;
  String _status = 'Din tur – du er X';
  Color _statusFarve = blaaMoerk;
  final List<int> _vindLinje = [];

  void _settStatus(String t, Color f) {
    _status = t;
    _statusFarve = f;
  }

  bool _afslut() {
    final u = _vinner(_brett);
    if (u == null) return false;
    _ferdig = true;
    if (u == 'X') {
      _x++;
      _settStatus('Du vandt! 🎉', groen);
      for (final l in _linjer) {
        if (_brett[l[0]] == 'X' && _brett[l[1]] == 'X' && _brett[l[2]] == 'X') {
          _vindLinje.addAll(l);
        }
      }
    } else if (u == 'O') {
      _o++;
      _settStatus('Computeren vandt denne gang', roed);
      for (final l in _linjer) {
        if (_brett[l[0]] == 'O' && _brett[l[1]] == 'O' && _brett[l[2]] == 'O') {
          _vindLinje.addAll(l);
        }
      }
    } else {
      _u++;
      _settStatus('Uafgjort – godt spillet!', svag);
    }
    return true;
  }

  void _computerTur() {
    _vent = true;
    Future.delayed(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      setState(() {
        final i = _computerTraek(_brett, _nivaa, _tilfaeldig);
        _vent = false;
        if (i >= 0) _brett[i] = 'O';
        if (!_afslut()) _settStatus('Din tur – du er X', blaaMoerk);
      });
    });
  }

  void _klikk(int i) {
    if (_ferdig || _vent || _brett[i].isNotEmpty) return;
    setState(() {
      _brett[i] = 'X';
      if (!_afslut()) _computerTur();
    });
  }

  void _nyttSpil() {
    setState(() {
      _brett = List.filled(9, '');
      _ferdig = false;
      _vent = false;
      _vindLinje.clear();
      _settStatus('Din tur – du er X', blaaMoerk);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Card(
          color: Colors.white,
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: linje),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_status,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: _statusFarve)),
                const SizedBox(height: 12),
                LayoutBuilder(builder: (context, begraensning) {
                  final stoerrelse =
                      min(begraensning.maxWidth, 330.0);
                  return SizedBox(
                    width: stoerrelse,
                    height: stoerrelse,
                    child: GridView.count(
                      crossAxisCount: 3,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 1,
                      children: [
                        for (var i = 0; i < 9; i++)
                          _felt(i),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Text('Modstander:',
                        style: TextStyle(fontWeight: FontWeight.w600, color: svag)),
                    const SizedBox(width: 8),
                    DropdownButton<String>(
                      value: _nivaa,
                      underline: const SizedBox.shrink(),
                      items: const [
                        DropdownMenuItem(value: 'Lett', child: Text('Let')),
                        DropdownMenuItem(value: 'Middel', child: Text('Middel')),
                        DropdownMenuItem(value: 'Svær', child: Text('Svær (minimax)')),
                      ],
                      onChanged: (v) {
                        setState(() => _nivaa = v!);
                        _nyttSpil();
                      },
                    ),
                    const Spacer(),
                    ElevatedButton(
                      onPressed: _nyttSpil,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: blaa,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text('Nyt spil'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text('X dig $_x   ·   O computer $_o   ·   Uafgjort $_u',
                    style: const TextStyle(color: svag, fontSize: 14)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _felt(int i) {
    final erVind = _vindLinje.contains(i);
    return FilledButton.tonal(
      onPressed: (_ferdig || _vent || _brett[i].isNotEmpty) ? null : () => _klikk(i),
      style: FilledButton.styleFrom(
        backgroundColor: erVind ? vind : const Color(0xFFFBFCFD),
        foregroundColor: _brett[i] == 'O' ? orange : blaa,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: erVind ? groen : linje, width: 2),
        ),
        textStyle: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800),
      ),
      child: Text(_brett[i]),
    );
  }
}

// ---------------- NFC (pladsholder – defineres senere) ----------------

class NfcFane extends StatelessWidget {
  const NfcFane({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Card(
          color: Colors.white,
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: linje),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.nfc, size: 48, color: blaa),
                SizedBox(height: 12),
                Text('NFC-skanning kommer snart',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: tekst)),
                SizedBox(height: 8),
                Text(
                  'Faneindholdet defineres senere. Skanning af NFC-brikker på Android '
                  'kræver NFC-tilladelse og et NFC-bibliotek – det tilføjes i en kommende '
                  'version. Web-versionen kan allerede skanne via Web NFC (Chrome på Android).',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: svag, fontSize: 14),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
