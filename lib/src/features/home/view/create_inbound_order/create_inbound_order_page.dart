import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';
import 'package:store_app_demo/src/core/utils/app_toast.dart';
import 'package:store_app_demo/src/features/home/view/create_inbound_order/widgets/inbound_arrow_field.dart';
import 'package:store_app_demo/src/features/home/view/create_inbound_order/widgets/inbound_product_line_card.dart';
import 'package:store_app_demo/src/features/home/view/create_inbound_order/widgets/select_inbound_products_sheet.dart';
import 'package:store_app_demo/src/features/home/view/create_inbound_order/widgets/select_inbound_supplier_sheet.dart';
import 'package:store_app_demo/src/features/orders/data/inbound_order_store.dart';
import 'package:store_app_demo/src/features/orders/model/inbound_order_item.dart';
import 'package:store_app_demo/src/features/products/data/product_store.dart';
import 'package:store_app_demo/src/features/products/model/product_item.dart';
import 'package:store_app_demo/src/features/products/model/supplier_item.dart';

class CreateInboundOrderPage extends StatefulWidget {
  const CreateInboundOrderPage({super.key});

  @override
  State<CreateInboundOrderPage> createState() => _CreateInboundOrderPageState();
}

class _CreateInboundOrderPageState extends State<CreateInboundOrderPage> {
  static const List<String> _paymentMethods = [
    'TM/CK',
    'Quẹt thẻ',
    'Chuyển khoản',
    'Tiền mặt',
  ];

  static const List<String> _statuses = [
    'Hoàn thành',
    'Chờ xác nhận',
    'Đã hủy',
    'Đặt cọc',
  ];

  late final TextEditingController _supplierController;
  late final TextEditingController _productController;
  late final TextEditingController _discountController;
  late final TextEditingController _vatController;
  late final TextEditingController _otherCostController;
  late final TextEditingController _totalPayController;
  late final TextEditingController _paidController;
  late final TextEditingController _noteController;

  bool _discountPercentMode = true;
  String _paymentMethod = _paymentMethods.first;
  String _status = _statuses.first;
  DateTime? _createdAt;

  final List<InboundLineSnapshot> _lines = [];
  final Map<String, int> _lineTotals = {};
  final Map<String, int> _lineQty = {};
  bool _isRecalculatingTotalPay = false;
  SupplierItem? _selectedSupplier;

  OutlineInputBorder _fieldBorder() {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: Colors.grey.shade400),
    );
  }

  @override
  void initState() {
    super.initState();
    _supplierController = TextEditingController();
    _productController = TextEditingController();
    _discountController = TextEditingController(text: '0');
    _vatController = TextEditingController(text: '0');
    _otherCostController = TextEditingController(text: '0');
    _totalPayController = TextEditingController(text: '0');
    _paidController = TextEditingController(text: '0');
    _noteController = TextEditingController();

    _discountController.addListener(_recalcTotalPay);
    _vatController.addListener(_recalcTotalPay);
    _otherCostController.addListener(_recalcTotalPay);

    _recalcTotalPay();
  }

  @override
  void dispose() {
    _supplierController.dispose();
    _productController.dispose();
    _discountController.dispose();
    _vatController.dispose();
    _otherCostController.dispose();
    _totalPayController.dispose();
    _paidController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  String _formatDateTime(DateTime dt) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(dt.day)}/${two(dt.month)}/${dt.year} ${two(dt.hour)}:${two(dt.minute)}';
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final base = _createdAt ?? now;
    final d = await showDatePicker(
      context: context,
      initialDate: base,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (d == null || !mounted) return;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(base),
    );
    if (t == null || !mounted) return;
    setState(() {
      _createdAt = DateTime(d.year, d.month, d.day, t.hour, t.minute);
    });
  }

  int _parseIntMoney(String value) {
    final cleaned = value.replaceAll('.', '').replaceAll(',', '').trim();
    return int.tryParse(cleaned) ?? 0;
  }

  double _parseDoubleMoney(String value) {
    final cleaned = value.replaceAll(',', '.').trim();
    return double.tryParse(cleaned) ?? 0;
  }

  String _formatIntMoney(int value) {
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
    return value < 0 ? '-$s' : s;
  }

  ProductItem? _findProduct(String id) {
    for (final p in ProductStore.products.value) {
      if (p.id == id) return p;
    }
    return null;
  }

  Future<void> _openProductPicker() async {
    final ids = await showSelectInboundProductsSheet(context);
    if (!mounted || ids == null) return;
    setState(() {
      for (final id in ids) {
        if (_lines.any((l) => l.productId == id)) continue;
        final p = _findProduct(id);
        if (p != null) {
          _lines.add(InboundLineSnapshot.fromProduct(p));
          _lineQty[id] = 1;
        }
      }
      _syncProductFieldText();
    });
  }

  Future<void> _openSupplierPicker() async {
    final picked = await showSelectInboundSupplierSheet(
      context,
      initialSupplierId: _selectedSupplier?.id,
    );
    if (!mounted || picked == null) return;
    setState(() {
      _selectedSupplier = picked;
      _supplierController.text = picked.name;
    });
  }

  void _syncProductFieldText() {
    if (_lines.isEmpty) {
      _productController.clear();
    } else {
      _productController.text = 'Đã chọn ${_lines.length} sản phẩm';
    }
  }

  void _removeLine(String productId) {
    setState(() {
      _lines.removeWhere((l) => l.productId == productId);
      _lineTotals.remove(productId);
      _lineQty.remove(productId);
      _syncProductFieldText();
    });
    _recalcTotalPay();
  }

  int get _sumQty =>
      _lines.fold(0, (s, l) => s + (_lineQty[l.productId] ?? 1));

  int get _sumLineTotals =>
      _lineTotals.values.fold(0, (a, b) => a + b);

  void _recalcTotalPay() {
    if (_isRecalculatingTotalPay) return;
    _isRecalculatingTotalPay = true;

    final subtotal = _sumLineTotals;
    final discountVal = _parseDoubleMoney(_discountController.text);
    final discountAmount = _discountPercentMode
        ? ((subtotal * discountVal) / 100).round()
        : discountVal.round();
    final vatAmount = _parseIntMoney(_vatController.text);
    final otherCost = _parseIntMoney(_otherCostController.text);

    final total = (subtotal - discountAmount) + vatAmount + otherCost;
    final safeTotal = total < 0 ? 0 : total;

    final formatted = _formatIntMoney(safeTotal);
    if (_totalPayController.text != formatted) {
      _totalPayController.text = formatted;
    }

    _isRecalculatingTotalPay = false;
  }

  String _inboundOrderId() {
    final now = DateTime.now();
    final y = now.year.toString();
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    final ms = (now.microsecondsSinceEpoch % 100000).toString().padLeft(5, '0');
    return 'DNH-$y$m$d-$ms';
  }

  void _createInboundOrder() {
    final supplier = _selectedSupplier;
    if (supplier == null) {
      AppToast.showWarning(context, 'Vui lòng chọn nhà cung cấp');
      return;
    }
    if (_lines.isEmpty) {
      AppToast.showWarning(context, 'Vui lòng chọn ít nhất 1 sản phẩm');
      return;
    }

    final lines = _lines.map((l) {
      final qty = _lineQty[l.productId] ?? 1;
      final total = _lineTotals[l.productId] ?? 0;
      return InboundOrderLine(
        productId: l.productId,
        productName: l.name,
        sku: l.sku,
        unit: l.unit,
        qty: qty < 1 ? 1 : qty,
        lineTotal: total < 0 ? 0 : total,
      );
    }).toList(growable: false);

    final order = InboundOrderItem(
      id: _inboundOrderId(),
      supplierId: supplier.id,
      supplierName: supplier.name,
      lines: lines,
      totalQty: _sumQty,
      productSubtotal: _sumLineTotals,
      discountValue: _parseDoubleMoney(_discountController.text),
      discountPercentMode: _discountPercentMode,
      vatAmount: _parseIntMoney(_vatController.text),
      otherCost: _parseIntMoney(_otherCostController.text),
      totalPay: _parseIntMoney(_totalPayController.text),
      paidAmount: _parseIntMoney(_paidController.text),
      paymentMethod: _paymentMethod,
      status: _status,
      note: _noteController.text.trim(),
      createdAt: _createdAt ?? DateTime.now(),
    );

    InboundOrderStore.add(order);
    AppToast.showSuccess(context, 'Đã tạo đơn nhập hàng');
    Navigator.of(context).pop();
  }

  InputDecoration _moneyDec({String? suffix}) {
    return InputDecoration(
      isDense: true,
      contentPadding: const EdgeInsets.only(left: 12, right: 8, top: 12, bottom: 12),
      suffixText: suffix,
      suffixStyle: const TextStyle(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
      border: _fieldBorder(),
      enabledBorder: _fieldBorder(),
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
        borderSide: BorderSide(color: AppColors.primary, width: 1.4),
      ),
    );
  }

  Widget _buildDiscountModeSuffix() {
    final brown = AppColors.brandBrown;
    final selectedBg = brown;
    final unselectedBg = Colors.grey.shade200;
    final selectedFg = Colors.white;
    final unselectedFg = AppColors.textPrimary;

    Widget seg(String text, bool active, VoidCallback onTap) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(6),
          child: Container(
            height: 30,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: active ? selectedBg : unselectedBg,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Center(
              child: Text(
                text,
                style: TextStyle(
                  color: active ? selectedFg : unselectedFg,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      );
    }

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
            seg(
              '%',
              _discountPercentMode,
              () {
                setState(() => _discountPercentMode = true);
                _recalcTotalPay();
              },
            ),
            const SizedBox(width: 2),
            seg(
              'đ',
              !_discountPercentMode,
              () {
                setState(() => _discountPercentMode = false);
                _recalcTotalPay();
              },
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(String s) {
    switch (s) {
      case 'Hoàn thành':
        return Colors.green.shade700;
      case 'Chờ xác nhận':
        return Colors.orange.shade800;
      case 'Đã hủy':
        return Colors.red.shade700;
      case 'Đặt cọc':
        return AppColors.accent;
      default:
        return AppColors.textPrimary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close_rounded),
        ),
        title: const Text('Tạo đơn nhập hàng'),
        actions: [
          IconButton(
            onPressed: () => AppToast.showInfo(context, 'Danh sách (sau)'),
            icon: const Icon(Icons.fact_check_outlined),
          ),
          IconButton(
            onPressed: () => AppToast.showInfo(context, 'Quét mã (sau)'),
            icon: const Icon(Icons.qr_code_scanner_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Thông tin nhà cung cấp',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  InboundArrowField(
                    hintText: 'Chọn nhà cung cấp',
                    controller: _supplierController,
                    readOnly: true,
                    onArrowTap: _openSupplierPicker,
                  ),
                  const SizedBox(height: 14),
                  InboundArrowField(
                    label: 'Tên sản phẩm',
                    hintText: 'Chọn sản phẩm',
                    controller: _productController,
                    readOnly: true,
                    onArrowTap: _openProductPicker,
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(color: Colors.grey.shade300),
                        bottom: BorderSide(color: Colors.grey.shade300),
                      ),
                    ),
                    child: Text(
                      'Tổng SL sản phẩm: $_sumQty',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  if (_lines.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    ...List.generate(_lines.length, (i) {
                      final snap = _lines[i];
                      return InboundProductLineCard(
                        key: ValueKey(snap.productId),
                        index: i + 1,
                        snapshot: snap,
                        onDeleted: () => _removeLine(snap.productId),
                        onLineTotalChanged: (total) {
                          setState(() {
                            _lineTotals[snap.productId] = total;
                          });
                          _recalcTotalPay();
                        },
                        onQtyChanged: (q) {
                          setState(() {
                            _lineQty[snap.productId] = q;
                          });
                        },
                      );
                    }),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        'Tổng tiền hàng: ${InboundProductLineCard.formatMoney(_sumLineTotals)}',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: AppColors.brandBrown,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 120,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(
                            'Chiết khấu',
                            style: TextStyle(
                              color: Colors.grey.shade800,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _discountController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9.,]'),
                            ),
                          ],
                          decoration: _moneyDec().copyWith(
                            suffix: _buildDiscountModeSuffix(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 120,
                        child: Text(
                          'VAT',
                          style: TextStyle(
                            color: Colors.grey.shade800,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _vatController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9.,]'),
                            ),
                          ],
                          decoration: _moneyDec(suffix: 'đ'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      SizedBox(
                        width: 120,
                        child: Text(
                          'Chi phí khác',
                          style: TextStyle(
                            color: Colors.grey.shade800,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _otherCostController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9.,]'),
                            ),
                          ],
                          decoration: _moneyDec(suffix: 'đ'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      SizedBox(
                        width: 120,
                        child: Text(
                          'Tổng tiền T.Toán',
                          style: TextStyle(
                            color: Colors.grey.shade800,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _totalPayController,
                          readOnly: true,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9.,]'),
                            ),
                          ],
                          decoration: _moneyDec(suffix: 'đ'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      SizedBox(
                        width: 120,
                        child: Text(
                          'Đã T.Toán',
                          style: TextStyle(
                            color: Colors.grey.shade800,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _paidController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9.,]'),
                            ),
                          ],
                          decoration: _moneyDec(suffix: 'đ'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _paymentMethod,
                    decoration: InputDecoration(
                      labelText: 'Hình thức T.Toán',
                      border: _fieldBorder(),
                      enabledBorder: _fieldBorder(),
                      focusedBorder: const OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                        borderSide: BorderSide(color: AppColors.primary, width: 1.4),
                      ),
                    ),
                    items: _paymentMethods
                        .map(
                          (e) => DropdownMenuItem<String>(
                            value: e,
                            child: Text(e),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v == null) return;
                      setState(() => _paymentMethod = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _status,
                    decoration: InputDecoration(
                      labelText: 'Trạng thái',
                      border: _fieldBorder(),
                      enabledBorder: _fieldBorder(),
                      focusedBorder: const OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                        borderSide: BorderSide(color: AppColors.primary, width: 1.4),
                      ),
                    ),
                    selectedItemBuilder: (context) {
                      return _statuses.map((e) {
                        return Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            e,
                            style: TextStyle(
                              color: _statusColor(e),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      }).toList();
                    },
                    items: _statuses
                        .map(
                          (e) => DropdownMenuItem<String>(
                            value: e,
                            child: Text(
                              e,
                              style: TextStyle(color: _statusColor(e)),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v == null) return;
                      setState(() => _status = v);
                    },
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Thời gian tạo đơn',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: _pickDateTime,
                    borderRadius: BorderRadius.circular(10),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        border: _fieldBorder(),
                        enabledBorder: _fieldBorder(),
                        suffixIcon: _createdAt == null
                            ? null
                            : IconButton(
                                onPressed: () {
                                  setState(() => _createdAt = null);
                                },
                                icon: const Icon(Icons.close_rounded, size: 20),
                              ),
                      ),
                      child: Text(
                        _createdAt == null
                            ? 'Chọn ngày giờ'
                            : _formatDateTime(_createdAt!),
                        style: TextStyle(
                          color: _createdAt == null
                              ? Colors.grey.shade600
                              : AppColors.textPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _noteController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      labelText: 'Ghi chú',
                      hintText: 'Nhập ghi chú',
                      alignLabelWithHint: true,
                      border: _fieldBorder(),
                      enabledBorder: _fieldBorder(),
                      focusedBorder: const OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                        borderSide: BorderSide(color: AppColors.primary, width: 1.4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Thêm ảnh/PDF (0/3)'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: BorderSide(color: Colors.grey.shade400),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.success,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _createInboundOrder,
                  icon: const Icon(Icons.receipt_long_rounded, size: 22),
                  label: const Text(
                    'Tạo đơn',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
