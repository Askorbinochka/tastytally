import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../database/user_repository.dart';
import '../models/user.dart';
import '../theme/app_colors.dart';
import '../widgets/app_text_field.dart';
import '../widgets/user_avatar.dart';

class EditProfileScreen extends StatefulWidget {
  final User user;

  const EditProfileScreen({super.key, required this.user});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _bioController;
  String? _avatarPath;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _emailController = TextEditingController(text: widget.user.email);
    _bioController = TextEditingController(text: widget.user.bio ?? '');
    _avatarPath = widget.user.avatarPath;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _pickAvatar() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    final dir = await getApplicationDocumentsDirectory();
    final folder = Directory(p.join(dir.path, 'avatars'));
    await folder.create(recursive: true);

    final fileName =
        '${DateTime.now().millisecondsSinceEpoch}${p.extension(picked.path)}';
    final saved = await File(picked.path).copy(p.join(folder.path, fileName));

    if (!mounted) return;
    setState(() => _avatarPath = saved.path);
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();

    if (name.isEmpty) {
      _showMessage('Введіть імʼя');
      return;
    }
    if (!email.contains('@')) {
      _showMessage('Введіть коректний email');
      return;
    }

    setState(() => _saving = true);
    final updated = await UserRepository.instance.updateProfile(
      widget.user,
      name: name,
      email: email,
      bio: _bioController.text,
      avatarPath: _avatarPath,
    );
    if (!mounted) return;
    setState(() => _saving = false);

    if (updated == null) {
      _showMessage('Цей email уже використовується');
      return;
    }
    Navigator.pop(context, updated); // повертаємо оновленого користувача
  }

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: AppColors.cardBorder),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        IconButton(
                          icon: Icon(Icons.arrow_back,
                              color: AppColors.primaryBrown),
                          onPressed: () => Navigator.pop(context),
                        ),
                        Text(
                          'Редагувати профіль',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryBrown,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Фото профілю
                    Center(
                      child: GestureDetector(
                        onTap: _pickAvatar,
                        child: Stack(
                          children: [
                            UserAvatar(
                              name: _nameController.text,
                              path: _avatarPath,
                              radius: 50,
                            ),
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: CircleAvatar(
                                radius: 16,
                                backgroundColor: AppColors.button,
                                child: const Icon(Icons.photo_camera,
                                    size: 16, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (_avatarPath != null)
                      Center(
                        child: TextButton(
                          onPressed: () => setState(() => _avatarPath = null),
                          child: Text(
                            'Прибрати фото',
                            style: TextStyle(color: AppColors.subtitleBrown),
                          ),
                        ),
                      ),
                    const SizedBox(height: 16),

                    AppTextField(
                      label: 'Імʼя',
                      hint: 'Ваше імʼя',
                      controller: _nameController,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Email',
                      hint: 'email@domain.com',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 16),

                    Text(
                      'Про себе',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.primaryBrown,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _bioController,
                      minLines: 2,
                      maxLines: 4,
                      maxLength: 120,
                      decoration: InputDecoration(
                        hintText: 'Люблю готувати десерти',
                        hintStyle:
                            TextStyle(color: AppColors.hint, fontSize: 14),
                        filled: true,
                        fillColor: Colors.white,
                        enabledBorder: border,
                        focusedBorder: border.copyWith(
                          borderSide: BorderSide(color: AppColors.button),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.button,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: _saving ? null : _save,
                  child: const Text('Зберегти'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}