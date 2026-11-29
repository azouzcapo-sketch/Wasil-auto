import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models.dart';
import '../../data/repository.dart';
import '../../state/store.dart';
import '../../theme.dart';

class PartFormScreen extends StatefulWidget {
  final String shopId;
  final Part? part;
  const PartFormScreen({super.key, required this.shopId, this.part});

  @override
  State<PartFormScreen> createState() => _PartFormScreenState();
}

class _PartFormScreenState extends State<PartFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.part?.name);
  late final _brand = TextEditingController(text: widget.part?.brand);
  late final _ref = TextEditingController(text: widget.part?.reference);
  late final _price = TextEditingController(
      text: widget.part == null ? '' : widget.part!.price.toStringAsFixed(3));
  late final _stock = TextEditingController(text: '${widget.part?.stock ?? 1}');
  late String? _category = widget.part?.categoryId;
  late final Set<String> _fits = {...?widget.part?.fits};
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_name, _brand, _ref, _price, _stock]) {
      c.dispose();
    }
    super.dispose();
  }

  double? _num(String s) => double.tryParse(s.trim().replaceAll(',', '.'));

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final p = Part(
      id: widget.part?.id ?? '',
      categoryId: _category!,
      name: _name.text.trim(),
      brand: _brand.text.trim(),
      reference: _ref.text.trim(),
      price: _num(_price.text)!,
      shopId: widget.shopId,
      stock: int.tryParse(_stock.text.trim()) ?? 0,
      fits: _fits.toList(),
    );
    try {
      await context.read<Repository>().savePart(p);
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      _fail();
    }
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تفسخ القطعة هاذي؟'),
        content: Text(widget.part!.name),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('لا')),
          FilledButton(
              style: FilledButton.styleFrom(backgroundColor: C.red),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('فسّخ')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await context.read<Repository>().deletePart(widget.part!.id);
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      _fail();
    }
  }

  void _fail() {
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ما تسجّلش. ثبّت في الكونيكسيون وعاود.')));
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<Store>();
    final models = {for (final v in store.vehicles) v.makeModel}.toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.part == null ? 'قطعة جديدة' : 'بدّل القطعة'),
        actions: [
          if (widget.part != null)
            IconButton(
                tooltip: 'فسّخ',
                onPressed: _busy ? null : _delete,
                icon: const Icon(Icons.delete_outline)),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(20), children: [
          TextFormField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'إسم القطعة'),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'لازم' : null,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _category,
            decoration: const InputDecoration(labelText: 'الصنف'),
            items: [
              for (final c in store.categories)
                DropdownMenuItem(value: c.id, child: Text(c.label)),
            ],
            onChanged: (v) => setState(() => _category = v),
            validator: (v) => v == null ? 'اختار الصنف' : null,
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: TextFormField(
                controller: _brand,
                decoration: const InputDecoration(labelText: 'الماركة'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _ref,
                textDirection: TextDirection.ltr,
                decoration: const InputDecoration(labelText: 'الريفيرونس'),
              ),
            ),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: TextFormField(
                controller: _price,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'السوم', suffixText: 'د.ت'),
                validator: (v) {
                  final n = _num(v ?? '');
                  return (n == null || n <= 0) ? 'سوم موش صحيح' : null;
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _stock,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'الستوك (العدد)'),
                validator: (v) => int.tryParse(v?.trim() ?? '') == null ? 'عدد' : null,
              ),
            ),
          ]),
          const SizedBox(height: 16),
          const Text('تمشي مع (ما تختار شي = الكراهب الكل)',
              style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final m in models)
              FilterChip(
                label: Text(m),
                selected: _fits.contains(m),
                onSelected: (on) => setState(() => on ? _fits.add(m) : _fits.remove(m)),
              ),
          ]),
          const SizedBox(height: 24),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
            onPressed: _busy ? null : _save,
            child: Text(_busy ? 'لحظة…' : 'سجّل'),
          ),
        ]),
      ),
    );
  }
}
