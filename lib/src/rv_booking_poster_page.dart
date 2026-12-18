import 'package:flutter/material.dart';
import 'reservation_page.dart';

/// All salon reservation entry points use the live menu form rather than
/// static posters containing outdated packages. Imperial remains access-gated
/// by ReservationPage.
class RvBookingPosterPage extends StatelessWidget {
  const RvBookingPosterPage({super.key, required this.salonName});
  final String salonName;

  @override
  Widget build(BuildContext context) => ReservationPage(salonName: salonName);
}
