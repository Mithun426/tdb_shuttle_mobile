/// Application-level configuration.
///
/// Toggle [useMockApi] to switch between [MockShuttleApiDataSource]
/// and [RealShuttleApiDataSource].
class AppConfig {
  const AppConfig({
    this.useMockApi = true,
    this.apiBaseUrl = 'https://api.example.com/v1',
    this.mockMinDelayMs = 200,
    this.mockMaxDelayMs = 1500,
    this.mockFailureRate = 0.20,
    this.mockPostCommitFailureRate = 0.0,
  });

  final bool useMockApi;
  final String apiBaseUrl;
  final int mockMinDelayMs;
  final int mockMaxDelayMs;
  final double mockFailureRate;
  final double mockPostCommitFailureRate;
}
