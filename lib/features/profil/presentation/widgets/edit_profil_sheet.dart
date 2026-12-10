import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuliahku/features/profil/application/profil_providers.dart';
import 'package:kuliahku/features/profil/domain/profil_logic.dart';
import 'package:material_ui/material_ui.dart';

/// BottomSheet untuk mengedit identitas lokal mahasiswa & warna avatar.
class EditProfilSheet extends ConsumerStatefulWidget {
  const EditProfilSheet({
    super.key,
    required this.initialProfil,
  });

  final ProfilMahasiswa initialProfil;

  @override
  ConsumerState<EditProfilSheet> createState() => _EditProfilSheetState();
}

class _EditProfilSheetState extends ConsumerState<EditProfilSheet> {
  late final TextEditingController _namaController;
  late final TextEditingController _prodiController;
  late final TextEditingController _kampusController;
  late final TextEditingController _nimController;
  late int _selectedAvatarColor;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(text: widget.initialProfil.nama);
    _prodiController = TextEditingController(text: widget.initialProfil.prodi);
    _kampusController =
        TextEditingController(text: widget.initialProfil.kampus);
    _nimController = TextEditingController(text: widget.initialProfil.nim);
    _selectedAvatarColor = widget.initialProfil.avatarColorValue;
  }

  @override
  void dispose() {
    _namaController.dispose();
    _prodiController.dispose();
    _kampusController.dispose();
    _nimController.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      final updated = ProfilMahasiswa(
        nama: _namaController.text.trim(),
        prodi: _prodiController.text.trim(),
        kampus: _kampusController.text.trim(),
        nim: _nimController.text.trim(),
        avatarColorValue: _selectedAvatarColor,
      );
      await ref.read(profilActionProvider.notifier).simpanProfil(updated);
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final viewInsetsBottom = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 8, 20, 20 + viewInsetsBottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Edit Profil',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Tutup',
                  onPressed:
                      _isSaving ? null : () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _namaController,
              enabled: !_isSaving,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Nama Panggilan',
                hintText: 'Contoh: Kahlil Gibran',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _prodiController,
              enabled: !_isSaving,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Program Studi',
                hintText: 'Contoh: Teknik Informatika',
                prefixIcon: Icon(Icons.school_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _kampusController,
              enabled: !_isSaving,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Kampus',
                hintText: 'Contoh: Universitas Negeri',
                prefixIcon: Icon(Icons.account_balance_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nimController,
              enabled: !_isSaving,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'NIM (Opsional)',
                hintText: 'Contoh: 23051204001',
                prefixIcon: Icon(Icons.badge_outlined),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Warna Avatar',
              style: theme.textTheme.labelLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              children: profilAvatarColorPalette.map((color) {
                final argb = color.toARGB32();
                final isSelected = _selectedAvatarColor == argb;
                final checkColor =
                    ThemeData.estimateBrightnessForColor(color) ==
                            Brightness.dark
                        ? Colors.white
                        : Colors.black;

                return InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: _isSaving
                      ? null
                      : () => setState(() => _selectedAvatarColor = argb),
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: isSelected
                          ? Border.all(
                              color: colorScheme.onSurface,
                              width: 2.5,
                            )
                          : null,
                    ),
                    child: isSelected
                        ? Icon(Icons.check, size: 20, color: checkColor)
                        : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _isSaving ? null : _simpan,
              child: _isSaving
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colorScheme.onPrimary,
                      ),
                    )
                  : const Text('Simpan Profil'),
            ),
          ],
        ),
      ),
    );
  }
}
