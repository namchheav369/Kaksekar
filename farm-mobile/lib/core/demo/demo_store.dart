import 'package:flutter/foundation.dart';

enum DemoRole { farmer, buyer, admin }

enum DemoOrderStatus {
  requested,
  accepted,
  delivered,
  reported,
  completed,
  declined,
  cancelled,
}

class DemoProduct {
  DemoProduct({
    required this.id,
    required this.title,
    required this.farmer,
    required this.price,
    required this.unit,
    required this.stock,
    required this.location,
    this.photo,
    this.category = 'Vegetables',
  });
  final String id;
  bool closed = false;
  String title;
  String farmer;
  double price;
  String unit;
  double stock;
  String location;
  final String? photo;
  final String category;
}

class DemoOrder {
  DemoOrder({
    required this.id,
    required DemoProduct product,
    required this.quantity,
    this.status = DemoOrderStatus.requested,
  }) : product = product,
       unitPrice = product.price;
  final double unitPrice;
  final String id;
  final DemoProduct product;
  final double quantity;
  DemoOrderStatus status;
  bool farmerConfirmed = false;
  bool buyerConfirmed = false;
  double deliveredQuantity = 0;
  String? paymentReference;
  double get total =>
      unitPrice * (deliveredQuantity == 0 ? quantity : deliveredQuantity);
}

class DemoStore extends ChangeNotifier {
  DemoStore() {
    reset();
  }
  List<DemoProduct> products = [];
  List<DemoOrder> orders = [];
  DemoRole activeRole = DemoRole.buyer;

  void reset() {
    products = [
      DemoProduct(
        id: 'p1',
        photo: 'assets/figma/greens.png',
        title: 'បន្លែសរីរាង្គ',
        farmer: 'កសិដ្ឋានសុខា',
        price: 2.40,
        unit: 'kg',
        stock: 120,
        location: 'កណ្ដាល',
      ),
      DemoProduct(
        id: 'p2',
        photo: 'assets/figma/tomatoes.png',
        title: 'ប៉េងប៉ោះស្រស់',
        farmer: 'កសិដ្ឋានដារ៉ា',
        price: 1.80,
        unit: 'kg',
        stock: 80,
        location: 'កំពង់ចាម',
      ),
      DemoProduct(
        id: 'p3',
        photo: 'assets/demo/rice.jpg',
        category: 'Rice',
        title: 'អង្ករផ្កាម្លិះ',
        farmer: 'សហគមន៍ស្រែ',
        price: 18,
        unit: 'bag',
        stock: 35,
        location: 'បាត់ដំបង',
      ),
      DemoProduct(
        id: 'p4',
        title: 'ស្វាយទុំ',
        farmer: 'កសិដ្ឋានសុខា',
        price: 1.70,
        unit: 'kg',
        stock: 40,
        location: 'កណ្ដាល',
        category: 'Fruit',
        photo: 'assets/figma/mangoes.png',
      ),
    ];
    orders = [
      DemoOrder(
        id: 'AG-2026-0008',
        product: products[2],
        quantity: 2,
        status: DemoOrderStatus.completed,
      )..deliveredQuantity = 2,
    ];
    notifyListeners();
  }

  void saveListing(
    DemoProduct? existing,
    String title,
    double price,
    double stock,
  ) {
    if (activeRole != DemoRole.farmer ||
        title.trim().isEmpty ||
        !price.isFinite ||
        price < 0.01 ||
        !stock.isFinite ||
        stock < 0.01) {
      return;
    }
    if (existing == null) {
      products.insert(
        0,
        DemoProduct(
          id: 'demo-${products.length + 1}',
          title: title,
          farmer: products.first.farmer,
          price: price,
          unit: 'kg',
          stock: stock,
          location: products.first.location,
        ),
      );
    } else if (products.contains(existing) && !existing.closed) {
      existing
        ..title = title
        ..price = price
        ..stock = stock;
    }
    notifyListeners();
  }

  void closeListing(DemoProduct product) {
    if (activeRole != DemoRole.farmer || !products.contains(product)) return;
    product.closed = true;
    notifyListeners();
  }

  void switchRole(DemoRole role) {
    activeRole = role;
    notifyListeners();
  }

  List<DemoProduct> search(String query, {String Function(String)? display}) {
    final term = query.toLowerCase();
    return products.where((product) {
      if (product.closed) return false;
      final fields = [product.title, product.farmer, product.location];
      return fields.join(' ').toLowerCase().contains(term) ||
          (display != null &&
              fields.map(display).join(' ').toLowerCase().contains(term));
    }).toList();
  }

  DemoOrder? request(DemoProduct product, double quantity) {
    if (!quantity.isFinite ||
        quantity <= 0 ||
        product.closed ||
        !products.contains(product) ||
        product.stock < quantity) {
      return null;
    }
    final order = DemoOrder(
      id: 'AG-2026-${(orders.length + 12).toString().padLeft(4, '0')}',
      product: product,
      quantity: quantity,
    );
    orders.add(order);
    notifyListeners();
    return order;
  }

  bool accept(DemoOrder order) {
    if (!orders.contains(order) ||
        order.status != DemoOrderStatus.requested ||
        order.product.closed ||
        order.product.stock < order.quantity) {
      return false;
    }
    order.status = DemoOrderStatus.accepted;
    order.product.stock -= order.quantity;
    notifyListeners();
    return true;
  }

  void cancel(DemoOrder order) {
    if (activeRole != DemoRole.buyer ||
        !orders.contains(order) ||
        order.status != DemoOrderStatus.requested) {
      return;
    }
    order.status = DemoOrderStatus.cancelled;
    notifyListeners();
  }

  void decline(DemoOrder order) {
    if (orders.contains(order) && order.status == DemoOrderStatus.requested) {
      order.status = DemoOrderStatus.declined;
      notifyListeners();
    }
  }

  void confirmDelivery(DemoOrder order, DemoRole role, double quantity) {
    if (!orders.contains(order) ||
        order.status != DemoOrderStatus.accepted ||
        role == DemoRole.admin ||
        !quantity.isFinite ||
        quantity <= 0 ||
        quantity > order.quantity) {
      return;
    }
    if (order.deliveredQuantity != quantity) {
      order.farmerConfirmed = false;
      order.buyerConfirmed = false;
      order.deliveredQuantity = quantity;
    }
    if (role == DemoRole.farmer) order.farmerConfirmed = true;
    if (role == DemoRole.buyer) order.buyerConfirmed = true;
    if (order.farmerConfirmed && order.buyerConfirmed) {
      order.status = DemoOrderStatus.delivered;
      order.product.stock += order.quantity - quantity;
    }
    notifyListeners();
  }

  bool reportPayment(DemoOrder order, String reference) {
    final normalized = reference.trim().toUpperCase();
    if (!orders.contains(order) ||
        order.status != DemoOrderStatus.delivered ||
        normalized.isEmpty ||
        orders.any((existing) => existing.paymentReference == normalized)) {
      return false;
    }
    order.paymentReference = normalized;
    order.status = DemoOrderStatus.reported;
    notifyListeners();
    return true;
  }

  void verifyPayment(DemoOrder order) {
    if (orders.contains(order) && order.status == DemoOrderStatus.reported) {
      order.status = DemoOrderStatus.completed;
      notifyListeners();
    }
  }

  double get verifiedSales => orders
      .where((o) => o.status == DemoOrderStatus.completed)
      .fold(0, (sum, o) => sum + o.total);
}
