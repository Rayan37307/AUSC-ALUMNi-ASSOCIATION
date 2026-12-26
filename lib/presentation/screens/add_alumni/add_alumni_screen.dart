import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/phone.dart';
import '../../../core/widgets/animated_avatar.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/phone_input.dart';
import '../../../core/widgets/year_selector.dart';
import '../../../data/models/alumni.dart';
import '../../../data/sources/remote/avatar_storage.dart';
import '../../providers/alumni_detail_provider.dart';
import '../../providers/alumni_list_provider.dart';
import '../../providers/auth_provider.dart';

class AddAlumniScreen extends StatefulWidget {
  /// When set, the form edits this record instead of adding a new one.
  final Alumni? existing;

  const AddAlumniScreen({super.key, this.existing});

  @override
  State<AddAlumniScreen> createState() => _AddAlumniScreenState();
}

class _AddAlumniScreenState extends State<AddAlumniScreen> {
  static const List<String> _examLevels = ['SSC', 'HSC'];
  static const List<String> _groups = ['Science', 'Business Studies', 'Humanities'];

  static const List<String> _bloodGroups = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];

  // Profile photos are shrunk on the device before upload. 512 px is sharp
  // even on large phone screens, and quality 75 keeps each file small.
  static const double _photoMaxSide = 512;
  static const int _photoQuality = 75;

  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();
  final _phoneController = TextEditingController();
  final _picker = ImagePicker();

  String _name = '';
  String _phone = '';
  PhoneCountry _phoneCountry = Phone.bangladesh;
  String _currentAddress = '';
  String _permVillage = '';
  String _permUnion = '';
  String _permUpazila = '';
  String _permDistrict = '';
  String _position = '';
  String _currentlyDoing = '';
  String _examLevel = '';
  String _group = '';
  String _batchYear = DateTime.now().year.toString();
  String? _bloodGroup;
  bool _bloodGroupError = false;
  bool _examLevelError = false;
  bool _groupError = false;

  Uint8List? _pickedBytes;
  String _photoExtension = 'jpg';
  bool _removePhoto = false;

  bool _isLoading = false;
  bool _isPickingPhoto = false;

  bool get _isEditing => widget.existing != null;

  bool get _hasPhoto =>
      _pickedBytes != null ||
      (!_removePhoto &&
          widget.existing?.photoUrl != null &&
          widget.existing!.photoUrl!.isNotEmpty);

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    if (existing != null) {
      _name = existing.name;
      final (country, national) = Phone.parse(existing.phone);
      _phoneCountry = country;
      _phone = country.code == 'BD' ? '0$national' : national;
      _currentAddress = existing.currentAddress;
      _permVillage = existing.permVillage;
      _permUnion = existing.permUnion;
      _permUpazila = existing.permUpazila;
      _permDistrict = existing.permDistrict;
      _position = existing.position;
      _currentlyDoing = existing.currentlyDoing;
      _examLevel = _examLevels.contains(existing.examLevel)
          ? existing.examLevel
          : '';
      _group = _groups.contains(existing.group) ? existing.group : '';
      // The year picker only handles plain years; keep the default otherwise.
      if (int.tryParse(existing.batchYear) != null) {
        _batchYear = existing.batchYear;
      }
      final savedGroup = existing.bloodGroup?.trim().toUpperCase();
      if (savedGroup != null && _bloodGroups.contains(savedGroup)) {
        _bloodGroup = savedGroup;
      }
      _phoneController.text = _phone;
      return;
    }
    // Start from the signed-in account's details.
    final auth = context.read<AuthProvider>();
    _name = auth.displayName;
    if (auth.phone.isNotEmpty) {
      final (country, national) = Phone.parse(auth.phone);
      _phoneCountry = country;
      _phone = country.code == 'BD' ? '0$national' : national;
    }
    _phoneController.text = _phone;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    if (_isPickingPhoto) return;
    setState(() => _isPickingPhoto = true);
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: _photoMaxSide,
        maxHeight: _photoMaxSide,
        imageQuality: _photoQuality,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      final extension = picked.name.contains('.')
          ? picked.name.split('.').last.toLowerCase()
          : 'jpg';
      setState(() {
        _pickedBytes = bytes;
        _photoExtension = extension.isEmpty ? 'jpg' : extension;
        _removePhoto = false;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open your photos. Please allow photo access.'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isPickingPhoto = false);
    }
  }

  void _removePickedPhoto() {
    setState(() {
      _pickedBytes = null;
      _removePhoto = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: _buildAppBar(),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark
                  ? [AppColors.darkBackground, AppColors.darkSurface]
                  : [
                      AppColors.primaryStart.withValues(alpha: 0.1),
                      AppColors.lightBackground,
                    ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            child: Form(
              key: _formKey,
              child: ListView(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                children: [
                  _buildPhotoField(),
                  const SizedBox(height: 24),
                  _buildSectionTitle('Your Details'),
                  _buildNameField(),
                  const SizedBox(height: 16),
                  _buildPhoneField(),
                  const SizedBox(height: 24),
                  _buildBloodGroupField(),
                  const SizedBox(height: 24),
                  _buildEducationFields(),
                  const SizedBox(height: 24),
                  _buildBatchYearSelector(),
                  const SizedBox(height: 24),
                  _buildSectionTitle('Permanent Address'),
                  _buildPermanentAddressFields(),
                  const SizedBox(height: 24),
                  _buildSectionTitle('Current Address'),
                  _buildCurrentAddressField(),
                  const SizedBox(height: 24),
                  _buildSectionTitle('Work'),
                  _buildProfessionalFields(),
                  const SizedBox(height: 32),
                  _buildSubmitButton(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      leading: IconButton(
        onPressed: () => context.pop(),
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      title: Text(_isEditing ? 'Edit Alumni' : 'Add Alumni'),
    );
  }

  Widget _buildSectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        style: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _buildPhotoField() {
    final existingUrl = _removePhoto ? null : widget.existing?.photoUrl;
    final name = _name.trim().isEmpty ? '?' : _name.trim();

    Widget photo = AnimatedAvatar(
      name: name,
      size: 96,
      showRing: false,
      photoUrl: _pickedBytes != null ? null : existingUrl,
      animate: false,
    );
    if (_pickedBytes != null) {
      photo = ClipOval(
        child: Image.memory(
          _pickedBytes!,
          width: 96,
          height: 96,
          fit: BoxFit.cover,
        ),
      );
    }

    return GlassCard(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
      child: Column(
        children: [
          photo,
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            children: [
              TextButton.icon(
                onPressed: _isPickingPhoto ? null : _pickPhoto,
                icon: const Icon(Icons.photo_library_outlined, size: 18),
                label: Text(
                  _isPickingPhoto
                      ? 'Opening photos...'
                      : (_hasPhoto ? 'Change Photo' : 'Add Photo'),
                ),
              ),
              if (_hasPhoto)
                TextButton.icon(
                  onPressed: _isPickingPhoto ? null : _removePickedPhoto,
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    size: 18,
                    color: AppColors.error,
                  ),
                  label: const Text(
                    'Remove Photo',
                    style: TextStyle(color: AppColors.error),
                  ),
                ),
            ],
          ),
          Text(
            'Profile picture (optional). A clear face photo works best. '
            'The app makes the file small before upload.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildNameField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 0),
      child: _ModernTextField(
        label: 'Full Name',
        hint: 'Enter your full name',
        icon: Icons.person_rounded,
        value: _name,
        onChanged: (value) => setState(() => _name = value),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Name is required';
          }
          return null;
        },
        onSaved: (value) => _name = value!.trim(),
        textCapitalization: TextCapitalization.words,
      ),
    );
  }

  Widget _buildPhoneField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 0),
      child: PhoneInputField(
        country: _phoneCountry,
        onCountryChanged: (value) => setState(() => _phoneCountry = value),
        controller: _phoneController,
        label: 'Mobile Number',
        onChanged: (value) => _phone = value,
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Mobile number is required';
          }
          return Phone.validateNational(_phoneCountry, value);
        },
      ),
    );
  }

  Widget _buildBloodGroupField() {
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.bloodtype_rounded,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Blood Group *',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Tap to choose one.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final group in _bloodGroups)
                ChoiceChip(
                  label: Text(group),
                  selected: _bloodGroup == group,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: _bloodGroup == group
                        ? Colors.white
                        : Theme.of(context).colorScheme.onSurface,
                  ),
                  selectedColor: AppColors.primary,
                  onSelected: (_) {
                    HapticFeedback.selectionClick();
                    setState(() {
                      _bloodGroup = group;
                      _bloodGroupError = false;
                    });
                  },
                ),
            ],
          ),
          if (_bloodGroupError) ...[
            const SizedBox(height: 8),
            const Text(
              'Please choose your blood group.',
              style: TextStyle(color: AppColors.error, fontSize: 12.5),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEducationFields() {
    Widget row(String label, List<String> options, String selected, void Function(String) onPicked) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in options)
                ChoiceChip(
                  label: Text(option),
                  selected: selected == option,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: selected == option ? Colors.white : Theme.of(context).colorScheme.onSurface,
                  ),
                  selectedColor: AppColors.primary,
                  onSelected: (_) {
                    HapticFeedback.selectionClick();
                    onPicked(option);
                  },
                ),
            ],
          ),
        ],
      );
    }

    return GlassCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.school_rounded, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Text(
                'Highest Exam *',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Tap SSC if you only passed SSC, HSC if you passed both. '
            'The year below is that exam year.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          row('Highest Exam', _examLevels, _examLevel, (value) {
            setState(() {
              _examLevel = value;
              _examLevelError = false;
            });
          }),
          const SizedBox(height: 14),
          row('Group', _groups, _group, (value) {
            setState(() {
              _group = value;
              _groupError = false;
            });
          }),
          if (_examLevelError || _groupError) ...[
            const SizedBox(height: 8),
            const Text(
              'Please choose your highest exam and group.',
              style: TextStyle(color: AppColors.error, fontSize: 12.5),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBatchYearSelector() {
    return GlassCard(
      padding: const EdgeInsets.all(4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: Row(
              children: [
                const Icon(
                  Icons.school_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Exam Year',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          YearSelector(
            selectedYear: int.parse(_batchYear),
            onYearSelected: (year) {
              HapticFeedback.selectionClick();
              setState(() {
                _batchYear = year.toString();
              });
            },
            minYear: AppConstants.minBatchYear,
            maxYear: DateTime.now().year + 5,
          ),
        ],
      ),
    );
  }

  Widget _buildPermanentAddressFields() {
    return Column(
      children: [
        _buildTextField(
          label: 'Village / Area',
          hint: 'e.g. Kazirchar',
          icon: Icons.holiday_village_rounded,
          value: _permVillage,
          onChanged: (value) => setState(() => _permVillage = value),
          textCapitalization: TextCapitalization.words,
        ),
        const SizedBox(height: 12),
        _buildTextField(
          label: 'Union / Municipality',
          hint: 'e.g. Gopinathpur Union',
          icon: Icons.account_tree_outlined,
          value: _permUnion,
          onChanged: (value) => setState(() => _permUnion = value),
          textCapitalization: TextCapitalization.words,
        ),
        const SizedBox(height: 12),
        _buildTextField(
          label: 'Upazila / Thana',
          hint: 'e.g. Sadar',
          icon: Icons.location_city_rounded,
          value: _permUpazila,
          onChanged: (value) => setState(() => _permUpazila = value),
          textCapitalization: TextCapitalization.words,
        ),
        const SizedBox(height: 12),
        _buildTextField(
          label: 'District',
          hint: 'e.g. Kishoreganj',
          icon: Icons.map_outlined,
          value: _permDistrict,
          onChanged: (value) => setState(() => _permDistrict = value),
          textCapitalization: TextCapitalization.words,
        ),
      ],
    );
  }

  Widget _buildCurrentAddressField() {
    return _buildTextField(
      label: 'Where you live now',
      hint: 'e.g. Mirpur, Dhaka',
      icon: Icons.location_on_rounded,
      value: _currentAddress,
      onChanged: (value) => setState(() => _currentAddress = value),
      textCapitalization: TextCapitalization.words,
      maxLines: 2,
    );
  }

  Widget _buildProfessionalFields() {
    return Column(
      children: [
        _buildTextField(
          label: 'Current Position',
          hint: 'e.g. Software Engineer, Student',
          icon: Icons.work_rounded,
          value: _position,
          onChanged: (value) => setState(() => _position = value),
          textCapitalization: TextCapitalization.words,
        ),
        const SizedBox(height: 12),
        _buildTextField(
          label: 'Currently Doing *',
          hint: 'Describe what you are currently doing',
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Currently Doing is required';
            }
            return null;
          },
          icon: Icons.description_rounded,
          value: _currentlyDoing,
          onChanged: (value) => setState(() => _currentlyDoing = value),
          textCapitalization: TextCapitalization.sentences,
          maxLines: 3,
        ),
      ],
    );
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    required IconData icon,
    required String value,
    required ValueChanged<String> onChanged,
    TextInputType? keyboardType,
    TextCapitalization textCapitalization = TextCapitalization.none,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return _ModernTextField(
      label: label,
      hint: hint,
      icon: icon,
      value: value,
      onChanged: onChanged,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      maxLines: maxLines,
      validator: validator,
    );
  }

  Widget _buildSubmitButton() {
    return GradientButton(
      text: _isEditing ? 'Save Changes' : 'Add Alumni',
      icon: _isEditing ? Icons.check_rounded : Icons.add_rounded,
      isLoading: _isLoading,
      onPressed: _submitForm,
    );
  }

  Future<void> _submitForm() async {
    FocusScope.of(context).unfocus();
    final formOk = _formKey.currentState!.validate();
    final educationMissing = _examLevel.isEmpty || _group.isEmpty;
    if (!formOk || _bloodGroup == null || educationMissing) {
      setState(() {
        _bloodGroupError = _bloodGroup == null;
        _examLevelError = _examLevel.isEmpty;
        _groupError = _group.isEmpty;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _bloodGroup == null
                ? 'Please choose your blood group'
                : educationMissing
                    ? 'Please choose your highest exam and group'
                    : 'Please fill in all required fields',
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    _formKey.currentState!.save();

    setState(() {
      _isLoading = true;
    });

    final existing = widget.existing;
    final oldPhotoUrl = existing?.photoUrl;
    String? newPhotoUrl = oldPhotoUrl;
    String? uploadedPhotoUrl;

    try {
      // Upload the picked photo first, so a failed upload never saves a bad link.
      if (_pickedBytes != null) {
        final userId = Supabase.instance.client.auth.currentUser?.id;
        if (userId == null || userId.isEmpty) {
          throw Exception('Please sign in again to add a photo.');
        }
        uploadedPhotoUrl = await AvatarStorage.upload(
          bytes: _pickedBytes!,
          userId: userId,
          extension: _photoExtension,
        );
        newPhotoUrl = uploadedPhotoUrl;
      } else if (_removePhoto) {
        newPhotoUrl = null;
      }

      final now = DateTime.now();
      final addressParts = [
        _permVillage.trim(),
        _permUnion.trim(),
        _permUpazila.trim(),
        _permDistrict.trim(),
      ].where((part) => part.isNotEmpty).toList();
      final permanentAddress = addressParts.isNotEmpty
          ? addressParts.join(', ')
          : (existing?.permanentAddress ?? '');
      final savedPhone = Phone.storageString(_phoneCountry, _phone);

      if (existing != null) {
        final updated = Alumni(
          id: existing.id,
          name: _name,
          phone: savedPhone,
          currentAddress: _currentAddress.trim(),
          permanentAddress: permanentAddress,
          permVillage: _permVillage.trim(),
          permUnion: _permUnion.trim(),
          permUpazila: _permUpazila.trim(),
          permDistrict: _permDistrict.trim(),
          position: _position.trim(),
          currentlyDoing: _currentlyDoing.trim(),
          examLevel: _examLevel,
          group: _group,
          batchYear: _batchYear,
          bloodGroup: _bloodGroup,
          photoUrl: newPhotoUrl,
          ownerId: existing.ownerId,
          createdAt: existing.createdAt,
          updatedAt: now,
        );
        // Updates the detail screen and the cached list in one step.
        await context.read<AlumniDetailProvider>().updateAlumni(updated);
        if (mounted) {
          await context.read<AlumniListProvider>().loadAlumni();
        }
      } else {
        final alumni = Alumni(
          id: '',
          name: _name,
          phone: savedPhone,
          currentAddress: _currentAddress.trim(),
          permanentAddress: permanentAddress,
          permVillage: _permVillage.trim(),
          permUnion: _permUnion.trim(),
          permUpazila: _permUpazila.trim(),
          permDistrict: _permDistrict.trim(),
          position: _position.trim(),
          currentlyDoing: _currentlyDoing.trim(),
          examLevel: _examLevel,
          group: _group,
          batchYear: _batchYear,
          bloodGroup: _bloodGroup,
          photoUrl: newPhotoUrl,
          createdAt: now,
          updatedAt: now,
        );

        await context.read<AlumniListProvider>().addAlumni(alumni);
      }

      // The new record is saved; the replaced or removed file can go now.
      if (oldPhotoUrl != null &&
          oldPhotoUrl.isNotEmpty &&
          oldPhotoUrl != newPhotoUrl) {
        await AvatarStorage.remove(oldPhotoUrl);
      }

      if (mounted) {
        HapticFeedback.heavyImpact();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing
                  ? 'Alumni updated successfully!'
                  : 'Alumni added successfully!',
            ),
            backgroundColor: AppColors.success,
          ),
        );
        context.pop();
      }
    } catch (e) {
      // Do not leave an unused upload behind if saving the record failed.
      if (uploadedPhotoUrl != null) {
        await AvatarStorage.remove(uploadedPhotoUrl);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error: ${e.toString().replaceFirst("Exception: ", "")}',
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}

/// Loads the record and opens the form in edit mode.
class EditAlumniScreen extends StatefulWidget {
  final String alumniId;

  const EditAlumniScreen({super.key, required this.alumniId});

  @override
  State<EditAlumniScreen> createState() => _EditAlumniScreenState();
}

class _EditAlumniScreenState extends State<EditAlumniScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<AlumniDetailProvider>();
      if (provider.alumni?.id != widget.alumniId && !provider.isLoading) {
        provider.loadAlumni(widget.alumniId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AlumniDetailProvider>();
    final alumni = provider.alumni;
    if (alumni != null && alumni.id == widget.alumniId) {
      return AddAlumniScreen(existing: alumni);
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Alumni')),
      body: Center(
        child: provider.hasError
            ? Padding(
                padding: const EdgeInsets.all(24),
                child: Text(provider.error, textAlign: TextAlign.center),
              )
            : const CircularProgressIndicator(color: AppColors.primary),
      ),
    );
  }
}

class _ModernTextField extends StatefulWidget {
  final String label;
  final String hint;
  final IconData icon;
  final String value;
  final ValueChanged<String> onChanged;
  final String? Function(String?)? validator;
  final void Function(String?)? onSaved;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final int maxLines;

  const _ModernTextField({
    required this.label,
    required this.hint,
    required this.icon,
    required this.value,
    required this.onChanged,
    this.validator,
    this.onSaved,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.maxLines = 1,
  });

  @override
  State<_ModernTextField> createState() => _ModernTextFieldState();
}

class _ModernTextFieldState extends State<_ModernTextField> {
  late TextEditingController _controller;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(_ModernTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _controller.text) {
      _controller.text = widget.value;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Focus(
      onFocusChange: (focused) {
        setState(() {
          _isFocused = focused;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: _isFocused
              ? LinearGradient(
                  colors: [
                    AppColors.primaryStart.withValues(alpha: 0.1),
                    AppColors.primaryEnd.withValues(alpha: 0.1),
                  ],
                )
              : null,
          border: Border.all(
            color: _isFocused
                ? AppColors.primary
                : (isDark ? AppColors.darkDivider : AppColors.lightDivider),
            width: _isFocused ? 2 : 1,
          ),
          boxShadow: _isFocused
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: TextFormField(
          controller: _controller,
          onChanged: widget.onChanged,
          validator: widget.validator,
          onSaved: widget.onSaved,
          keyboardType: widget.keyboardType,
          textCapitalization: widget.textCapitalization,
          maxLines: widget.maxLines,
          style: Theme.of(context).textTheme.bodyLarge,
          decoration: InputDecoration(
            labelText: widget.label,
            hintText: widget.hint,
            prefixIcon: Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _isFocused
                    ? AppColors.primary.withValues(alpha: 0.1)
                    : (isDark
                        ? AppColors.darkSurfaceVariant
                        : AppColors.lightSurfaceVariant),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                widget.icon,
                color: _isFocused
                    ? AppColors.primary
                    : (isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary),
                size: 20,
              ),
            ),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            errorBorder: InputBorder.none,
            focusedErrorBorder: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
        ),
      ),
    );
  }
}
