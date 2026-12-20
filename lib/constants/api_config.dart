const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://localhost/Pakar_Cabai2',
);

Uri apiUri(String endpoint) {
  final baseUrl = apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
  return Uri.parse('$baseUrl/$endpoint');
}
