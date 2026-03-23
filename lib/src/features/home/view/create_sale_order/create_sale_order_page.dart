import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';
import 'package:store_app_demo/src/core/utils/app_toast.dart';
import 'package:store_app_demo/src/features/customers/model/customer_item.dart';
import 'package:store_app_demo/src/features/home/view/create_inbound_order/widgets/inbound_arrow_field.dart';
import 'package:store_app_demo/src/features/home/view/create_inbound_order/widgets/select_inbound_products_sheet.dart';
import 'package:store_app_demo/src/features/home/view/create_sale_order/widgets/sale_product_line_card.dart';
import 'package:store_app_demo/src/features/home/view/create_sale_order/widgets/select_sale_customer_sheet.dart';
import 'package:store_app_demo/src/features/orders/data/sale_order_store.dart';
import 'package:store_app_demo/src/features/orders/model/sale_order_item.dart';
import 'package:store_app_demo/src/features/products/data/product_store.dart';
import 'package:store_app_demo/src/features/products/model/product_item.dart';

class CreateSaleOrderPage extends StatefulWidget {
  const CreateSaleOrderPage({super.key});

  @override
  State<CreateSaleOrderPage> createState() => _CreateSaleOrderPageState();
}

class _CreateSaleOrderPageState extends State<CreateSaleOrderPage> {
  static const List<String> _paymentMethods = [
    'TM/CK',
    'Quẹt thẻ',
    'Chuyển khoản',
    'Tiền mặt',
  ];

  static const List<String> _statuses = [
    'Hoàn thành',
    'Chờ xác nhận',
    'Chờ đóng gói',
    'Đang giao',
    'Đặt cọc',
  ];

  late final TextEditingController _customerController;
  late final TextEditingController _productController;
  late final TextEditingController _vatController;
  late final TextEditingController _totalPayController;
  late final TextEditingController _paidController;

  String _paymentMethod = _paymentMethods.first;
  String _status = _statuses.first;

  final List<SaleLineSnapshot> _lines = [];
  final Map<String, int> _lineTotals = {};
  final Map<String, int> _lineQty = {};
  bool _isRecalculatingTotalPay = false;

  CustomerItem? _selectedCustomer;

  OutlineInputBorder _fieldBorder() {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: Colors.grey.shade400),
    );
  }

  @override
  void initState() {
    super.initState();
    _customerController = TextEditingController();
    _productController = TextEditingController();
    _vatController = TextEditingController(text: '0');
    _totalPayController = TextEditingController(text: '0');
    _paidController = TextEditingController(text: '0');

    _vatController.addListener(_recalcTotalPay);
    _recalcTotalPay();
  }

  @override
  void dispose() {
    _customerController.dispose();
    _productController.dispose();
    _vatController.dispose();
    _totalPayController.dispose();
    _paidController.dispose();
    super.dispose();
  }

  int _parseIntMoney(String value) {
    final cleaned = value.replaceAll('.', '').replaceAll(',', '').trim();
    return int.tryParse(cleaned) ?? 0;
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
          _lines.add(SaleLineSnapshot.fromProduct(p));
          _lineQty[id] = 1;
        }
      }
      _syncProductFieldText();
    });
  }

  Future<void> _openCustomerPicker() async {
    final picked = await showSelectSaleCustomerSheet(
      context,
      initialCustomerId: _selectedCustomer?.id,
    );
    if (!mounted || picked == null) return;
    setState(() {
      _selectedCustomer = picked;
      _customerController.text = picked.name;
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

  int get _sumQty => _lines.fold(0, (s, l) => s + (_lineQty[l.productId] ?? 1));

  int get _sumLineTotals => _lineTotals.values.fold(0, (a, b) => a + b);

  void _recalcTotalPay() {
    if (_isRecalculatingTotalPay) return;
    _isRecalculatingTotalPay = true;

    final subtotal = _sumLineTotals;
    final vatAmount = _parseIntMoney(_vatController.text);

    final total = subtotal + vatAmount;
    final safeTotal = total < 0 ? 0 : total;

    final formatted = _formatIntMoney(safeTotal);
    if (_totalPayController.text != formatted) {
      _totalPayController.text = formatted;
    }

    // When the order is completed, default the paid amount to total payable.
    if (_status == 'Hoàn thành' && _parseIntMoney(_paidController.text) == 0) {
      if (_paidController.text != formatted) {
        _paidController.text = formatted;
      }
    }

    _isRecalculatingTotalPay = false;
  }

  String _saleOrderId() {
    final now = DateTime.now();
    final y = now.year.toString();
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    final ms = (now.microsecondsSinceEpoch % 100000).toString().padLeft(5, '0');
    return 'SOB-$y$m$d-$ms';
  }

  void _createSaleOrder() {
    if (_selectedCustomer == null) {
      AppToast.showWarning(context, 'Vui lòng chọn khách hàng');
      return;
    }
    if (_lines.isEmpty) {
      AppToast.showWarning(context, 'Vui lòng chọn ít nhất 1 sản phẩm');
      return;
    }

    final customer = _selectedCustomer!;

    final lines = _lines
        .map((l) {
          final qty = _lineQty[l.productId] ?? 1;
          final total = _lineTotals[l.productId] ?? 0;
          return SaleOrderLine(
            productId: l.productId,
            productName: l.name,
            sku: l.sku,
            unit: l.unit,
            qty: qty < 1 ? 1 : qty,
            lineTotal: total < 0 ? 0 : total,
          );
        })
        .toList(growable: false);

    final totalPayRaw = _parseIntMoney(_totalPayController.text);
    var paidAmount = _parseIntMoney(_paidController.text);
    if (_status == 'Hoàn thành' && paidAmount == 0) {
      paidAmount = totalPayRaw;
    }

    final order = SaleOrderItem(
      id: _saleOrderId(),
      customerId: customer.id,
      customerName: customer.name,
      lines: lines,
      totalQty: _sumQty,
      productSubtotal: _sumLineTotals,
      discountValue: 0,
      discountPercentMode: true,
      vatAmount: _parseIntMoney(_vatController.text),
      otherCost: 0,
      totalPay: totalPayRaw,
      paidAmount: paidAmount,
      paymentMethod: _paymentMethod,
      status: _status,
      note: '',
      createdAt: DateTime.now(),
    );

    SaleOrderStore.add(order);
    AppToast.showSuccess(context, 'Đã tạo đơn bán hàng');
    Navigator.of(context).pop();
  }

  InputDecoration _moneyDec({String? suffix}) {
    return InputDecoration(
      isDense: true,
      contentPadding: const EdgeInsets.only(
        left: 12,
        right: 8,
        top: 12,
        bottom: 12,
      ),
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

  Color _statusColor(String s) {
    switch (s) {
      case 'Hoàn thành':
        return Colors.green.shade700;
      case 'Chờ xác nhận':
        return Colors.orange.shade800;
      case 'Chờ đóng gói':
        return Colors.blueGrey.shade700;
      case 'Đang giao':
        return Colors.teal.shade700;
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
        title: const Text('Tạo đơn bán hàng'),
        actions: [
          IconButton(
            onPressed: () => AppToast.showInfo(context, 'Quét mã (sau)'),
            icon: const Icon(Icons.qr_code_scanner_rounded),
          ),
          IconButton(
            onPressed: () => AppToast.showInfo(context, 'Menu (sau)'),
            icon: const Icon(Icons.more_vert_rounded),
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
                    'Thông tin khách hàng',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  InboundArrowField(
                    hintText: 'Chọn khách hàng',
                    controller: _customerController,
                    readOnly: true,
                    onArrowTap: _openCustomerPicker,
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
                      return SaleProductLineCard(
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
                        'Tổng tiền hàng: ${SaleProductLineCard.formatMoney(_sumLineTotals)}',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: AppColors.brandBrown,
                        ),
                      ),
                    ),
                  ],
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
                          'Tổng tiền thanh toán',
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
                          'Khách thanh toán',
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
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _paymentMethod,
                    decoration: InputDecoration(
                      labelText: 'Hình thức thanh toán',
                      border: _fieldBorder(),
                      enabledBorder: _fieldBorder(),
                      focusedBorder: const OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                        borderSide: BorderSide(
                          color: AppColors.primary,
                          width: 1.4,
                        ),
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
                        borderSide: BorderSide(
                          color: AppColors.primary,
                          width: 1.4,
                        ),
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
                      setState(() {
                        _status = v;
                        if (_status == 'Hoàn thành' &&
                            _parseIntMoney(_paidController.text) == 0) {
                          _paidController.text = _totalPayController.text;
                        }
                      });
                    },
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
                  onPressed: _createSaleOrder,
                  icon: const Icon(Icons.receipt_long_rounded, size: 22),
                  label: const Text(
                    'Tạo đơn',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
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
