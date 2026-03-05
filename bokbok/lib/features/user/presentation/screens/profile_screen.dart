import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../auth/data/models/user_model.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ProfileBloc>().add(LoadProfile());
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileBloc, ProfileState>(
      listener: (context, state) {
        if (state is ProfileLogout) {
          context.go('/login');
        }
        if (state is ProfileError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.surface,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
              onPressed: () => context.pop(),
            ),
            title: Text(
              'Profile',
              style: AppTextStyles.h3.copyWith(color: AppColors.textPrimary),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.settings, color: AppColors.textPrimary),
                onPressed: () => context.push('/settings'),
              ),
            ],
          ),
          body: _buildBody(state),
        );
      },
    );
  }

  Widget _buildBody(ProfileState state) {
    if (state is ProfileLoading || state is ProfileInitial) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (state is ProfileError && state.user == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: AppColors.error, size: 64),
            const SizedBox(height: 16),
            Text('Failed to load profile', style: AppTextStyles.h3),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => context.read<ProfileBloc>().add(LoadProfile()),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    UserModel user;
    bool isUpdating = false;
    
    if (state is ProfileLoaded) {
      user = state.user;
    } else if (state is ProfileUpdating) {
      user = state.user;
      isUpdating = true;
    } else if (state is ProfileError && state.user != null) {
      user = state.user!;
    } else {
      return const Center(child: Text('Unknown state'));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Avatar
          Stack(
            children: [
              CircleAvatar(
                radius: 60,
                backgroundColor: AppColors.primary,
                backgroundImage: user.avatarUrl != null
                    ? CachedNetworkImageProvider(user.avatarUrl!)
                    : null,
                child: user.avatarUrl == null
                    ? Text(
                        user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                        style: const TextStyle(
                          fontSize: 40,
                          color: Colors.white,
                        ),
                      )
                    : null,
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: GestureDetector(
                  onTap: isUpdating ? null : _pickImage,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: isUpdating
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 20,
                          ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),

          // Info cards
          _buildInfoTile(
            icon: Icons.person,
            label: 'Name',
            value: user.name,
            onTap: () => _showEditDialog('name', user.name),
          ),
          _buildInfoTile(
            icon: Icons.info_outline,
            label: 'About',
            value: user.about ?? 'No about text',
            onTap: () => _showEditDialog('about', user.about ?? ''),
          ),
          _buildInfoTile(
            icon: Icons.phone,
            label: 'Phone',
            value: user.phone,
            isEditable: false,
          ),
          _buildInfoTile(
            icon: Icons.email_outlined,
            label: 'Email',
            value: user.email ?? 'No email',
            onTap: () => _showEditDialog('email', user.email ?? ''),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String label,
    required String value,
    VoidCallback? onTap,
    bool isEditable = true,
  }) {
    return Card(
      color: AppColors.surface,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: AppColors.primary),
        title: Text(
          label,
          style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
        ),
        subtitle: Text(
          value,
          style: AppTextStyles.body1.copyWith(color: AppColors.textPrimary),
        ),
        trailing: isEditable && onTap != null
            ? const Icon(Icons.edit, color: AppColors.textSecondary, size: 20)
            : null,
      ),
    );
  }

  void _showEditDialog(String field, String currentValue) {
    final controller = TextEditingController(text: currentValue);
    final title = field == 'name' ? 'Edit Name' : 'Edit ${field[0].toUpperCase()}${field.substring(1)}';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(title, style: AppTextStyles.h3),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: AppTextStyles.body1.copyWith(color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'Enter $field',
            hintStyle: AppTextStyles.body1.copyWith(color: AppColors.textHint),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: AppTextStyles.button.copyWith(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              final newValue = controller.text.trim();
              if (newValue.isNotEmpty && newValue != currentValue) {
                if (field == 'name') {
                  this.context.read<ProfileBloc>().add(UpdateProfile(name: newValue));
                } else if (field == 'about') {
                  this.context.read<ProfileBloc>().add(UpdateProfile(about: newValue));
                } else if (field == 'email') {
                  this.context.read<ProfileBloc>().add(UpdateProfile(email: newValue));
                }
              }
              Navigator.pop(context);
            },
            child: Text('Save', style: AppTextStyles.button.copyWith(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      context.read<ProfileBloc>().add(UpdateAvatar(image.path));
    }
  }
}
