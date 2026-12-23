import 'package:farm_mobile/core/demo/demo_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Listing edits preserve agreed prices and cancellation releases no extra stock', () {
    final store = DemoStore();
    addTearDown(store.dispose);
    final product = store.products.first;
    final order = store.request(product, 2)!;
    final amount = order.total;
    store.switchRole(DemoRole.farmer);
    store.saveListing(product, product.title, 7, 10);
    expect(order.total, amount);
    store.switchRole(DemoRole.buyer);
    store.cancel(order);
    expect(store.accept(order), false);
    expect(product.stock, 10);
    store.switchRole(DemoRole.farmer);
    store.closeListing(product);
    expect(store.search(''), isNot(contains(product)));
    expect(store.request(product, 1), isNull);
  });

  test('Competing requests cannot reserve more stock than is available', () {
    final store = DemoStore();
    addTearDown(store.dispose);
    final product = store.products.first;
    expect(store.request(product, double.nan), isNull);
    final first = store.request(product, 100)!;
    final second = store.request(product, 30)!;
    expect(store.accept(first), isTrue);
    expect(store.accept(second), isFalse);
    expect(second.status, DemoOrderStatus.requested);
    expect(product.stock, 20);
  });

  test(
    'Delivery requires matching confirmations and restores unused stock',
    () {
      final store = DemoStore();
      addTearDown(store.dispose);
      final product = store.products.first;
      final order = store.request(product, 10)!;
      expect(store.accept(order), isTrue);
      store.confirmDelivery(order, DemoRole.farmer, 10);
      store.confirmDelivery(order, DemoRole.buyer, 8);
      expect(order.status, DemoOrderStatus.accepted);
      expect(order.farmerConfirmed, isFalse);
      expect(product.stock, 110);
      expect(store.reportPayment(order, 'TEST-1'), isFalse);
      store.confirmDelivery(order, DemoRole.farmer, 8);
      expect(order.status, DemoOrderStatus.delivered);
      expect(order.total, closeTo(19.2, 0.00001));
      expect(product.stock, 112);

      expect(store.reportPayment(order, 'test-1'), isTrue);
      store.verifyPayment(order);
      expect(order.status, DemoOrderStatus.completed);
      final second = store.request(product, 10)!;
      store.accept(second);
      store.confirmDelivery(second, DemoRole.farmer, 10);
      store.confirmDelivery(second, DemoRole.buyer, 10);
      expect(store.reportPayment(second, ' TEST-1 '), isFalse);
      expect(second.status, DemoOrderStatus.delivered);
    },
  );
}
