import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/auth/auth_service.dart';
import '../../core/providers/app_providers.dart';
import '../../core/widgets/sub_page_app_bar.dart';
import 'widgets/profile_form_widgets.dart';
import 'widgets/profile_photo_card.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  static const Color _royalBlue = Color(0xFF1D4ED8);
  static const Color _surfaceBg = Color(0xFFF8FAFC);

  late TextEditingController _firstNameCtrl;
  late TextEditingController _lastNameCtrl;
  late TextEditingController _usernameCtrl;
  late TextEditingController _dobCtrl;

  String _gender = 'Male';
  String _avatar = '';

  @override
  void initState() {
    super.initState();
    _firstNameCtrl = TextEditingController();
    _lastNameCtrl = TextEditingController();
    _usernameCtrl = TextEditingController();
    _dobCtrl = TextEditingController(text: '06/15/1998');
    _loadInitialValues();
  }

  void _loadInitialValues() {
    final profile = ref.read(customerProfileProvider);
    final user = ref.read(authStateProvider);
    final fullName =
        (profile.name.isNotEmpty ? profile.name : (user?.displayName ?? ''))
            .trim();
    final parts = fullName.isEmpty
        ? <String>[]
        : fullName.split(RegExp(r'\s+'));

    _firstNameCtrl.text = parts.isNotEmpty ? parts.first : '';
    _lastNameCtrl.text = parts.length > 1 ? parts.sublist(1).join(' ') : '';
    final email = profile.email.isNotEmpty
        ? profile.email
        : (user?.email ?? '');
    final emailPrefix = (email.isNotEmpty ? email : 'user').split('@').first;
    _usernameCtrl.text = profile.username.isNotEmpty
        ? profile.username
        : emailPrefix;
    _gender = profile.gender.isNotEmpty ? profile.gender : 'Male';
    _dobCtrl.text = profile.dob.isNotEmpty ? profile.dob : '06/15/1998';
    _avatar = profile.avatar;
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _usernameCtrl.dispose();
    _dobCtrl.dispose();
    super.dispose();
  }

  double get _completionProgress {
    int filled = 0;
    const total = 5;
    if (_firstNameCtrl.text.trim().isNotEmpty) filled++;
    if (_lastNameCtrl.text.trim().isNotEmpty) filled++;
    if (_usernameCtrl.text.trim().isNotEmpty) filled++;
    if (_dobCtrl.text.trim().isNotEmpty) filled++;
    if (_avatar.trim().isNotEmpty) filled++;
    return filled / total;
  }

  Future<void> _pickAvatarFrom(ImageSource source, bool isKm) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 400,
        maxHeight: 400,
        imageQuality: 75,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      setState(() {
        _avatar = 'data:image/jpeg;base64,${base64Encode(bytes)}';
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isKm
                ? 'មិនអាចបើកកាមេរ៉ា ឬវិចិត្រសាលនៅលើឧបករណ៍នេះបានទេ។'
                : 'Unable to access camera or gallery on this device.',
          ),
        ),
      );
    }
  }

  Future<void> _promptAvatarUrl(bool isKm) async {
    var urlInput = _avatar.startsWith('http') ? _avatar : '';
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          isKm ? 'បញ្ចូលតំណភ្ជាប់ URL រូបភាព' : 'Enter Profile Image URL',
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
        content: TextFormField(
          initialValue: urlInput,
          keyboardType: TextInputType.url,
          onChanged: (v) => urlInput = v,
          decoration: InputDecoration(
            hintText: 'https://example.com/avatar.jpg',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isKm ? 'បោះបង់' : 'Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _royalBlue),
            onPressed: () => Navigator.pop(ctx, urlInput.trim()),
            child: Text(isKm ? 'យល់ព្រម' : 'Apply'),
          ),
        ],
      ),
    );
    if (result != null && result.isNotEmpty) {
      setState(() => _avatar = result);
    }
  }

  Future<void> _showPhotoPickerSheet(bool isKm) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Text(
                  isKm ? 'ប្តូររូបភាពប្រវត្តិរូប' : 'Change Profile Photo',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFEFF6FF),
                  child: Icon(Icons.photo_library_outlined, color: _royalBlue),
                ),
                title: Text(
                  isKm ? 'ជ្រើសរើសពីវិចិត្រសាល' : 'Choose from Gallery',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickAvatarFrom(ImageSource.gallery, isKm);
                },
              ),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFF5F3FF),
                  child: Icon(
                    Icons.camera_alt_outlined,
                    color: Color(0xFF7C3AED),
                  ),
                ),
                title: Text(
                  isKm ? 'ថតរូបថ្មី' : 'Take a Photo',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickAvatarFrom(ImageSource.camera, isKm);
                },
              ),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFECFDF5),
                  child: Icon(Icons.link_rounded, color: Color(0xFF10B981)),
                ),
                title: Text(
                  isKm ? 'បញ្ចូលតំណភ្ជាប់ URL រូបភាព' : 'Paste Image URL',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _promptAvatarUrl(isKm);
                },
              ),
              if (_avatar.isNotEmpty)
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFFEF2F2),
                    child: Icon(Icons.delete_outline, color: Color(0xFFEF4444)),
                  ),
                  title: Text(
                    isKm ? 'លុបរូបភាពបច្ចុប្បន្ន' : 'Remove Current Photo',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFEF4444),
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    setState(() => _avatar = '');
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickDob() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(1998, 6, 15),
      firstDate: DateTime(1940),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _dobCtrl.text = DateFormat('MM/dd/yyyy').format(picked);
      });
    }
  }

  Future<void> _saveChanges() async {
    final isKm = ref.read(langProvider) == 'km';
    final existing = ref.read(customerProfileProvider);
    final fullName =
        '${_firstNameCtrl.text.trim()} ${_lastNameCtrl.text.trim()}'.trim();

    try {
      final updatedUser = await ref.read(authServiceProvider).updateProfile(
            name: fullName,
            avatarUrl: _avatar,
          );
      ref.read(authStateProvider.notifier).setUser(updatedUser);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
      return;
    }

    await ref.read(customerProfileProvider.notifier).save(
          existing.copyWith(
            name: fullName,
            avatar: _avatar,
            username: _usernameCtrl.text.trim(),
            gender: _gender,
            dob: _dobCtrl.text.trim(),
          ),
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isKm ? 'បានរក្សាទុកព័ត៌មានរួចរាល់' : 'Profile saved'),
      ),
    );
    context.go('/settings');
  }

  @override
  Widget build(BuildContext context) {
    final isKm = ref.watch(langProvider) == 'km';
    final fullName =
        '${_firstNameCtrl.text.trim()} ${_lastNameCtrl.text.trim()}'.trim();
    final displayName = fullName.isNotEmpty ? fullName : 'Localbrand User';
    final initials = displayName.isNotEmpty
        ? displayName[0].toUpperCase()
        : 'L';

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor = theme.colorScheme.surface;
    final borderColor = theme.colorScheme.outline;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: SubPageAppBar(
        title: isKm ? 'កែប្រែព័ត៌មាន' : 'Edit Information',
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton(
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFFEFF6FF),
                foregroundColor: _royalBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _saveChanges,
              child: Text(
                isKm ? 'រក្សាទុក' : 'Save',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          // Profile Photo & Completion Bar
          ProfilePhotoCard(
            avatar: _avatar,
            initials: initials,
            displayName: displayName,
            username: _usernameCtrl.text,
            progress: _completionProgress,
            isKm: isKm,
            onChangePhoto: () => _showPhotoPickerSheet(isKm),
          ),
          const SizedBox(height: 20),

          // BASIC INFORMATION
          Text(
            isKm ? 'ព័ត៌មានមូលដ្ឋាន' : 'BASIC INFORMATION',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Colors.grey.shade500,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: ProfileLabeledField(
                        label: isKm ? 'នាមខ្លួន' : 'First Name',
                        controller: _firstNameCtrl,
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ProfileLabeledField(
                        label: isKm ? 'នាមត្រកូល' : 'Last Name',
                        controller: _lastNameCtrl,
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ProfileLabeledField(
                  label: isKm ? 'ឈ្មោះអ្នកប្រើ' : 'Username',
                  controller: _usernameCtrl,
                  prefixText: '@ ',
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 14),
                Text(
                  isKm ? 'ភេទ' : 'Gender',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade700,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: ['Male', 'Female', 'Other'].map((g) {
                    final selected = _gender == g;
                    final gLabel = switch (g) {
                      'Male' => isKm ? 'ប្រុស' : 'Male',
                      'Female' => isKm ? 'ស្រី' : 'Female',
                      _ => isKm ? 'ផ្សេងៗ' : 'Other',
                    };
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: g != 'Other' ? 8 : 0),
                        child: GestureDetector(
                          onTap: () => setState(() => _gender = g),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            decoration: BoxDecoration(
                              color: selected ? _royalBlue : _surfaceBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selected
                                    ? _royalBlue
                                    : Colors.grey.shade200,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              gLabel,
                              style: TextStyle(
                                color: selected ? Colors.white : Colors.black87,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                Text(
                  isKm ? 'ថ្ងៃខែឆ្នាំកំណើត' : 'Date of Birth',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade700,
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  height: 48,
                  child: TextField(
                    controller: _dobCtrl,
                    readOnly: true,
                    onTap: _pickDob,
                    decoration: InputDecoration(
                      suffixIcon: const Icon(
                        Icons.calendar_today_outlined,
                        size: 18,
                      ),
                      filled: true,
                      fillColor: _surfaceBg,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade200),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade200),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        decoration: BoxDecoration(
          color: cardColor,
          border: Border(top: BorderSide(color: borderColor)),
        ),
        child: Row(
          children: [
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: isDark
                    ? const Color(0xFF1E293B)
                    : const Color(0xFFF1F5F9),
                foregroundColor: theme.colorScheme.onSurface,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () => setState(_loadInitialValues),
              child: Text(
                isKm ? 'កំណត់ឡើងវិញ' : 'Reset',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: _royalBlue,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: _saveChanges,
                child: Text(
                  isKm ? 'រក្សាទុកការផ្លាស់ប្តូរ' : 'Save Changes',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
