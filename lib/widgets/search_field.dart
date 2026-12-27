import 'package:material_ui/material_ui.dart';

class SearchField extends StatelessWidget {
  final String label;
  final ValueChanged<String> onChanged;

  const SearchField({super.key, required this.label, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: TextField(
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.search),
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
