/// Backend bergan tokenlar juftligi.
class Session {
  const Session({required this.accessToken, required this.refreshToken});

  factory Session.fromJson(Map<String, dynamic> json) => Session(
    accessToken: json['accessToken'] as String,
    refreshToken: json['refreshToken'] as String,
  );

  final String accessToken;
  final String refreshToken;
}
