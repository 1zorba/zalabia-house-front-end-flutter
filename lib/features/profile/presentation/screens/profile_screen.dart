import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:zalabia_house/core/theme/app_text_styles.dart';
import 'package:zalabia_house/core/widgets/app_button.dart';

import 'package:zalabia_house/features/auth/logic/cubit/auth_cubit.dart';
import 'package:zalabia_house/features/auth/logic/cubit/auth_state.dart';

import 'package:zalabia_house/features/profile/presentation/screens/edit_profile_screen.dart';
 
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('حسابي'), centerTitle: true),
      body: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          final user = state.user;

          if (user == null) {
            return const Center(child: Text('لا توجد بيانات مستخدم متاحة.'));
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _ProfileHeader(
                name: user.name,
                email: user.email,
                isActive: user.isActive,
              ),

              const SizedBox(height: 28),

              _SectionTitle(title: 'البيانات الشخصية'),

              const SizedBox(height: 14),

              _ProfileInfoTile(
                title: 'الاسم',
                value: user.name,
                icon: Icons.person_outline,
              ),

              _ProfileInfoTile(
                title: 'البريد الإلكتروني',
                value: user.email,
                icon: Icons.email_outlined,
              ),

              _ProfileInfoTile(
                title: 'رقم الهاتف',
                value: user.phone,
                icon: Icons.phone_outlined,
              ),

              _ProfileInfoTile(
                title: 'حالة الحساب',
                value: user.isActive ? 'نشط' : 'غير نشط',
                icon: Icons.verified_user_outlined,
                valueColor: user.isActive ? Colors.green : Colors.red,
              ),

              const SizedBox(height: 28),

              _SectionTitle(title: 'إدارة الحساب'),

              const SizedBox(height: 14),

              AppButton(
                title: 'تعديل البيانات',
                icon: Icons.edit_outlined,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const EditProfileScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),
              AppButton(
                title: 'نقاطي',
                icon: Icons.stars_outlined,
                onPressed: () {
                  // Navigator.push(
                  //   context,
                  //   MaterialPageRoute(builder: (_) => const PointsScreen()),
                  // );
                },
              ),

              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }
}

// ======================================================
// Profile Header
// ======================================================

class _ProfileHeader extends StatelessWidget {
  final String name;
  final String email;
  final bool isActive;

  const _ProfileHeader({
    required this.name,
    required this.email,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: theme.colorScheme.primary,
            child: Icon(
              Icons.person_outline,
              size: 38,
              color: theme.colorScheme.onPrimary,
            ),
          ),

          const SizedBox(height: 14),

          Text(
            name,
            textAlign: TextAlign.center,
            style: AppTextStyles.titleLarge.copyWith(
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            email,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium.copyWith(
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),

          const SizedBox(height: 14),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: isActive
                  ? Colors.green.withValues(alpha: 0.12)
                  : Colors.red.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              isActive ? 'حساب نشط' : 'حساب غير نشط',
              style: theme.textTheme.labelMedium?.copyWith(
                color: isActive ? Colors.green : Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ======================================================
// Section Title
// ======================================================

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: AppTextStyles.titleMedium.copyWith(
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}

// ======================================================
// Profile Info Tile
// ======================================================

class _ProfileInfoTile extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color? valueColor;

  const _ProfileInfoTile({
    required this.title,
    required this.value,
    required this.icon,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: theme.dividerColor.withValues(alpha: 0.3)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        leading: Icon(icon, color: theme.colorScheme.primary, size: 24),
        title: Text(
          title,
          style: AppTextStyles.bodySmall.copyWith(color: theme.hintColor),
        ),
        subtitle: Text(
          value,
          style: AppTextStyles.titleMedium.copyWith(
            color: valueColor ?? theme.colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}
