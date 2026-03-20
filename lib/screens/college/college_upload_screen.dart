import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../models/app_user.dart';
import '../../models/video_model.dart';
import '../../services/firestore_service.dart';
import '../../services/storage_service.dart';

class CollegeUploadScreen extends StatefulWidget {
  const CollegeUploadScreen({super.key, required this.user});

  final AppUser user;

  @override
  State<CollegeUploadScreen> createState() => _CollegeUploadScreenState();
}

class _CollegeUploadScreenState extends State<CollegeUploadScreen> {
  final _titleController = TextEditingController();
  final _professionController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _categoryController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();
  final _storageService = StorageService();
  final _firestoreService = FirestoreService();

  XFile? _selectedVideo;
  bool _isUploading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _professionController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  Future<void> _pickVideo() async {
    final file = await _picker.pickVideo(source: ImageSource.gallery);
    if (file == null) {
      return;
    }
    setState(() => _selectedVideo = file);
  }

  Future<void> _upload() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (_selectedVideo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Сначала выбери видео')),
      );
      return;
    }

    setState(() => _isUploading = true);
    try {
      final videoUrl = await _storageService.uploadVideo(
        file: File(_selectedVideo!.path),
        userId: widget.user.id,
      );

      final category = _categoryController.text.trim();
      await _firestoreService.createVideo(
        VideoModel(
          id: '',
          title: _titleController.text.trim(),
          profession: _professionController.text.trim(),
          description: _descriptionController.text.trim(),
          category: category,
          videoUrl: videoUrl,
          collegeName: widget.user.name,
          createdBy: widget.user.id,
          likes: 0,
          views: 0,
          tags: category.isEmpty ? const [] : [category],
          createdAt: DateTime.now(),
        ),
      );

      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Видео загружено')),
      );
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка загрузки: $error')),
      );
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Загрузить видео')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _professionController,
                decoration: const InputDecoration(labelText: 'Профессия'),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? 'Введите профессию' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Название'),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? 'Введите название' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Описание'),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? 'Введите описание' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _categoryController,
                decoration: const InputDecoration(labelText: 'Категория'),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? 'Введите категорию' : null,
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: _pickVideo,
                icon: const Icon(Icons.video_library_outlined),
                label: Text(
                  _selectedVideo == null ? 'Выбрать видео' : 'Видео выбрано',
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _isUploading ? null : _upload,
                  child: _isUploading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Загрузить видео'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
