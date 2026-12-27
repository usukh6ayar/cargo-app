# Cargo

Гадаадаас ирэх ачааг бүртгэх, төлөвийг нь хянах Flutter апп. Хэрэглэгч зөвхөн өөрийн ачааг харж, «Бүртгүүлсэн» төлөвт засаж эсвэл устгана. Админ бүх ачааг хайж, төлвөөр шүүж, жин болон төлбөрийг бүртгэж, төлөвийг нэг нэг шатаар урагшлуулна.

## Ажиллуулах

Flutter SDK (Dart 3), Android emulator эсвэл iOS Simulator шаардлагатай.

```sh
flutter pub get
flutter run
```

Шалгах болон Android release APK гаргах:

```sh
flutter analyze
flutter test
flutter build apk --release
```

APK: `build/app/outputs/flutter-apk/app-release.apk`. Android болон iOS-ийн Firebase тохиргооны файлууд төсөлд бий. Firestore дүрмийг Firebase project-д хэрэгжүүлэх шаардлагатай бол `firebase deploy --only firestore:rules` ажиллуулна. Firebase холболтгүй үед апп SQLite дээр ажиллана.

## Туршилтын бүртгэл ба үнэ

Анх өгөгдлийн сан үүсэхэд админ бэлэн байна:

| Роль | Утас | Нууц үг |
|---|---|---|
| Админ | `99000000` | `admin123` |

Хэрэглэгчийг аппын бүртгэлийн дэлгэцээс үүсгэнэ. Оюутны код **22B1NUM0182**, сүүлийн цифр **2** тул тариф **2700 ₮/кг** (`2500 + 100 × 2`). Үнэ `max(3000, round(жин × 2700))` томьёогоор бүхэл төгрөгт бодогдоно.

## Дэлгэцийн зураг

Simulator дээр авсан жинхэнэ дэлгэцийн зургууд:

| Нэвтрэх | Бүртгүүлэх |
|---|---|
| ![Нэвтрэх](docs/screenshots/01-login.png) | ![Бүртгүүлэх](docs/screenshots/02-register.png) |

| Ачаа нэмэх | Дэлгэрэнгүй |
|---|---|
| ![Ачаа нэмэх](docs/screenshots/03-add-shipment.png) | ![Дэлгэрэнгүй](docs/screenshots/04-detail.png) |

## Бүтэц

| Хавтас | Үүрэг |
|---|---|
| `lib/core/` | Тариф, үнэ, төлөв, validator, router-ийн эрхийн дүрэм |
| `lib/models/` | Хэрэглэгч, ачаа, төлөвийн түүхийн модель |
| `lib/data/` | SQLite, нэвтрэлт, ачааны repository, Firebase хуулбар |
| `lib/providers/` | Нэвтрэлт болон хоёр ролийн төлөв |
| `lib/screens/` | Нэвтрэх, бүртгүүлэх, хэрэглэгч, админ, ачааны форм ба дэлгэрэнгүй |
| `lib/widgets/` | Дахин ашигладаг карт, жагсаалтын төлөв, төлөвийн түүх |
| `test/` | Үнэ, validator, эрх, repository, provider, widget тестүүд |
| `firestore.rules` | Firebase дээр роль ба ачааны эрхийг хамгаалах дүрэм |

SQLite нь нэг төхөөрөмж дэх үндсэн өгөгдөл. Firebase Auth болон Firestore руу бичилтийг хуулбарлах оролдлого хийнэ; сүлжээний алдаа SQLite үйлдлийг зогсоохгүй. Админы Firebase `users/{uid}` баримт дахь `role: admin` утгыг Firebase Console-оос тохируулна. Аппаас өөрийгөө админ болгох боломжгүй.

## Ашигласан хэрэгсэл

Flutter, Dart, Provider, go_router, sqflite, Firebase Auth, Cloud Firestore ашигласан. `crypto` нь нууц үгийн hash, `shared_preferences` нь нэвтэрсэн хэрэглэгчийн ID, `intl` нь огнооны форматад хэрэглэгдэнэ. Эхний wireframe-ийг гараар зурсан (`docs/sketches/`); өмнөх UI санааны зураг AI хэрэгслээр гарсан (`docs/design/`). Одоогийн загварыг хэрэглэгчийн өгсөн Cargo зурагт тулгуурлан өөрчилсөн. Код, UI, баримт бичгийг боловсруулах, алдаа шалгахад ChatGPT/Codex AI туслагч ашигласан.

## Хийж амжаагүй зүйл

- Firebase нь SQLite-ийн хуулбар тул өөр төхөөрөмж хооронд хоёр талын синк байхгүй.
- Кодын сүүлийн өөрчлөлтөөр release APK-г дахин build хийх шаардлагатай.
- 10–15 минутын тайлбартай дэлгэцийн бичлэгийг тусад нь бэлтгэнэ.

Эх код: https://github.com/usukh6ayar/cargo-app
