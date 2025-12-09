// lib/screen_edit_user.dart
import 'package:flutter/material.dart';
import 'data.dart';

class ScreenEditUser extends StatefulWidget {
  final User user;
  const ScreenEditUser({Key? key, required this.user}) : super(key: key);

  @override
  State<ScreenEditUser> createState() => _ScreenEditUserState();
}

class _ScreenEditUserState extends State<ScreenEditUser> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _credController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _credController = TextEditingController(text: widget.user.credential);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _credController.dispose();
    super.dispose();
  }

  // Actualiza avatarAssetPath según el nombre actual (minúsculas)
  void _updateAvatarPathFromName(String name) {
    widget.user.avatarAssetPath = 'assets/faces/${name.toLowerCase()}.png';
  }

  void _onSubmit() {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      widget.user.name = _nameController.text.trim();
      widget.user.credential = _credController.text.trim();
      // recalculamos ruta del avatar en función del nuevo nombre
      _updateAvatarPathFromName(widget.user.name);
    });

    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved')));

    // Permanecemos en la pantalla (no hacemos pop)
  }

  Widget _avatarBig() {
    // Avatar grande circular centrado (si asset no existe, habrá que proporcionar uno por defecto)
    return CircleAvatar(
      radius: 80,
      backgroundColor: Colors.grey.shade200,
      backgroundImage: AssetImage(widget.user.avatarAssetPath),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final onPrimary = Theme.of(context).colorScheme.onPrimary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('User'),
        backgroundColor: primary,
        foregroundColor: onPrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Avatar grande
              Center(child: _avatarBig()),
              const SizedBox(height: 18),

              // Name label + field
              const Align(alignment: Alignment.centerLeft, child: Text('name', style: TextStyle(fontSize: 13, color: Colors.black54))),
              const SizedBox(height: 6),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
                style: const TextStyle(fontSize: 20),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter a name' : null,
              ),
              const SizedBox(height: 20),

              // Credential label + field
              const Align(alignment: Alignment.centerLeft, child: Text('credential', style: TextStyle(fontSize: 13, color: Colors.black54))),
              const SizedBox(height: 6),
              TextFormField(
                controller: _credController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
                style: const TextStyle(fontSize: 18),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Please enter a 5 digits number';
                  final reg = RegExp(r'^\d{5}$');
                  if (!reg.hasMatch(v.trim())) return 'Please enter a 5 digits number';
                  return null;
                },
              ),

              const SizedBox(height: 28),
              // Submit pill
              Center(
                child: SizedBox(
                  width: 140,
                  height: 40,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(shape: const StadiumBorder(), elevation: 3),
                    onPressed: _onSubmit,
                    child: const Text('Submit'),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

