import 'package:flutter/material.dart';

import 'data.dart';
import 'the_drawer.dart';

import 'screen_info_form.dart';
import 'screen_schedule.dart';
import 'screen_actions.dart';
import 'screen_list_users.dart';

class ScreenUsersMenu extends StatefulWidget {
  final UserGroup userGroup;

  // estos pueden quedarse como campos del widget (final)
  final List<String> tiles = ["Info", "Schedule", "Actions", "Places", "Users"];
  final Map<String, IconData> tileIcons = {
    "Info": Icons.description,
    "Schedule": Icons.calendar_today,
    "Actions": Icons.settings_applications,
    "Places": Icons.apartment,
    "Users": Icons.person
  };

  ScreenUsersMenu({super.key, required this.userGroup});

  @override
  State<ScreenUsersMenu> createState() => _ScreenUsersMenuState();
}

class _ScreenUsersMenuState extends State<ScreenUsersMenu> {
  late UserGroup userGroup;

  @override
  void initState() {
    super.initState();
    userGroup = widget.userGroup; // guardamos la referencia localmente
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        title: Text("Group ${userGroup.name}"),
      ),
      body: GridView.builder(
          padding: const EdgeInsets.all(12),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.0,
        ),
        itemCount: widget.tiles.length,
        itemBuilder: (context, index) {
          final key = widget.tiles[index];
          return _buildTile(context, key, widget.tileIcons[key] ?? Icons.help);
        },
      ),
    );
  }

  Widget _buildTile(BuildContext context, String label, IconData icon) {
    // colores y estilo — ajústalos a tu theme
    final tileColor = const Color(0xFF4F5B64); // gris azulado como la imagen
    final iconColor = Colors.white;
    final textColor = Colors.white;

    return Card(
      color: tileColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: () {
          
          switch(label) {
            case "Info":
              Navigator.of(context)
              .push(MaterialPageRoute<void>(
              builder: (context) => ScreenInfoForm(userGroup: userGroup),
              ))
              .then((var v) => setState(() {}));
            break;

            case "Schedule":
              Navigator.of(context)
              .push(MaterialPageRoute<void>(
              builder: (context) => ScreenSchedule(userGroup: userGroup),
              ))
              .then((var v) => setState(() {}));
            break;

            case "Actions":
              Navigator.of(context)
              .push(MaterialPageRoute<void>(
              builder: (context) => ScreenActions(userGroup: userGroup),
              ))
              .then((var v) => setState(() {}));
            break;

            case "Users":
              Navigator.of(context)
              .push(MaterialPageRoute<void>(
              builder: (context) => ScreenListUsers(userGroup: userGroup),
              ))
              .then((var v) => setState(() {}));
            break;


          }
          // acción al pulsar: por ejemplo navegar según label
          // Aquí puedes poner navegación dependiendo del label:
          // if (label == 'Users') Navigator.of(context).push(...)
          
          print('Tapped $label');
        },
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 120, color: iconColor),
              const SizedBox(height: 12),
              Text(
                label,
                style: TextStyle(color: textColor, fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
