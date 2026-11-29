import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config.dart';
import '../main.dart' show firebaseError;
import '../data/models.dart';
import '../state/session.dart';
import '../state/store.dart';
import '../theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _pin = TextEditingController();
  Role _role = Role.client;
  String? _shopId;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _pin.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await context.read<Session>().login(
            name: _name.text.trim(),
            phone: _phone.text.trim(),
            role: _role,
            shopId: _role == Role.shop ? _shopId : null,
          );
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('ما نجمناش ندخلو. ثبّت في الكونيكسيون وعاود.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<Store>();
    final t = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: C.navy,
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
            children: [
              Row(children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                      color: C.amber, borderRadius: BorderRadius.circular(16)),
                  child: const Icon(Icons.local_shipping, color: C.navy, size: 32),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(AppConfig.appName,
                        style: t.headlineSmall?.copyWith(color: Colors.white)),
                    const Text('قطعة كرهبتك توصلك وين ما تحب',
                        style: TextStyle(color: C.onNavyMuted)),
                  ]),
                ),
              ]),
              const SizedBox(height: 32),
              const Text('شكونك؟',
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final r in Role.values)
                  ChoiceChip(
                    label: Text(r.label),
                    selected: _role == r,
                    onSelected: (_) => setState(() => _role = r),
                    selectedColor: C.amber,
                    labelStyle: TextStyle(
                        color: _role == r ? C.navy : Colors.white,
                        fontWeight: FontWeight.w700),
                    backgroundColor: C.navy2,
                    side: BorderSide.none,
                  ),
              ]),
              const SizedBox(height: 20),
              TextFormField(
                controller: _name,
                decoration: InputDecoration(
                    labelText: _role == Role.shop ? 'إسمك (مسؤول المحل)' : 'الإسم'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'لازم' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                textDirection: TextDirection.ltr,
                decoration: const InputDecoration(labelText: 'رقم التليفون'),
                validator: (v) =>
                    (v == null || v.replaceAll(RegExp(r'\D'), '').length < 8)
                        ? 'رقم موش صحيح'
                        : null,
              ),
              if (_role == Role.shop) ...[
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _shopId,
                  decoration: const InputDecoration(labelText: 'المحل متاعك'),
                  items: [
                    for (final s in store.shops)
                      DropdownMenuItem(value: s.id, child: Text('${s.name} · ${s.city}')),
                  ],
                  onChanged: (v) => setState(() => _shopId = v),
                  validator: (v) => v == null ? 'اختار المحل' : null,
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: Text('المحل متاعك موش موجود؟ اطلب من الـAdmin يزيدو.',
                      style: TextStyle(color: C.onNavyMuted, fontSize: 12)),
                ),
              ],
              if (_role == Role.admin) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _pin,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'كود الـAdmin'),
                  validator: (v) => v == store.settings.adminPin ? null : 'الكود غالط',
                ),
              ],
              const SizedBox(height: 24),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: C.amber,
                  foregroundColor: C.navy,
                  minimumSize: const Size.fromHeight(54),
                ),
                onPressed: _busy ? null : _submit,
                child: Text(_busy ? 'لحظة…' : 'ادخل'),
              ),
              const SizedBox(height: 16),
              Text(
                store.isLive ? '● متّصل بالسيرفور' : '○ Mode démo: المعطيات تقعد في التليفون هذا برك',
                textAlign: TextAlign.center,
                style: const TextStyle(color: C.onNavyMuted, fontSize: 12),
              ),
              if (!store.isLive && firebaseError != null) ...[
                const SizedBox(height: 8),
                SelectableText(
                  'السبب: ${firebaseError!.length > 300 ? firebaseError!.substring(0, 300) : firebaseError!}',
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(color: C.amber, fontSize: 11),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
