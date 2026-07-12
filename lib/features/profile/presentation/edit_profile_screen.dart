import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/utils/validators.dart';
import '../../../repositories/auth_repository.dart';
import '../../../repositories/user_repository.dart';
import '../../../services/storage_service.dart';
import 'camera_capture_screen.dart';

enum _PhotoSource { gallery, camera }

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  late final TextEditingController _name;
  late final TextEditingController _bio;
  late final TextEditingController _skills;
  late final TextEditingController _linkedIn;
  late final TextEditingController _github;
  late final TextEditingController _portfolio;
  late final TextEditingController _phone;

  bool _saving = false;
  bool _uploading = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(currentAppUserProvider).value;
    _name = TextEditingController(text: user?.fullName ?? '');
    _bio = TextEditingController(text: user?.bio ?? '');
    _skills = TextEditingController(text: (user?.skills ?? []).join(', '));
    _linkedIn = TextEditingController(text: user?.linkedIn ?? '');
    _github = TextEditingController(text: user?.github ?? '');
    _portfolio = TextEditingController(text: user?.portfolioUrl ?? '');
    _phone = TextEditingController(text: user?.phone ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _bio.dispose();
    _skills.dispose();
    _linkedIn.dispose();
    _github.dispose();
    _portfolio.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _uploadPickedImage(XFile image) async {
    try {
      setState(() => _uploading = true);
      final user = ref.read(currentAppUserProvider).value;
      if (user == null) return;

      final extension = _imageExtension(image);
      final url = await ref.read(storageServiceProvider).uploadImage(
            path: 'users/${user.uid}/profile_photo.$extension',
            image: image,
          );

      await ref.read(userRepositoryProvider).updateProfile(
            user.copyWith(photoUrl: url),
          );
      ref.invalidate(currentAppUserProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile photo updated successfully')),
        );
      }
    } on FirebaseException catch (e) {
      if (mounted) {
        final message = switch (e.code) {
          'unauthorized' || 'permission-denied' =>
            'You do not have permission to upload this photo.',
          'object-not-found' =>
            'Photo upload failed. Check that Firebase Storage is enabled and storage rules are deployed.',
          _ => 'Failed to upload photo: ${e.message ?? e.code}',
        };
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to upload photo: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  String _imageExtension(XFile image) {
    final lowerPath = image.path.toLowerCase();
    if (lowerPath.endsWith('.png')) return 'png';
    if (lowerPath.endsWith('.webp')) return 'webp';
    if (lowerPath.endsWith('.gif')) return 'gif';
    return 'jpg';
  }

  Future<void> _pickFromGallery() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (image == null || !mounted) return;
    await _uploadPickedImage(image);
  }

  Future<void> _takePhoto() async {
    final image = await Navigator.of(context).push<XFile>(
      MaterialPageRoute(builder: (_) => const CameraCaptureScreen()),
    );
    if (image == null || !mounted) return;
    await _uploadPickedImage(image);
  }

  Future<void> _choosePhotoSource() async {
    final source = await showModalBottomSheet<_PhotoSource>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Upload image'),
              onTap: () => Navigator.pop(sheetContext, _PhotoSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a photo'),
              onTap: () => Navigator.pop(sheetContext, _PhotoSource.camera),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );

    if (source == null || !mounted) return;
    if (source == _PhotoSource.gallery) {
      await _pickFromGallery();
    } else {
      await _takePhoto();
    }
  }

  Future<void> _save() async {
    final user = ref.read(currentAppUserProvider).value;
    if (user == null) return;

    setState(() => _saving = true);
    try {
      await ref.read(userRepositoryProvider).updateProfile(user.copyWith(
            fullName: _name.text.trim(),
            bio: _bio.text.trim(),
            skills: _skills.text
                .split(',')
                .map((e) => e.trim())
                .where((e) => e.isNotEmpty)
                .toList(),
            linkedIn: _linkedIn.text.trim(),
            github: _github.text.trim(),
            portfolioUrl: _portfolio.text.trim(),
            phone: _phone.text.trim(),
          ));
      ref.invalidate(currentAppUserProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully')),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentAppUserProvider).value;
    final theme = Theme.of(context);

    return Scaffold(
      key: const Key('edit_profile_screen'),
      appBar: AppBar(
        title: const Text('Edit Profile'),
        actions: [
          if (!_saving && !_uploading)
            TextButton(
              key: const Key('save_button'),
              onPressed: _save,
              child: const Text('Save'),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Stack(
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: theme.colorScheme.surfaceContainerHighest,
                    ),
                    child: ClipOval(
                      child: user?.photoUrl != null
                          ? CachedNetworkImage(
                              imageUrl: user!.photoUrl!,
                              width: 120,
                              height: 120,
                              fit: BoxFit.cover,
                              placeholder: (_, __) => Icon(Icons.person,
                                  size: 60, color: theme.colorScheme.outline),
                              errorWidget: (_, __, ___) => Icon(Icons.person,
                                  size: 60, color: theme.colorScheme.outline),
                            )
                          : Icon(Icons.person,
                              size: 60, color: theme.colorScheme.outline),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: _uploading
                            ? SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      theme.colorScheme.onPrimary),
                                ),
                              )
                            : const Icon(Icons.camera_alt, color: Colors.white),
                        onPressed: _uploading ? null : _choosePhotoSource,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const _SectionHeader(
                title: 'Personal Information', icon: Icons.person),
            const SizedBox(height: 16),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Full Name',
                prefixIcon: Icon(Icons.person_outline),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                prefixIcon: Icon(Icons.phone),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _bio,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Bio',
                hintText: 'Tell us about yourself...',
                prefixIcon: Icon(Icons.info_outline),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            const _SectionHeader(title: 'Skills', icon: Icons.psychology),
            const SizedBox(height: 16),
            TextFormField(
              controller: _skills,
              decoration: const InputDecoration(
                labelText: 'Skills',
                hintText: 'e.g., Flutter, Firebase, UI Design',
                helperText: 'Separate skills with commas',
                prefixIcon: Icon(Icons.star_outline),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            const _SectionHeader(title: 'Links', icon: Icons.link),
            const SizedBox(height: 16),
            TextFormField(
              controller: _portfolio,
              decoration: const InputDecoration(
                labelText: 'Portfolio URL',
                hintText: 'https://your-portfolio.com',
                prefixIcon: Icon(Icons.web),
                border: OutlineInputBorder(),
              ),
              validator: Validators.url,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _linkedIn,
              decoration: const InputDecoration(
                labelText: 'LinkedIn Profile',
                hintText: 'https://linkedin.com/in/your-profile',
                prefixIcon: Icon(Icons.work_outline),
                border: OutlineInputBorder(),
              ),
              validator: Validators.url,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _github,
              decoration: const InputDecoration(
                labelText: 'GitHub Profile',
                hintText: 'https://github.com/your-username',
                prefixIcon: Icon(Icons.code),
                border: OutlineInputBorder(),
              ),
              validator: Validators.url,
            ),
            const SizedBox(height: 32),
            if (_saving)
              const Center(child: CircularProgressIndicator())
            else
              FilledButton(
                onPressed: _save,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child:
                    const Text('Save Changes', style: TextStyle(fontSize: 16)),
              ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;

  const _SectionHeader({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, color: theme.colorScheme.primary, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}
