import 'package:flutter/material.dart';
import '../models/folder.dart';
import '../repositories/folder_repository.dart';
import '../helpers/suit_utils.dart';

class AddEditFolderScreen extends StatefulWidget {
  final Folder? folder;

  const AddEditFolderScreen({super.key, this.folder});

  @override
  State<AddEditFolderScreen> createState() => _AddEditFolderScreenState();
}

class _AddEditFolderScreenState extends State<AddEditFolderScreen> {
  final FolderRepository _folderRepo = FolderRepository();
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  bool _isSaving = false;
  String? _selectedSuit;

  bool get _isEditMode => widget.folder != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
        text: _isEditMode ? widget.folder!.folderName : '');
    _selectedSuit =
        _isEditMode ? widget.folder!.folderName : null;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      // Use suit name if selected, otherwise use typed name
      final name = _selectedSuit ?? _nameController.text.trim();

      final folder = Folder(
        id: _isEditMode ? widget.folder!.id : null,
        folderName: name,
        timestamp: DateTime.now().toIso8601String(),
      );

      if (_isEditMode) {
        await _folderRepo.updateFolder(folder);
      } else {
        await _folderRepo.insertFolder(folder);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEditMode ? 'Folder updated!' : 'Folder created!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Save failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        title: Text(
          _isEditMode ? 'Edit Folder' : 'New Folder',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1A1A2E),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Quick suit picker ──────────────────────────────────────
              const Text(
                'Choose a Standard Suit',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF374151)),
              ),
              const SizedBox(height: 12),
              Row(
                children: SuitUtils.allSuits.map((suit) {
                  final isSelected = _selectedSuit == suit;
                  final color = SuitUtils.colorFor(suit);
                  final symbol = SuitUtils.symbolFor(suit);
                  return Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedSuit = suit;
                          _nameController.text = suit;
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? color.withOpacity(0.15)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? color : Colors.grey.shade300,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(symbol,
                                style:
                                    TextStyle(fontSize: 22, color: color)),
                            const SizedBox(height: 4),
                            Text(
                              suit,
                              style: TextStyle(
                                fontSize: 10,
                                color: isSelected ? color : Colors.grey,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // ── Custom name ────────────────────────────────────────────
              const Text(
                'Or Enter a Custom Name',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF374151)),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameController,
                onChanged: (_) => setState(() => _selectedSuit = null),
                decoration: InputDecoration(
                  hintText: 'Folder name…',
                  prefixIcon: const Icon(Icons.folder_outlined),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                ),
                validator: (v) {
                  if ((v == null || v.trim().isEmpty) &&
                      _selectedSuit == null) {
                    return 'Folder name is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),

              ElevatedButton.icon(
                onPressed: _isSaving ? null : _save,
                icon: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child:
                            CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.create_new_folder),
                label:
                    Text(_isEditMode ? 'Update Folder' : 'Create Folder'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1A1A2E),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  textStyle: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
