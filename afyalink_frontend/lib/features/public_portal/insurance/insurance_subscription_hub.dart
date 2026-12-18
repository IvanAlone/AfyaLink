import 'package:flutter/material.dart';

class InsuranceProduct {
  final String company;
  final String initial;
  final Color color;
  final String planName;
  final int price;
  final String covers;
  final String desc;
  final double rating;
  final String tag;
  final int subscribers;
  InsuranceProduct({
    required this.company,
    required this.initial,
    required this.color,
    required this.planName,
    required this.price,
    required this.covers,
    required this.desc,
    required this.rating,
    required this.tag,
    required this.subscribers,
  });
}

class InsuranceSubscriptionHub extends StatefulWidget {
  const InsuranceSubscriptionHub({super.key});
  @override
  State<InsuranceSubscriptionHub> createState() =>
      _InsuranceSubscriptionHubState();
}

class _InsuranceSubscriptionHubState extends State<InsuranceSubscriptionHub> {
  int _tab = 0;
  String _selectedCompany = 'All';
  String _search = '';
  String _myCover = '';
  final _companyCtrl = TextEditingController();
  final _planCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _coversCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _newTag = 'FAMILY';
  Color _newColor = const Color(0xFF00796B);

  final List<InsuranceProduct> _products = [
    InsuranceProduct(
      company: 'Jubilee',
      initial: 'J',
      color: const Color(0xFF0D47A1),
      planName: 'Jubilee Afya Family',
      price: 75000,
      covers: '5 Family • Outpatient • Inpatient',
      desc:
          'Covers 5 members, unlimited doctor meet-ups, lab tests, dental check-up 1x/yr.',
      rating: 4.8,
      tag: 'MOST POPULAR',
      subscribers: 1240,
    ),
    InsuranceProduct(
      company: 'Sanlam',
      initial: 'S',
      color: const Color(0xFF00796B),
      planName: 'Sanlam Health Plus',
      price: 45000,
      covers: 'Solo • Outpatient • Pharmacy 20% off',
      desc:
          'For young professionals. Outpatient, pharmacy discount, 1 ambulance / yr.',
      rating: 4.7,
      tag: 'BEST VALUE',
      subscribers: 980,
    ),
    InsuranceProduct(
      company: 'Prudential',
      initial: 'P',
      color: const Color(0xFFD32F2F),
      planName: 'Prudential PruHealth',
      price: 95000,
      covers: 'Family • Inpatient • Dental • Optical',
      desc: 'Premium cover. Full inpatient, dental, optical, maternity.',
      rating: 4.9,
      tag: 'PREMIUM',
      subscribers: 620,
    ),
    InsuranceProduct(
      company: 'Britam',
      initial: 'B',
      color: const Color(0xFF6A1B9A),
      planName: 'Britam MediCare',
      price: 35000,
      covers: 'Solo • Outpatient • Accidents',
      desc:
          'Starter cover. Outpatient, accident cover, ambulance, pharmacy 15% off.',
      rating: 4.5,
      tag: 'CHEAPEST',
      subscribers: 1540,
    ),
  ];

  List<String> get _companies {
    List<String> list = ['All'];
    for (var p in _products) {
      if (!list.contains(p.company)) list.add(p.company);
    }
    return list;
  }

  List<InsuranceProduct> get _filtered {
    return _products.where((p) {
      bool c = _selectedCompany == 'All' || p.company == _selectedCompany;
      bool s =
          _search.isEmpty ||
          p.planName.toLowerCase().contains(_search.toLowerCase()) ||
          p.company.toLowerCase().contains(_search.toLowerCase());
      return c && s;
    }).toList();
  }

  void _addProduct() {
    if (_companyCtrl.text.trim().isEmpty ||
        _planCtrl.text.trim().isEmpty ||
        _priceCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill Company, Plan Name and Price'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    int price = int.tryParse(_priceCtrl.text.trim()) ?? 0;
    String company = _companyCtrl.text.trim();
    setState(() {
      _products.insert(
        0,
        InsuranceProduct(
          company: company,
          initial: company.isNotEmpty ? company[0].toUpperCase() : 'A',
          color: _newColor,
          planName: _planCtrl.text.trim(),
          price: price,
          covers: _coversCtrl.text.trim().isEmpty
              ? 'Outpatient • Inpatient'
              : _coversCtrl.text.trim(),
          desc: _descCtrl.text.trim().isEmpty
              ? 'New product added by $company via AfyaLink Platform.'
              : _descCtrl.text.trim(),
          rating: 5.0,
          tag: _newTag,
          subscribers: 0,
        ),
      );
      _tab = 0;
      _selectedCompany = 'All';
      _companyCtrl.clear();
      _planCtrl.clear();
      _priceCtrl.clear();
      _coversCtrl.clear();
      _descCtrl.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Product published! It is now LIVE in Marketplace.'),
        backgroundColor: Color(0xFF00796B),
      ),
    );
  }

  void _subscribe(InsuranceProduct p) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            left: 18,
            right: 18,
            top: 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: p.color,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: Text(
                        p.initial,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 20,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.company,
                          style: const TextStyle(
                            color: Colors.black54,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          p.planName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                p.desc,
                style: const TextStyle(color: Colors.black87, fontSize: 13),
              ),
              const SizedBox(height: 8),
              Text(
                'Covers: ${p.covers}',
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8E1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('You pay'),
                    Flexible(
                      child: Text(
                        'UGX ${p.price} / month',
                        textAlign: TextAlign.end,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF00796B),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Pay with',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: _payChip('MTN MoMo', true)),
                  const SizedBox(width: 8),
                  Expanded(child: _payChip('Airtel Money', false)),
                  const SizedBox(width: 8),
                  Expanded(child: _payChip('Card', false)),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF00796B),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(ctx);
                    setState(() => _myCover = '${p.company} • ${p.planName}');
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Subscribed to ${p.planName} • Digital card sent to 0772450890',
                        ),
                        backgroundColor: const Color(0xFF00796B),
                      ),
                    );
                  },
                  child: Text(
                    'CONFIRM • PAY UGX ${p.price}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              const Center(
                child: Text(
                  'Money goes to insurer • AfyaLink takes small platform fee',
                  style: TextStyle(fontSize: 11, color: Colors.black54),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Widget _payChip(String label, bool selected) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: selected ? const Color(0xFFE0F2F1) : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: selected ? const Color(0xFF00796B) : Colors.grey.shade300,
          width: selected ? 2 : 1,
        ),
      ),
      child: Center(
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
        ),
      ),
    );
  }

  Widget _input(
    TextEditingController c,
    String label,
    String hint, {
    TextInputType? type,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: c,
        keyboardType: type,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _companyCtrl.dispose();
    _planCtrl.dispose();
    _priceCtrl.dispose();
    _coversCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isWide = MediaQuery.of(context).size.width > 700;
    int crossCount = isWide ? 3 : 2;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1100),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.fromLTRB(14, 10, 14, 0),
              padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF00695C), Color(0xFF0277BD)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.shield_rounded,
                      color: Color(0xFF00796B),
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Insurance Platform',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(height: 1),
                        Text(
                          'Companies add products • People compare & subscribe',
                          style: TextStyle(color: Colors.white70, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.20),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${_products.length} PRODUCTS',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 14),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _tabBtn(0, Icons.store_rounded, 'Marketplace'),
                  ),
                  Expanded(
                    child: _tabBtn(
                      1,
                      Icons.add_business_rounded,
                      'Add Product',
                    ),
                  ),
                  Expanded(
                    child: _tabBtn(2, Icons.dashboard_rounded, 'My Products'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: _tab == 0
                  ? _buildMarketplace(crossCount)
                  : _tab == 1
                  ? _buildAddProduct()
                  : _buildMyProducts(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabBtn(int index, IconData icon, String label) {
    bool sel = _tab == index;
    return InkWell(
      onTap: () => setState(() => _tab = index),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: sel ? const Color(0xFF00796B) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: sel ? Colors.white : Colors.black54),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: sel ? Colors.white : Colors.black54,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMarketplace(int crossCount) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
      children: [
        if (_myCover.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: const Color(0xFFE0F2F1),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF00796B)),
            ),
            child: Row(
              children: [
                const Icon(Icons.verified_rounded, color: Color(0xFF00796B)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Your Active Cover',
                        style: TextStyle(fontSize: 11, color: Colors.black54),
                      ),
                      Text(
                        _myCover,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const Text(
                  'VIEW CARD →',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF00796B),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        if (_myCover.isNotEmpty) const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: TextField(
            onChanged: (v) => setState(() => _search = v),
            decoration: const InputDecoration(
              hintText: 'Search company, plan, family, maternity...',
              prefixIcon: Icon(Icons.search_rounded, color: Color(0xFF00796B)),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 11),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Companies on AfyaLink',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _companies.map((c) {
              bool sel = _selectedCompany == c;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: InkWell(
                  onTap: () => setState(() => _selectedCompany = c),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: sel ? const Color(0xFF00796B) : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: sel
                            ? const Color(0xFF00796B)
                            : Colors.grey.shade300,
                      ),
                    ),
                    child: Text(
                      c,
                      style: TextStyle(
                        color: sel ? Colors.white : Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          '${_filtered.length} Products • Added by insurers',
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _filtered.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossCount,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.78,
          ),
          itemBuilder: (context, i) {
            final p = _filtered[i];
            return InkWell(
              onTap: () => _subscribe(p),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.shade200),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: p.color,
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: Center(
                            child: Text(
                              p.initial,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 17,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.company,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.black54,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                p.planName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF8E1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 11,
                                color: Colors.amber,
                              ),
                              Text(
                                ' ${p.rating}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: p.color.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        p.tag,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: p.color,
                          fontSize: 8,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      p.covers,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      p.desc,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.black87,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'UGX ${p.price} / mo',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: p.color,
                              fontWeight: FontWeight.w900,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${p.subscribers} joined',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () => _subscribe(p),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF00796B),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'SUBSCRIBE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        const Center(
          child: Text(
            'AfyaLink is a marketplace • Insurers are licensed by IRA Uganda • AfyaLink does not underwrite cover',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: Colors.black54),
          ),
        ),
      ],
    );
  }

  Widget _buildAddProduct() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
      children: [
        Container(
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
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.business_rounded,
                  color: Colors.black,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'For Insurance Companies',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                    SizedBox(height: 1),
                    Text(
                      'Add your product • Reach 12k+ users • Get paid via MoMo',
                      style: TextStyle(color: Colors.white70, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Add New Product',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
        ),
        const SizedBox(height: 3),
        const Text(
          'Fill this form — your product goes LIVE instantly in Marketplace.',
          style: TextStyle(fontSize: 12, color: Colors.black54),
        ),
        const SizedBox(height: 12),
        _input(
          _companyCtrl,
          'Company Name *',
          'e.g. Jubilee, Sanlam, Prudential',
        ),
        _input(_planCtrl, 'Plan Name *', 'e.g. Family Gold, Health Plus'),
        _input(
          _priceCtrl,
          'Price per Month (UGX) *',
          'e.g. 75000',
          type: TextInputType.number,
        ),
        _input(
          _coversCtrl,
          'What it Covers',
          'e.g. 5 Family • Outpatient • Maternity • Dental',
        ),
        _input(
          _descCtrl,
          'Description',
          'Tell users why they should choose this plan...',
        ),
        const SizedBox(height: 4),
        const Text(
          'Plan Tag',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children:
              [
                'FAMILY',
                'BEST VALUE',
                'PREMIUM',
                'CHEAPEST',
                'CORPORATE',
                'MOST POPULAR',
              ].map((t) {
                bool sel = _newTag == t;
                return ChoiceChip(
                  label: Text(t),
                  selected: sel,
                  selectedColor: const Color(0xFF00796B),
                  labelStyle: TextStyle(
                    color: sel ? Colors.white : Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                  onSelected: (_) => setState(() => _newTag = t),
                );
              }).toList(),
        ),
        const SizedBox(height: 12),
        const Text(
          'Brand Color',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        const SizedBox(height: 8),
        Row(
          children:
              [
                const Color(0xFF0D47A1),
                const Color(0xFF00796B),
                const Color(0xFFD32F2F),
                const Color(0xFFEF6C00),
                const Color(0xFF6A1B9A),
                const Color(0xFF0288D1),
              ].map((c) {
                bool sel = _newColor == c;
                return Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: InkWell(
                    onTap: () => setState(() => _newColor = c),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: sel ? Colors.black : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: sel
                          ? const Icon(
                              Icons.check_rounded,
                              color: Colors.white,
                              size: 18,
                            )
                          : null,
                    ),
                  ),
                );
              }).toList(),
        ),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF00796B),
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: _addProduct,
            icon: const Icon(Icons.rocket_launch_rounded, size: 18),
            label: const Text(
              'PUBLISH PRODUCT • GO LIVE',
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Center(
          child: Text(
            'No coding • No approval delay • Edit / delete anytime in My Products',
            style: TextStyle(fontSize: 11, color: Colors.black54),
          ),
        ),
      ],
    );
  }

  Widget _buildMyProducts() {
    int totalSubs = _products.fold(0, (sum, p) => sum + p.subscribers);
    int totalRevenue = _products.fold(
      0,
      (sum, p) => sum + (p.price * p.subscribers),
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
      children: [
        Row(
          children: [
            Expanded(
              child: _dashCard(
                'Products',
                '${_products.length}',
                Icons.inventory_rounded,
                const Color(0xFF00796B),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _dashCard(
                'Subscribers',
                '$totalSubs',
                Icons.people_rounded,
                const Color(0xFF0288D1),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _dashCard(
                'Revenue / mo',
                'UGX ${totalRevenue ~/ 1000}k',
                Icons.account_balance_wallet_rounded,
                const Color(0xFFEF6C00),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        const Text(
          'Your Products',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
        ),
        const SizedBox(height: 3),
        const Text(
          'These are LIVE in Marketplace. Tap delete to remove.',
          style: TextStyle(fontSize: 12, color: Colors.black54),
        ),
        const SizedBox(height: 10),
        ..._products.map((p) {
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: p.color,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      p.initial,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.planName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        '${p.company} • UGX ${p.price} / mo • ${p.subscribers} subscribers',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                      ),
                      Text(
                        p.covers,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'LIVE',
                    style: TextStyle(
                      color: Color(0xFF2E7D32),
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: () => setState(() => _products.remove(p)),
                  child: const Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.red,
                    size: 20,
                  ),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => setState(() => _tab = 1),
            icon: const Icon(Icons.add_rounded),
            label: const Text(
              'ADD ANOTHER PRODUCT',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  Widget _dashCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}
