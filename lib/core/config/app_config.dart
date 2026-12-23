/// Application-level configuration.
///
/// Toggle [useMockApi] to switch between the in-memory [MockShuttleApiDataSource]
/// and a real backend [RealShuttleApiDataSource].
class AppConfig {
  const AppConfig({
    this.useMockApi = true,
    this.apiBaseUrl = 'https://api.example.com/v1',
    this.mockNetworkDelay = const Duration(milliseconds: 350),
  });

  final bool useMockApi;
  final String apiBaseUrl;
  final Duration mockNetworkDelay;
}
