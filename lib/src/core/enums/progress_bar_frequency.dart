enum ProgressBarFrequency {
  live(null),
  medium(Duration(milliseconds: 250)),
  infrequent(Duration(milliseconds: 500));

  const ProgressBarFrequency(this.interval);

  /// Shortest time between two updates, or null to glide with every pixel.
  final Duration? interval;
}
