import 'package:flutter/material.dart';

class MedicineModel {
  final String name;
  final String pack;
  final int price;
  final int oldPrice;
  final bool rx;
  final String category;
  final Color boxColor;
  final String emoji;
  final String desc;
  final String image;
  final double rating;
  const MedicineModel({
    required this.name,
    required this.pack,
    required this.price,
    required this.oldPrice,
    required this.rx,
    required this.category,
    required this.boxColor,
    required this.emoji,
    required this.desc,
    required this.image,
    required this.rating,
  });
}

class PharmacySafeBodaHub extends StatefulWidget {
  const PharmacySafeBodaHub({super.key});
  @override
  State<PharmacySafeBodaHub> createState() => _PharmacySafeBodaHubState();
}

class _PharmacySafeBodaHubState extends State<PharmacySafeBodaHub> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _nameController = TextEditingController(
    text: 'Patient Name',
  );
  final TextEditingController _phoneController = TextEditingController(
    text: '0772450890',
  );
  final TextEditingController _addressController = TextEditingController(
    text: 'Namugongo, Martyrs Road, Gate 3',
  );
  final TextEditingController _payPhoneController = TextEditingController(
    text: '0772450890',
  );
  final ScrollController _scrollController = ScrollController();
  String _filter = 'All';
  String _district = 'Kampala';
  String _payMethod = 'Cash on Delivery';
  String _orderId = '';
  bool _orderPlaced = false;
  Map<String, int> _cartQty = {};
  Map<String, int> _cardQty = {};

  final List<MedicineModel> _catalog = const [
    MedicineModel(
      name: 'Coartem',
      pack: 'Antimalarial • 24 Tablets • 1 Strip',
      price: 18000,
      oldPrice: 22000,
      rx: true,
      category: 'Malaria',
      boxColor: Color(0xFF2E7D32),
      emoji: '💊',
      desc:
          'Malaria treatment. 4 tablets twice daily for 3 days. Take with food.',
      image: 'assets/images/medicines/coartem.jfif',
      rating: 4.9,
    ),
    MedicineModel(
      name: 'Paracetamol 500mg',
      pack: 'Pain & Fever • 20 Tablets • 2 Strips',
      price: 3000,
      oldPrice: 4000,
      rx: false,
      category: 'Pain',
      boxColor: Color(0xFF0288D1),
      emoji: '💊',
      desc: 'Pain, headache, fever. 1-2 tablets every 6 hours. Max 8 per day.',
      image: 'assets/images/medicines/paracetamol.jfif',
      rating: 4.8,
    ),
    MedicineModel(
      name: 'Amoxicillin 500mg',
      pack: 'Antibiotic • 15 Capsules • 1 Strip',
      price: 12000,
      oldPrice: 15000,
      rx: true,
      category: 'Antibiotic',
      boxColor: Color(0xFFD32F2F),
      emoji: '💊',
      desc: 'Bacterial infection. Complete full dose. Prescription needed.',
      image: 'assets/images/medicines/amoxicilin.jfif',
      rating: 4.9,
    ),
    MedicineModel(
      name: 'Panadol Extra',
      pack: 'Pain & Fever • 16 Tablets • 2 Strips',
      price: 6500,
      oldPrice: 8000,
      rx: false,
      category: 'Pain',
      boxColor: Color(0xFFEF6C00),
      emoji: '💊',
      desc: 'Headache, migraine, body pain. Fast relief with caffeine.',
      image: 'assets/images/medicines/panadol.jfif',
      rating: 4.7,
    ),
    MedicineModel(
      name: 'Vitamin C + Zinc',
      pack: 'Immunity • 20 Tablets • 2 Strips',
      price: 15000,
      oldPrice: 18000,
      rx: false,
      category: 'Vitamins',
      boxColor: Color(0xFFFF8F00),
      emoji: '🍊',
      desc: 'Immunity boost, energy, skin health. 1 tablet daily.',
      image: 'assets/images/medicines/vitaminc.jfif',
      rating: 4.8,
    ),
    MedicineModel(
      name: 'Flagyl 400mg',
      pack: 'Antibiotic • 15 Tablets • 1 Strip',
      price: 8000,
      oldPrice: 9500,
      rx: true,
      category: 'Antibiotic',
      boxColor: Color(0xFF7B1FA2),
      emoji: '💊',
      desc: 'Stomach infection, diarrhoea. Prescription needed. No alcohol.',
      image: 'assets/images/medicines/flagyl.jfif',
      rating: 4.7,
    ),
    MedicineModel(
      name: 'ORS - Oral Rehydration',
      pack: 'Diarrhoea • 10 Sachets • 1 Box',
      price: 5000,
      oldPrice: 6000,
      rx: false,
      category: 'Child',
      boxColor: Color(0xFF00796B),
      emoji: '💧',
      desc: 'For diarrhoea, dehydration. Mix 1 sachet in 1 litre clean water.',
      image: 'assets/images/medicines/ors.jfif',
      rating: 5.0,
    ),
    MedicineModel(
      name: 'Cetirizine 10mg',
      pack: 'Allergy • 14 Tablets • 1 Strip',
      price: 4500,
      oldPrice: 5500,
      rx: false,
      category: 'Allergy',
      boxColor: Color(0xFF5C6BC0),
      emoji: '💊',
      desc: 'Allergy, sneezing, itching, flu. 1 tablet daily at night.',
      image: 'assets/images/medicines/cetirizine.jfif',
      rating: 4.8,
    ),
    MedicineModel(
      name: 'Omeprazole 20mg',
      pack: 'Acidity • 14 Capsules • 1 Strip',
      price: 9000,
      oldPrice: 11000,
      rx: false,
      category: 'Stomach',
      boxColor: Color(0xFF00897B),
      emoji: '💊',
      desc: 'Acidity, ulcers, heartburn. 1 capsule before food.',
      image: 'assets/images/medicines/omeprazole.jfif',
      rating: 4.8,
    ),
    MedicineModel(
      name: 'Multivitamin Syrup',
      pack: 'Child • 200ml Bottle • 1 Bottle',
      price: 14000,
      oldPrice: 17000,
      rx: false,
      category: 'Child',
      boxColor: Color(0xFFE91E63),
      emoji: '🍼',
      desc: 'For children, appetite, growth, immunity. 1 spoon daily.',
      image: 'assets/images/medicines/multivitamin.jfif',
      rating: 4.9,
    ),
    MedicineModel(
      name: 'Cough Syrup',
      pack: 'Cough • 100ml Bottle',
      price: 7500,
      oldPrice: 9000,
      rx: false,
      category: 'Cough',
      boxColor: Color(0xFF6A1B9A),
      emoji: '🫁',
      desc: 'Dry cough, chest congestion. 2 spoons 3x daily.',
      image: 'assets/images/medicines/cough.jfif',
      rating: 4.7,
    ),
    MedicineModel(
      name: 'Iron + Folic Acid',
      pack: 'Pregnancy • 30 Tablets • 3 Strips',
      price: 10000,
      oldPrice: 12000,
      rx: false,
      category: 'Women',
      boxColor: Color(0xFFAD1457),
      emoji: '🤰',
      desc: 'For pregnancy, anaemia. 1 tablet daily with food.',
      image: 'assets/images/medicines/iron.jfif',
      rating: 4.9,
    ),
  ];

  List<MedicineModel> get _filtered {
    List<MedicineModel> list = [];
    for (final m in _catalog) {
      bool matchFilter = true;
      if (_filter != 'All') matchFilter = m.category == _filter;
      bool matchSearch = true;
      if (_searchController.text.isNotEmpty) {
        String q = _searchController.text.toLowerCase();
        matchSearch =
            m.name.toLowerCase().contains(q) ||
            m.category.toLowerCase().contains(q);
      }
      if (matchFilter && matchSearch) list.add(m);
    }
    return list;
  }

  int get _cartCount {
    int total = 0;
    _cartQty.forEach((key, value) {
      total = total + value;
    });
    return total;
  }

  int get _subTotal {
    int total = 0;
    for (final m in _catalog) {
      int qty = _cartQty[m.name] ?? 0;
      total = total + (qty * m.price);
    }
    return total;
  }

  int get _deliveryFee {
    if (_district == 'Kampala') return 5000;
    if (_district == 'Mukono') return 8000;
    if (_district == 'Entebbe') return 10000;
    return 15000;
  }

  int get _grandTotal => _subTotal + _deliveryFee;
  bool get _isInsideZone =>
      _district == 'Kampala' || _district == 'Mukono' || _district == 'Entebbe';
  List<String> get _payOptions {
    if (_isInsideZone) return ['Cash on Delivery', 'MTN MoMo', 'Airtel Money'];
    return ['Cash on Delivery'];
  }

  int _qtyFor(String name) => _cardQty[name] ?? 1;

  void _changeCardQty(String name, int delta) {
    setState(() {
      int next = _qtyFor(name) + delta;
      if (next < 1) next = 1;
      if (next > 10) next = 10;
      _cardQty[name] = next;
    });
  }

  void _addToCart(MedicineModel m) {
    setState(() {
      int add = _qtyFor(m.name);
      _cartQty[m.name] = (_cartQty[m.name] ?? 0) + add;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Added ${m.name} x${_qtyFor(m.name)} • Cart: $_cartCount items',
        ),
        backgroundColor: const Color(0xFF00796B),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _changeCartQty(String name, int delta) {
    setState(() {
      int next = (_cartQty[name] ?? 0) + delta;
      if (next <= 0) {
        _cartQty.remove(name);
      } else {
        _cartQty[name] = next;
      }
    });
  }

  void _openDetail(MedicineModel m) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext ctx) {
        return SizedBox(
          height: MediaQuery.of(ctx).size.height * 0.85,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 60,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Center(child: _medicineImage(m, 200, 160)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: m.rx
                            ? const Color(0xFFD32F2F)
                            : const Color(0xFF2E7D32),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        m.rx
                            ? 'Rx • Prescription Required'
                            : 'OTC • No Prescription',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF8E1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 14,
                            color: Colors.amber,
                          ),
                          Text(
                            ' ${m.rating} • 120+ reviews',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  m.name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(m.pack, style: const TextStyle(color: Colors.black54)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      'UGX ${m.price}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF00796B),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'UGX ${m.oldPrice}',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade500,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  m.desc,
                  style: const TextStyle(fontSize: 14, color: Colors.black87),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Row(
                      children: [
                        _qtyButton(Icons.remove_rounded, () {
                          _changeCardQty(m.name, -1);
                          Navigator.pop(ctx);
                          _openDetail(m);
                        }),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            'Qty: ${_qtyFor(m.name)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        _qtyButton(Icons.add_rounded, () {
                          _changeCardQty(m.name, 1);
                          Navigator.pop(ctx);
                          _openDetail(m);
                        }),
                      ],
                    ),
                    const Spacer(),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF00796B),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(ctx);
                        _addToCart(m);
                      },
                      icon: const Icon(Icons.shopping_cart_rounded, size: 18),
                      label: Text(
                        'ADD • UGX ${m.price * _qtyFor(m.name)}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openCheckout() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext ctx) {
        return StatefulBuilder(
          builder: (BuildContext ctx2, Function setSheet) {
            List<MedicineModel> cartItems = [];
            for (final m in _catalog) {
              if ((_cartQty[m.name] ?? 0) > 0) cartItems.add(m);
            }
            return SizedBox(
              height: MediaQuery.of(ctx2).size.height * 0.88,
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(ctx2).viewInsets.bottom,
                  left: 18,
                  right: 18,
                  top: 16,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'Checkout • SafeBoda',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const Spacer(),
                          InkWell(
                            onTap: () => Navigator.pop(ctx2),
                            child: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      if (cartItems.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: Text(
                            'Cart is empty. Add medicines first.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.black54),
                          ),
                        ),
                      if (cartItems.isNotEmpty)
                        Column(
                          children: cartItems.map((MedicineModel m) {
                            int qty = _cartQty[m.name] ?? 0;
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: Row(
                                children: [
                                  _medicineImage(m, 56, 56),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          m.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                          ),
                                        ),
                                        Text(
                                          'UGX ${m.price} x $qty = UGX ${m.price * qty}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.black54,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      _qtyButton(Icons.remove_rounded, () {
                                        setSheet(() {
                                          _changeCartQty(m.name, -1);
                                        });
                                        setState(() {});
                                      }),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                        ),
                                        child: Text(
                                          '$qty',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      _qtyButton(Icons.add_rounded, () {
                                        setSheet(() {
                                          _changeCartQty(m.name, 1);
                                        });
                                        setState(() {});
                                      }),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      const SizedBox(height: 12),
                      const Text(
                        'Your Details',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: 'Full Name',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _phoneController,
                        decoration: InputDecoration(
                          labelText: 'Phone Number',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _addressController,
                        decoration: InputDecoration(
                          labelText: 'Delivery Address (Landmark, Gate, House)',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Delivery District',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children:
                            [
                              'Kampala',
                              'Mukono',
                              'Entebbe',
                              'Outside Kampala',
                            ].map((String d) {
                              bool selected = _district == d;
                              return ChoiceChip(
                                label: Text(d),
                                selected: selected,
                                selectedColor: const Color(0xFF00796B),
                                labelStyle: TextStyle(
                                  color: selected ? Colors.white : Colors.black,
                                  fontWeight: FontWeight.bold,
                                ),
                                onSelected: (_) {
                                  setSheet(() {
                                    _district = d;
                                    if (!_isInsideZone)
                                      _payMethod = 'Cash on Delivery';
                                  });
                                  setState(() {});
                                },
                              );
                            }).toList(),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF8E1),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          children: [
                            _billRow(
                              'Subtotal ($_cartCount items)',
                              'UGX $_subTotal',
                            ),
                            const SizedBox(height: 4),
                            _billRow(
                              'SafeBoda Delivery ($_district)',
                              'UGX $_deliveryFee',
                            ),
                            const Divider(),
                            _billRow('TOTAL TO PAY', 'UGX $_grandTotal'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _isInsideZone
                            ? 'Payment Method'
                            : 'Outside Kampala / Mukono / Entebbe — CASH ONLY to rider',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _isInsideZone ? Colors.black : Colors.red,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Column(
                        children: _payOptions.map((String p) {
                          bool selected = _payMethod == p;
                          String sub = p == 'Cash on Delivery'
                              ? 'Pay cash to SafeBoda rider when package arrives'
                              : p == 'MTN MoMo'
                              ? 'You will receive a MoMo prompt to approve'
                              : 'You will receive an Airtel Money prompt to approve';
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            decoration: BoxDecoration(
                              color: selected
                                  ? const Color(0xFFE0F2F1)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selected
                                    ? const Color(0xFF00796B)
                                    : Colors.grey.shade300,
                                width: selected ? 2 : 1,
                              ),
                            ),
                            child: RadioListTile<String>(
                              value: p,
                              groupValue: _payMethod,
                              activeColor: const Color(0xFF00796B),
                              title: Text(
                                p,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(
                                sub,
                                style: const TextStyle(fontSize: 12),
                              ),
                              onChanged: (String? v) {
                                setSheet(() {
                                  _payMethod = v ?? 'Cash on Delivery';
                                });
                                setState(() {});
                              },
                            ),
                          );
                        }).toList(),
                      ),
                      if (_payMethod != 'Cash on Delivery')
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: TextField(
                            controller: _payPhoneController,
                            decoration: InputDecoration(
                              labelText: '$_payMethod Number for Prompt',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 6),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF00796B),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        onPressed: cartItems.isEmpty
                            ? null
                            : () {
                                Navigator.pop(ctx2);
                                setState(() {
                                  _orderId =
                                      'AFYA-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
                                  _orderPlaced = true;
                                });
                                _openSuccess();
                              },
                        icon: const Icon(Icons.local_shipping_rounded),
                        label: Text(
                          'PLACE ORDER • UGX $_grandTotal • $_payMethod',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Sealed package • Rider calls you before delivery • Do not pay if seal is broken',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11, color: Colors.black54),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _openSuccess() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Color(0xFFE0F2F1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 40,
                  color: Color(0xFF00796B),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Order Placed!',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 6),
              Text(
                'Order $_orderId',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                'Rider David (UFL 890P) is picking your package.\nETA 14 mins • $_district\nPay UGX $_grandTotal via $_payMethod',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF00796B),
                  ),
                  onPressed: () {
                    Navigator.pop(ctx);
                    setState(() {
                      _cartQty = {};
                      _orderPlaced = false;
                    });
                  },
                  child: const Text('TRACK ORDER • DONE'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _billRow(String label, String value) {
    bool isTotal = label.contains('TOTAL');
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.black54,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: isTotal ? 16 : 14,
            color: isTotal ? const Color(0xFF00796B) : Colors.black,
          ),
        ),
      ],
    );
  }

  Widget _qtyButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Icon(icon, size: 14),
      ),
    );
  }

  Widget _medicineImage(MedicineModel m, double w, double h) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.asset(
        m.image,
        width: w,
        height: h,
        fit: BoxFit.cover,
        errorBuilder: (BuildContext context, Object error, StackTrace? stack) {
          return Container(
            width: w,
            height: h,
            color: m.boxColor.withValues(alpha: 0.15),
            child: Center(
              child: Text(m.emoji, style: const TextStyle(fontSize: 30)),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMedicineCard(MedicineModel m) {
    int qty = _qtyFor(m.name);
    int inCart = _cartQty[m.name] ?? 0;
    int discount = ((1 - m.price / m.oldPrice) * 100).round();
    return InkWell(
      onTap: () => _openDetail(m),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 10,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                Container(
                  height: 125,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: m.boxColor.withValues(alpha: 0.08),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(18),
                    ),
                  ),
                  child: Center(child: _medicineImage(m, 110, 95)),
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: m.rx
                          ? const Color(0xFFD32F2F)
                          : const Color(0xFF2E7D32),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      m.rx ? 'Rx' : 'OTC',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFCC00),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '-$discount%',
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
                if (inCart > 0)
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00796B),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'In Cart: $inCart',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        size: 13,
                        color: Colors.amber,
                      ),
                      Text(
                        ' ${m.rating} • ${m.category}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    m.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    m.pack,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: Colors.black54),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        'UGX ${m.price}',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF00796B),
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'UGX ${m.oldPrice}',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade500,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _qtyButton(
                        Icons.remove_rounded,
                        () => _changeCardQty(m.name, -1),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 7),
                        child: Text(
                          'Qty: $qty',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      _qtyButton(
                        Icons.add_rounded,
                        () => _changeCardQty(m.name, 1),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 38,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF00796B),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () => _addToCart(m),
                      icon: const Icon(Icons.shopping_cart_rounded, size: 16),
                      label: Text(
                        'ADD • UGX ${m.price * qty}',
                        style: const TextStyle(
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
      ),
    );
  }

  Widget _buildFilterChips() {
    List<String> filters = [
      'All',
      'Malaria',
      'Pain',
      'Antibiotic',
      'Vitamins',
      'Child',
      'Allergy',
      'Stomach',
      'Cough',
      'Women',
    ];
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: filters.map((String f) {
          bool selected = _filter == f;
          return ChoiceChip(
            label: Text(f),
            selected: selected,
            selectedColor: const Color(0xFF00796B),
            labelStyle: TextStyle(
              color: selected ? Colors.white : Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
            onSelected: (_) {
              setState(() {
                _filter = f;
              });
            },
          );
        }).toList(),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isWide = MediaQuery.of(context).size.width > 700;
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFCC00),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.two_wheeler_rounded,
                        color: Colors.black,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Pharmacy • SafeBoda Express',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                              if (_orderPlaced)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.green,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    'Order $_orderId • Rider Coming',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Sealed medicines • 14 mins • Kampala 5k • Mukono 8k • Entebbe 10k',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                margin: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            hintText: 'Search medicine, e.g. Coartem...',
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              color: Color(0xFF00796B),
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 11),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: _openCheckout,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00796B),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.shopping_cart_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '$_cartCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              _buildFilterChips(),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${_filtered.length} Medicines',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const Text(
                      'Tap card for details',
                      style: TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ScrollbarTheme(
                  data: ScrollbarThemeData(
                    thickness: MaterialStateProperty.all(6),
                    radius: const Radius.circular(10),
                    thumbColor: MaterialStateProperty.all(
                      const Color(0xFFC1C1C1),
                    ),
                    trackColor: MaterialStateProperty.all(Colors.transparent),
                    trackBorderColor: MaterialStateProperty.all(
                      Colors.transparent,
                    ),
                    thumbVisibility: MaterialStateProperty.all(true),
                    trackVisibility: MaterialStateProperty.all(false),
                    crossAxisMargin: 2,
                    mainAxisMargin: 4,
                    interactive: true,
                  ),
                  child: Scrollbar(
                    controller: _scrollController,
                    thumbVisibility: true,
                    child: GridView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
                      physics: const BouncingScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: isWide ? 4 : 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        mainAxisExtent: 340,
                      ),
                      itemCount: _filtered.length,
                      itemBuilder: (BuildContext context, int i) =>
                          _buildMedicineCard(_filtered[i]),
                    ),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 10,
                      offset: Offset(0, -2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Cart: $_cartCount items • Total UGX $_grandTotal',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            'Subtotal UGX $_subTotal + Delivery UGX $_deliveryFee • $_payMethod',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF00796B),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                      ),
                      onPressed: _cartCount == 0 ? null : _openCheckout,
                      icon: const Icon(Icons.local_shipping_rounded, size: 18),
                      label: const Text(
                        'CHECKOUT',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
