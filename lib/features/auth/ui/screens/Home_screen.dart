import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zalabia_house/core/theme/theme_cubit.dart';
import 'package:zalabia_house/features/profile/presentation/screens/profile_screen.dart';

import '../../../auth/logic/cubit/auth_cubit.dart';
import '../../../auth/logic/cubit/auth_state.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color primary = Color(0xFFD65353);
  static const Color background = Color(0xFFFFFCF9);
  static const Color textDark = Color(0xFF292524);
  static const Color textLight = Color(0xFF88817B);
  static const Color borderColor = Color(0xFFEFEAE5);

  final TextEditingController _searchController = TextEditingController();

  String _selectedCategory = 'الكل';
  int _selectedBottomIndex = 0;
  String _searchQuery = '';

  final List<String> _categories = [
    'الكل',
    'أطباق البرعي',
    'الزلابيا',
    'الفطائر والمعجنات',
    'المشروبات',
  ];

  final List<_Product> _products = [
    _Product(
      name: 'برعي ملكي باللحم',
      description: 'برعي صنعاني بلدي باللحم',
      price: 2500,
      rating: '4.9',
      category: 'أطباق البرعي',
      image: 'assets/images/products/burai_meat.jpg',
    ),
    _Product(
      name: 'زلابيا مقرمشة تقليدية',
      description: 'زلابيا ذهبية مقرمشة',
      price: 600,
      rating: '4.8',
      category: 'الزلابيا',
      image: 'assets/images/products/zalabia.jpg',
    ),
    _Product(
      name: 'برعي صنعاني بلدي',
      description: 'الطريقة الصنعانية الأصيلة',
      price: 1800,
      rating: '4.9',
      category: 'أطباق البرعي',
      image: 'assets/images/products/burai.jpg',
    ),
    _Product(
      name: 'زلابيا عدنية بالعسل',
      description: 'زلابيا بالعسل الطبيعي',
      price: 800,
      rating: '4.7',
      category: 'الزلابيا',
      image: 'assets/images/products/zalabia_honey.jpg',
    ),
  ];

  List<_Product> get _filteredProducts {
    return _products.where((product) {
      final matchesCategory =
          _selectedCategory == 'الكل' || product.category == _selectedCategory;

      final matchesSearch =
          product.name.contains(_searchQuery) ||
          product.description.contains(_searchQuery);

      return matchesCategory && matchesSearch;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: textDark,
        ),
      );
  }

  void _selectBottomItem(int index) {
    setState(() {
      _selectedBottomIndex = index;
    });

    if (index != 0) {
      const pages = ['الرئيسية', 'القائمة', 'السلة', 'حسابي'];

      _showMessage('${pages[index]} ستكون متاحة قريباً.');
    }
  }

  void _selectDrawerItem(String title) {
    Navigator.pop(context);
    _showMessage('$title ستكون متاحة قريباً.');
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, authState) {
        final user = authState.user;

        return Scaffold(
          backgroundColor: background,

          drawer: _AppDrawer(
            userName: user?.name ?? 'عميلنا العزيز',
            email: user?.email ?? '',
            onItemTap: _selectDrawerItem,
            onLogout: () {
              Navigator.pop(context);
              context.read<AuthCubit>().logout();
            },
          ),

          body: SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(),

                        const SizedBox(height: 20),

                        _buildWelcome(user?.name ?? 'عميلنا العزيز'),

                        const SizedBox(height: 16),

                        _buildSearch(),

                        const SizedBox(height: 16),

                        _buildOfferBanner(),

                        const SizedBox(height: 20),

                        _buildCategories(),

                        const SizedBox(height: 20),

                        _buildPopularHeader(),

                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),

                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: _filteredProducts.isEmpty
                      ? const SliverToBoxAdapter(
                          child: Center(
                            child: Padding(
                              padding: EdgeInsets.all(30),
                              child: Text(
                                'لا توجد منتجات مطابقة للبحث.',
                                style: TextStyle(color: textLight),
                              ),
                            ),
                          ),
                        )
                      : SliverGrid(
                          delegate: SliverChildBuilderDelegate((
                            context,
                            index,
                          ) {
                            final product = _filteredProducts[index];

                            return _ProductCard(
                              product: product,
                              onAdd: () {
                                _showMessage(
                                  'تم اختيار ${product.name}. السلة ستتاح قريباً.',
                                );
                              },
                              onTap: () {
                                _showMessage(
                                  'تفاصيل المنتج ستكون متاحة قريباً.',
                                );
                              },
                            );
                          }, childCount: _filteredProducts.length),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 14,
                                mainAxisExtent: 230,
                              ),
                        ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 20)),
              ],
            ),
          ),

          bottomNavigationBar: _buildBottomNavigation(),
        );
      },
    );
  }

  // =====================================================
  // Header
  // =====================================================

  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Builder(
                builder: (context) => IconButton(
                  onPressed: () {
                    Scaffold.of(context).openDrawer();
                  },
                  icon: const Icon(Icons.menu_rounded),
                  tooltip: 'القائمة',
                ),
              ),
              const SizedBox(width: 2),
              const Icon(Icons.location_on, color: primary, size: 20),
              const SizedBox(width: 4),
              const Expanded(
                child: Text(
                  'صنعاء، اليمن',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: textDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 8),

        const _RestaurantLogo(),

        const SizedBox(width: 8),

        IconButton(
          onPressed: () {
            _showMessage('الإشعارات ستكون متاحة قريباً.');
          },
          icon: const Icon(Icons.notifications_none_rounded),
          tooltip: 'الإشعارات',
        ),
      ],
    );
  }

  // =====================================================
  // Welcome
  // =====================================================

  Widget _buildWelcome(String userName) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconButton(
          onPressed: () {
            context.read<ThemeCubit>().toggleTheme();
          },
          icon: Icon(
            Theme.of(context).brightness == Brightness.dark
                ? Icons.light_mode_rounded
                : Icons.dark_mode_rounded,
          ),
        ),
        Text(
          'أهلاً بك، $userName ',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: textDark,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'ماذا تود أن تطلب اليوم؟',
          style: TextStyle(fontSize: 13, color: textLight),
        ),
      ],
    );
  }

  // =====================================================
  // Search
  // =====================================================

  Widget _buildSearch() {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() {
            _searchQuery = value.trim();
          });
        },
        decoration: InputDecoration(
          hintText: 'ابحث عن برعي، زلابيا، أو وجبتك...',
          hintStyle: const TextStyle(fontSize: 12, color: textLight),
          prefixIcon: const Icon(Icons.search_rounded, color: textLight),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _searchQuery = '';
                    });
                  },
                  icon: const Icon(Icons.close),
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 13),
        ),
      ),
    );
  }

  // =====================================================
  // Offer Banner
  // =====================================================

  Widget _buildOfferBanner() {
    return Container(
      height: 150,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: primary,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Stack(
        children: [
          Positioned(
            left: -12,
            top: 0,
            bottom: 0,
            width: 170,
            child: _AssetImage(
              path: 'assets/images/products/featured_burai.jpg',
              fit: BoxFit.cover,
            ),
          ),

          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    primary.withValues(alpha: 0.05),
                    primary.withValues(alpha: 0.95),
                  ],
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'وجبة الفطور اليمني الأصيل 🍵',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'برعي بلدي ساخن مع زلابيا مقرمشة',
                  style: TextStyle(color: Colors.white, fontSize: 11),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE7A8),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'اكتشف منتجاتنا',
                    style: TextStyle(
                      color: textDark,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Spacer(),
                SizedBox(
                  height: 29,
                  child: ElevatedButton(
                    onPressed: () {
                      _showMessage('العروض ستكون متاحة قريباً.');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: primary,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 13),
                    ),
                    child: const Text(
                      'اطلب الآن ←',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // Categories
  // =====================================================

  Widget _buildCategories() {
    final categoryImages = {
      'الكل': 'assets/images/categories/all.jpg',
      'أطباق البرعي': 'assets/images/categories/burai.jpg',
      'الزلابيا': 'assets/images/categories/zalabia.jpg',
      'الفطائر والمعجنات': 'assets/images/categories/pastries.jpg',
      'المشروبات': 'assets/images/categories/drinks.jpg',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'التصنيفات',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: textDark,
          ),
        ),
        const SizedBox(height: 12),

        SizedBox(
          height: 92,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 15),
            itemBuilder: (context, index) {
              final category = _categories[index];
              final selected = _selectedCategory == category;

              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedCategory = category;
                  });
                },
                child: SizedBox(
                  width: 64,
                  child: Column(
                    children: [
                      Container(
                        width: 61,
                        height: 61,
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selected ? primary : borderColor,
                            width: selected ? 2 : 1,
                          ),
                        ),
                        child: ClipOval(
                          child: _AssetImage(
                            path: categoryImages[category]!,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        category == 'أطباق البرعي'
                            ? 'برعي'
                            : category == 'الفطائر والمعجنات'
                            ? 'معجنات'
                            : category,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          color: selected ? primary : textDark,
                          fontWeight: selected
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // =====================================================
  // Popular Products Header
  // =====================================================

  Widget _buildPopularHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'الأكثر طلباً',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: textDark,
          ),
        ),
        TextButton(
          onPressed: () {
            _showMessage('قائمة الطعام ستكون متاحة قريباً.');
          },
          child: const Text(
            'عرض الكل',
            style: TextStyle(color: primary, fontSize: 12),
          ),
        ),
      ],
    );
  }

  // =====================================================
  // Bottom Navigation
  // =====================================================

  Widget _buildBottomNavigation() {
    final items = [
      (Icons.home_rounded, 'الرئيسية'),
      (Icons.menu_book_rounded, 'القائمة'),
      (Icons.shopping_cart_outlined, 'السلة'),
      (Icons.person_outline_rounded, 'حسابي'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: borderColor)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            children: List.generate(items.length, (index) {
              final selected = _selectedBottomIndex == index;

              return Expanded(
                child: InkWell(
                  onTap: () => _selectBottomItem(index),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        items[index].$1,
                        size: 22,
                        color: selected ? primary : textLight,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        items[index].$2,
                        style: TextStyle(
                          fontSize: 10,
                          color: selected ? primary : textLight,
                          fontWeight: selected
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

// =======================================================
// Restaurant Logo
// =======================================================

class _RestaurantLogo extends StatelessWidget {
  const _RestaurantLogo();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 105,
      height: 43,
      child: _AssetImage(
        path: 'assets/images/logo.png',
        fit: BoxFit.contain,
        fallback: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'بيت البرعي والزلابيا',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: HomeScreenStateColors.primary,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =======================================================
// Product Card
// =======================================================

class _ProductCard extends StatelessWidget {
  final _Product product;
  final VoidCallback onAdd;
  final VoidCallback onTap;

  const _ProductCard({
    required this.product,
    required this.onAdd,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: HomeScreenStateColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.035),
              blurRadius: 7,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _AssetImage(path: product.image, fit: BoxFit.cover),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(9, 7, 9, 3),
              child: Text(
                product.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: HomeScreenStateColors.textDark,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 9),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${product.price} ريال',
                    style: const TextStyle(
                      color: HomeScreenStateColors.primary,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: Color(0xFFE6B344),
                        size: 14,
                      ),
                      Text(
                        product.rating,
                        style: const TextStyle(
                          fontSize: 10,
                          color: HomeScreenStateColors.textLight,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(7),
              child: SizedBox(
                height: 29,
                child: ElevatedButton.icon(
                  onPressed: onAdd,
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('إضافة', style: TextStyle(fontSize: 11)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: HomeScreenStateColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(7),
                    ),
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

// =======================================================
// Drawer
// =======================================================

class _AppDrawer extends StatelessWidget {
  final String userName;
  final String email;
  final ValueChanged<String> onItemTap;
  final VoidCallback onLogout;

  const _AppDrawer({
    required this.userName,
    required this.email,
    required this.onItemTap,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: HomeScreenStateColors.background,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              color: HomeScreenStateColors.primary,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CircleAvatar(
                    radius: 27,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.person_rounded,
                      color: HomeScreenStateColors.primary,
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 13),
                  Text(
                    userName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (email.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(
                      email,
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  const SizedBox(height: 5),
                  const Text(
                    'أهلاً بك في بيت البرعي والزلابيا',
                    style: TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                children: [
                  _DrawerItem(
                    icon: Icons.home_outlined,
                    title: 'الرئيسية',
                    selected: true,
                    onTap: () => Navigator.pop(context),
                  ),
                  _DrawerItem(
                    icon: Icons.restaurant_menu_rounded,
                    title: 'قائمة الطعام',
                    onTap: () => onItemTap('قائمة الطعام'),
                  ),
                  _DrawerItem(
                    icon: Icons.shopping_bag_outlined,
                    title: 'طلباتي',
                    onTap: () => onItemTap('طلباتي'),
                  ),
                  _DrawerItem(
                    icon: Icons.shopping_cart_outlined,
                    title: 'سلة المشتريات',
                    onTap: () => onItemTap('سلة المشتريات'),
                  ),

                  const Divider(height: 20),

                  _DrawerItem(
                    icon: Icons.local_offer_outlined,
                    title: 'العروض',
                    onTap: () => onItemTap('العروض'),
                  ),
                  _DrawerItem(
                    icon: Icons.stars_rounded,
                    title: 'نقاطي',
                    onTap: () => onItemTap('نقاطي'),
                  ),

                  const Divider(height: 20),

                  _DrawerItem(
                    icon: Icons.location_on_outlined,
                    title: 'عناوين التوصيل',
                    onTap: () => onItemTap('عناوين التوصيل'),
                  ),
                  _DrawerItem(
                    icon: Icons.notifications_none_rounded,
                    title: 'الإشعارات',
                    onTap: () => onItemTap('الإشعارات'),
                  ),
                  _DrawerItem(
                    icon: Icons.person_outline_rounded,
                    title: 'حسابي',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ProfileScreen()),
                    ),
                  ),
                  _DrawerItem(
                    icon: Icons.settings_outlined,
                    title: 'الإعدادات',
                    onTap: () => onItemTap('الإعدادات'),
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            _DrawerItem(
              icon: Icons.logout_rounded,
              title: 'تسجيل الخروج',
              color: HomeScreenStateColors.primary,
              onTap: onLogout,
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool selected;
  final Color? color;

  const _DrawerItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.selected = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      selected: selected,
      selectedTileColor: HomeScreenStateColors.primary.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
      leading: Icon(
        icon,
        color:
            color ??
            (selected
                ? HomeScreenStateColors.primary
                : HomeScreenStateColors.textLight),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: selected ? FontWeight.bold : FontWeight.w500,
          color: color ?? HomeScreenStateColors.textDark,
        ),
      ),
    );
  }
}

// =======================================================
// Asset Image With Fallback
// =======================================================

class _AssetImage extends StatelessWidget {
  final String path;
  final BoxFit fit;
  final Widget? fallback;

  const _AssetImage({
    required this.path,
    this.fit = BoxFit.cover,
    this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      path,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        return fallback ??
            Container(
              color: const Color(0xFFF1EAE4),
              alignment: Alignment.center,
              child: const Icon(
                Icons.restaurant_rounded,
                color: Color(0xFFB9A99B),
                size: 34,
              ),
            );
      },
    );
  }
}

// =======================================================
// Product Model - Temporary Mock Data
// =======================================================

class _Product {
  final String name;
  final String description;
  final int price;
  final String rating;
  final String category;
  final String image;

  const _Product({
    required this.name,
    required this.description,
    required this.price,
    required this.rating,
    required this.category,
    required this.image,
  });
}

// =======================================================
// Colors For Widgets Outside Home State
// =======================================================

class HomeScreenStateColors {
  HomeScreenStateColors._();

  static const Color primary = Color(0xFFD65353);
  static const Color background = Color(0xFFFFFCF9);
  static const Color textDark = Color(0xFF292524);
  static const Color textLight = Color(0xFF88817B);
  static const Color border = Color(0xFFEFEAE5);
}
