// lib/screen_actions.dart
import 'package:flutter/material.dart';
import 'data.dart' as app;

class ScreenActions extends StatefulWidget {
  final app.UserGroup userGroup;
  const ScreenActions({Key? key, required this.userGroup}) : super(key: key);

  @override
  State<ScreenActions> createState() => _ScreenActionsState();
}

class _ScreenActionsState extends State<ScreenActions> {
  static const Color _appBlue = Color(0xFF0D6EA8);

  late final List<String> _actionKeys;

  final Map<String, String> _titles = {
    'open': 'Open',
    'close': 'Close',
    'lock': 'Lock',
    'unlock': 'Unlock',
    'unlock_shortly': 'Unlock shortly',
  };

  final Map<String, String> _descriptions = {
    'open': 'opens an unlocked door',
    'close': 'closes an open door',
    'lock': 'Locks a door or all the doors in a room or group of rooms, if closed',
    'unlock': 'Unlocks a locked door or all the locked doors in a room',
    'unlock_shortly': 'Unlocks a door during 10 seconds and then locks it if it is closed',
  };

  late Set<String> _selected;

  @override
  void initState() {
    super.initState();
    _actionKeys = List<String>.from(app.Actions.all);
    _selected = widget.userGroup.actions.toSet();
  }

  void _saveSelection() {
    final List<String> newList =
        _actionKeys.where((k) => _selected.contains(k)).toList();

    widget.userGroup.actions = newList;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Saved')),
    );

    setState(() {});
  }

  // -------------------------------------------------------------
  // TILE AMB TÍTOL NORMAL I LÍNIA BÀSICA DE SEPARACIÓ
  // -------------------------------------------------------------
  Widget _buildTile(String key) {
    final title = _titles[key] ?? key;
    final desc = _descriptions[key] ?? "";
    final checked = _selected.contains(key);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            title: Text(
              title,
              style: const TextStyle(
                fontSize: 20,              // 🔹 Més gran, però SENSE negreta
                fontWeight: FontWeight.w400,
              ),
            ),
            subtitle: Text(
              desc,
              style: const TextStyle(
                fontSize: 13,              // 🔹 Descripció petita
                color: Colors.black87,
              ),
            ),
            trailing: Checkbox(
              value: checked,
              onChanged: (v) {
                setState(() {
                  if (v == true) _selected.add(key);
                  else _selected.remove(key);
                });
              },
            ),
            onTap: () {
              setState(() {
                if (checked) _selected.remove(key);
                else _selected.add(key);
              });
            },
          ),
        ),

        // 🔹 Línia bàsica, simple, fina
        const Divider(height: 1, thickness: 1),
      ],
    );
  }

  // -------------------------------------------------------------
  // BUILD PRINCIPAL
  // -------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        appBarTheme: const AppBarTheme(
          backgroundColor: _appBlue,
          foregroundColor: Colors.white,
        ),
        colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.blue)
            .copyWith(primary: _appBlue),
      ),
      child: Scaffold(
        appBar: AppBar(
          title: Text("Actions ${widget.userGroup.name}"),
        ),

        body: Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: _actionKeys.length,
                itemBuilder: (context, i) {
                  return _buildTile(_actionKeys[i]);
                },
              ),
            ),

            // ------------------- SUBMIT BUTTON -------------------
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 18.0),
              child: Center(
                child: SizedBox(
                  width: 160,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: _saveSelection,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: _appBlue,
                      elevation: 3,
                      shape: const StadiumBorder(),
                      side: BorderSide(color: Colors.grey.shade300),
                    ),
                    child: const Text('Submit', style: TextStyle(fontSize: 16)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
