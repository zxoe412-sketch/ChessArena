enum RatingPool { rapid, classical }

class TimeControl {
  final String label;
  final int minutes;
  final RatingPool pool;
  const TimeControl(this.label, this.minutes, this.pool);
  static const rapid = [
    TimeControl('1 min', 1, RatingPool.rapid),
    TimeControl('3 min', 3, RatingPool.rapid),
    TimeControl('5 min', 5, RatingPool.rapid),
  ];
  static const classical = [
    TimeControl('10 min', 10, RatingPool.classical),
    TimeControl('15 min', 15, RatingPool.classical),
    TimeControl('20 min', 20, RatingPool.classical),
  ];
  String get ratingKey => pool.name;
}
