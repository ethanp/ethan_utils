import 'package:ethan_utils/ethan_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const onePass = CenteredMovingAverage(halfWindow: 1, passCount: 1);

  test('a flat series stays flat', () {
    const smoother = CenteredMovingAverage(halfWindow: 2, passCount: 3);
    expect(smoother.smoothValues([4, 4, 4, 4, 4]), [4, 4, 4, 4, 4]);
  });

  test('a spike spreads onto its neighbors', () {
    expect(onePass.smoothValues([0, 0, 9, 0, 0]), [3, 3, 3, 3, 3]);
    expect(onePass.smoothValues([0, 0, 0, 9, 0, 0, 0]), [0, 0, 3, 3, 3, 0, 0]);
  });

  test('the ends average as many samples as the middle', () {
    expect(onePass.smoothValues([9, 0, 0, 0, 6]), [3, 3, 0, 2, 2]);
  });

  test('a series shorter than the window becomes its average', () {
    const wide = CenteredMovingAverage(halfWindow: 5, passCount: 1);
    expect(wide.smoothValues([1, 2, 6]), [3, 3, 3]);
    expect(wide.smoothValues([]), isEmpty);
  });

  test('two passes equal one pass applied twice', () {
    const twoPasses = CenteredMovingAverage(halfWindow: 1, passCount: 2);
    const values = [0.0, 0.0, 9.0, 0.0, 0.0, 3.0];
    expect(
      twoPasses.smoothValues(values),
      onePass.smoothValues(onePass.smoothValues(values)),
    );
  });
}
