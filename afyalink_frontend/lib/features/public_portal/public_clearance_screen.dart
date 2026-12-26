import 'package:flutter/material.dart';
import '../users/home_map/models/health_profile.dart';

class PublicClearancePortalScreen extends StatefulWidget {
  final void Function(String name, String email) onAuthSuccess;
  const PublicClearancePortalScreen({super.key, required this.onAuthSuccess});
  @override State<PublicClearancePortalScreen> createState() => _PublicClearancePortalScreenState();
}

class _PublicClearancePortalScreenState extends State<PublicClearancePortalScreen> {
  bool _isRegister = false;
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscurePass = true;
  bool _obscureConfirm = true;
  bool _loading = false;
  bool _agree = true;
  String _error = '';
  bool _showHealthForm = false;
  String _tempName = '';
  String _tempEmail = '';
  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_isRegister && !_agree) {
      setState(() => _error = 'Please agree to Terms & Privacy');
      return;
    }
    setState(() { _loading = true; _error = ''; });
    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      setState(() => _loading = false);
      String name = _nameCtrl.text.trim().isEmpty ? _emailCtrl.text.trim().split('@').first : _nameCtrl.text.trim();
      String email = _emailCtrl.text.trim();
      if (_isRegister) {
        setState(() { _tempName = name; _tempEmail = email; _showHealthForm = true; });
        return;
      }
      widget.onAuthSuccess(name, email);
    });
  }
  @override void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }
  @override Widget build(BuildContext context) {
    if (_showHealthForm) {
      return HealthProfileForm(userName: _tempName, onSave: (HealthProfile profile) => widget.onAuthSuccess(_tempName, _tempEmail), onSkip: () => widget.onAuthSuccess(_tempName, _tempEmail));
    }
    bool isDesktop = MediaQuery.of(context).size.width >= 850;
    if (!isDesktop) {
      return Scaffold(body: Container(width: double.infinity, height: double.infinity, decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF004D40), Color(0xFF00796B), Color(0xFF0288D1)], begin: Alignment.topLeft, end: Alignment.bottomRight)), child: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(16), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 460), child: Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)), child: _authForm()))))));
    }
    return Scaffold(body: Row(children: [
      Expanded(flex: 13, child: Stack(fit: StackFit.expand, children: [
        Image.asset(_isRegister ? 'assets/images/login&register/Register.JPG' : 'assets/images/login&register/Login.JPG', fit: BoxFit.cover, errorBuilder: (context, error, stack) => Container(decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF004D40), Color(0xFF00796B)], begin: Alignment.topLeft, end: Alignment.bottomRight)))),
        Container(decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.black.withValues(alpha: 0.15), Colors.black.withValues(alpha: 0.65)], begin: Alignment.topCenter, end: Alignment.bottomCenter))),
        Positioned(left: 40, right: 40, bottom: 48, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Your Health, Connected', style: TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900, height: 1.1)),
          const SizedBox(height: 10),
          Text(_isRegister ? 'Join AfyaLink to access doctors, pharmacy, ambulance and insurance across Uganda.' : 'Welcome back to AfyaLink. Doctors, pharmacy, ambulance and insurance in one place.', style: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.5)),
          const SizedBox(height: 18),
          Wrap(spacing: 8, runSpacing: 8, children: ['✓ Verified Doctors','✓ 24/7 Emergency','✓ SafeBoda Delivery'].map((t) => Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20)), child: Text(t, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)))).toList()),
        ])),
        Positioned(top: 28, left: 32, child: Row(children: [
          Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(11)), child: const Icon(Icons.local_hospital_rounded, color: Color(0xFF00796B), size: 22)),
          const SizedBox(width: 10),
          const Text('AfyaLink', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
        ])),
      ])),
      Expanded(flex: 7, child: Container(color: Colors.white, child: Center(child: SingleChildScrollView(padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: _authForm()))))),
    ]));
  }
  Widget _authForm() {
    return Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      Row(children: [
        Container(width: 48, height: 48, decoration: BoxDecoration(color: const Color(0xFFE0F2F1), borderRadius: BorderRadius.circular(13)), child: const Icon(Icons.health_and_safety_rounded, color: Color(0xFF00796B), size: 26)),
        const SizedBox(width: 10),
        const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('AfyaLink', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
          Text('Digital Health & Emergency Network', style: TextStyle(fontSize: 11, color: Colors.black54)),
        ]),
      ]),
      const SizedBox(height: 20),
      Text(_isRegister ? 'Create your account' : 'Welcome back', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20)),
      const SizedBox(height: 4),
      Text(_isRegister ? 'Register to access doctors, pharmacy, ambulance & insurance' : 'Login with your email and password', style: const TextStyle(color: Colors.black54, fontSize: 13)),
      const SizedBox(height: 16),
      if (_isRegister) ...[
        TextFormField(controller: _nameCtrl, validator: (v) => _isRegister && (v == null || v.trim().isEmpty) ? 'Enter your full name' : null, decoration: _dec('Full Name', 'e.g. Grace Atim', Icons.person_rounded)),
        const SizedBox(height: 12),
      ],
      TextFormField(controller: _emailCtrl, keyboardType: TextInputType.emailAddress, validator: (v) {
        if (v == null || v.trim().isEmpty) return 'Enter your email';
        if (!v.contains('@') || !v.contains('.')) return 'Enter a valid email';
        return null;
      }, decoration: _dec('Email Address', 'you@example.com', Icons.email_rounded)),
      const SizedBox(height: 12),
      if (_isRegister) ...[
        TextFormField(controller: _phoneCtrl, keyboardType: TextInputType.phone, validator: (v) => _isRegister && (v == null || v.trim().isEmpty) ? 'Enter your phone number' : null, decoration: _dec('Phone Number', '+256 772 450 890', Icons.phone_android_rounded)),
        const SizedBox(height: 12),
      ],
      TextFormField(controller: _passCtrl, obscureText: _obscurePass, validator: (v) {
        if (v == null || v.isEmpty) return 'Enter your password';
        if (v.length < 6) return 'Password must be at least 6 characters';
        return null;
      }, decoration: _dec('Password', '••••••••', Icons.lock_rounded, suffix: InkWell(onTap: () => setState(() => _obscurePass = !_obscurePass), child: Icon(_obscurePass ? Icons.visibility_off_rounded : Icons.visibility_rounded, color: Colors.grey, size: 20)))),
      if (_isRegister) ...[
        const SizedBox(height: 12),
        TextFormField(controller: _confirmCtrl, obscureText: _obscureConfirm, validator: (v) {
          if (_isRegister && (v == null || v.isEmpty)) return 'Confirm your password';
          if (_isRegister && v != _passCtrl.text) return 'Passwords do not match';
          return null;
        }, decoration: _dec('Confirm Password', '••••••••', Icons.lock_outline_rounded, suffix: InkWell(onTap: () => setState(() => _obscureConfirm = !_obscureConfirm), child: Icon(_obscureConfirm ? Icons.visibility_off_rounded : Icons.visibility_rounded, color: Colors.grey, size: 20)))),
        const SizedBox(height: 6),
        CheckboxListTile(contentPadding: EdgeInsets.zero, dense: true, controlAffinity: ListTileControlAffinity.leading, value: _agree, activeColor: const Color(0xFF00796B), title: const Text('I agree to Terms & Privacy', style: TextStyle(fontSize: 12)), onChanged: (v) => setState(() => _agree = v ?? false)),
      ],
      if (_error.isNotEmpty) Container(width: double.infinity, margin: const EdgeInsets.only(top: 8), padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: const Color(0xFFFFEBEE), borderRadius: BorderRadius.circular(10)), child: Text(_error, style: const TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold))),
      const SizedBox(height: 14),
      SizedBox(width: double.infinity, child: FilledButton(style: FilledButton.styleFrom(backgroundColor: const Color(0xFF00796B), padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13))), onPressed: _loading ? null : _submit, child: _loading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : Text(_isRegister ? 'REGISTER' : 'LOGIN', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 1)))),
      const SizedBox(height: 12),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(_isRegister ? 'Already have an account? ' : "Don't have an account? ", style: const TextStyle(color: Colors.black54, fontSize: 13)),
        InkWell(onTap: () => setState(() { _isRegister = !_isRegister; _error = ''; }), child: Text(_isRegister ? 'Login' : 'Register', style: const TextStyle(color: Color(0xFF00796B), fontWeight: FontWeight.w900, fontSize: 13))),
      ]),
      const SizedBox(height: 8),
      const Center(child: Text('Demo: any email + password (6+ chars) works', style: TextStyle(fontSize: 11, color: Colors.black54))),
    ]));
  }
  InputDecoration _dec(String label, String hint, IconData icon, {Widget? suffix}) {
    return InputDecoration(labelText: label, hintText: hint, prefixIcon: Icon(icon, color: const Color(0xFF00796B), size: 20), suffixIcon: suffix, border: OutlineInputBorder(borderRadius: BorderRadius.circular(13)));
  }
}

class HealthProfileForm extends StatefulWidget {
  final String userName;
  final void Function(HealthProfile profile) onSave;
  final VoidCallback onSkip;
  const HealthProfileForm({super.key, required this.userName, required this.onSave, required this.onSkip});
  @override State<HealthProfileForm> createState() => _HealthProfileFormState();
}

class _HealthProfileFormState extends State<HealthProfileForm> {
  final _allergyCtrl = TextEditingController();
  final _medsCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _ice1NameCtrl = TextEditingController();
  final _ice1PhoneCtrl = TextEditingController();
  final _ice2NameCtrl = TextEditingController();
  final _ice2PhoneCtrl = TextEditingController();
  DateTime? _dob;
  String? _bloodGroup;
  final List<String> _allergies = [];
  final List<String> _illnesses = [];
  final List<String> _bloodGroups = ['Unknown','O+','O-','A+','A-','B+','B-','AB+','AB-'];
  final List<String> _commonIllnesses = ['Asthma','Diabetes','Hypertension','Epilepsy','Sickle Cell','Heart Problem','Ulcers','Allergy / Sinus'];
  @override void dispose() {
    _allergyCtrl.dispose();
    _medsCtrl.dispose();
    _notesCtrl.dispose();
    _ice1NameCtrl.dispose();
    _ice1PhoneCtrl.dispose();
    _ice2NameCtrl.dispose();
    _ice2PhoneCtrl.dispose();
    super.dispose();
  }
  Future<void> _pickDob() async {
    final picked = await showDatePicker(context: context, initialDate: DateTime(2000, 1, 1), firstDate: DateTime(1940), lastDate: DateTime.now());
    if (picked != null) setState(() => _dob = picked);
  }
  String? _clean(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();
  void _save() {
    widget.onSave(HealthProfile(dateOfBirth: _dob, bloodGroup: _bloodGroup, allergies: List.from(_allergies), illnesses: List.from(_illnesses), currentMedications: _clean(_medsCtrl), chronicNotes: _clean(_notesCtrl), ice1Name: _clean(_ice1NameCtrl), ice1Phone: _clean(_ice1PhoneCtrl), ice2Name: _clean(_ice2NameCtrl), ice2Phone: _clean(_ice2PhoneCtrl)));
  }
  @override Widget build(BuildContext context) {
    return Scaffold(body: Container(width: double.infinity, height: double.infinity, decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF004D40), Color(0xFF00796B), Color(0xFF0288D1)], begin: Alignment.topLeft, end: Alignment.bottomRight)), child: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(16), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 460), child: Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      Row(children: [
        Container(width: 48, height: 48, decoration: BoxDecoration(color: const Color(0xFFE0F2F1), borderRadius: BorderRadius.circular(13)), child: const Icon(Icons.medical_information_rounded, color: Color(0xFF00796B), size: 26)),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Your Health Profile', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
          Text('Hi ${widget.userName}', style: const TextStyle(fontSize: 12, color: Colors.black54)),
        ])),
        TextButton(onPressed: widget.onSkip, child: const Text('SKIP', style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF00796B)))),
      ]),
      const SizedBox(height: 12),
      Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFFE0F2F1), borderRadius: BorderRadius.circular(12)), child: const Text('Help doctors save you faster if you get an accident. All questions are OPTIONAL.', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF004D40)))),
      const SizedBox(height: 18),
      _label('1. Date of Birth'),
      InkWell(onTap: _pickDob, child: InputDecorator(decoration: _dec('', Icons.calendar_today_outlined), child: Text(_dob == null ? 'Select date of birth (optional)' : '${_dob!.day}/${_dob!.month}/${_dob!.year}', style: TextStyle(color: _dob == null ? Colors.black54 : Colors.black87)))),
      const SizedBox(height: 14),
      _label('2. Blood Group'),
      DropdownButtonFormField<String>(initialValue: _bloodGroup, hint: const Text('Select blood group (optional)'), decoration: _dec('', null), items: _bloodGroups.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(), onChanged: (v) => setState(() => _bloodGroup = v)),
      const SizedBox(height: 14),
      _label('3. What are your allergies?'),
      const Text('e.g. Penicillin, Peanuts, Dust', style: TextStyle(color: Colors.black54, fontSize: 11)),
      const SizedBox(height: 8),
      Row(children: [
        Expanded(child: TextField(controller: _allergyCtrl, decoration: _dec('Type allergy', Icons.add_alert_outlined))),
        const SizedBox(width: 8),
        FilledButton(style: FilledButton.styleFrom(backgroundColor: const Color(0xFF00796B)), onPressed: () {
          final v = _allergyCtrl.text.trim();
          if (v.isNotEmpty) setState(() { _allergies.add(v); _allergyCtrl.clear(); });
        }, child: const Text('Add')),
      ]),
      if (_allergies.isNotEmpty) ...[
        const SizedBox(height: 8),
        Wrap(spacing: 8, children: _allergies.map((a) => Chip(label: Text(a), deleteIcon: const Icon(Icons.close, size: 16), onDeleted: () => setState(() => _allergies.remove(a)))).toList()),
      ],
      const SizedBox(height: 14),
      _label('4. Common illnesses you have?'),
      const Text('Tap to select. Optional.', style: TextStyle(color: Colors.black54, fontSize: 11)),
      const SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 8, children: _commonIllnesses.map((ill) {
        bool selected = _illnesses.contains(ill);
        return FilterChip(label: Text(ill), selected: selected, selectedColor: const Color(0xFFB2DFDB), onSelected: (v) => setState(() => v ? _illnesses.add(ill) : _illnesses.remove(ill)));
      }).toList()),
      const SizedBox(height: 14),
      _label('5. Medications you take now?'),
      TextField(controller: _medsCtrl, decoration: _dec('e.g. Ventolin inhaler (optional)', Icons.medication_outlined)),
      const SizedBox(height: 14),
      _label('6. Anything else doctor should know?'),
      TextField(controller: _notesCtrl, maxLines: 2, decoration: _dec('e.g. I faint when I see blood (optional)', null)),
      const SizedBox(height: 14),
      _label('7. Emergency Contacts (ICE)'),
      const Text('Who should we call?', style: TextStyle(color: Colors.black54, fontSize: 11)),
      const SizedBox(height: 8),
      TextField(controller: _ice1NameCtrl, decoration: _dec('Contact 1 Name e.g. Mum', Icons.person_outline)),
      const SizedBox(height: 10),
      TextField(controller: _ice1PhoneCtrl, keyboardType: TextInputType.phone, decoration: _dec('Contact 1 Phone e.g. 0772...', Icons.phone_outlined)),
      const SizedBox(height: 10),
      TextField(controller: _ice2NameCtrl, decoration: _dec('Contact 2 Name (optional)', Icons.person_outline)),
      const SizedBox(height: 10),
      TextField(controller: _ice2PhoneCtrl, keyboardType: TextInputType.phone, decoration: _dec('Contact 2 Phone (optional)', Icons.phone_outlined)),
      const SizedBox(height: 20),
      SizedBox(width: double.infinity, child: FilledButton(style: FilledButton.styleFrom(backgroundColor: const Color(0xFF00796B), padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13))), onPressed: _save, child: const Text('SAVE & CONTINUE', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14)))),
      const SizedBox(height: 10),
      SizedBox(width: double.infinity, child: TextButton(onPressed: widget.onSkip, child: const Text('Skip for now - I will fill later', style: TextStyle(color: Colors.black54)))),
    ])))))));
  }
  Widget _label(String text) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(text, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)));
  InputDecoration _dec(String hint, IconData? icon) {
    return InputDecoration(hintText: hint, prefixIcon: icon == null ? null : Icon(icon, color: Colors.black38, size: 20), filled: true, fillColor: const Color(0xFFF8FAFC), border: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: BorderSide(color: Colors.grey.shade300)), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: BorderSide(color: Colors.grey.shade300)));
  }
}