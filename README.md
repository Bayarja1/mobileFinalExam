# Карго

Гадаадаас ирэх ачааг бүртгэж, явцыг хянах Flutter апп.

- **Хэрэглэгч:** ачаагаа бүртгүүлж, үнэ, явцыг нь харна.
- **Админ:** бүх ачааг хайж, жинлэж, төлөвийг нь урагшлуулна.

|                 |                                               |
| --------------- | --------------------------------------------- |
| Оюутны код      | 23b1num0621                                   |
| Тариф           | 2500 + 100 × 1 = **2600₮/кг**, доод үнэ 3000₮ |
| Туршилтын админ | утас `99000001`, нууц үг `admin123`           |
| Видео           | https://youtu.be/yg8-QsST0WQ                  |

## Commit-ийн тухай

Багшаа, би кодоо компьютер дээрээ хийж дуусаад repo руу нэг мөсөн push хийсэн. Тиймээс commit-ийн түүхэнд ажлын явц өдөр өдрөөр харагдахгүй, 4 өөр өдрийн commit-ийн шаардлага биелээгүй.

## Ажиллуулах

```bash
flutter pub get
flutter run
```

```bash
flutter test
```

```bash
flutter build apk --release --target-platform android-arm64
```

## Дэлгэцүүд

| Нэвтрэх                    | Миний ачаа                         | Ачааны явц                           |
| -------------------------- | ---------------------------------- | ------------------------------------ |
| ![](screenshots/login.png) | ![](screenshots/customer_home.png) | ![](screenshots/customer_detail.png) |

| Админы нүүр                     | Жин бүртгэх                       | Төлөв солих                       |
| ------------------------------- | --------------------------------- | --------------------------------- |
| ![](screenshots/admin_home.png) | ![](screenshots/admin_weight.png) | ![](screenshots/admin_detail.png) |

## Хавтасны бүтэц

```
lib/
├── core/            үнэ, validator, эрх, router, загвар
├── models/          хэрэглэгч, ачаа, төлөв
├── data/
│   ├── local/       SQLite (бүх SQL энд)
│   └── firebase/    Auth, Firestore
├── providers/       дэлгэцийн төлөв
├── screens/         дэлгэцүүд
└── widgets/         дундын хэсгүүд
test/own/            40 тест
firestore.rules      серверийн эрхийн дүрэм
```

Урсгал: **Screen → Provider → Repository → SQLite / Firestore**

## Гол дүрэм

- Төлөв зөвхөн нэг алхмаар урагшилна. Төлөв ба түүх нэг transaction-д хадгалагдана.
- Жинг зөвхөн «Агуулахад ирсэн» төлөвт бүртгэнэ. Жингүй ачааг тээвэрлэхгүй.
- Засах, устгах нь зөвхөн «Бүртгүүлсэн» төлөвт боломжтой.
- Эрхийг router, repository, Security Rules гурван газар шалгана.
- Нууц үгийг salt-тай hash болгож хадгална.
- Өгөгдөл эхлээд SQLite-д, дараа нь Firestore-д хадгалагдана. Сүлжээгүй үед ч ажиллана.

## Firebase

Төсөл: `cargo-app-c2543e` (Email/Password нэвтрэлт, Firestore). Дүрмийг ингэж байршуулна:

```bash
firebase deploy --only firestore:rules --project cargo-app-c2543e
```

Админы роль аппаас үүсдэггүй. Console дээр гараар нэмнэ:

1. Authentication → Add user: `99000001@cargo-app.example`
2. Firestore → `users/{тэр хэрэглэгчийн UID}`: `name`, `phone`, `role: "admin"`

**Ачаа** (`shipments/{трак код}`): төлөв, жин, үнэ, төлөв бүрийн огноо.

![](screenshots/firestore_shipment.png)

**Хэрэглэгч** (`users/{UID}`): аппаас бүртгүүлэхэд `role: "customer"` болно.

![](screenshots/firestore_customer.png)

**Админ** (`users/{UID}`): `role: "admin"`-ийг зөвхөн Console-оос өгнө.

![](screenshots/firestore_admin.png)

## Ашигласан сан

| Сан                                           | Шалтгаан               |
| --------------------------------------------- | ---------------------- |
| provider                                      | төлөв удирдах          |
| go_router                                     | замыг ролиор хамгаалах |
| sqflite, path                                 | локал өгөгдөл          |
| crypto                                        | нууц үгийн hash        |
| firebase_core, firebase_auth, cloud_firestore | үүлэн өгөгдөл          |

## Хийж амжаагүй

- Release APK debug түлхүүрээр гарын үсэг зурсан.
- Нууц үг сэргээх, push мэдэгдэл байхгүй.
- iOS дээр туршаагүй.
