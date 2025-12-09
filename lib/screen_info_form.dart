// lib/screen_info_form.dart
import 'package:flutter/material.dart';
import 'data.dart';

class ScreenInfoForm extends StatefulWidget {
  final UserGroup userGroup;

  const ScreenInfoForm({Key? key, required this.userGroup}) : super(key: key);

  @override
  State<ScreenInfoForm> createState() => _ScreenInfoFormState();
}

class _ScreenInfoFormState extends State<ScreenInfoForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.userGroup.name);
    _descController = TextEditingController(text: widget.userGroup.description);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _onSubmit() {
    if (!_formKey.currentState!.validate()) return;

    // Guardamos directamente en la instancia pasada
    widget.userGroup.name = _nameController.text.trim();
    widget.userGroup.description = _descController.text.trim();

    // Mensaje breve
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Saved')),
    );

    // Volvemos al anterior y éste hará setState() gracias al .then(...) que tienes
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    // Usamos Theme para que el AppBar tenga exactamente el color del resto
    final primary = Theme.of(context).colorScheme.primary;
    final onPrimary = Theme.of(context).colorScheme.onPrimary;

    return Scaffold(
      // NO drawer -> aparece flecha de volver automáticamente si viniste con Navigator.push
      appBar: AppBar(
        backgroundColor: primary,
        foregroundColor: onPrimary,
        // Título concreto: "Info <nombre del grupo>"
        title: Text('Info ${widget.userGroup.name}'),
        // <-- sin actions, sin icono a la derecha
      ),
      body: SingleChildScrollView(
        // para que no se corte en pantallas pequeñas con teclado
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 18.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Etiqueta pequeña (como en la imagen)
                const Text(
                  'name group',
                  style: TextStyle(fontSize: 13, color: Colors.black54),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Please enter a name';
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                const Text(
                  'description',
                  style: TextStyle(fontSize: 13, color: Colors.black54),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _descController,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  ),
                  minLines: 4,
                  maxLines: 8,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Please enter a description';
                    return null;
                  },
                ),

                const SizedBox(height: 28),

                // Botón centrado sin icono (pill)
                Center(
                  child: SizedBox(
                    width: 140, // ancho similar al diseño
                    height: 40,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        shape: const StadiumBorder(),
                        elevation: 3,
                        // El color del botón ya lo gestiona el tema; si quieres forzarlo:
                        // backgroundColor: primary,
                        // foregroundColor: onPrimary,
                      ),
                      onPressed: _onSubmit,
                      child: const Text('Submit'),
                    ),
                  ),
                ),

                const SizedBox(height: 24),
                // espacio final para que el contenedor no choque con el borde inferior
              ],
            ),
          ),
        ),
      ),
    );
  }
}
