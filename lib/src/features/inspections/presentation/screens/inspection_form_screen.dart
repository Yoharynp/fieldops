import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:field_ops/src/core/di/service_locator.dart';
import 'package:field_ops/src/core/sync/sync_repository.dart';
import 'package:field_ops/src/core/theme/app_colors.dart';
import 'package:field_ops/src/core/theme/app_dimensions.dart';
import 'package:field_ops/src/core/utils/equipment_status.dart';
import 'package:field_ops/src/shared/widgets/form_header.dart';
import 'package:field_ops/src/shared/widgets/form_text_field.dart';
import 'package:field_ops/src/shared/widgets/submit_button.dart';


import '../widgets/photo_section.dart';
import '../widgets/status_selector.dart';

import 'package:flutter_animate/flutter_animate.dart';

class InspectionFormScreen extends StatefulWidget {
  const InspectionFormScreen({super.key});

  @override
  State<InspectionFormScreen> createState() => _InspectionFormScreenState();
}

class _InspectionFormScreenState extends State<InspectionFormScreen> {
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  EquipmentStatus _selectedStatus = EquipmentStatus.operativo;
  final List<String> _photos = [];
  
  bool _isSaving = false;
  

  bool get _isValid =>
      _titleController.text.isNotEmpty &&
      _locationController.text.isNotEmpty &&
      _descriptionController.text.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _titleController.addListener(_onFieldChanged);
    _locationController.addListener(_onFieldChanged);
    _descriptionController.addListener(_onFieldChanged);
  }

  void _onFieldChanged() {
    setState(() {});
  }


  Future<void> _addPhoto() async {
    if (_photos.length >= 3) return;

    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 70,
    );

    if (pickedFile != null) {
      setState(() {
        _photos.add(pickedFile.path);
      });
    }
  }

  void _removePhoto(int index) {
    setState(() {
      _photos.removeAt(index);
    });
  }

  Future<void> _handleSubmit() async {
    if (!_isValid) return;

    setState(() => _isSaving = true);

    try {
      final syncRepo = getIt<SyncRepository>();
      
      final String? mainPhoto = _photos.isNotEmpty ? _photos.first : null;

      await syncRepo.saveInspectionOffline(
        title: _titleController.text,
        description: _descriptionController.text,
        location: _locationController.text,
        status: _selectedStatus.value,
        localImagePath: mainPhoto,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Inspección guardada correctamente'),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al guardar: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [

            FormHeader(onBack: () => Navigator.pop(context))
              .animate().slideY(begin: -0.5, end: 0, duration: 500.ms, curve: Curves.easeOut),


            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppDimensions.xxl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    FormTextField(
                      label: 'ID del Equipo / Título',
                      controller: _titleController,
                      placeholder: 'Ej: GEN-4502',
                    ).animate().fadeIn(delay: 100.ms).slideX(begin: 0.1, end: 0),
                    const SizedBox(height: AppDimensions.xxl),


                    FormTextField(
                      label: 'Ubicación',
                      controller: _locationController,
                      placeholder: 'Ej: Pasillo B4, Zona de Carga',
                    ).animate().fadeIn(delay: 200.ms).slideX(begin: 0.1, end: 0),
                    const SizedBox(height: AppDimensions.xxl),


                    StatusSelector(
                      selectedStatus: _selectedStatus,
                      onStatusChanged: (status) {
                        setState(() => _selectedStatus = status);
                      },
                    ).animate().fadeIn(delay: 300.ms).slideX(begin: 0.1, end: 0),
                    const SizedBox(height: AppDimensions.xxl),


                    FormTextField(
                      label: 'Observaciones',
                      controller: _descriptionController,
                      placeholder: 'Detalles adicionales del equipo o inspección...',
                      maxLines: 4,
                    ).animate().fadeIn(delay: 400.ms).slideX(begin: 0.1, end: 0),
                    const SizedBox(height: AppDimensions.xxl),


                    PhotoSection(
                      photos: _photos,
                      onAddPhoto: _addPhoto,
                      onRemovePhoto: _removePhoto,
                    ).animate().fadeIn(delay: 500.ms).slideX(begin: 0.1, end: 0),
                    
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),


            SubmitButton(
              onPressed: (_isValid && !_isSaving) ? _handleSubmit : null,
              label: _isSaving ? 'Guardando...' : 'Guardar Inspección',
            ).animate(target: _isSaving ? 1 : 0)
             .shimmer(duration: 1000.ms, color: Colors.white24)
             .animate().slideY(begin: 1.0, end: 0, curve: Curves.easeOut, delay: 600.ms),
          ],
        ),
      ),
    );
  }
}
