import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/models/user_model.dart';
import '../../data/user_repository.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  final UserModel currentUser;
  const EditProfileScreen({super.key, required this.currentUser});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _phoneController = TextEditingController();
  final _nameController = TextEditingController();
  final _vehicleModelController = TextEditingController();
  final _plateNumberController = TextEditingController();

  String _selectedVehicleType = 'Bike';
  File? _profileImage;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _phoneController.text = widget.currentUser.phone;
    _nameController.text = widget.currentUser.name ?? '';

    if (widget.currentUser.vehicle != null) {
      _selectedVehicleType = widget.currentUser.vehicle!.type;
      _vehicleModelController.text = widget.currentUser.vehicle!.modelName;
      _plateNumberController.text = widget.currentUser.vehicle!.plateNumber;
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _nameController.dispose();
    _vehicleModelController.dispose();
    _plateNumberController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile =
    await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (pickedFile != null) {
      setState(() => _profileImage = File(pickedFile.path));
    }
  }

  void _updateProfile() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('Name cannot be empty'),
        backgroundColor: RideMateTheme.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
      return;
    }

    setState(() => _isLoading = true);

    try {
      VehicleModel? vehicle = widget.currentUser.vehicle;
      if (widget.currentUser.userType == 'driver') {
        vehicle = VehicleModel(
          type: _selectedVehicleType,
          modelName: _vehicleModelController.text.trim(),
          plateNumber: _plateNumberController.text.trim(),
        );
      }

      await ref.read(userRepositoryProvider).updateUserProfile(
        widget.currentUser.uid,
        name: _nameController.text.trim(),
        profileImage: _profileImage,
        vehicle: vehicle,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Text('Profile updated successfully!'),
          backgroundColor: RideMateTheme.success,
          behavior: SnackBarBehavior.floating,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ));
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDriver = widget.currentUser.userType == 'driver';
    final hasPhoto = widget.currentUser.profilePhotoUrl != null &&
        widget.currentUser.profilePhotoUrl!.isNotEmpty;

    ImageProvider? currentPhoto;
    if (_profileImage != null) {
      currentPhoto = FileImage(_profileImage!);
    } else if (hasPhoto) {
      currentPhoto = CachedNetworkImageProvider(widget.currentUser.profilePhotoUrl!);
    }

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
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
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
                      child: const Icon(Icons.arrow_back_rounded,
                          color: RideMateTheme.textPrimary, size: 20),
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Edit Profile',
                            style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: RideMateTheme.textPrimary,
                                fontFamily: 'Outfit',
                                letterSpacing: -0.3)),
                        Text('Update your info anytime',
                            style: TextStyle(
                                fontSize: 12,
                                color: RideMateTheme.textSecondary,
                                fontFamily: 'Outfit')),
                      ],
                    ),
                  ),
                  // User type badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isDriver
                          ? RideMateTheme.warning.withOpacity(0.12)
                          : RideMateTheme.success.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      isDriver ? '🚗  Driver' : '🎒  Rider',
                      style: TextStyle(
                          color: isDriver
                              ? RideMateTheme.warning
                              : RideMateTheme.success,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Outfit'),
                    ),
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
                        onTap: _pickImage,
                        child: Stack(
                          children: [
                            Container(
                              width: 110,
                              height: 110,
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
                                  radius: 45,
                                  backgroundColor: RideMateTheme.elevated,
                                  backgroundImage: currentPhoto,
                                  child: currentPhoto == null
                                      ? const Icon(Icons.person_rounded,
                                      size: 40,
                                      color: RideMateTheme.textSecondary)
                                      : null,
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 8,
                              right: 8,
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: RideMateTheme.warning,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: RideMateTheme.primary, width: 2),
                                  boxShadow: [
                                    BoxShadow(
                                        color: RideMateTheme.warning
                                            .withOpacity(0.35),
                                        blurRadius: 10)
                                  ],
                                ),
                                child: const Icon(Icons.camera_alt_rounded,
                                    color: Colors.white, size: 15),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // New photo indicator
                    if (_profileImage != null) ...[
                      const SizedBox(height: 10),
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                            color: RideMateTheme.success.withOpacity(0.10),
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.check_circle_outline_rounded,
                                  size: 13, color: RideMateTheme.success),
                              SizedBox(width: 5),
                              Text('New photo selected',
                                  style: TextStyle(
                                      color: RideMateTheme.success,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      fontFamily: 'Outfit')),
                            ],
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 28),

                    // ── Personal Info ──
                    _SectionHeader(
                        label: 'Personal Info',
                        icon: Icons.person_outline_rounded),
                    const SizedBox(height: 14),

                    // Read-only phone
                    _InputField(
                      controller: _phoneController,
                      hint: 'Registered Phone',
                      icon: Icons.phone_locked_rounded,
                      readOnly: true,
                    ),
                    const SizedBox(height: 12),
                    _InputField(
                      controller: _nameController,
                      hint: 'Full Name',
                      icon: Icons.badge_outlined,
                    ),

                    // ── Vehicle Details (driver only) ──
                    if (isDriver) ...[
                      const SizedBox(height: 28),
                      _SectionHeader(
                          label: 'Vehicle Details',
                          icon: Icons.two_wheeler_rounded),
                      const SizedBox(height: 14),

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
                              child: Text(type,
                                  style: TextStyle(
                                      color: selected
                                          ? Colors.white
                                          : RideMateTheme.textSecondary,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                      fontFamily: 'Outfit')),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),
                      _InputField(
                        controller: _vehicleModelController,
                        hint: 'Vehicle Model',
                        icon: Icons.directions_car_outlined,
                      ),
                      const SizedBox(height: 12),
                      _InputField(
                        controller: _plateNumberController,
                        hint: 'License Plate',
                        icon: Icons.pin_rounded,
                        caps: TextCapitalization.characters,
                      ),
                    ],

                    const SizedBox(height: 32),

                    // Info note
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: RideMateTheme.surface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.info_outline_rounded,
                              color: RideMateTheme.textSecondary, size: 18),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Phone number and user type (Rider/Driver) cannot be changed.',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: RideMateTheme.textSecondary,
                                  fontFamily: 'Outfit',
                                  height: 1.5),
                            ),
                          ),
                        ],
                      ),
                    ),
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
                          color: RideMateTheme.warning.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.edit_rounded,
                            color: RideMateTheme.warning, size: 20),
                      ),
                      const SizedBox(width: 12),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Save your changes',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                  fontFamily: 'Outfit')),
                          Text('Changes take effect immediately',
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
                    onTap: _isLoading ? null : _updateProfile,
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
                            child: const Icon(Icons.save_rounded,
                                color: Colors.white, size: 20),
                          ),
                          const Expanded(
                            child: Text('Save Changes',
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