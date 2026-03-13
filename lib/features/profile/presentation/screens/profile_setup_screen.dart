import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/models/user_model.dart';
import '../../../auth/data/auth_repository.dart';
import '../../data/user_repository.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _nameController = TextEditingController();
  final _enrollmentController = TextEditingController();
  final _vehicleModelController = TextEditingController();
  final _plateNumberController = TextEditingController();

  String _selectedUserType = 'rider';
  String _selectedVehicleType = 'Bike';
  File? _profileImage;
  File? _idCardImage;
  bool _isLoading = false;

  Future<void> _pickImage(bool isProfile) async {
    final picker = ImagePicker();
    final pickedFile =
    await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (pickedFile != null) {
      setState(() {
        if (isProfile) {
          _profileImage = File(pickedFile.path);
        } else {
          _idCardImage = File(pickedFile.path);
        }
      });
    }
  }

  void _saveProfile() async {
    if (_nameController.text.trim().isEmpty ||
        _enrollmentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('Please fill all required fields'),
        backgroundColor: RideMateTheme.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
      return;
    }

    if (_selectedUserType == 'driver' &&
        (_vehicleModelController.text.trim().isEmpty ||
            _plateNumberController.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('Drivers must provide vehicle details'),
        backgroundColor: RideMateTheme.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = ref.read(authRepositoryProvider).currentUser;
      if (user == null) throw Exception('Not authenticated');

      String? idCardUrl;
      if (_idCardImage != null) {
        idCardUrl = await ref
            .read(userRepositoryProvider)
            .uploadIdCardImage(user.uid, _idCardImage!);
      }

      VehicleModel? vehicle;
      if (_selectedUserType == 'driver') {
        vehicle = VehicleModel(
          type: _selectedVehicleType,
          modelName: _vehicleModelController.text.trim(),
          plateNumber: _plateNumberController.text.trim(),
        );
      }

      final newUserProfile = UserModel(
        uid: user.uid,
        phone: user.phoneNumber ?? '',
        name: _nameController.text.trim(),
        enrollmentNumber: _enrollmentController.text.trim(),
        idCardUrl: idCardUrl,
        userType: _selectedUserType,
        role: 'student',
        vehicle: vehicle,
        createdAt: DateTime.now(),
      );

      await ref.read(userRepositoryProvider).createUserProfile(newUserProfile);

      if (_profileImage != null) {
        await ref
            .read(userRepositoryProvider)
            .updateUserProfile(user.uid, profileImage: _profileImage);
      }

      if (mounted) context.go('/home');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDriver = _selectedUserType == 'driver';

    return Scaffold(
      backgroundColor: RideMateTheme.primary,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ───────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: RideMateTheme.surface,
                      borderRadius: BorderRadius.circular(13),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 8,
                            offset: const Offset(0, 2))
                      ],
                    ),
                    child: const Icon(Icons.directions_bike_rounded,
                        color: RideMateTheme.warning, size: 22),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Setup Profile',
                            style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: RideMateTheme.textPrimary,
                                fontFamily: 'Outfit',
                                letterSpacing: -0.3)),
                        Text('One-time setup to get started',
                            style: TextStyle(
                                fontSize: 12,
                                color: RideMateTheme.textSecondary,
                                fontFamily: 'Outfit')),
                      ],
                    ),
                  ),
                  // Step indicator
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: RideMateTheme.warning.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: const Text('Step 1 of 1',
                        style: TextStyle(
                            color: RideMateTheme.warning,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'Outfit')),
                  ),
                ],
              ),
            ),

            // ── Scrollable content ────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Avatar picker ──
                    Center(
                      child: GestureDetector(
                        onTap: () => _pickImage(true),
                        child: Stack(
                          children: [
                            Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    RideMateTheme.warning.withOpacity(0.15),
                                    RideMateTheme.warning.withOpacity(0.04),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(10),
                                child: CircleAvatar(
                                  radius: 40,
                                  backgroundColor: RideMateTheme.elevated,
                                  backgroundImage: _profileImage != null
                                      ? FileImage(_profileImage!)
                                      : null,
                                  child: _profileImage == null
                                      ? const Icon(Icons.person_rounded,
                                      size: 36,
                                      color: RideMateTheme.textSecondary)
                                      : null,
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 8,
                              right: 8,
                              child: Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  color: RideMateTheme.warning,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: RideMateTheme.primary, width: 2),
                                  boxShadow: [
                                    BoxShadow(
                                        color:
                                        RideMateTheme.warning.withOpacity(0.3),
                                        blurRadius: 8)
                                  ],
                                ),
                                child: const Icon(Icons.camera_alt_rounded,
                                    color: Colors.white, size: 14),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 28),

                    // ── Section: Personal Info ──
                    _SectionHeader(
                        label: 'Personal Info',
                        icon: Icons.person_outline_rounded),
                    const SizedBox(height: 14),

                    _InputField(
                      controller: _nameController,
                      hint: 'Full Name',
                      icon: Icons.badge_outlined,
                    ),
                    const SizedBox(height: 12),
                    _InputField(
                      controller: _enrollmentController,
                      hint: 'University Roll Number',
                      icon: Icons.numbers_rounded,
                    ),

                    const SizedBox(height: 28),

                    // ── Section: Role selection ──
                    _SectionHeader(
                        label: 'How will you use RideMate?',
                        icon: Icons.swap_horiz_rounded),
                    const SizedBox(height: 14),

                    Row(
                      children: [
                        Expanded(
                          child: _RoleCard(
                            label: 'Rider',
                            subtitle: 'Find & book rides',
                            icon: Icons.person_rounded,
                            isSelected: _selectedUserType == 'rider',
                            onTap: () =>
                                setState(() => _selectedUserType = 'rider'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _RoleCard(
                            label: 'Driver',
                            subtitle: 'Offer rides & earn',
                            icon: Icons.directions_bike_rounded,
                            isSelected: _selectedUserType == 'driver',
                            onTap: () =>
                                setState(() => _selectedUserType = 'driver'),
                          ),
                        ),
                      ],
                    ),

                    // ── Driver-only: Vehicle Details ──
                    if (isDriver) ...[
                      const SizedBox(height: 28),
                      _SectionHeader(
                          label: 'Vehicle Details',
                          icon: Icons.two_wheeler_rounded),
                      const SizedBox(height: 14),

                      // Vehicle type selector chips
                      Row(
                        children: ['Bike', 'Scooter'].map((type) {
                          final selected = _selectedVehicleType == type;
                          return GestureDetector(
                            onTap: () =>
                                setState(() => _selectedVehicleType = type),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.only(right: 10),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 18, vertical: 10),
                              decoration: BoxDecoration(
                                color: selected
                                    ? RideMateTheme.warning
                                    : RideMateTheme.surface,
                                borderRadius: BorderRadius.circular(100),
                                boxShadow: selected
                                    ? [
                                  BoxShadow(
                                      color: RideMateTheme.warning
                                          .withOpacity(0.3),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4))
                                ]
                                    : [],
                              ),
                              child: Text(
                                type,
                                style: TextStyle(
                                  color: selected
                                      ? Colors.white
                                      : RideMateTheme.textSecondary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                  fontFamily: 'Outfit',
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),
                      _InputField(
                        controller: _vehicleModelController,
                        hint: 'Vehicle Model (e.g., Honda Activa)',
                        icon: Icons.directions_car_outlined,
                      ),
                      const SizedBox(height: 12),
                      _InputField(
                        controller: _plateNumberController,
                        hint: 'License Plate (e.g., UP 11 AB 1234)',
                        icon: Icons.pin_rounded,
                        caps: TextCapitalization.characters,
                      ),
                    ],

                    const SizedBox(height: 28),

                    // ── Section: Campus Verification ──
                    _SectionHeader(
                        label: 'Campus Verification',
                        icon: Icons.verified_user_rounded),
                    const SizedBox(height: 6),
                    const Text(
                      'Upload your university ID card for verification.',
                      style: TextStyle(
                          fontSize: 13,
                          color: RideMateTheme.textSecondary,
                          fontFamily: 'Outfit'),
                    ),
                    const SizedBox(height: 14),

                    GestureDetector(
                      onTap: () => _pickImage(false),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: double.infinity,
                        height: 130,
                        decoration: BoxDecoration(
                          color: RideMateTheme.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _idCardImage != null
                                ? RideMateTheme.success
                                : RideMateTheme.divider,
                            width: _idCardImage != null ? 2 : 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 12,
                                offset: const Offset(0, 4))
                          ],
                        ),
                        child: _idCardImage != null
                            ? ClipRRect(
                          borderRadius: BorderRadius.circular(19),
                          child: Stack(
                            children: [
                              Image.file(_idCardImage!,
                                  width: double.infinity,
                                  height: double.infinity,
                                  fit: BoxFit.cover),
                              Positioned(
                                top: 10,
                                right: 10,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: RideMateTheme.success,
                                    borderRadius:
                                    BorderRadius.circular(100),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.check_circle_rounded,
                                          color: Colors.white, size: 12),
                                      SizedBox(width: 4),
                                      Text('Uploaded',
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              fontFamily: 'Outfit')),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                            : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color:
                                RideMateTheme.warning.withOpacity(0.10),
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: const Icon(Icons.badge_rounded,
                                  color: RideMateTheme.warning, size: 22),
                            ),
                            const SizedBox(height: 10),
                            const Text('Tap to upload University ID Card',
                                style: TextStyle(
                                    color: RideMateTheme.textSecondary,
                                    fontSize: 13,
                                    fontFamily: 'Outfit')),
                            const SizedBox(height: 4),
                            const Text('JPG, PNG supported',
                                style: TextStyle(
                                    color: RideMateTheme.divider,
                                    fontSize: 11,
                                    fontFamily: 'Outfit')),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),

            // ── Dark Bottom Tray ──────────────────────
            Container(
              decoration: const BoxDecoration(
                color: RideMateTheme.textPrimary,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: EdgeInsets.fromLTRB(
                  24, 20, 24, MediaQuery.of(context).padding.bottom + 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: RideMateTheme.success.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.lock_outline_rounded,
                            color: RideMateTheme.success, size: 20),
                      ),
                      const SizedBox(width: 12),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Your choice is permanent',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                  fontFamily: 'Outfit')),
                          Text('Rider/Driver cannot be changed later',
                              style: TextStyle(
                                  color: Colors.white38,
                                  fontSize: 12,
                                  fontFamily: 'Outfit')),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: _isLoading ? null : _saveProfile,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      height: 56,
                      decoration: BoxDecoration(
                        color: _isLoading
                            ? RideMateTheme.warning.withOpacity(0.6)
                            : RideMateTheme.warning,
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: _isLoading
                          ? const Center(
                          child: SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2.5)))
                          : Row(
                        children: [
                          Container(
                            margin: const EdgeInsets.all(6),
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(100),
                            ),
                            child: const Icon(Icons.check_rounded,
                                color: Colors.white, size: 22),
                          ),
                          const Expanded(
                            child: Text('Complete Setup',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16,
                                    fontFamily: 'Outfit')),
                          ),
                          Container(
                            margin: const EdgeInsets.all(6),
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(100),
                            ),
                            child: const Icon(Icons.arrow_forward_rounded,
                                color: Colors.white, size: 20),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Shared sub-widgets ────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String label;
  final IconData icon;
  const _SectionHeader({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: RideMateTheme.warning.withOpacity(0.10),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, color: RideMateTheme.warning, size: 16),
        ),
        const SizedBox(width: 10),
        Text(label,
            style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: RideMateTheme.textPrimary,
                fontFamily: 'Outfit')),
      ],
    );
  }
}

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool readOnly;
  final TextCapitalization caps;

  const _InputField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.readOnly = false,
    this.caps = TextCapitalization.words,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: readOnly ? RideMateTheme.elevated : RideMateTheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: TextField(
        controller: controller,
        readOnly: readOnly,
        textCapitalization: caps,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: readOnly
              ? RideMateTheme.textSecondary
              : RideMateTheme.textPrimary,
          fontFamily: 'Outfit',
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
              color: RideMateTheme.textSecondary,
              fontWeight: FontWeight.w400,
              fontFamily: 'Outfit'),
          prefixIcon:
          Icon(icon, color: RideMateTheme.textSecondary, size: 20),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide:
            const BorderSide(color: RideMateTheme.warning, width: 2),
          ),
          filled: false,
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String label;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleCard({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? RideMateTheme.textPrimary : RideMateTheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color:
            isSelected ? RideMateTheme.warning : RideMateTheme.divider,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
            BoxShadow(
                color: RideMateTheme.warning.withOpacity(0.18),
                blurRadius: 16,
                offset: const Offset(0, 6))
          ]
              : [
            BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isSelected
                    ? RideMateTheme.warning.withOpacity(0.15)
                    : RideMateTheme.elevated,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon,
                  color: isSelected
                      ? RideMateTheme.warning
                      : RideMateTheme.textSecondary,
                  size: 22),
            ),
            const SizedBox(height: 12),
            Text(label,
                style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: isSelected ? Colors.white : RideMateTheme.textPrimary,
                    fontFamily: 'Outfit')),
            const SizedBox(height: 3),
            Text(subtitle,
                style: TextStyle(
                    fontSize: 11,
                    color: isSelected
                        ? Colors.white54
                        : RideMateTheme.textSecondary,
                    fontFamily: 'Outfit')),
            if (isSelected) ...[
              const SizedBox(height: 10),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                          color: RideMateTheme.warning,
                          shape: BoxShape.circle)),
                  const SizedBox(width: 5),
                  const Text('Selected',
                      style: TextStyle(
                          color: RideMateTheme.warning,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Outfit')),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}