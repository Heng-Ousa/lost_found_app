enum LocationVisibility {
  approximate('APPROXIMATE'),
  hidden('HIDDEN');

  const LocationVisibility(this.apiValue);
  final String apiValue;
}
