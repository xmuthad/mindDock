import 'package:flutter/material.dart';
import '../models/tag.dart';

class TagChip extends StatelessWidget {
  final Tag tag;
  final VoidCallback? onDeleted;
  final VoidCallback? onTap;

  const TagChip({
    super.key,
    required this.tag,
    this.onDeleted,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Chip(
        label: Text(
          tag.name,
          style: TextStyle(
            color: _getContrastColor(tag.color),
            fontSize: 12,
          ),
        ),
        backgroundColor: tag.color,
        deleteIcon: onDeleted != null
            ? Icon(
                Icons.close,
                size: 16,
                color: _getContrastColor(tag.color),
              )
            : null,
        onDeleted: onDeleted,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }

  Color _getContrastColor(Color color) {
    final luminance = color.computeLuminance();
    return luminance > 0.5 ? Colors.black : Colors.white;
  }
}

class TagColorPicker extends StatelessWidget {
  final Color? selectedColor;
  final ValueChanged<Color> onColorSelected;

  const TagColorPicker({
    super.key,
    this.selectedColor,
    required this.onColorSelected,
  });

  static const List<Color> _colors = [
    Colors.red,
    Colors.pink,
    Colors.purple,
    Colors.deepPurple,
    Colors.indigo,
    Colors.blue,
    Colors.lightBlue,
    Colors.cyan,
    Colors.teal,
    Colors.green,
    Colors.lightGreen,
    Colors.lime,
    Colors.yellow,
    Colors.amber,
    Colors.orange,
    Colors.deepOrange,
    Colors.brown,
    Colors.grey,
    Colors.blueGrey,
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _colors.map((color) {
        final isSelected = selectedColor?.toARGB32() == color.toARGB32();
        return GestureDetector(
          onTap: () => onColorSelected(color),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: isSelected
                  ? Border.all(color: Colors.white, width: 3)
                  : null,
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: color.withAlpha(128),
                        blurRadius: 8,
                        spreadRadius: 2,
                      )
                    ]
                  : null,
            ),
            child: isSelected
                ? const Icon(Icons.check, color: Colors.white, size: 20)
                : null,
          ),
        );
      }).toList(),
    );
  }
}

class TagManagerDialog extends StatefulWidget {
  final List<Tag> existingTags;
  final List<Tag> collectionTags;
  final Function(Tag) onCreateTag;
  final Function(int) onDeleteTag;
  final Function(int) onAddTagToCollection;
  final Function(int) onRemoveTagFromCollection;

  const TagManagerDialog({
    super.key,
    required this.existingTags,
    required this.collectionTags,
    required this.onCreateTag,
    required this.onDeleteTag,
    required this.onAddTagToCollection,
    required this.onRemoveTagFromCollection,
  });

  @override
  State<TagManagerDialog> createState() => _TagManagerDialogState();
}

class _TagManagerDialogState extends State<TagManagerDialog> {
  final TextEditingController _nameController = TextEditingController();
  Color _selectedColor = Colors.blue;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _createTag() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    final tag = Tag(name: name, colorValue: _selectedColor.toARGB32());
    widget.onCreateTag(tag);
    _nameController.clear();
    setState(() {
      _selectedColor = Colors.blue;
    });
  }

  @override
  Widget build(BuildContext context) {
    final assignedTagIds = widget.collectionTags.map((t) => t.id).toSet();
    final availableTags = widget.existingTags
        .where((t) => !assignedTagIds.contains(t.id))
        .toList();

    return AlertDialog(
      title: const Text('Manage Tags'),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Create New Tag',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        hintText: 'Tag name',
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: _createTag,
                    child: const Text('Add'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TagColorPicker(
                selectedColor: _selectedColor,
                onColorSelected: (color) {
                  setState(() {
                    _selectedColor = color;
                  });
                },
              ),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 8),
              const Text(
                'Tags on this collection',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (widget.collectionTags.isEmpty)
                const Text(
                  'No tags assigned',
                  style: TextStyle(color: Colors.grey),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: widget.collectionTags.map((tag) {
                    return TagChip(
                      tag: tag,
                      onDeleted: () {
                        if (tag.id != null) {
                          widget.onRemoveTagFromCollection(tag.id!);
                        }
                      },
                    );
                  }).toList(),
                ),
              const SizedBox(height: 16),
              const Text(
                'Available tags',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (availableTags.isEmpty)
                const Text(
                  'All tags are assigned',
                  style: TextStyle(color: Colors.grey),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: availableTags.map((tag) {
                    return TagChip(
                      tag: tag,
                      onTap: () {
                        if (tag.id != null) {
                          widget.onAddTagToCollection(tag.id!);
                        }
                      },
                    );
                  }).toList(),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Done'),
        ),
      ],
    );
  }
}
