import 'package:flutter/material.dart';
import '../models/playing_card.dart';
import '../repositories/card_repository.dart';
import '../repositories/folder_repository.dart';
import '../models/folder.dart';
import '../helpers/suit_utils.dart';

class AddEditCardScreen extends StatefulWidget {
  final int folderId;
  final PlayingCard? card; // null = add mode, non-null = edit mode

  const AddEditCardScreen({
    super.key,
    required this.folderId,
    this.card,
  });

  @override
  State<AddEditCardScreen> createState() => _AddEditCardScreenState();
}

class _AddEditCardScreenState extends State<AddEditCardScreen> {
  final CardRepository _cardRepo = CardRepository();
  final FolderRepository _folderRepo = FolderRepository();
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _imageUrlController;
  String? _selectedSuit;
  int? _selectedFolderId;
  List<Folder> _folders = [];
  bool _isSaving = false;

  bool get _isEditMode => widget.card != null;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: _isEditMode ? widget.card!.cardName : '');
    _imageUrlController =
        TextEditingController(text: _isEditMode ? (widget.card!.imageUrl ?? '') : '');
    _selectedSuit =
        _isEditMode ? widget.card!.suit : SuitUtils.allSuits.first;
    _selectedFolderId =
        _isEditMode ? widget.card!.folderId : widget.folderId;
    _loadFolders();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _loadFolders() async {
    try {
      final folders = await _folderRepo.getAllFolders();
      if (mounted) setState(() => _folders = folders);
    } catch (_) {}
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      final card = PlayingCard(
        id: _isEditMode ? widget.card!.id : null,
        cardName: _nameController.text.trim(),
        suit: _selectedSuit!,
        imageUrl: _imageUrlController.text.trim().isEmpty
            ? null
            : _imageUrlController.text.trim(),
        folderId: _selectedFolderId!,
      );

      if (_isEditMode) {
        await _cardRepo.updateCard(card);
      } else {
        await _cardRepo.insertCard(card);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditMode ? 'Card updated!' : 'Card added!',
            ),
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
          _isEditMode ? 'Edit Card' : 'Add New Card',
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
              // ── Preview card ───────────────────────────────────────────
              Center(
                child: AnimatedBuilder(
                  animation: Listenable.merge(
                      [_nameController, _imageUrlController]),
                  builder: (_, __) {
                    return _buildCardPreview();
                  },
                ),
              ),
              const SizedBox(height: 28),

              // ── Card Name ──────────────────────────────────────────────
              _buildSectionLabel('Card Name'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameController,
                decoration: _inputDecoration(
                  label: 'e.g. Ace, King, 7…',
                  icon: Icons.badge_outlined,
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Card name is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // ── Suit Dropdown ──────────────────────────────────────────
              _buildSectionLabel('Suit'),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedSuit,
                decoration: _inputDecoration(
                    label: 'Select a suit', icon: Icons.style),
                items: SuitUtils.allSuits.map((suit) {
                  return DropdownMenuItem(
                    value: suit,
                    child: Row(
                      children: [
                        Text(
                          SuitUtils.symbolFor(suit),
                          style: TextStyle(
                            color: SuitUtils.colorFor(suit),
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(suit),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (v) => setState(() => _selectedSuit = v),
                validator: (v) =>
                    v == null ? 'Please select a suit' : null,
              ),
              const SizedBox(height: 20),

              // ── Folder Assignment ──────────────────────────────────────
              _buildSectionLabel('Folder'),
              const SizedBox(height: 8),
              _folders.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : DropdownButtonFormField<int>(
                      value: _selectedFolderId,
                      decoration: _inputDecoration(
                          label: 'Assign to folder',
                          icon: Icons.folder_outlined),
                      items: _folders.map((folder) {
                        return DropdownMenuItem(
                          value: folder.id,
                          child: Row(
                            children: [
                              Icon(
                                SuitUtils.iconFor(folder.folderName),
                                color:
                                    SuitUtils.colorFor(folder.folderName),
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Text(folder.folderName),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (v) =>
                          setState(() => _selectedFolderId = v),
                      validator: (v) =>
                          v == null ? 'Please select a folder' : null,
                    ),
              const SizedBox(height: 20),

              // ── Image URL ──────────────────────────────────────────────
              _buildSectionLabel('Image URL (optional)'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _imageUrlController,
                keyboardType: TextInputType.url,
                decoration: _inputDecoration(
                  label: 'https://example.com/card.png',
                  icon: Icons.image_outlined,
                ),
              ),
              const SizedBox(height: 32),

              // ── Save button ────────────────────────────────────────────
              ElevatedButton.icon(
                onPressed: _isSaving ? null : _save,
                icon: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child:
                            CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save),
                label: Text(_isEditMode ? 'Update Card' : 'Add Card'),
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

              // ── Cancel button ──────────────────────────────────────────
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

  Widget _buildCardPreview() {
    final rank = _nameController.text.trim().isEmpty
        ? '?'
        : SuitUtils.shortRank(_nameController.text.trim());
    final suit = _selectedSuit ?? 'Hearts';
    final color = SuitUtils.colorFor(suit);
    final symbol = SuitUtils.symbolFor(suit);

    return Container(
      width: 100,
      height: 140,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 6,
            left: 8,
            child: Column(
              children: [
                Text(rank,
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: color)),
                Text(symbol,
                    style: TextStyle(fontSize: 12, color: color)),
              ],
            ),
          ),
          Positioned(
            bottom: 6,
            right: 8,
            child: RotatedBox(
              quarterTurns: 2,
              child: Column(
                children: [
                  Text(rank,
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: color)),
                  Text(symbol,
                      style: TextStyle(fontSize: 12, color: color)),
                ],
              ),
            ),
          ),
          Center(
            child: Text(symbol,
                style: TextStyle(fontSize: 36, color: color)),
          ),
          Positioned(
            bottom: 4,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                'Preview',
                style: TextStyle(
                    fontSize: 9, color: Colors.grey.shade400),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Color(0xFF374151)),
    );
  }

  InputDecoration _inputDecoration(
      {required String label, required IconData icon}) {
    return InputDecoration(
      hintText: label,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      filled: true,
      fillColor: Colors.white,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }
}
