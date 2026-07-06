import 'package:flutter/material.dart';
import 'cart_screen.dart';
import 'package:flutter/services.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin {
  static const int _cardCount = 5;
  // البدء من المنتصف (الفهرس 2) لتظهر البطاقات يميناً ويساراً
  double _page = 2.0;
  String _selectedCategory = "Plants";
  late final AnimationController _snapController;
  Animation<double>? _snapAnimation;

  static const double _cartCollapsedHeight = 110;
  static const double _cartExpandedHeight = 580;
  late final AnimationController _cartSheetController;

  static const List<Map<String, dynamic>> _cartItemsData = [
    {'name': 'The Potted Head', 'image': 'assets/images/6.jpg', 'unitPrice': 50.0},
    {'name': 'Ledger Block', 'image': 'assets/images/7.jpg', 'unitPrice': 42.5},
    {'name': 'The Friendly Fern', 'image': 'assets/images/8.jpg', 'unitPrice': 60.0},
    {'name': 'Mini Cacti', 'image': 'assets/images/9.jpg', 'unitPrice': 25.0},
  ];
  final List<int> _cartQuantities = [1, 2, 3, 1];
  static const double _deliveryAmount = 25.50;

  double _payProgress = 0.0;
  late final AnimationController _payController;
  Animation<double>? _payAnimation;
  late final AnimationController _payHintController;

  @override
  void initState() {
    super.initState();
    _snapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    )..addListener(() {
        if (_snapAnimation != null) {
          setState(() => _page = _snapAnimation!.value);
        }
      });
    _cartSheetController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
      lowerBound: 0.0,
      upperBound: 1.0,
    );
    _payController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    )..addListener(() {
        if (_payAnimation != null) {
          setState(() => _payProgress = _payAnimation!.value);
        }
      });
    _payHintController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _snapController.dispose();
    _cartSheetController.dispose();
    _payController.dispose();
    _payHintController.dispose();
    super.dispose();
  }

  int get _totalItems => _cartQuantities.length;

  double get _itemsTotal {
    double sum = 0;
    for (var i = 0; i < _cartItemsData.length; i++) {
      sum += (_cartItemsData[i]['unitPrice'] as double) * _cartQuantities[i];
    }
    return sum;
  }

  double get _grandTotal => _itemsTotal + _deliveryAmount;

  void _onPayDragUpdate(double dx, double maxWidth) {
    setState(() {
      _payProgress = (_payProgress + dx / maxWidth).clamp(0.0, 1.0);
    });
  }

  void _onPayDragEnd() {
    if (_payProgress > 0.85) {
      _payAnimation = Tween<double>(begin: _payProgress, end: 1.0)
          .animate(CurvedAnimation(parent: _payController, curve: Curves.easeOut));
      _payController.forward(from: 0);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Payment confirmed successfully')),
      );
      Future.delayed(const Duration(milliseconds: 900), () {
        if (!mounted) return;
        _payAnimation = Tween<double>(begin: _payProgress, end: 0.0)
            .animate(CurvedAnimation(parent: _payController, curve: Curves.easeOut));
        _payController.forward(from: 0);
      });
    } else {
      _payAnimation = Tween<double>(begin: _payProgress, end: 0.0)
          .animate(CurvedAnimation(parent: _payController, curve: Curves.easeOut));
      _payController.forward(from: 0);
    }
  }

  void _onCartDragUpdate(DragUpdateDetails details) {
    final delta = -details.primaryDelta! /
        (_cartExpandedHeight - _cartCollapsedHeight);
    _cartSheetController.value =
        (_cartSheetController.value + delta).clamp(0.0, 1.0);
  }

  void _onCartDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (velocity < -200) {
      _cartSheetController.animateTo(1.0, curve: Curves.easeOutCubic);
    } else if (velocity > 200) {
      _cartSheetController.animateTo(0.0, curve: Curves.easeOutCubic);
    } else if (_cartSheetController.value > 0.5) {
      _cartSheetController.animateTo(1.0, curve: Curves.easeOutCubic);
    } else {
      _cartSheetController.animateTo(0.0, curve: Curves.easeOutCubic);
    }
  }

  void _onDragStart() {
    _snapController.stop();
  }

  void _onDragUpdate(double dx, double cardWidth) {
    setState(() {
      _page = (_page - dx / cardWidth).clamp(0.0, (_cardCount - 1).toDouble());
    });
  }

  void _onDragEnd() {
    final target = _page.roundToDouble().clamp(0.0, (_cardCount - 1).toDouble());
    _snapAnimation = Tween<double>(begin: _page, end: target)
        .animate(CurvedAnimation(parent: _snapController, curve: Curves.easeOutCubic));
    _snapController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Color(0xFFF8FAFC),
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: _cartCollapsedHeight),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: _buildHeader(),
                    ),
                    const SizedBox(height: 20),
                    _buildCategories(),
                    const SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: _buildSectionTitle("Plant Collections"),
                    ),
                    const SizedBox(height: 10),
                    _buildPlantCarousel(),
                    const SizedBox(height: 10),
                  ],
                ),
            ),
          ),
          AnimatedBuilder(
            animation: _cartSheetController,
            builder: (context, _) {
              if (_cartSheetController.value == 0) {
                return const SizedBox.shrink();
              }
              return Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: () => _cartSheetController.animateTo(
                    0.0,
                    curve: Curves.easeOutCubic,
                  ),
                ),
              );
            },
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildBottomCartBar(),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: const TextSpan(
            style: TextStyle(
              fontSize: 32,
              color: Colors.black,
              fontFamily: 'sans-serif',
              height: 1.2,
            ),
            children: [
              TextSpan(text: "Let's Make our\n", style: TextStyle(fontWeight: FontWeight.w300)),
              TextSpan(text: "lives ", style: TextStyle(fontWeight: FontWeight.w300)),
              TextSpan(text: "Greener", style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE2E8F0)),
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Icon(Icons.menu, color: Color(0xFF1E293B)),
        ),
      ],
    );
  }

  Widget _buildCategories() {
    final categories = ["Plants", "Flowers", "Cacti", "Herbs", "Bonsai"];
    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.only(left: 24, bottom: 20),
          child: Row(
            children: categories.map((category) {
              bool isSelected = category == _selectedCategory;
              return GestureDetector(
                onTap: () => setState(() => _selectedCategory = category),
                child: Container(
                  margin: const EdgeInsets.only(right: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF4ADE80) : Colors.white,
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(
                      color: Colors.white,
                      width: 4,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: isSelected
                            ? const Color(0xFF4ADE80).withOpacity(0.15)
                            : Colors.black.withOpacity(0.08),
                        blurRadius: 10,
                        spreadRadius: 0,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: Text(
                    category,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w400,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Container(
            height: 1.5,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF4ADE80).withOpacity(0.0),
                  const Color(0xFF4ADE80).withOpacity(0.5),
                  const Color(0xFF4ADE80).withOpacity(0.0),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w400,
            color: Color(0xFF1E293B),
          ),
        ),
        const Icon(Icons.arrow_forward, color: Color(0xFF1E293B)),
      ],
    );
  }

  Widget _buildPlantCarousel() {
    final plantImages = [
      'assets/images/1.jpg',
      'assets/images/2.jpg',
      'assets/images/3.jpg',
      'assets/images/4.jpg',
      'assets/images/5.jpg',
    ];
    final plantNames = [
      "The Potted Head",
      "Green Monstera",
      "Desert Cactus",
      "Aloe Vera",
      "Snake Plant",
    ];
    final plantDescriptions = [
      "A charming little planter that brings a playful touch of green to any corner of your home",
      "Bold, glossy leaves that make a striking statement piece for bright, airy rooms",
      "Thrives on neglect and sunshine, ideal if you tend to forget watering day",
      "A soothing succulent known for its healing gel and effortless care",
      "Nearly indestructible and air-purifying, great for low-light spaces",
    ];

    return SizedBox(
      height: 420,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // عرض البطاقة المركزية
          final cardWidth = constraints.maxWidth * 0.58;
          final cardHeight = 400.0;
          // زيادة المسافة لتظهر البطاقات من الخلف يميناً ويساراً
          final cardSpacing = cardWidth * 0.55;

          // ترتيب البطاقات لضمان ظهور المركزية في الأعلى والجانبية خلفها
          final indices = List.generate(_cardCount, (i) => i)
            ..sort((a, b) {
              final distA = (a - _page).abs();
              final distB = (b - _page).abs();
              if (distA != distB) return distA.compareTo(distB);
              return a.compareTo(b);
            });
          final order = indices.reversed.toList();

          return GestureDetector(
            onHorizontalDragStart: (_) => _onDragStart(),
            onHorizontalDragUpdate: (details) =>
                _onDragUpdate(details.primaryDelta ?? 0, cardSpacing * 1.2),
            onHorizontalDragEnd: (_) => _onDragEnd(),
            child: Container(
              width: double.infinity,
              alignment: Alignment.center,
              child: Stack(
                clipBehavior: Clip.none,
                children: order.map((index) {
                  final diff = index - _page;
                  final distance = diff.abs();
                  
                  // تعديل الحجم والشفافية لتعزيز رؤية البطاقات الجانبية
                  final scale = (1 - distance * 0.15).clamp(0.75, 1.0);
                  final opacity = (1 - distance * 0.3).clamp(0.6, 1.0);
                  
                  // إزاحة البطاقات لتظهر من خلف المركزية
                  final dx = diff * cardSpacing;
                  
                  return Transform.translate(
                    offset: Offset(dx, 0),
                    child: Center(
                      child: Opacity(
                        opacity: opacity,
                        child: Transform.scale(
                          scale: scale,
                          child: SizedBox(
                            width: cardWidth,
                            height: cardHeight,
                            child: _buildPlantCard(
                              imagePath: plantImages[index],
                              name: plantNames[index],
                              description: plantDescriptions[index],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPlantCard({
    required String imagePath,
    required String name,
    required String description,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(35),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(25),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(25),
                child: Image.asset(
                  imagePath,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.eco,
                    size: 80,
                    color: Colors.green,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            name,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 13,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/icons/bag.png',
                  width: 18,
                  height: 18,
                  color: const Color(0xFF4ADE80),
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.shopping_basket_outlined, color: Color(0xFF4ADE80), size: 18),
                ),
                const SizedBox(width: 8),
                const Text(
                  "Add",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  '\$50',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomCartBar() {
    return AnimatedBuilder(
      animation: _cartSheetController,
      builder: (context, _) {
        final t = _cartSheetController.value;
        final height = _cartCollapsedHeight +
            (_cartExpandedHeight - _cartCollapsedHeight) * t;
        final isExpanded = t > 0.5;

        final handle = GestureDetector(
          behavior: HitTestBehavior.opaque,
          onVerticalDragUpdate: _onCartDragUpdate,
          onVerticalDragEnd: _onCartDragEnd,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Container(
              width: 45,
              height: 5,
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        );

        if (!isExpanded) {
          return Container(
              height: height,
              width: double.infinity,
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/navbar/Rectangle 1.png'),
                  fit: BoxFit.fill,
                ),
              ),
              child: Column(
                children: [
                  handle,
                  const SizedBox(height: 8),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onVerticalDragUpdate: _onCartDragUpdate,
                    onVerticalDragEnd: _onCartDragEnd,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 24.0, right: 24.0),
                      child: Row(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: const BoxDecoration(
                              color: Colors.black,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                "$_totalItems",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Cart",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                              Text(
                                "$_totalItems items",
                                style: const TextStyle(
                                  color: Color(0xFF1E293B),
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          SizedBox(
                            width: 120,
                            height: 50,
                            child: Stack(
                              alignment: Alignment.centerRight,
                              children: List.generate(
                                _cartItemsData.length,
                                (index) => _buildCartItemIcon(
                                  index,
                                  _cartItemsData[index]['image'] as String,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
          );
        }

        return Container(
          height: height,
          width: double.infinity,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
          ),
          child: Column(
            children: [
              handle,
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Cart",
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    Container(
                      width: 50,
                      height: 50,
                      decoration: const BoxDecoration(
                        color: Color(0xFF4ADE80),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          "$_totalItems",
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Opacity(
                  opacity: t,
                  child: _buildCartItemsList(),
                ),
              ),
              _buildCartSummaryCard(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCartItemIcon(int index, String assetPath) {
    return Positioned(
      right: index * 25.0,
      child: Container(
        width: 45,
        height: 45,
        decoration: BoxDecoration(
          color: const Color(0xFFDCFCE7),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: ClipOval(
          child: Image.asset(
            assetPath,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                const Icon(Icons.eco, size: 20, color: Colors.green),
          ),
        ),
      ),
    );
  }

  Widget _buildCartItemsList() {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFF8FAFC),
        borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
      ),
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        children: [
          ..._cartItemsData.asMap().entries.expand((entry) {
            final index = entry.key;
            final item = entry.value;
            final quantity = _cartQuantities[index];
            final unitPrice = item['unitPrice'] as double;
            final isLast = index == _cartItemsData.length - 1;
            return [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 15),
                child: Row(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: const BoxDecoration(
                        color: Color(0xFFE0F2FE),
                        shape: BoxShape.circle,
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          item['image'] as String,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.eco, size: 30, color: Colors.green),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['name'] as String,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: Colors.black,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            quantity > 1 ? '$quantity pieces' : '$quantity piece',
                            style: const TextStyle(
                              color: Color(0xFF64748B),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Text(
                        '\$${(unitPrice * quantity).toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (!isLast) const Divider(color: Color(0xFFE2E8F0), thickness: 1.5, height: 1),
            ];
          }),
        ],
      ),
    );
  }

  Widget _buildCartSummaryCard() {
    return ClipPath(
      clipper: CustomNotchClipper(),
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 50, 24, 20),
        decoration: const BoxDecoration(
          color: Color(0xFF4ADE80),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Delivery Amount',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
                Text(
                  '\$${_deliveryAmount.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total Amount',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                Text(
                  '\$${_grandTotal.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildSlideToPay(),
          ],
        ),
      ),
    );
  }

  Widget _buildSlideToPay() {
    return LayoutBuilder(
      builder: (context, constraints) {
        const trackHeight = 56.0;
        final trackWidth = constraints.maxWidth;
        final knobWidth = 80.0;
        final maxDx = trackWidth - knobWidth;
        final knobX = _payProgress * maxDx;
        final done = _payProgress > 0.85;

        return Container(
          height: trackHeight,
          width: trackWidth,
          decoration: BoxDecoration(
            color: const Color(0xFFBBF7D0),
            borderRadius: BorderRadius.circular(trackHeight / 2),
            border: Border.all(color: Colors.black, width: 1.5),
          ),
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              const Padding(
                padding: EdgeInsets.only(left: 24),
                child: Text(
                  'Make Payment',
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
              Positioned(
                left: knobX,
                child: GestureDetector(
                  onHorizontalDragUpdate: (details) =>
                      _onPayDragUpdate(details.primaryDelta ?? 0, maxDx),
                  onHorizontalDragEnd: (_) => _onPayDragEnd(),
                  child: Container(
                    width: knobWidth,
                    height: trackHeight,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(trackHeight / 2),
                    ),
                    child: done
                        ? const Icon(Icons.check, color: Colors.white)
                        : const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.chevron_right, color: Colors.white38, size: 20),
                              Icon(Icons.chevron_right, color: Colors.white70, size: 20),
                              Icon(Icons.chevron_right, color: Colors.white, size: 20),
                            ],
                          ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class CustomNotchClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    double notchWidth = size.width * 0.4;
    double notchHeight = 25;
    double cornerRadius = 40;

    path.moveTo(0, cornerRadius);
    path.quadraticBezierTo(0, 0, cornerRadius, 0);
    
    // Left shoulder
    path.lineTo((size.width - notchWidth) / 2 - 20, 0);
    path.quadraticBezierTo(
      (size.width - notchWidth) / 2, 0,
      (size.width - notchWidth) / 2 + 10, notchHeight / 2,
    );
    
    // Bottom of notch
    path.lineTo((size.width + notchWidth) / 2 - 10, notchHeight / 2);
    
    // Right shoulder
    path.quadraticBezierTo(
      (size.width + notchWidth) / 2, 0,
      (size.width + notchWidth) / 2 + 20, 0,
    );

    path.lineTo(size.width - cornerRadius, 0);
    path.quadraticBezierTo(size.width, 0, size.width, cornerRadius);
    path.lineTo(size.width, size.width);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
