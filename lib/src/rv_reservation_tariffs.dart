/// Reservation-only tariffs approved for the exclusive Royal Village salons.
const rvThreeHourTariffs = <String, int>{
  'Salon Âme du Poète': 15000000,
  'Salon Jardin': 12000000,
  'Salon Doré': 10000000,
};
const rvImperialHourlyTariff = 20000000;
const rvMinReservationMinutes = 1;
const rvMaxReservationMinutes = 240;

int? rvReservationQuote(String salon, int minutes) {
  final amount = rvThreeHourTariffs[salon];
  if (amount == null) return null;
  if (minutes < rvMinReservationMinutes || minutes > rvMaxReservationMinutes) {
    throw RangeError.range(minutes, rvMinReservationMinutes, rvMaxReservationMinutes);
  }
  return (amount * minutes + 90) ~/ 180;
}

String rvPersianNumber(int amount) {
  final raw = amount.toString();
  const digits = '۰۱۲۳۴۵۶۷۸۹';
  final result = StringBuffer();
  for (var i = 0; i < raw.length; i++) {
    if (i > 0 && (raw.length - i) % 3 == 0) result.write('٬');
    result.write(digits[int.parse(raw[i])]);
  }
  return result.toString();
}

String rvReservationDuration(int minutes) {
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  if (hours == 0) return '${rvPersianNumber(rest)} دقیقه';
  if (rest == 0) return '${rvPersianNumber(hours)} ساعت';
  return '${rvPersianNumber(hours)} ساعت و ${rvPersianNumber(rest)} دقیقه';
}
