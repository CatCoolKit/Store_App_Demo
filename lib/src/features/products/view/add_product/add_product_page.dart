import 'dart:math';

import 'package:flutter/material.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';
import 'package:store_app_demo/src/core/utils/app_toast.dart';
import 'package:store_app_demo/src/features/products/data/product_store.dart';
import 'package:store_app_demo/src/features/products/model/product_item.dart';
import 'package:store_app_demo/src/features/products/view/add_product/widgets/add_product_advanced_tax_section.dart';
import 'package:store_app_demo/src/features/products/view/add_product/widgets/add_product_apply_tax_row.dart';
import 'package:store_app_demo/src/features/products/view/add_product/widgets/add_product_basic_section.dart';
import 'package:store_app_demo/src/features/products/view/add_product/widgets/add_product_bottom_bar.dart';
import 'package:store_app_demo/src/features/products/view/add_product/widgets/add_product_brand_section.dart';
import 'package:store_app_demo/src/features/products/view/add_product/widgets/add_product_group_section.dart';
import 'package:store_app_demo/src/features/products/view/add_product/widgets/add_product_description_section.dart';
import 'package:store_app_demo/src/features/products/view/add_product/widgets/add_product_images_section.dart';
import 'package:store_app_demo/src/features/products/view/add_product/widgets/add_product_pricing_section.dart';
import 'package:store_app_demo/src/features/products/view/add_product/widgets/add_product_settings_toggles.dart';

class AddProductPage extends StatefulWidget {
  const AddProductPage({
    super.key,
    this.initialItem,
  });

  final ProductItem? initialItem;

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  static const List<String> _industryOptions = [
    'Phân phối, buôn bán hàng hóa',
    'Sản xuất, vận tải, ăn uống, dịch vụ gắn với hàng hóa, xây dựng có bao thầu nguyên vật liệu',
    'Dịch vụ xây dựng không bao gồm thầu nguyên vật liệu',
    'Dịch vụ nội dung số giải trí, phim ảnh số, trò chơi điện tử, quảng cáo số',
    'Thuê bất động sản (trừ dịch vụ lưu trú)',
    'Ngành nghề khác',
  ];

  static const Map<String, _IndustryTaxPreset> _industryTaxPresets = {
    'Phân phối, buôn bán hàng hóa': _IndustryTaxPreset(
      taxRate: '1.5',
      vatGtgt: '1.0',
      tncn: '0.5',
    ),
    'Sản xuất, vận tải, ăn uống, dịch vụ gắn với hàng hóa, xây dựng có bao thầu nguyên vật liệu':
        _IndustryTaxPreset(
      taxRate: '3.0',
      vatGtgt: '2.0',
      tncn: '1.0',
    ),
    'Dịch vụ xây dựng không bao gồm thầu nguyên vật liệu': _IndustryTaxPreset(
      taxRate: '5.0',
      vatGtgt: '3.0',
      tncn: '2.0',
    ),
    'Dịch vụ nội dung số giải trí, phim ảnh số, trò chơi điện tử, quảng cáo số':
        _IndustryTaxPreset(
      taxRate: '7.0',
      vatGtgt: '5.0',
      tncn: '2.0',
    ),
    'Thuê bất động sản (trừ dịch vụ lưu trú)': _IndustryTaxPreset(
      taxRate: '10.0',
      vatGtgt: '5.0',
      tncn: '5.0',
    ),
    'Ngành nghề khác': _IndustryTaxPreset(
      taxRate: '2.0',
      vatGtgt: '1.0',
      tncn: '1.0',
    ),
  };

  static const List<String> _taxReductionOptions = [
    'Không giảm%',
    'Giảm 5%',
    'Giảm 10%',
  ];

  static const List<String> _unitOptions = [
    'Cái',
    'Con',
    'Chiếc',
    'Chai',
    'Lọ',
    'Hộp',
    'Vỉ',
    'Gói',
    'Thùng',
    'Lốc',
    'Cân',
    'Lạng',
    'Khay',
    'Ống',
    'Can',
  ];

  late final TextEditingController _name;
  late final TextEditingController _sku;
  late final TextEditingController _cost;
  late final TextEditingController _retail;
  late final TextEditingController _wholesale;
  late final TextEditingController _discount;
  late final TextEditingController _vat;
  late final TextEditingController _commission;
  late final TextEditingController _taxRate;
  late final TextEditingController _vatGtgt;
  late final TextEditingController _tncn;
  late final TextEditingController _description;

  String? _industry;
  String _unit = _unitOptions.first;
  String _taxReduction = _taxReductionOptions.first;
  List<String> _groupIds = [];
  List<String> _brandIds = [];

  bool _discountPercentMode = true;
  bool _commissionPercentMode = false;
  bool _applyTax = true;
  bool _syncBranches = false;
  bool _initInventory = false;
  bool _combo = false;

  bool get _isEditMode => widget.initialItem != null;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController();
    _sku = TextEditingController();
    _cost = TextEditingController(text: '0');
    _retail = TextEditingController(text: '0');
    _wholesale = TextEditingController(text: '0');
    _discount = TextEditingController(text: '0');
    _vat = TextEditingController(text: '0');
    _commission = TextEditingController(text: '0');
    _taxRate = TextEditingController(text: '0');
    _vatGtgt = TextEditingController(text: '0');
    _tncn = TextEditingController(text: '0');
    _description = TextEditingController();
    _fillInitialDataIfNeeded();
  }

  void _fillInitialDataIfNeeded() {
    final item = widget.initialItem;
    if (item == null) return;
    _name.text = item.name;
    _sku.text = item.sku;
    _unit = _unitOptions.contains(item.unit) ? item.unit : _unitOptions.first;
    _cost.text = item.costPrice.toString();
    _retail.text = item.retailPrice.toString();
    _wholesale.text = item.wholesalePrice.toString();
    _discount.text = item.discount.toStringAsFixed(0);
    _vat.text = item.vat.toStringAsFixed(0);
    _commission.text = item.commission.toStringAsFixed(0);
    _taxRate.text = item.taxRate.toStringAsFixed(1);
    _vatGtgt.text = item.vatGtgt.toStringAsFixed(1);
    _tncn.text = item.tncn.toStringAsFixed(1);
    _description.text = item.description;
    _industry = item.industry;
    _groupIds = List<String>.from(item.groupIds);
    _brandIds = List<String>.from(item.brandIds);
    _applyTax = item.applyTax;
    _syncBranches = item.syncBranches;
    _initInventory = item.initInventory;
    _combo = item.combo;
  }

  @override
  void dispose() {
    _name.dispose();
    _sku.dispose();
    _cost.dispose();
    _retail.dispose();
    _wholesale.dispose();
    _discount.dispose();
    _vat.dispose();
    _commission.dispose();
    _taxRate.dispose();
    _vatGtgt.dispose();
    _tncn.dispose();
    _description.dispose();
    super.dispose();
  }

  void _applyIndustryTaxPreset(String? industry) {
    if (industry == null) {
      _taxRate.text = '0';
      _vatGtgt.text = '0';
      _tncn.text = '0';
      return;
    }
    final preset = _industryTaxPresets[industry];
    if (preset == null) {
      _taxRate.text = '0';
      _vatGtgt.text = '0';
      _tncn.text = '0';
      return;
    }
    _taxRate.text = preset.taxRate;
    _vatGtgt.text = preset.vatGtgt;
    _tncn.text = preset.tncn;
  }

  void _toastDemo(String msg) {
    AppToast.showInfo(context, msg);
  }

  int _parseInt(String value, {int fallback = 0}) {
    final cleaned = value.replaceAll('.', '').replaceAll(',', '').trim();
    return int.tryParse(cleaned) ?? fallback;
  }

  double _parseDouble(String value, {double fallback = 0}) {
    final cleaned = value.replaceAll(',', '.').trim();
    return double.tryParse(cleaned) ?? fallback;
  }

  String _randomSku7() {
    final n = Random().nextInt(9000000) + 1000000;
    return n.toString();
  }

  String _formatDateTime(DateTime dt) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(dt.day)}/${two(dt.month)}/${dt.year} ${two(dt.hour)}:${two(dt.minute)}';
  }

  ProductItem _buildProduct() {
    final initial = widget.initialItem;
    final id = initial?.id ?? DateTime.now().microsecondsSinceEpoch.toString();
    final now = DateTime.now();
    final name = _name.text.trim();
    final sku = _sku.text.trim().isEmpty ? (initial?.sku ?? _randomSku7()) : _sku.text.trim();
    final unit = _unit;
    final costPrice = _parseInt(_cost.text);
    final retailPrice = _parseInt(_retail.text);
    final wholesalePrice = _parseInt(_wholesale.text);
    return ProductItem(
      id: id,
      name: name,
      sku: sku,
      unit: unit,
      stock: 500,
      retailPrice: retailPrice > 0 ? retailPrice : 170000,
      wholesalePrice: wholesalePrice > 0 ? wholesalePrice : (retailPrice > 0 ? retailPrice : 170000),
      costPrice: costPrice,
      discount: _parseDouble(_discount.text),
      vat: _parseDouble(_vat.text),
      commission: _parseDouble(_commission.text),
      taxRate: _parseDouble(_taxRate.text),
      vatGtgt: _parseDouble(_vatGtgt.text),
      tncn: _parseDouble(_tncn.text),
      description: _description.text.trim(),
      createdAt: initial?.createdAt ?? _formatDateTime(now),
      updatedAt: _formatDateTime(now),
      industry: _industry,
      groupIds: List<String>.from(_groupIds),
      brandIds: List<String>.from(_brandIds),
      applyTax: _applyTax,
      syncBranches: _syncBranches,
      initInventory: _initInventory,
      combo: _combo,
    );
  }

  void _createProduct({required bool popAfterCreate}) {
    if (_name.text.trim().isEmpty) {
      AppToast.showWarning(context, 'Vui lòng nhập tên sản phẩm');
      return;
    }
    final product = _buildProduct();
    ProductStore.add(product);
    AppToast.showSuccess(context, 'Đã thêm sản phẩm vào danh sách');
    if (popAfterCreate) {
      Navigator.of(context).pop();
      return;
    }
    _name.clear();
    _sku.clear();
    _unit = _unitOptions.first;
    _description.clear();
    _groupIds = [];
    _brandIds = [];
    setState(() {});
  }

  void _updateProduct() {
    if (_name.text.trim().isEmpty) {
      AppToast.showWarning(context, 'Vui lòng nhập tên sản phẩm');
      return;
    }
    final product = _buildProduct();
    ProductStore.update(product);
    AppToast.showSuccess(context, 'Đã cập nhật sản phẩm');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(_isEditMode ? 'Sửa sản phẩm' : 'Thêm sản phẩm'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => _toastDemo('Cài đặt (demo)'),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.pageGradient),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AddProductBasicSection(
                      nameController: _name,
                      skuController: _sku,
                      unitValue: _unit,
                      unitOptions: _unitOptions,
                      onUnitChanged: (v) {
                        if (v == null) return;
                        setState(() => _unit = v);
                      },
                    ),
                    const SizedBox(height: 20),
                    AddProductPricingSection(
                      costController: _cost,
                      retailController: _retail,
                      wholesaleController: _wholesale,
                      discountController: _discount,
                      vatController: _vat,
                      commissionController: _commission,
                      discountPercentMode: _discountPercentMode,
                      commissionPercentMode: _commissionPercentMode,
                      onDiscountModeChanged: (v) {
                        setState(() => _discountPercentMode = v);
                      },
                      onCommissionModeChanged: (v) {
                        setState(() => _commissionPercentMode = v);
                      },
                    ),
                    const SizedBox(height: 20),
                    AddProductAdvancedTaxSection(
                      taxRateController: _taxRate,
                      vatGtgtController: _vatGtgt,
                      tncnController: _tncn,
                      industryValue: _industry,
                      taxReductionValue: _taxReduction,
                      industryOptions: _industryOptions,
                      taxReductionOptions: _taxReductionOptions,
                      onIndustryChanged: (v) {
                        setState(() {
                          _industry = v;
                          _applyIndustryTaxPreset(v);
                        });
                      },
                      onTaxReductionChanged: (v) {
                        if (v == null) return;
                        setState(() => _taxReduction = v);
                      },
                    ),
                    const SizedBox(height: 20),
                    AddProductBrandSection(
                      selectedBrandIds: _brandIds,
                      onBrandsChanged: (ids) {
                        setState(() => _brandIds = ids);
                      },
                    ),
                    const SizedBox(height: 20),
                    AddProductGroupSection(
                      selectedGroupIds: _groupIds,
                      onGroupsChanged: (ids) {
                        setState(() => _groupIds = ids);
                      },
                    ),
                    const SizedBox(height: 20),
                    AddProductImagesSection(
                      onPickGallery: () => _toastDemo('Chọn ảnh (demo)'),
                      onTakePhoto: () => _toastDemo('Chụp ảnh (demo)'),
                    ),
                    const SizedBox(height: 20),
                    AddProductDescriptionSection(
                      descriptionController: _description,
                    ),
                    const SizedBox(height: 12),
                    const Divider(height: 1),
                    AddProductApplyTaxRow(
                      applyTax: _applyTax,
                      onChanged: (v) => setState(() => _applyTax = v),
                    ),
                    const Divider(height: 1),
                    AddProductSettingsToggles(
                      syncBranches: _syncBranches,
                      initInventory: _initInventory,
                      combo: _combo,
                      onSyncBranches: (v) => setState(() => _syncBranches = v),
                      onInitInventory: (v) => setState(() => _initInventory = v),
                      onCombo: (v) => setState(() => _combo = v),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
            AddProductBottomBar(
              isEditMode: _isEditMode,
              onPrimaryPressed: _isEditMode
                  ? _updateProduct
                  : () => _createProduct(popAfterCreate: true),
              onSecondaryPressed: _isEditMode
                  ? null
                  : () => _createProduct(popAfterCreate: false),
            ),
          ],
        ),
      ),
    );
  }
}

class _IndustryTaxPreset {
  const _IndustryTaxPreset({
    required this.taxRate,
    required this.vatGtgt,
    required this.tncn,
  });

  final String taxRate;
  final String vatGtgt;
  final String tncn;
}
