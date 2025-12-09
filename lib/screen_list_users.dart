// lib/screen_list_users.dart
import 'package:flutter/material.dart';
import 'data.dart';
import 'screen_edit_user.dart';

class ScreenListUsers extends StatefulWidget {
  final UserGroup userGroup;
  const ScreenListUsers({Key? key, required this.userGroup}) : super(key: key);

  @override
  State<ScreenListUsers> createState() => _ScreenListUsersState();
}

class _ScreenListUsersState extends State<ScreenListUsers> {
  late UserGroup userGroup;

  @override
  void initState() {
    super.initState();
    userGroup = widget.userGroup;
  }

  Widget _buildAvatar(User user) {
    // Usa AssetImage. Si no existe el asset, CircleAvatar mostrará el icono por fallback.
    return CircleAvatar(
      radius: 22,
      backgroundColor: Colors.grey.shade200,
      backgroundImage: AssetImage(user.avatarAssetPath),
      // Si falla la carga del asset, Flutter lanzará error en assets; asegúrate que el asset exista.
    );
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: Text('Users ${userGroup.name}'),
        backgroundColor: primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: userGroup.users.length,
        itemBuilder: (context, index) {
          final user = userGroup.users[index];
          return Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => ScreenEditUser(user: user)),
                );
                setState(() {}); // refrescar si se editaron campos
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  children: [
                    _buildAvatar(user),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(user.name, style: const TextStyle(fontSize: 16)),
                    ),
                    // credential a la derecha
                    Text(user.credential, style: const TextStyle(color: Colors.black54, fontSize: 13)),
                  ],
                ),
              ),
            ),
          );
        },
        separatorBuilder: (context, index) => const Divider(height: 1),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Crear nuevo user con credential generado de 5 dígitos
          final seed = DateTime.now().millisecondsSinceEpoch.remainder(100000).abs();
          final cred = seed.toString().padLeft(5, '0').substring(0, 5);
          final newUser = User('new user', cred);
          setState(() {
            userGroup.users.add(newUser);
          });
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

