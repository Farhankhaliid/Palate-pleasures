import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nakhla_store/core/errors/app_exception.dart';
import 'package:nakhla_store/data/repositories/store_repository.dart';
import 'package:nakhla_store/domain/models/box_and_bundle_models.dart';
import 'package:nakhla_store/domain/models/cms_and_ops_models.dart';
import 'package:nakhla_store/domain/models/commerce_models.dart';

void main() {
  group('End-to-End Store & Admin Workflows', () {
    test(
      'cart, coupon validation, COD checkout, inventory deduction & idempotency',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        final notifier = container.read(storeProvider.notifier);
        final initialState = container.read(storeProvider);
        final product = initialState.products.first;
        final variant = product.variants.first;
        final initialStock = variant.availableStock;

        // Add 2 units to cart
        notifier.addProductToCart(product, variant: variant, quantity: 2);
        expect(container.read(storeProvider).cartItemCount, 2);

        // Invalid coupon rejected
        expect(notifier.applyCoupon('INVALID99'), isNotNull);
        // Valid coupon accepted
        expect(notifier.applyCoupon('WELCOME10'), isNull);
        expect(
          container.read(storeProvider).cartCouponDiscountPkr,
          greaterThan(0),
        );

        // Place COD order
        final order = notifier.placeOrder(
          idempotencyKey: 'idem-key-001',
          customerName: 'Bilal Ahmed',
          email: 'bilal@example.pk',
          phone: '03001234567',
          whatsapp: '03001234567',
          city: 'Lahore',
          area: 'Gulberg III',
          address: 'House 10, Main Blvd',
          paymentMethod: PaymentMethod.cod,
        );

        expect(order.orderNumber, startsWith('NK-'));
        expect(container.read(storeProvider).cartItems, isEmpty);

        // Stock deducted accurately
        final updatedProduct = container
            .read(storeProvider)
            .products
            .firstWhere((p) => p.id == product.id);
        expect(updatedProduct.variants.first.availableStock, initialStock - 2);

        // Duplicate checkout request rejected
        notifier.addProductToCart(product, variant: variant, quantity: 1);
        expect(
          () => notifier.placeOrder(
            idempotencyKey: 'idem-key-001',
            customerName: 'Bilal Ahmed',
            email: 'bilal@example.pk',
            phone: '03001234567',
            whatsapp: '03001234567',
            city: 'Lahore',
            area: 'Gulberg III',
            address: 'House 10',
            paymentMethod: PaymentMethod.cod,
          ),
          throwsA(isA<ValidationException>()),
        );
      },
    );

    test(
      'custom box disables COD and supports Bank Transfer prepaid discount',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);
        final notifier = container.read(storeProvider.notifier);

        notifier.addCustomBoxToCart(
          const CustomBoxSelection(
            boxConfigId: 'box_12',
            boxName: 'Signature Luxury Box',
            capacity: 12,
            flavourQuantities: {'flv_pistachio_kunafa': 6, 'flv_tiramisu': 6},
            flavourNames: {
              'flv_pistachio_kunafa': 'Pistachio Kunafa',
              'flv_tiramisu': 'Espresso Tiramisu',
            },
            packagingId: 'pkg_keepsake',
            packagingName: 'Magnetic Keepsake Box',
            packagingCostPkr: 0,
            giftMessage: 'Eid Mubarak!',
            unitPricePkr: 2350,
          ),
        );

        expect(container.read(storeProvider).cartAllowsCod, isFalse);

        // COD throws validation error
        expect(
          () => notifier.placeOrder(
            idempotencyKey: 'idem-custom-cod',
            customerName: 'Sana',
            email: 'sana@example.pk',
            phone: '03009998877',
            whatsapp: '03009998877',
            city: 'Karachi',
            area: 'Clifton',
            address: 'Block 4',
            paymentMethod: PaymentMethod.cod,
          ),
          throwsA(isA<ValidationException>()),
        );

        // Bank Transfer succeeds with prepaid bonus
        final order = notifier.placeOrder(
          idempotencyKey: 'idem-custom-bank',
          customerName: 'Sana',
          email: 'sana@example.pk',
          phone: '03009998877',
          whatsapp: '03009998877',
          city: 'Karachi',
          area: 'Clifton',
          address: 'Block 4',
          paymentMethod: PaymentMethod.bankTransfer,
          receiptFileName: 'bank-slip-01.png',
        );
        expect(order.prepaidDiscountPkr, greaterThan(0));
        expect(order.paymentStatus, PaymentStatus.receiptUploaded);
      },
    );

    test(
      'prevents out-of-stock checkout and negative inventory adjustments',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);
        final notifier = container.read(storeProvider.notifier);

        final lowStockProduct = container
            .read(storeProvider)
            .products
            .firstWhere((p) => p.id == 'prod_dark_almond');
        final variant = lowStockProduct.variants.first; // 3 in stock

        // Try to buy 10 when only 3 available
        notifier.addProductToCart(
          lowStockProduct,
          variant: variant,
          quantity: 10,
        );
        expect(
          () => notifier.placeOrder(
            idempotencyKey: 'idem-oos',
            customerName: 'Test',
            email: 'test@example.pk',
            phone: '03001112223',
            whatsapp: '03001112223',
            city: 'Lahore',
            area: 'Model Town',
            address: 'House 1',
            paymentMethod: PaymentMethod.bankTransfer,
          ),
          throwsA(isA<ValidationException>()),
        );

        // Negative stock clamp
        notifier.adjustVariantStock(lowStockProduct.id, variant.id, -999);
        final afterAdjust = container
            .read(storeProvider)
            .products
            .firstWhere((p) => p.id == lowStockProduct.id)
            .variants
            .first
            .availableStock;
        expect(afterAdjust, 0);
      },
    );

    test(
      'corporate & wedding enquiries and admin order updates work cleanly',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);
        final notifier = container.read(storeProvider.notifier);

        final corp = notifier.submitCorporateEnquiry(
          companyName: 'Lahore Tech Co.',
          contactPerson: 'Ali Raza',
          phone: '03001234567',
          email: 'ali@lahoretech.pk',
          quantity: 80,
          budgetPkr: 172000,
          boxType: 'Signature Luxury Box (12 Dates)',
          deliveryCity: 'Lahore',
          requiredDate: '2027-03-01',
        );
        notifier.updateCorporateEnquiry(corp.id, status: EnquiryStatus.quoted);
        expect(
          container
              .read(storeProvider)
              .corporateEnquiries
              .firstWhere((e) => e.id == corp.id)
              .status,
          EnquiryStatus.quoted,
        );

        final wed = notifier.submitWeddingEnquiry(
          customerName: 'Zara & Omar',
          phone: '03211234567',
          eventType: 'Nikah',
          eventDate: '2027-04-10',
          quantity: 150,
          budgetPkr: 63000,
          packaging: '2-Date Velvet Ribbon Pouch',
          theme: 'Ivory & Burgundy',
          deliveryCity: 'Islamabad',
        );
        notifier.updateWeddingEnquiry(wed.id, status: EnquiryStatus.approved);
        expect(
          container
              .read(storeProvider)
              .weddingEnquiries
              .firstWhere((e) => e.id == wed.id)
              .status,
          EnquiryStatus.approved,
        );
      },
    );
  });
}
