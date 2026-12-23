import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'order_database.dart';

void main() {
  runApp(const GroceryApp());
}

class GroceryApp extends StatelessWidget {
  const GroceryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Green Basket',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF287A55),
          surface: const Color(0xFFF7F8F3),
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F8F3),
        useMaterial3: true,
      ),
      home: const GroceryOrderPage(),
    );
  }
}

class GroceryOrderPage extends StatefulWidget {
  const GroceryOrderPage({super.key});

  @override
  State<GroceryOrderPage> createState() => _GroceryOrderPageState();
}

class _GroceryOrderPageState extends State<GroceryOrderPage> {
  static const _itemName = 'Honeycrisp Apples';
  static const _unitPrice = 4.99;
  static const _expressDeliveryPrice = 2.50;
  static const _giftWrappingPrice = 1.50;
  static const _storePhone = '+15550147788';

  bool _expressDelivery = false;
  bool _giftWrapping = false;
  bool _isSaving = false;
  String? _confirmation;
  List<Map<String, Object?>> _recentOrders = [];

  double get _totalCost =>
      _unitPrice +
      (_expressDelivery ? _expressDeliveryPrice : 0) +
      (_giftWrapping ? _giftWrappingPrice : 0);

  @override
  void initState() {
    super.initState();
    _loadRecentOrders();
  }

  Future<void> _loadRecentOrders() async {
    try {
      final orders = await OrderDatabase.instance.getRecentOrders();
      if (mounted) {
        setState(() => _recentOrders = orders);
      }
    } catch (error) {
      debugPrint('Could not load saved orders: $error');
    }
  }

  Future<void> _placeOrder() async {
    if (_isSaving) return;

    final selectedAddons = <String>[
      if (_expressDelivery) 'Express Delivery',
      if (_giftWrapping) 'Gift Wrapping',
    ];
    final orderTotal = _totalCost;

    setState(() {
      _isSaving = true;
      _confirmation = null;
    });

    try {
      final orderId = await OrderDatabase.instance.insertOrder(
        itemName: _itemName,
        price: _unitPrice,
        addons: selectedAddons,
        totalCost: orderTotal,
      );
      final orders = await OrderDatabase.instance.getRecentOrders();
      if (!mounted) return;

      setState(() {
        _recentOrders = orders;
        _confirmation =
            'Order #$orderId placed! Your total is \$${orderTotal.toStringAsFixed(2)}.';
        _expressDelivery = false;
        _giftWrapping = false;
      });
    } catch (error) {
      debugPrint('Could not save grocery order: $error');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Order could not be saved: $error')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _callStore() async {
    try {
      final launched = await launchUrl(Uri(scheme: 'tel', path: _storePhone));
      if (launched || !mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No phone app is available on this device.'),
        ),
      );
    } catch (error) {
      debugPrint('Could not launch store phone number: $error');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the phone app.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 22),
                  _buildProductCard(),
                  const SizedBox(height: 22),
                  _buildAddonsCard(),
                  const SizedBox(height: 18),
                  _buildTotalCard(),
                  if (_confirmation != null) ...[
                    const SizedBox(height: 14),
                    _buildConfirmation(),
                  ],
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: FilledButton(
                      onPressed: _isSaving ? null : _placeOrder,
                      child: _isSaving
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Place order'),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildRecentOrders(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          height: 44,
          width: 44,
          decoration: BoxDecoration(
            color: const Color(0xFFE5F1E8),
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Icon(Icons.eco_rounded, color: Color(0xFF287A55)),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'GREEN BASKET',
                style: TextStyle(
                  color: Color(0xFF287A55),
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Fresh picks for you',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        IconButton.filledTonal(
          tooltip: 'Call the store',
          onPressed: _callStore,
          icon: const Icon(Icons.call_outlined),
        ),
      ],
    );
  }

  Widget _buildProductCard() {
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              SizedBox(
                height: 210,
                width: double.infinity,
                child: Image.network(
                  'https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?w=1000&auto=format&fit=crop&q=85',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: const Color(0xFFE7F1E5),
                    alignment: Alignment.center,
                    child: const Text('🍎', style: TextStyle(fontSize: 92)),
                  ),
                ),
              ),
              Positioned(
                top: 14,
                left: 14,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Text(
                    'FRESH TODAY',
                    style: TextStyle(
                      color: Color(0xFF287A55),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ),
              const Positioned(
                right: 14,
                bottom: 14,
                child: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(Icons.favorite_border, color: Color(0xFF287A55)),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 17, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Expanded(
                      child: Text(
                        _itemName,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Text(
                      '\$${_unitPrice.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Color(0xFF287A55),
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Crisp, naturally sweet apples picked at peak ripeness. '
                  'One fresh bag, ready for your table.',
                  style: TextStyle(
                    color: Color(0xFF69716C),
                    height: 1.5,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 15),
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: _callStore,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.storefront_outlined,
                          size: 19,
                          color: Color(0xFF287A55),
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Green Basket Market · +1 (555) 014-7788 (demo)',
                            style: TextStyle(
                              color: Color(0xFF48534D),
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.call_outlined,
                          size: 18,
                          color: Color(0xFF287A55),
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
    );
  }

  Widget _buildAddonsCard() {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Make it extra special',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            const Text(
              'Optional services',
              style: TextStyle(color: Color(0xFF7C847F), fontSize: 13),
            ),
            const SizedBox(height: 8),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _expressDelivery,
              onChanged: (value) => setState(() {
                _expressDelivery = value ?? false;
                _confirmation = null;
              }),
              title: const Text(
                'Express delivery',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              ),
              subtitle: const Text('At your door in under 45 minutes'),
              secondary: const Text(
                '+\$2.50',
                style: TextStyle(
                  color: Color(0xFF287A55),
                  fontWeight: FontWeight.w700,
                ),
              ),
              activeColor: const Color(0xFF287A55),
            ),
            const Divider(height: 1),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _giftWrapping,
              onChanged: (value) => setState(() {
                _giftWrapping = value ?? false;
                _confirmation = null;
              }),
              title: const Text(
                'Gift wrapping',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              ),
              subtitle: const Text('A thoughtful finishing touch'),
              secondary: const Text(
                '+\$1.50',
                style: TextStyle(
                  color: Color(0xFF287A55),
                  fontWeight: FontWeight.w700,
                ),
              ),
              activeColor: const Color(0xFF287A55),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF3EC),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your total',
                  style: TextStyle(
                    color: Color(0xFF53635A),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Taxes included',
                  style: TextStyle(color: Color(0xFF79847D), fontSize: 11),
                ),
              ],
            ),
          ),
          Text(
            '\$${_totalCost.toStringAsFixed(2)}',
            key: const ValueKey('order-total'),
            style: const TextStyle(
              color: Color(0xFF216A48),
              fontSize: 25,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmation() {
    return Container(
      key: const ValueKey('order-confirmation'),
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFE6F4EA),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFB8DCC2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Color(0xFF287A55)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _confirmation!,
              style: const TextStyle(
                color: Color(0xFF205B3D),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentOrders() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 19,
              color: Color(0xFF287A55),
            ),
            SizedBox(width: 8),
            Text(
              'Recent orders',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 9),
        if (_recentOrders.isEmpty)
          const Text(
            'Your saved orders will appear here.',
            style: TextStyle(color: Color(0xFF7C847F), fontSize: 13),
          )
        else
          ..._recentOrders.map((order) {
            final id = order['id'];
            final total = (order['totalCost'] as num).toDouble();
            return ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text('${order['itemName']}'),
              subtitle: Text('${order['addons']}'),
              trailing: Text(
                '#$id · \$${total.toStringAsFixed(2)}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            );
          }),
      ],
    );
  }
}
