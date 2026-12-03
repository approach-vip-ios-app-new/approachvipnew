/// Approximate distance bands returned by `getNearby` (exact coordinates never leave the server).
enum DistanceBand {
  underPointOne('Under 0.1 mi'),
  pointTwo('0.2 mi'),
  pointFive('0.5 mi'),
  oneMile('1 mi'),
  overOneMile('1+ mi');

  const DistanceBand(this.label);

  final String label;
}
