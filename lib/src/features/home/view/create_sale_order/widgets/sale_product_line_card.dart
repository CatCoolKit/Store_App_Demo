import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';
import 'package:store_app_demo/src/features/products/model/product_item.dart';

class SaleLineSnapshot {
  SaleLineSnapshot({
    required this.productId,
    required this.name,
    required this.sku,
    required this.unit,
    required this.stock,
    required this.defaultUnitPrice,
    required this.defaultVat,
  });

  final String productId;
  final String name;
  final String sku;
  final String unit;
  final int stock;
  final int defaultUnitPrice;
  final double defaultVat;

  factory SaleLineSnapshot.fromProduct(ProductItem p) {
    return SaleLineSnapshot(
      productId: p.id,
      name: p.name,
      sku: p.sku,
      unit: p.unit,
      stock: p.stock,
      defaultUnitPrice: p.retailPrice,
      defaultVat: p.vat,
    );
  }
}

class SaleProductLineCard extends StatefulWidget {
  const SaleProductLineCard({
    super.key,
    required this.index,
    required this.snapshot,
    required this.onDeleted,
    required this.onLineTotalChanged,
    required this.onQtyChanged,
  });

  final int index;
  final SaleLineSnapshot snapshot;
  final VoidCallback onDeleted;
  final ValueChanged<int> onLineTotalChanged;
  final ValueChanged<int> onQtyChanged;

  static String formatMoney(int value) {
    final raw = value.abs().toString();
    final buf = StringBuffer();
    for (var i = 0; i < raw.length; i++) {
      final reverse = raw.length - i;
      buf.write(raw[i]);
      if (reverse > 1 && reverse % 3 == 1) {
        buf.write('.');
      }
    }
    final s = buf.toString();
    return value < 0 ? '-$s đ' : '$s đ';
  }

  static int parseDigits(String s) {
    return int.tryParse(s.replaceAll('.', '').replaceAll(',', '').trim()) ?? 0;
  }

  static double parseDecimal(String s) {
    return double.tryParse(s.replaceAll(',', '.').trim()) ?? 0;
  }

  @override
  State<SaleProductLineCard> createState() => _SaleProductLineCardState();
}

class _SaleProductLineCardState extends State<SaleProductLineCard> {
  late final TextEditingController _qtyController;
  late final TextEditingController _priceController;
  late final TextEditingController _vatController;
  bool _vatPercentMode = true;

  @override
  void initState() {
    super.initState();
    _qtyController = TextEditingController(text: '1');
    _priceController = TextEditingController(
      text: widget.snapshot.defaultUnitPrice.toString(),
    );
    _vatController = TextEditingController(
      text: widget.snapshot.defaultVat == widget.snapshot.defaultVat.roundToDouble()
          ? widget.snapshot.defaultVat.toInt().toString()
          : widget.snapshot.defaultVat.toStringAsFixed(1),
    );
    _qtyController.addListener(_notify);
    _priceController.addListener(_notify);
    _vatController.addListener(_notify);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.onLineTotalChanged(computeLineTotal());
      }
    });
  }

  void _notify() {
    widget.onLineTotalChanged(computeLineTotal());
    final q = SaleProductLineCard.parseDigits(_qtyController.text);
    widget.onQtyChanged(q < 1 ? 1 : q);
  }

  @override
  void dispose() {
    _qtyController.removeListener(_notify);
    _priceController.removeListener(_notify);
    _vatController.removeListener(_notify);
    _qtyController.dispose();
    _priceController.dispose();
    _vatController.dispose();
    super.dispose();
  }

  int computeLineTotal() {
    final q = SaleProductLineCard.parseDigits(_qtyController.text);
    final qty = q < 1 ? 1 : q;
    final price = SaleProductLineCard.parseDigits(_priceController.text);
    final vat = SaleProductLineCard.parseDecimal(_vatController.text);
    final base = qty * price;
    if (_vatPercentMode) {
      return (base * (1 - vat / 100)).round();
    }
    return (base - vat.round()).clamp(0, 999999999999);
  }

  void _bumpQty(int delta) {
    final q = SaleProductLineCard.parseDigits(_qtyController.text);
    final next = (q < 1 ? 1 : q) + delta;
    _qtyController.text = next < 1 ? '1' : '$next';
  }

  OutlineInputBorder _border() {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: Colors.grey.shade400),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.snapshot;
    final brown = AppColors.brandBrown;

    Widget vatModeSuffix() {
      final selectedBg = brown;
      final unselectedBg = Colors.grey.shade200;
      return Padding(
        padding: const EdgeInsets.only(right: 4),
        child: Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    setState(() => _vatPercentMode = true);
                    _notify();
                  },
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    height: 30,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: _vatPercentMode ? selectedBg : unselectedBg,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Center(
                      child: Text(
                        '%',
                        style: TextStyle(
                          color:
                              _vatPercentMode ? Colors.white : AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 2),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    setState(() => _vatPercentMode = false);
                    _notify();
                  },
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    height: 30,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: !_vatPercentMode ? selectedBg : unselectedBg,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Center(
                      child: Text(
                        'đ',
                        style: TextStyle(
                          color:
                              !_vatPercentMode ? Colors.white : AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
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

    final qtyDisplay = SaleProductLineCard.parseDigits(_qtyController.text);
    final qtySafe = qtyDisplay < 1 ? 1 : qtyDisplay;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${widget.index}. ${s.name}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 17,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              IconButton(
                onPressed: widget.onDeleted,
                icon: Icon(Icons.delete_outline_rounded, color: brown),
              ),
            ],
          ),
          Text(
            s.sku,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Material(
                    color: brown,
                    borderRadius: BorderRadius.circular(6),
                    child: InkWell(
                      onTap: () => _bumpQty(-1),
                      borderRadius: BorderRadius.circular(6),
                      child: const SizedBox(
                        width: 36,
                        height: 40,
                        child: Center(
                          child: Text(
                            '−',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 52,
                    child: TextField(
                      controller: _qtyController,
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      decoration: InputDecoration(
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(vertical: 10),
                        border: _border(),
                        enabledBorder: _border(),
                      ),
                    ),
                  ),
                  Material(
                    color: brown,
                    borderRadius: BorderRadius.circular(6),
                    child: InkWell(
                      onTap: () => _bumpQty(1),
                      borderRadius: BorderRadius.circular(6),
                      child: const SizedBox(
                        width: 36,
                        height: 40,
                        child: Center(
                          child: Text(
                            '+',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _priceController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.only(
                      left: 12,
                      right: 8,
                      top: 12,
                      bottom: 12,
                    ),
                    suffixText: 'đ',
                    suffixStyle: TextStyle(
                      color: Colors.deepOrange.shade700,
                      fontWeight: FontWeight.w700,
                    ),
                    border: _border(),
                    enabledBorder: _border(),
                  ),
                  style: TextStyle(
                    color: Colors.deepOrange.shade700,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Đơn vị: ${s.unit} - SL: $qtySafe',
            style: TextStyle(
              color: Colors.grey.shade800,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          Divider(color: Colors.grey.shade400, height: 20),
          Text(
            'VAT',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: TextField(
                  controller: _vatController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  decoration: InputDecoration(
                    isDense: true,
                    suffix: vatModeSuffix(),
                    contentPadding: const EdgeInsets.only(
                      left: 12,
                      right: 8,
                      top: 12,
                      bottom: 12,
                    ),
                    border: _border(),
                    enabledBorder: _border(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 18,
                  color: brown,
                ),
                const SizedBox(width: 6),
                Text(
                  'Tổng tiền: ${SaleProductLineCard.formatMoney(computeLineTotal())}',
                  style: TextStyle(
                    color: brown,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

