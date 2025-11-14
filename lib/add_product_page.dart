import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class AddProductPage extends StatefulWidget {
  const AddProductPage({Key? key}) : super(key: key);

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _descController = TextEditingController();

  final _picker = ImagePicker();
  XFile? _pickedImage; // 유저가 고른 이미지
  bool _isSaving = false;

  // 슬라이드에서 주신 기본 이미지
  static const String _defaultImageUrl =
      'https://handong.edu/site/handong/res/img/logo.png';

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image != null) {
      setState(() {
        _pickedImage = image;
      });
    }
  }

  Future<String> _uploadImageIfNeeded() async {
    // 선택한 이미지가 없으면 기본 이미지 URL 사용
    if (_pickedImage == null) {
      return _defaultImageUrl;
    }

    // Firebase Storage에 업로드
    final fileName =
        'products/${DateTime.now().millisecondsSinceEpoch}_${_pickedImage!.name}';
    final ref = FirebaseStorage.instance.ref().child(fileName);

    if (kIsWeb) {
      // 웹일 때
      final bytes = await _pickedImage!.readAsBytes();
      final uploadTask = await ref.putData(bytes);
      return await uploadTask.ref.getDownloadURL();
    } else {
      // 모바일(iOS/Android)일 때
      final file = File(_pickedImage!.path);
      final uploadTask = await ref.putFile(file);
      return await uploadTask.ref.getDownloadURL();
    }
  }

  Future<void> _saveProduct() async {
    if (_nameController.text.trim().isEmpty ||
        _priceController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('이름과 가격을 입력하세요.')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final imageUrl = await _uploadImageIfNeeded();

      final priceValue = num.tryParse(_priceController.text.trim()) ?? 0;

      await FirebaseFirestore.instance.collection('product').add({
        'name': _nameController.text.trim(),
        'price': priceValue,
        'description': _descController.text.trim(),
        'imageUrl': imageUrl,
        'createdAt': Timestamp.now(),
      });

      if (!mounted) return;
      Navigator.pop(context); // HomePage로 복귀
    } catch (e) {
      if (kDebugMode) {
        print('Save product error: $e');
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('저장 실패: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final imgWidget = _pickedImage != null
        ? (kIsWeb
            ? Image.network(_pickedImage!.path, fit: BoxFit.cover)
            : Image.file(File(_pickedImage!.path), fit: BoxFit.cover))
        : Image.network( // 디폴트 이미지
            _defaultImageUrl,
            fit: BoxFit.cover,
          );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add'),
        leading: TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _saveProduct,
            child: _isSaving
                ? const SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save'),
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 16),
          // 이미지 영역
          Center(
            child: Stack(
              children: [
                Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.grey[200],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: imgWidget,
                ),
                Positioned(
                  right: 4,
                  bottom: 4,
                  child: IconButton(
                    onPressed: _pickImage,
                    icon: const Icon(Icons.camera_alt),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // 폼 영역
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Product Name',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _priceController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Price',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _descController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
