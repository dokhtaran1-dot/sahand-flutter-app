/// Removing a case helps the player only when its value is strictly below
/// the average of all currently sealed cases (including the player's case).
/// This uses only public remaining amounts, not the secret case mapping.
bool raisesRemainingAverage(int removedValue, Iterable<int> sealedAmounts) {
  var count = 0;
  var sum = 0;
  for (final amount in sealedAmounts) {
    count++;
    sum += amount;
  }
  return count > 1 && removedValue * count < sum;
}
