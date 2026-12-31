import 'package:flutter/widgets.dart';

import 'app_language.dart';

/// Type-safe multi-language strings for English, Khmer, and Chinese.
///
/// Access anywhere via `context.tr` (e.g., `context.tr.pointOfSale`).
/// Adding a new language parameter to [_t] lets the Dart compiler flag
/// every string that needs a translation.
class AppStrings {
  const AppStrings._(this.language);

  final AppLanguage language;

  static AppStrings of(BuildContext context) {
    final code = Localizations.localeOf(context).languageCode;
    return AppStrings._(AppLanguage.fromCode(code));
  }

  String _t({required String en, required String km, required String zh}) {
    return switch (language) {
      AppLanguage.english => en,
      AppLanguage.khmer => km,
      AppLanguage.chinese => zh,
    };
  }

  // Navigation
  String get pointOfSale =>
      _t(en: 'Point of Sale', km: 'លក់ទំនិញ (POS)', zh: '收银台 (POS)');
  String get orders => _t(en: 'Orders', km: 'ការបញ្ជាទិញ', zh: '订单');
  String get inventory => _t(en: 'Inventory', km: 'ស្តុកទំនិញ', zh: '库存商品');
  String get customers => _t(en: 'Customers', km: 'អតិថិជន', zh: '客户');
  String get reports => _t(en: 'Reports', km: 'របាយការណ៍', zh: '报表');
  String get tables => _t(en: 'Tables', km: 'តុ', zh: '桌子');
  String get settings => _t(en: 'Settings', km: 'ការកំណត់', zh: '设置');

  // Shell & Common
  String get storeCashier =>
      _t(en: 'Store Cashier', km: 'អ្នកគិតលុយ', zh: '门店收银员');
  String get registerOnline => _t(
    en: 'Register #01 • Online',
    km: 'ម៉ាស៊ីន #01 • តភ្ជាប់',
    zh: '收银机 #01 • 在线',
  );
  String get collapseSidebar =>
      _t(en: 'Collapse sidebar', km: 'បង្រួមម៉ឺនុយ', zh: '收起侧边栏');
  String get expandSidebar =>
      _t(en: 'Expand sidebar', km: 'ពង្រីកម៉ឺនុយ', zh: '展开侧边栏');
  String get goToPos =>
      _t(en: 'Go to Point of Sale', km: 'ទៅកាន់ផ្ទាំងលក់', zh: '前往收银台');
  String get cancel => _t(en: 'Cancel', km: 'បោះបង់', zh: '取消');
  String get delete => _t(en: 'Delete', km: 'លុប', zh: '删除');
  String get retry => _t(en: 'Retry', km: 'ព្យាយាមម្តងទៀត', zh: '重试');
  String get somethingWentWrong =>
      _t(en: 'Something went wrong', km: 'មានបញ្ហាកើតឡើង', zh: '出错了');
  String get clearSearch =>
      _t(en: 'Clear search', km: 'សម្អាតការស្វែងរក', zh: '清除搜索');

  // POS Screen
  String get searchProductsHint => _t(
    en: 'Search products by name, SKU, or category...',
    km: 'ស្វែងរកទំនិញតាមឈ្មោះ លេខកូដ ឬប្រភេទ...',
    zh: '按名称、SKU 或分类搜索商品...',
  );
  String get allCategory => _t(en: 'All', km: 'ទាំងអស់', zh: '全部');
  String get noMatchingProducts =>
      _t(en: 'No matching products', km: 'រកមិនឃើញទំនិញ', zh: '未找到匹配商品');
  String get tryAnotherKeyword => _t(
    en: 'Try another keyword or switch category.',
    km: 'សូមសាកល្បងពាក្យផ្សេង ឬប្តូរប្រភេទ។',
    zh: '请尝试其他关键词或切换分类。',
  );
  String get outOfStock => _t(en: 'Out of stock', km: 'អស់ស្តុក', zh: '缺货');
  String lowStockLabel(int stock) =>
      _t(en: 'Low: $stock', km: 'ជិតអស់: $stock', zh: '库存低: $stock');
  String inStockLabel(int stock) =>
      _t(en: '$stock in stock', km: 'សល់ $stock', zh: '库存 $stock');
  String get currentOrder =>
      _t(en: 'Current Order', km: 'ការបញ្ជាទិញបច្ចុប្បន្ន', zh: '当前订单');
  String get clear => _t(en: 'Clear', km: 'សម្អាត', zh: '清空');
  String get cartEmpty =>
      _t(en: 'Cart is empty', km: 'កន្ត្រកទទេ', zh: '购物车为空');
  String get tapProductToStart => _t(
    en: 'Tap any product to start an order.',
    km: 'ចុចលើទំនិញដើម្បីចាប់ផ្តើមបញ្ជាទិញ។',
    zh: '点击任意商品开始下单。',
  );
  String get viewCart => _t(en: 'View Cart', km: 'មើលកន្ត្រក', zh: '查看购物车');
  String get subtotal => _t(en: 'Subtotal', km: 'សរុបរង', zh: '小计');
  String get tax => _t(en: 'Tax', km: 'ពន្ធ', zh: '税费');
  String get total => _t(en: 'Total', km: 'សរុប', zh: '合计');
  String get addItemsToCheckout => _t(
    en: 'Add items to checkout',
    km: 'បន្ថែមទំនិញដើម្បីគិតលុយ',
    zh: '添加商品以结账',
  );
  String chargeAmount(double amount) => _t(
    en: 'Charge \$${amount.toStringAsFixed(2)}',
    km: 'គិតលុយ \$${amount.toStringAsFixed(2)}',
    zh: '收款 \$${amount.toStringAsFixed(2)}',
  );
  String get completePayment =>
      _t(en: 'Complete Payment', km: 'បញ្ចប់ការទូទាត់', zh: '完成付款');
  String get amountDue =>
      _t(en: 'Amount Due', km: 'ទឹកប្រាក់ត្រូវបង់', zh: '应付金额');
  String get cashReceived =>
      _t(en: 'Cash received', km: 'ប្រាក់ទទួលបាន', zh: '实收现金');
  String get changeDue => _t(en: 'Change due', km: 'ប្រាក់អាប់', zh: '找零');
  String get confirmPayment =>
      _t(en: 'Confirm Payment', km: 'បញ្ជាក់ការទូទាត់', zh: '确认付款');
  String get failedToLoadProducts => _t(
    en: 'Failed to load products',
    km: 'មិនអាចផ្ទុកទំនិញបានទេ',
    zh: '加载商品失败',
  );

  // Products CRUD
  String get addProduct => _t(en: 'Add Product', km: 'បន្ថែមទំនិញ', zh: '添加商品');
  String get addShort => _t(en: 'Add', km: 'បន្ថែម', zh: '添加');
  String get editProduct =>
      _t(en: 'Edit Product', km: 'កែប្រែទំនិញ', zh: '编辑商品');
  String get deleteProduct =>
      _t(en: 'Delete Product', km: 'លុបទំនិញ', zh: '删除商品');
  String get createProduct =>
      _t(en: 'Create Product', km: 'បង្កើតទំនិញ', zh: '创建商品');
  String get saveChanges => _t(en: 'Save Changes', km: 'រក្សាទុក', zh: '保存更改');
  String get productName =>
      _t(en: 'Product name', km: 'ឈ្មោះទំនិញ', zh: '商品名称');
  String get sku => _t(en: 'SKU', km: 'លេខកូដ (SKU)', zh: '商品编码 (SKU)');
  String get category => _t(en: 'Category', km: 'ប្រភេទ', zh: '分类');
  String get price => _t(en: 'Price', km: 'តម្លៃ', zh: '价格');
  String get stockQty => _t(en: 'Stock qty', km: 'ចំនួនស្តុក', zh: '库存数量');
  String get colorLabel => _t(en: 'Color', km: 'ពណ៌', zh: '颜色');
  String get iconLabel => _t(en: 'Icon', km: 'រូបតំណាង', zh: '图标');
  String get actions => _t(en: 'Actions', km: 'សកម្មភាព', zh: '操作');
  String get noProductsFound =>
      _t(en: 'No products found', km: 'រកមិនឃើញទំនិញទេ', zh: '未找到商品');
  String get productCreated =>
      _t(en: 'Product created.', km: 'បានបង្កើតទំនិញរួចរាល់។', zh: '商品已创建。');
  String get productUpdated =>
      _t(en: 'Product updated.', km: 'បានកែប្រែទំនិញរួចរាល់។', zh: '商品已更新。');
  String get loadMore => _t(en: 'Load more', km: 'ផ្ទុកបន្ថែម', zh: '加载更多');
  String get loadingMore =>
      _t(en: 'Loading more...', km: 'កំពុងផ្ទុកបន្ថែម...', zh: '正在加载更多...');
  String get failedToLoadMore => _t(
    en: 'Could not load more products.',
    km: 'មិនអាចផ្ទុកទំនិញបន្ថែមបានទេ។',
    zh: '无法加载更多商品。',
  );
  String showingProducts(int loaded, int total) => _t(
    en: 'Showing $loaded of $total products',
    km: 'បង្ហាញ $loaded ក្នុងចំណោម $total ទំនិញ',
    zh: '已显示 $loaded / $total 件商品',
  );
  String allProductsLoaded(int total) => _t(
    en: 'All $total products loaded',
    km: 'បានផ្ទុកទំនិញទាំង $total រួចរាល់',
    zh: '已加载全部 $total 件商品',
  );

  // Customers CRUD
  String get searchCustomersHint => _t(
    en: 'Search customers by name, phone, or email...',
    km: 'ស្វែងរកអតិថិជនតាមឈ្មោះ លេខទូរសព្ទ ឬអ៊ីមែល...',
    zh: '按姓名、电话或邮箱搜索客户...',
  );
  String get failedToLoadCustomers => _t(
    en: 'Failed to load customers',
    km: 'មិនអាចផ្ទុកអតិថិជនបានទេ',
    zh: '加载客户失败',
  );
  String get addCustomer =>
      _t(en: 'Add Customer', km: 'បន្ថែមអតិថិជន', zh: '添加客户');
  String get editCustomer =>
      _t(en: 'Edit Customer', km: 'កែប្រែអតិថិជន', zh: '编辑客户');
  String get deleteCustomer =>
      _t(en: 'Delete Customer', km: 'លុបអតិថិជន', zh: '删除客户');
  String get createCustomer =>
      _t(en: 'Create Customer', km: 'បង្កើតអតិថិជន', zh: '创建客户');
  String get customerName =>
      _t(en: 'Customer name', km: 'ឈ្មោះអតិថិជន', zh: '客户姓名');
  String get phone => _t(en: 'Phone', km: 'លេខទូរសព្ទ', zh: '电话');
  String get email => _t(en: 'Email', km: 'អ៊ីមែល', zh: '邮箱');
  String get tier => _t(en: 'Tier', km: 'កម្រិត', zh: '等级');
  String get loyaltyPoints =>
      _t(en: 'Loyalty points', km: 'ពិន្ទុស្មោះត្រង់', zh: '会员积分');
  String get noCustomersFound =>
      _t(en: 'No customers found', km: 'រកមិនឃើញអតិថិជនទេ', zh: '未找到客户');
  String get tryAnotherCustomerKeyword => _t(
    en: 'Try another keyword or switch tier.',
    km: 'សូមសាកល្បងពាក្យផ្សេង ឬប្តូរកម្រិត។',
    zh: '请尝试其他关键词或切换等级。',
  );
  String deleteCustomerMessage(String name, String phone) => _t(
    en: 'Are you sure you want to delete "$name" ($phone)?',
    km: 'តើអ្នកប្រាកដជាចង់លុប "$name" ($phone) មែនទេ?',
    zh: '确定要删除 "$name" ($phone) 吗？',
  );
  String get enterCustomerName => _t(
    en: 'Enter a customer name.',
    km: 'សូមបញ្ចូលឈ្មោះអតិថិជន។',
    zh: '请输入客户姓名。',
  );
  String get enterPhone => _t(
    en: 'Enter a phone number.',
    km: 'សូមបញ្ចូលលេខទូរសព្ទ។',
    zh: '请输入电话号码。',
  );
  String get enterValidEmail => _t(
    en: 'Enter a valid email address.',
    km: 'សូមបញ្ចូលអ៊ីមែលដែលត្រឹមត្រូវ។',
    zh: '请输入有效的邮箱地址。',
  );
  String get enterValidPoints => _t(
    en: 'Enter 0 or more.',
    km: 'សូមបញ្ចូល ០ ឬច្រើនជាងនេះ។',
    zh: '请输入 0 或更大的数字。',
  );

  // Tables CRUD
  String get searchTablesHint => _t(
    en: 'Search tables by name...',
    km: 'ស្វែងរកតុតាមឈ្មោះ...',
    zh: '按桌号搜索...',
  );
  String get failedToLoadTables => _t(
    en: 'Failed to load tables',
    km: 'មិនអាចផ្ទុកតុបានទេ',
    zh: '加载桌子失败',
  );
  String get addTable =>
      _t(en: 'Add Table', km: 'បន្ថែមតុ', zh: '添加桌子');
  String get editTable =>
      _t(en: 'Edit Table', km: 'កែប្រែតុ', zh: '编辑桌子');
  String get deleteTable =>
      _t(en: 'Delete Table', km: 'លុបតុ', zh: '删除桌子');
  String get createTable =>
      _t(en: 'Create Table', km: 'បង្កើតតុ', zh: '创建桌子');
  String get tableName =>
      _t(en: 'Table name', km: 'ឈ្មោះតុ', zh: '桌子名称');
  String get tableSeats =>
      _t(en: 'Seats', km: 'ចំនួនអង្វរា', zh: '座位数');
  String get tableStatus =>
      _t(en: 'Status', km: 'ស្ថានភាព', zh: '状态');
  String get activeStatus =>
      _t(en: 'Active', km: 'បើក', zh: '启用');
  String get inactiveStatus =>
      _t(en: 'Inactive', km: 'បិទ', zh: '禁用');
  String get noTablesFound =>
      _t(en: 'No tables found', km: 'រកមិនឃើញតុទេ', zh: '未找到桌子');
  String get tryAnotherTableKeyword => _t(
    en: 'Try another keyword.',
    km: 'សូមសាកល្បងពាក្យផ្សេង។',
    zh: '请尝试其他关键词。',
  );
  String deleteTableMessage(String name, int seats) => _t(
    en: 'Are you sure you want to delete "$name" ($seats seats)?',
    km: 'តើអ្នកប្រាកដជាចង់លុប "$name" ($seats អង្វរា) មែនទេ?',
    zh: '确定要删除 "$name"（$seats 个座位）吗？',
  );
  String get enterTableName => _t(
    en: 'Enter a table name.',
    km: 'សូមបញ្ចូលឈ្មោះតុ។',
    zh: '请输入桌子名称。',
  );
  String get enterValidSeats => _t(
    en: 'Enter 1 to 12 seats.',
    km: 'សូមបញ្ចូល ១ ដល់ ១២ អង្វរា។',
    zh: '请输入 1 到 12 个座位。',
  );

  // Settings
  String get appearance => _t(en: 'Appearance', km: 'រូបរាង', zh: '外观');
  String get appearanceSubtitle => _t(
    en: 'Choose a primary theme color for navigation, buttons, and highlights.',
    km: 'ជ្រើសរើសពណ៌ចម្បងសម្រាប់ប៊ូតុង និងម៉ឺនុយ។',
    zh: '选择导航栏、按钮和高亮显示的主色调。',
  );
  String get languageTitle => _t(en: 'Language', km: 'ភាសា', zh: '语言');
  String get languageSubtitle => _t(
    en: 'Choose your preferred display language.',
    km: 'ជ្រើសរើសភាសាសម្រាប់កម្មវិធី។',
    zh: '选择您偏好的界面显示语言。',
  );
  String get posGridColumns =>
      _t(en: 'POS Grid Columns', km: 'ចំនួនជួរឈរទំនិញ (POS)', zh: 'POS 商品网格列数');
  String get posGridColumnsSubtitle => _t(
    en: 'Auto uses 6 columns on desktop, 3 on tablet, and 2 on mobile.',
    km: 'ស្វ័យប្រវត្តិប្រើ ៦ ជួរលើកុំព្យូទ័រ ៣ លើថេប្លេត និង ២ លើទូរស័ព្ទ។',
    zh: '自动模式：桌面 6 列、平板 3 列、手机 2 列。',
  );
  String get autoColumnsLabel => _t(
    en: 'Auto (6 / 3 / 2)',
    km: 'ស្វ័យប្រវត្តិ (6 / 3 / 2)',
    zh: '自动 (6 / 3 / 2)',
  );
  String columnsCountLabel(int count) =>
      _t(en: '$count Columns', km: '$count ជួរឈរ', zh: '$count 列');
  String get tableManagement => _t(en: 'Table Management', km: 'គ្រប់គ្រងតុ', zh: '桌台管理');
  String get tableManagementSubtitle =>
      _t(en: 'Enable table management and POS table layout.', km: 'បើកគ្រប់គ្រងតុ និងប្លង់ POS។', zh: '启用桌台管理及 POS 布局。');
  String get tableManagementEnabled => _t(en: 'Enabled', km: 'បើក', zh: '已启用');
  String get tableManagementDisabled => _t(en: 'Disabled', km: 'បិទ', zh: '已禁用');
}

extension AppStringsContext on BuildContext {
  AppStrings get tr => AppStrings.of(this);
}
