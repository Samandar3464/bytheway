# 0012. Yo'ldagi haydovchi OpenStreetMap xaritasida ko'rsatiladi

**Holat:** qabul qilingan, 2026-12-23

**Muammo:** yo'lovchi kutayotgan mashinasini xaritada ko'rishi kerak. Yandex MapKit'ning bepul sharti harakatdagi mashinani o'z xaritasida chizishga ruxsat bermaydi.

**Qaror:** faqat shu bitta sahifa OpenStreetMap plitkalarida, `flutter_map` kutubxonasi bilan chiziladi. Qolgan hamma xarita Yandex'da qoladi. Mashina nuqtasi `GET /api/v1/bookings/{id}/approach` javobida keladi va faqat haydovchini kutayotgan yo'lovchiga beriladi. U mashinaga chiqqach yoki safar bekor bo'lgach, nuqta berilmaydi va sahifa yopiladi.

**Sabab:** `flutter_map` Flutter'da yozilgan, kalit va pullik hisob talab qilmaydi. Mavjud `yandex_maps_mapkit` bu ish uchun yaramaydi.

**Oqibat:**

- [0006](0006-jonli-orin-bazada.md) o'zgarmadi: haydovchi yuborgan koordinata saqlanmaydi. Nuqta marshrutning o'tilgan ulushidan hisoblanadi, shuning uchun yo'ldan chetga chiqqan mashina ham marshrut ustida ko'rinadi.
- OpenStreetMap'ning [umumiy plitka serveri](https://operations.osmfoundation.org/policies/tiles/) kafolat bermaydi va tijoriy ilovaga ruxsatni istalgan payt to'xtatishi mumkin. Ommaviy ishga tushirishdan oldin o'z plitka serverimiz yoki pullik xizmat tanlanadi. Manzil `LIVE_MAP_TILES_URL` sozlamasida, lekin o'zgartirish uchun ilovani qayta yig'ish kerak.
- Server talabi bo'yicha ilova o'z nomi bilan so'rov yuboradi, plitkalar telefonda keshlanadi, oldindan yuklab olinmaydi, "© OpenStreetMap contributors" yozuvi doim ko'rinadi.
- Plitkalar yuklanmasa ham masofa va vaqt matnda qoladi.
