import 'package:material_ui/material_ui.dart';

import '../theme/app_text_styles.dart';

/// Kolom pencarian bergaya garis bawah.
/// Setiap ketikan diteruskan ke [onChanged]; debounce diurus provider.
class SearchField extends StatefulWidget {
  const SearchField({super.key, required this.onChanged, this.initialText = ''});

  final ValueChanged<String> onChanged;
  final String initialText;

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialText);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged('');
    setState(() {}); // sembunyikan tombol hapus
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      textInputAction: TextInputAction.search,
      style: AppTextStyles.body,
      decoration: InputDecoration(
        hintText: 'Cari merek atau model…',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Hapus pencarian',
                icon: const Icon(Icons.close),
                onPressed: _clear,
              ),
      ),
      onChanged: (text) {
        setState(() {}); // tampilkan/sembunyikan tombol hapus
        widget.onChanged(text);
      },
    );
  }
}
