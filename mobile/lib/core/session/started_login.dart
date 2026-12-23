/// Raqam yozilgan, lekin kod hali kiritilmagan kirish.
class StartedLogin {
  const StartedLogin({
    required this.id,
    required this.botUrl,
    required this.codeSent,
  });

  factory StartedLogin.fromJson(Map<String, dynamic> json) => StartedLogin(
    id: json['id'] as String,
    botUrl: Uri.parse(json['botUrl'] as String),
    codeSent: json['codeSent'] as bool,
  );

  final String id;
  final Uri botUrl;

  /// `false` bo'lsa, odam avval botda raqamini tasdiqlaydi.
  final bool codeSent;
}
