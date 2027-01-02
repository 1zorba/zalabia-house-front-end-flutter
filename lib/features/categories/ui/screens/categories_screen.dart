import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:zalabia_house/core/di/injection_container.dart';
import 'package:zalabia_house/features/categories/data/models/category_model.dart';
import 'package:zalabia_house/features/categories/data/models/product_model.dart';
import 'package:zalabia_house/features/categories/logic/cubit/categories_cubit.dart';
import 'package:zalabia_house/features/categories/logic/cubit/categories_state.dart';

class _MenuPalette {
  static const background = Color(0xFF100D0B);
  static const surface = Color(0xFF181411);
  static const surfaceElevated = Color(0xFF221C17);
  static const border = Color(0x26FFFFFF);
  static const gold = Color(0xFFE5B567);
  static const goldSoft = Color(0xFFF3D7A3);
  static const textPrimary = Color(0xFFF7F4EF);
  static const textSecondary = Color(0xFFB8AEA2);
}

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<CategoriesCubit>()..getCategories(),
      child: const _CategoriesView(),
    );
  }
}

class _CategoriesView extends StatelessWidget {
  const _CategoriesView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: _MenuPalette.background,
      appBar: const _EditorialGlassAppBar(title: 'قائمة المنتجات'),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _SubtleAmbientBackdrop(),
          SafeArea(
            bottom: false,
            child: BlocBuilder<CategoriesCubit, CategoriesState>(
              builder: (context, state) {
                if (state is CategoriesLoading) {
                  return const _LoadingState();
                }

                if (state is CategoriesError) {
                  return _ErrorView(
                    message: state.message,
                    onRetry: () {
                      context.read<CategoriesCubit>().getCategories();
                    },
                  );
                }

                if (state is CategoriesSuccess) {
                  if (state.categories.isEmpty) {
                    return const _EmptyState();
                  }

                  return _CategoriesContent(categories: state.categories);
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SubtleAmbientBackdrop extends StatelessWidget {
  const _SubtleAmbientBackdrop();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0.75, -0.85),
            radius: 1.25,
            colors: [Color(0x29E5B567), Color(0x00100D0B)],
          ),
        ),
      ),
    );
  }
}

class _EditorialGlassAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  final String title;

  const _EditorialGlassAppBar({required this.title});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 10);

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: AppBar(
          title: Text(
            title,
            style: const TextStyle(
              color: _MenuPalette.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          centerTitle: true,
          backgroundColor: _MenuPalette.background.withValues(alpha: 0.72),
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(height: 1, color: _MenuPalette.border),
          ),
        ),
      ),
    );
  }
}

class _CategoriesContent extends StatefulWidget {
  final List<CategoryModel> categories;

  const _CategoriesContent({required this.categories});

  @override
  State<_CategoriesContent> createState() => _CategoriesContentState();
}

class _CategoriesContentState extends State<_CategoriesContent> {
  int _selectedIndex = 0;

  @override
  void didUpdateWidget(covariant _CategoriesContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_selectedIndex >= widget.categories.length) {
      _selectedIndex = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedCategory = widget.categories[_selectedIndex];

    return RefreshIndicator(
      color: _MenuPalette.gold,
      backgroundColor: _MenuPalette.surfaceElevated,
      onRefresh: () => context.read<CategoriesCubit>().getCategories(),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 18, bottom: 12),
              child: _CategoryCirclesBar(
                categories: widget.categories,
                selectedIndex: _selectedIndex,
                onSelect: (index) {
                  setState(() => _selectedIndex = index);
                },
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
              child: Row(
                children: [
                  Container(
                    width: 3,
                    height: 18,
                    margin: const EdgeInsets.only(left: 10),
                    decoration: BoxDecoration(
                      color: _MenuPalette.gold,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      selectedCategory.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _MenuPalette.textPrimary,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    '${selectedCategory.products.length} منتجات',
                    style: const TextStyle(
                      color: _MenuPalette.textSecondary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (selectedCategory.products.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                child: Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: _MenuPalette.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: _MenuPalette.border),
                  ),
                  child: const Text(
                    'لا توجد منتجات في هذه الفئة حالياً',
                    style: TextStyle(
                      color: _MenuPalette.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 0.66,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) =>
                      _ProductCard(product: selectedCategory.products[index]),
                  childCount: selectedCategory.products.length,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CategoryCirclesBar extends StatelessWidget {
  final List<CategoryModel> categories;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  const _CategoryCirclesBar({
    required this.categories,
    required this.selectedIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 108,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = index == selectedIndex;

          return _CategoryCircleItem(
            category: category,
            isSelected: isSelected,
            onTap: () => onSelect(index),
          );
        },
      ),
    );
  }
}

class _CategoryCircleItem extends StatelessWidget {
  final CategoryModel category;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryCircleItem({
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final firstImage = category.products
        .map((p) => p.imageUrl)
        .firstWhere((url) => url != null && url.isNotEmpty, orElse: () => null);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 78,
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: 72,
              height: 72,
              padding: const EdgeInsets.all(2.5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? _MenuPalette.gold : _MenuPalette.border,
                  width: isSelected ? 2.2 : 1.1,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: _MenuPalette.gold.withValues(alpha: 0.25),
                          blurRadius: 14,
                          spreadRadius: 1,
                        ),
                      ]
                    : null,
              ),
              child: ClipOval(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                  child: Container(
                    color: isSelected
                        ? _MenuPalette.surfaceElevated
                        : _MenuPalette.surface.withValues(alpha: 0.85),
                    child: firstImage != null
                        ? Image.network(
                            firstImage,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.category_outlined,
                              color: _MenuPalette.goldSoft,
                              size: 26,
                            ),
                          )
                        : Icon(
                            Icons.category_outlined,
                            color: isSelected
                                ? _MenuPalette.gold
                                : _MenuPalette.textSecondary,
                            size: 26,
                          ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              category.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isSelected
                    ? _MenuPalette.goldSoft
                    : _MenuPalette.textSecondary,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final ProductModel product;

  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    final activeVariants = product.variants
        .where((variant) => variant.isActive)
        .toList(growable: false);

    final displayedVariants = activeVariants.take(3).toList();
    final remainingVariants = activeVariants.length - displayedVariants.length;

    final minPrice = activeVariants.isEmpty
        ? null
        : activeVariants.map((v) => v.price).reduce((a, b) => a < b ? a : b);

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          decoration: BoxDecoration(
            color: _MenuPalette.surface.withValues(alpha: 0.86),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _MenuPalette.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 108,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _ProductImage(imageUrl: product.imageUrl),
                    if (minPrice != null)
                      Positioned(
                        bottom: 8,
                        right: 8,
                        child: _StartingPriceBadge(price: minPrice),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _MenuPalette.textPrimary,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        product.description ?? 'لا يوجد وصف',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _MenuPalette.textSecondary,
                          fontSize: 11,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 7),
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: _MenuPalette.border,
                      ),
                      const SizedBox(height: 7),
                      if (activeVariants.isEmpty)
                        const Text(
                          'لا توجد أحجام متاحة',
                          style: TextStyle(
                            color: _MenuPalette.textSecondary,
                            fontSize: 11.5,
                          ),
                        )
                      else ...[
                        ...displayedVariants.map(
                          (variant) => _VariantPriceRow(
                            name: variant.name,
                            price: variant.price,
                          ),
                        ),
                        if (remainingVariants > 0)
                          Text(
                            '+ $remainingVariants خيارات أخرى',
                            style: const TextStyle(
                              color: _MenuPalette.goldSoft,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StartingPriceBadge extends StatelessWidget {
  final double price;

  const _StartingPriceBadge({required this.price});

  @override
  Widget build(BuildContext context) {
    final formatted = _formatPrice(price);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: _MenuPalette.background.withValues(alpha: 0.84),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: _MenuPalette.gold.withValues(alpha: 0.45)),
      ),
      child: Text(
        'من $formatted ريال',
        style: const TextStyle(
          color: _MenuPalette.goldSoft,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _VariantPriceRow extends StatelessWidget {
  final String name;
  final double price;

  const _VariantPriceRow({required this.name, required this.price});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3.5),
      child: Row(
        children: [
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: _MenuPalette.textSecondary,
                fontSize: 11,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '${_formatPrice(price)} ريال',
            style: const TextStyle(
              color: _MenuPalette.textPrimary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

String _formatPrice(double price) {
  return price == price.roundToDouble()
      ? price.toStringAsFixed(0)
      : price.toStringAsFixed(2);
}

class _ProductImage extends StatelessWidget {
  final String? imageUrl;

  const _ProductImage({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    if (imageUrl == null || imageUrl!.isEmpty) {
      return const _ImagePlaceholder();
    }

    return Image.network(
      imageUrl!,
      fit: BoxFit.cover,
      width: double.infinity,
      errorBuilder: (_, __, ___) => const _ImagePlaceholder(),
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          color: _MenuPalette.surfaceElevated,
          child: const Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: _MenuPalette.gold,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _MenuPalette.surfaceElevated,
      child: const Center(
        child: Icon(
          Icons.fastfood_outlined,
          size: 34,
          color: _MenuPalette.textSecondary,
        ),
      ),
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(
        color: _MenuPalette.gold,
        strokeWidth: 2.4,
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        decoration: BoxDecoration(
          color: _MenuPalette.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _MenuPalette.border),
        ),
        child: const Text(
          'لا توجد فئات متاحة حالياً',
          style: TextStyle(color: _MenuPalette.textSecondary, fontSize: 14.5),
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: _MenuPalette.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _MenuPalette.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.wifi_off_rounded,
                size: 40,
                color: _MenuPalette.gold,
              ),
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: _MenuPalette.textPrimary,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 18),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: _MenuPalette.gold,
                  foregroundColor: _MenuPalette.background,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: onRetry,
                child: const Text(
                  'إعادة المحاولة',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
