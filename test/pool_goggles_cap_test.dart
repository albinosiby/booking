import 'package:eden_booking/modules/bookings/models/booking_form_model.dart';
import 'package:eden_booking/modules/bookings/models/booking_models.dart';
import 'package:eden_booking/modules/pool/models/pool_configuration.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('pool goggles and cap setting round-trips and validates its price', () {
    final off = PoolResource(id: 'p', name: 'Main pool');
    expect(off.toJson().containsKey('goggles_cap'), isFalse);
    final on = off.copyWith(gogglesCap: true, gogglesCapPrice: '50');
    expect(on.toJson()['goggles_cap'], {'enabled': true, 'price_minor': 5000});
    expect(on.validateDetails(), isNull);
    expect(on.copyWith(gogglesCapPrice: '').validateDetails(), isNotNull);
    expect(on.copyWith(gogglesCapPrice: '0').validateDetails(), isNotNull);
    final saved = PoolResource.fromJson({
      ...on.toJson(),
      'tariffs': const [],
      'operating': on.hours.toJson(),
    });
    expect(saved.gogglesCap, isTrue);
    expect(saved.gogglesCapPrice, '50.00');
  });

  test(
    'goggles and cap sets are sent only when chosen and never exceed swimmers',
    () {
      BookingDraft draft(String people, String sets) => BookingDraft(
        businessId: 'b',
        spaceId: 's',
        optionId: 'regular',
        date: '2027-01-01',
        people: people,
        gogglesCapSets: sets,
      );
      expect(
        draft('3', '0').selection!.toJson().containsKey('goggles_cap_sets'),
        isFalse,
      );
      expect(draft('3', '2').selection!.toJson()['goggles_cap_sets'], 2);
      expect(draft('3', '9').selection!.gogglesCapSets, 3);
      expect(draft('3', 'x').selection!.gogglesCapSets, 0);
    },
  );

  test('quote and booking records read the goggles and cap add-on', () {
    final addon = BookingAddon.fromJson({
      'id': 'goggles_cap',
      'name': 'Goggles & cap',
      'quantity': 2,
      'unit_minor': 5000,
      'total_minor': 10000,
    });
    expect(addon.totalMinor, 10000);
    expect(BookingAddon.list(null), isEmpty);
    expect(
      BookingOption.fromJson({
        'id': 'regular',
        'name': 'Regular admission',
        'kind': 'hourly',
        'durations': [60],
        'goggles_cap_minor': 5000,
      }).gogglesCapMinor,
      5000,
    );
  });
}
