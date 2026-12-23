import 'package:flutter/material.dart';
import 'package:zalabia_house/core/theme/app_colors.dart';

class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Logo
        Container(
          width: 190,
          height: 190,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.surface,
            border: Border.all(
              color: AppColors.gold.withValues(alpha: 0.55),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.12),
                blurRadius: 30,
                spreadRadius: 3,
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Image.asset(
              'assets/images/logo1.png',
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return Icon(
                  Icons.storefront_rounded,
                  size: 65,
                  color: colors.primary,
                );
              },
            ),
          ),
        ),

        const SizedBox(height: 28),

        // Brand Name
        Text(
          'بيت الزلابيا والبرعي',
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w900,
            fontSize: 25,
            color: colors.onSurface,
            height: 1.5,
            letterSpacing: 0.2,
          ),
        ),

        const SizedBox(height: 10),

        // Decorative Divider
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(width: 35, height: 1.5, color: AppColors.primary),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Icon(
                Icons.fire_truck_sharp,
                color: AppColors.gold,
                size: 18,
              ),
            ),
            Container(width: 35, height: 1.5, color: AppColors.primary),
          ],
        ),

        const SizedBox(height: 14),

        Text(
          'مرحباً بعودتك!',
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: colors.primary,
          ),
        ),

        const SizedBox(height: 6),

        Text(
          'سجّل الدخول للمتابعة والاستمتاع بتجربتك',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
            fontSize: 13,
            height: 1.7,
          ),
        ),
      ],
    );
  }
}
