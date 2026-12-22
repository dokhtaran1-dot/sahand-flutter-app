import 'package:flutter_test/flutter_test.dart';
import 'package:sahand_consortium/src/rv_reservation_tariffs.dart';

void main() {
  test('Approved three-hour rates and proportional minute quotes', () {
    expect(rvReservationQuote('Salon Âme du Poète', 180), 15000000);
    expect(rvReservationQuote('Salon Jardin', 180), 12000000);
    expect(rvReservationQuote('Salon Doré', 180), 10000000);
    expect(rvReservationQuote('Salon Âme du Poète', 45), 3750000);
    expect(rvReservationQuote('Salon Jardin', 45), 3000000);
    expect(rvReservationQuote('Salon Doré', 45), 2500000);
    expect(rvReservationQuote('Salon Doré', 240), 13333333);
    expect(rvReservationQuote('Grand Salon', 45), isNull);
    expect(rvImperialHourlyTariff, 20000000);
    expect(() => rvReservationQuote('Salon Doré', 0), throwsRangeError);
    expect(() => rvReservationQuote('Salon Doré', 241), throwsRangeError);
    expect(rvPersianNumber(3750000), '۳٬۷۵۰٬۰۰۰');
    expect(rvReservationDuration(45), '۴۵ دقیقه');
    expect(rvReservationDuration(105), '۱ ساعت و ۴۵ دقیقه');
  });
}
