# ByTheWay mobil ilovasi

Flutter 3.50. Kod qoidalari repozitoriy ildizidagi `CLAUDE.md` da.

```bash
cp config/dev.example.json config/dev.json   # API manzili va Telegram Client ID
flutter run --dart-define-from-file=config/dev.json
```

Android emulyatorida `10.0.2.2` kompyuterdagi backend'ni bildiradi. Haqiqiy telefonda kompyuterning tarmoqdagi manzilini yozing.

## Telegram sozlamasi

@BotFather, bot sozlamalari, Login Widget bo'limida ilovani ro'yxatdan o'tkazing:

- Android: paket nomi `uz.bytheway.app` va imzo kalitining SHA-256 izi
- iOS: Bundle ID `uz.bytheway.app` va Apple Team ID

## Tekshirish

```bash
flutter analyze && flutter test
```

`*.freezed.dart` va `*.g.dart` fayllari modeldan hosil qilinadi: `dart run build_runner build`.
