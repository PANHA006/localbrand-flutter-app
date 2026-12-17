import 'package:flutter_test/flutter_test.dart';
import 'package:localbrand/core/constants/cambodia_data.dart';

void main() {
  group('Cambodia Data & Shipping Calculations', () {
    test('formatMoney and formatRiel format USD and KHR accurately', () {
      expect(formatMoney(128), '\$128.00');
      expect(formatMoney(1.5), '\$1.50');
      expect(formatRiel(1), '៛4,100');
      expect(formatRiel(10), '៛41,000');
    });

    test('formatPrice formats according to CurrencyDisplayMode', () {
      expect(formatPrice(10, CurrencyDisplayMode.usd), '\$10.00');
      expect(formatPrice(10, CurrencyDisplayMode.khr), '៛41,000');
    });

    test('cambodiaProvinces has all 25 provinces/cities', () {
      expect(cambodiaProvinces.length, 25);
      expect(cambodiaProvinces.first, contains('Phnom Penh'));
    });

    test('Phnom Penh delivery is always free (matches backend)', () {
      expect(
        calculateShippingFee(
          subtotalAfterDiscount: 10,
          province: 'Phnom Penh (រាជធានីភ្នំពេញ)',
          carrier: ShippingCarrier.vet,
        ),
        0.0,
      );
      expect(
        calculateShippingFee(
          subtotalAfterDiscount: 10,
          province: 'Phnom Penh (រាជធានីភ្នំពេញ)',
          carrier: ShippingCarrier.jnt,
        ),
        0.0,
      );
    });

    test('province delivery uses backend rates VET 2.00 / JND 2.50', () {
      expect(
        calculateShippingFee(
          subtotalAfterDiscount: 30,
          province: 'Siem Reap (ខេត្តសៀមរាប)',
          carrier: ShippingCarrier.vet,
        ),
        kVetShippingFee,
      );
      expect(
        calculateShippingFee(
          subtotalAfterDiscount: 30,
          province: 'Siem Reap (ខេត្តសៀមរាប)',
          carrier: ShippingCarrier.jnt,
        ),
        kJndShippingFee,
      );
      expect(kVetShippingFee, 2.00);
      expect(kJndShippingFee, 2.50);
    });

    test(
      'calculateShippingFee is free at \$50 or above, and for empty cart',
      () {
        expect(
          calculateShippingFee(
            subtotalAfterDiscount: 50,
            province: 'Siem Reap (ខេត្តសៀមរាប)',
            carrier: ShippingCarrier.jnt,
          ),
          0.0,
        );
        expect(
          calculateShippingFee(
            subtotalAfterDiscount: 49.99,
            province: 'Siem Reap (ខេត្តសៀមរាប)',
            carrier: ShippingCarrier.jnt,
          ),
          kJndShippingFee,
        );
        expect(
          calculateShippingFee(
            subtotalAfterDiscount: 0,
            province: 'Siem Reap (ខេត្តសៀមរាប)',
            carrier: ShippingCarrier.vet,
          ),
          0.0,
        );
      },
    );

    test('only WELCOME10 gives a 10% discount', () {
      expect(calculateCouponDiscount('WELCOME10', 100), 10.0);
      expect(calculateCouponDiscount(' welcome10 ', 55.5), 5.55);

      // Backend មិនគាំទ្រកូដទាំងនេះទេ
      expect(calculateCouponDiscount('BLUE15', 100), 0.0);
      expect(calculateCouponDiscount('SAVE25', 200), 0.0);
      expect(calculateCouponDiscount('FREESHIP', 100), 0.0);
      expect(calculateCouponDiscount(null, 100), 0.0);
    });

    test('totalKhr uses the same rate as backend (4100)', () {
      expect(calculateTotalKhr(10), 41000);
      expect(calculateTotalKhr(14.5), 59450);
    });

    test('isPhnomPenhProvince matches backend substring check', () {
      expect(isPhnomPenhProvince('Phnom Penh (រាជធានីភ្នំពេញ)'), isTrue);
      expect(isPhnomPenhProvince('Kandal (ខេត្តកណ្តាល)'), isFalse);
    });
  });
}
