import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/award.dart';
import '../providers/award_provider.dart';

class AddEditAwardScreen extends StatefulWidget {
  final Award? award;
  const AddEditAwardScreen({super.key, this.award});

  @override
  State<AddEditAwardScreen> createState() => _AddEditAwardScreenState();
}

class _AddEditAwardScreenState extends State<AddEditAwardScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _organizationController;
  late TextEditingController _dateController;
  late TextEditingController _descriptionController;
  late TextEditingController _categoryController;

  final ImagePicker _picker = ImagePicker();
  File? _imageFile;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.award?.title ?? '');
    _organizationController = TextEditingController(text: widget.award?.organization ?? '');
    _dateController = TextEditingController(text: widget.award?.date ?? '');
    _descriptionController = TextEditingController(text: widget.award?.description ?? '');
    _categoryController = TextEditingController(text: widget.award?.category ?? '');

    if (widget.award?.imagePath != null && widget.award!.imagePath!.isNotEmpty) {
      _imageFile = File(widget.award!.imagePath!);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _organizationController.dispose();
    _dateController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    DateTime initialDate = _selectedDate ?? DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.indigo,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = DateFormat('dd/MM/yyyy').format(picked);
      });
    }
  }

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final awardProvider = Provider.of<AwardProvider>(context, listen: false);
    final isEditing = widget.award != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Award' : 'Add Award'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                _buildTextField(_titleController, 'Title', Icons.title, validator: (v) => v!.isEmpty ? 'Enter title' : null),
                _buildTextField(_organizationController, 'Organization', Icons.business, validator: (v) => v!.isEmpty ? 'Enter organization' : null),

                
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: TextFormField(
                    controller: _dateController,
                    readOnly: true,
                    onTap: _pickDate,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.date_range),
                      labelText: 'Date',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    validator: (v) => v!.isEmpty ? 'Select date' : null,
                  ),
                ),

                _buildTextField(_descriptionController, 'Description', Icons.description, maxLines: 3),
                _buildTextField(_categoryController, 'Category', Icons.category),

                const SizedBox(height: 10),
                if (_imageFile != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.file(_imageFile!, height: 150, fit: BoxFit.cover),
                  ),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Choose Image'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo.shade400,
                    foregroundColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),

                ElevatedButton.icon(
                  icon: const Icon(Icons.save),
                  label: Text(isEditing ? 'Update Award' : 'Save Award'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      final newAward = Award(
                        id: widget.award?.id,
                        title: _titleController.text,
                        organization: _organizationController.text,
                        date: _dateController.text,
                        description: _descriptionController.text,
                        category: _categoryController.text,
                        imagePath: _imageFile?.path ?? widget.award?.imagePath,
                      );

                      if (isEditing) {
                        await awardProvider.updateAward(newAward);
                      } else {
                        await awardProvider.addAward(newAward);
                      }

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(isEditing
                              ? 'Award updated successfully!'
                              : 'Award added successfully!'),
                        ),
                      );

                      Navigator.pop(context);
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon,
      {FormFieldValidator<String>? validator, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        validator: validator,
        decoration: InputDecoration(
          prefixIcon: Icon(icon),
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }
}
