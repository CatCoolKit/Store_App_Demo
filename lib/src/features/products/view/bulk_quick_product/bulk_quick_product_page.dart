import 'package:flutter/material.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';
import 'package:store_app_demo/src/core/utils/app_toast.dart';
import 'package:store_app_demo/src/features/products/view/bulk_quick_product/widgets/bulk_quick_allow_negative_sale_tile.dart';
import 'package:store_app_demo/src/features/products/view/bulk_quick_product/widgets/bulk_quick_bottom_bar.dart';
import 'package:store_app_demo/src/features/products/view/bulk_quick_product/widgets/bulk_quick_summary_bar.dart';
import 'package:store_app_demo/src/features/products/view/bulk_quick_product/widgets/bulk_quick_table.dart';

class BulkQuickProductPage extends StatefulWidget {
  const BulkQuickProductPage({super.key});

  @override
  State<BulkQuickProductPage> createState() => _BulkQuickProductPageState();
}

class _BulkQuickProductPageState extends State<BulkQuickProductPage> {
  bool _allowNegativeSale = true;
  final List<bool> _rowSelected = [];

  List<TextEditingController> _name = [];
  List<TextEditingController> _unit = [];
  List<TextEditingController> _stock = [];
  List<TextEditingController> _sellPrice = [];
  List<TextEditingController> _costPrice = [];
  List<TextEditingController> _barcode = [];

  int get _rowCount => _name.length;

  int get _addedCount {
    var n = 0;
    for (var i = 0; i < _rowCount; i++) {
      if (_name[i].text.trim().isNotEmpty) n++;
    }
    return n;
  }

  int get _selectedCount {
    var n = 0;
    for (final s in _rowSelected) {
      if (s) n++;
    }
    return n;
  }

  @override
  void initState() {
    super.initState();
    _initRows(7);
  }

  void _initRows(int count) {
    _disposeControllers();
    _name = List.generate(count, (_) => TextEditingController());
    _unit = List.generate(count, (_) => TextEditingController());
    _stock = List.generate(count, (_) => TextEditingController());
    _sellPrice = List.generate(count, (_) => TextEditingController(text: '0'));
    _costPrice = List.generate(count, (_) => TextEditingController(text: '0'));
    _barcode = List.generate(count, (_) => TextEditingController());
    _rowSelected.clear();
    _rowSelected.addAll(List.filled(count, false));
  }

  void _disposeControllers() {
    for (final c in _name) {
      c.dispose();
    }
    for (final c in _unit) {
      c.dispose();
    }
    for (final c in _stock) {
      c.dispose();
    }
    for (final c in _sellPrice) {
      c.dispose();
    }
    for (final c in _costPrice) {
      c.dispose();
    }
    for (final c in _barcode) {
      c.dispose();
    }
  }

  @override
  void dispose() {
    _disposeControllers();
    super.dispose();
  }

  void _addRows(int n) {
    setState(() {
      for (var i = 0; i < n; i++) {
        _name.add(TextEditingController());
        _unit.add(TextEditingController());
        _stock.add(TextEditingController());
        _sellPrice.add(TextEditingController(text: '0'));
        _costPrice.add(TextEditingController(text: '0'));
        _barcode.add(TextEditingController());
        _rowSelected.add(false);
      }
    });
  }

  void _deleteSelectedRows() {
    if (_selectedCount == 0) return;
    setState(() {
      final keep = <int>[];
      for (var i = 0; i < _rowCount; i++) {
        if (!_rowSelected[i]) keep.add(i);
      }
      final newName = <TextEditingController>[];
      final newUnit = <TextEditingController>[];
      final newStock = <TextEditingController>[];
      final newSell = <TextEditingController>[];
      final newCost = <TextEditingController>[];
      final newBarcode = <TextEditingController>[];
      final newSel = <bool>[];
      for (final i in keep) {
        newName.add(_name[i]);
        newUnit.add(_unit[i]);
        newStock.add(_stock[i]);
        newSell.add(_sellPrice[i]);
        newCost.add(_costPrice[i]);
        newBarcode.add(_barcode[i]);
        newSel.add(false);
      }
      for (var i = 0; i < _rowCount; i++) {
        if (!keep.contains(i)) {
          _name[i].dispose();
          _unit[i].dispose();
          _stock[i].dispose();
          _sellPrice[i].dispose();
          _costPrice[i].dispose();
          _barcode[i].dispose();
        }
      }
      _name = newName;
      _unit = newUnit;
      _stock = newStock;
      _sellPrice = newSell;
      _costPrice = newCost;
      _barcode = newBarcode;
      _rowSelected
        ..clear()
        ..addAll(newSel);
      if (_name.isEmpty) {
        _initRows(7);
      }
    });
  }

  void _finish() {
    AppToast.showInfo(
      context,
      'Đã lưu ${_addedCount} sản phẩm (demo).',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Tạo sản phẩm hàng loạt'),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.pageGradient),
        child: Column(
          children: [
            BulkQuickAllowNegativeSaleTile(
              value: _allowNegativeSale,
              onChanged: (v) =>
                  setState(() => _allowNegativeSale = v ?? false),
            ),
            BulkQuickSummaryBar(
              addedCount: _addedCount,
              selectedCount: _selectedCount,
              onDeleteSelected:
                  _selectedCount > 0 ? _deleteSelectedRows : null,
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return BulkQuickTable(
                    constraints: constraints,
                    rowCount: _rowCount,
                    selectedCount: _selectedCount,
                    name: _name,
                    unit: _unit,
                    stock: _stock,
                    sellPrice: _sellPrice,
                    costPrice: _costPrice,
                    barcode: _barcode,
                    rowSelected: _rowSelected,
                    onHeaderCheckboxChanged: (v) {
                      setState(() {
                        final check = v ?? false;
                        for (var i = 0; i < _rowCount; i++) {
                          _rowSelected[i] = check;
                        }
                      });
                    },
                    onRowCheckboxChanged: (i, v) {
                      setState(() => _rowSelected[i] = v ?? false);
                    },
                    onNameChanged: () => setState(() {}),
                  );
                },
              ),
            ),
            BulkQuickBottomBar(
              onAddTenRows: () => _addRows(10),
              onFinish: _finish,
            ),
          ],
        ),
      ),
    );
  }
}
