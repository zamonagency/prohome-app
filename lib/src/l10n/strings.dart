enum AppLang { uz, ru, en }

extension AppLangX on AppLang {
  String get code => name;
  String get label => switch (this) {
    AppLang.uz => 'O‘zbekcha',
    AppLang.ru => 'Русский',
    AppLang.en => 'English',
  };
  static AppLang fromCode(String? c) => switch (c) {
    'ru' => AppLang.ru,
    'en' => AppLang.en,
    _ => AppLang.uz,
  };
}

class AppStrings {
  const AppStrings(this.lang);
  final AppLang lang;

  String call(String key) {
    final table = _data[key];
    if (table == null) return key;
    return table[lang] ?? table[AppLang.uz] ?? key;
  }

  /// Like [call] with `{n}` filled in and the plural form picked for [n].
  /// Plural forms are separated by `|`: Russian has three
  /// (1 · 2–4 · 5+), English two (1 · other).
  String count(String key, int n) {
    final forms = call(key).split('|');
    var i = 0;
    if (forms.length == 3) {
      final m10 = n % 10, m100 = n % 100;
      i = m10 == 1 && m100 != 11
          ? 0
          : (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14) ? 1 : 2);
    } else if (forms.length == 2) {
      i = n == 1 ? 0 : 1;
    }
    return forms[i].replaceAll('{n}', '$n');
  }

  static const Map<String, Map<AppLang, String>> _data = {
    'app.name': {
      AppLang.uz: 'ProHome',
      AppLang.ru: 'ProHome',
      AppLang.en: 'ProHome',
    },
    'image.no_photo': {
      AppLang.uz: 'Surat yo‘q',
      AppLang.ru: 'Нет фото',
      AppLang.en: 'No photo',
    },
    'common.load_failed': {
      AppLang.uz: 'Yuklab bo‘lmadi',
      AppLang.ru: 'Не удалось загрузить',
      AppLang.en: "Couldn't load",
    },
    'common.unsaved_title': {
      AppLang.uz: 'Chiqib ketasizmi?',
      AppLang.ru: 'Выйти без сохранения?',
      AppLang.en: 'Discard changes?',
    },
    'common.unsaved_body': {
      AppLang.uz: 'Kiritilgan ma’lumotlar saqlanmaydi.',
      AppLang.ru: 'Введённые данные не будут сохранены.',
      AppLang.en: "What you've entered won't be saved.",
    },
    'common.leave': {
      AppLang.uz: 'Chiqish',
      AppLang.ru: 'Выйти',
      AppLang.en: 'Discard',
    },
    'common.stay': {
      AppLang.uz: 'Qolish',
      AppLang.ru: 'Остаться',
      AppLang.en: 'Keep editing',
    },
    'master.rating_comment_hint': {
      AppLang.uz: 'Fikringiz, tavsiya yoki izohingizni yozing (ixtiyoriy)…',
      AppLang.ru: 'Ваш отзыв, рекомендация или комментарий (необязательно)...',
      AppLang.en: 'Your feedback, tips or comment (optional)...',
    },
    'common.send': {
      AppLang.uz: 'Yuborish',
      AppLang.ru: 'Отправить',
      AppLang.en: 'Send',
    },
    'common.attach_photo': {
      AppLang.uz: 'Rasm biriktirish',
      AppLang.ru: 'Прикрепить фото',
      AppLang.en: 'Attach photo',
    },
    'map.pick_point_hint': {
      AppLang.uz: 'Xaritani surib, aniq joyni belgilang',
      AppLang.ru: 'Передвиньте карту и отметьте точное место',
      AppLang.en: 'Move the map to mark the exact spot',
    },
    'map.listings_count': {
      AppLang.uz: '{n} ta e’lon',
      AppLang.ru: '{n} объявление|{n} объявления|{n} объявлений',
      AppLang.en: '{n} listing|{n} listings',
    },
    'region.tashkent_city': {
      AppLang.uz: 'Toshkent shahri',
      AppLang.ru: 'Ташкент',
      AppLang.en: 'Tashkent City',
    },
    'region.tashkent_region': {
      AppLang.uz: 'Toshkent viloyati',
      AppLang.ru: 'Ташкентская область',
      AppLang.en: 'Tashkent Region',
    },
    'region.andijan': {
      AppLang.uz: 'Andijon',
      AppLang.ru: 'Андижан',
      AppLang.en: 'Andijan',
    },
    'region.fergana': {
      AppLang.uz: 'Farg‘ona',
      AppLang.ru: 'Фергана',
      AppLang.en: 'Fergana',
    },
    'region.namangan': {
      AppLang.uz: 'Namangan',
      AppLang.ru: 'Наманган',
      AppLang.en: 'Namangan',
    },
    'region.samarkand': {
      AppLang.uz: 'Samarqand',
      AppLang.ru: 'Самарканд',
      AppLang.en: 'Samarkand',
    },
    'region.bukhara': {
      AppLang.uz: 'Buxoro',
      AppLang.ru: 'Бухара',
      AppLang.en: 'Bukhara',
    },
    'region.khorezm': {
      AppLang.uz: 'Xorazm (Xiva)',
      AppLang.ru: 'Хорезм (Хива)',
      AppLang.en: 'Khorezm (Khiva)',
    },
    'region.navoi': {
      AppLang.uz: 'Navoiy',
      AppLang.ru: 'Навои',
      AppLang.en: 'Navoi',
    },
    'region.kashkadarya': {
      AppLang.uz: 'Qashqadaryo',
      AppLang.ru: 'Кашкадарья',
      AppLang.en: 'Kashkadarya',
    },
    'region.surkhandarya': {
      AppLang.uz: 'Surxondaryo',
      AppLang.ru: 'Сурхандарья',
      AppLang.en: 'Surkhandarya',
    },
    'region.jizzakh': {
      AppLang.uz: 'Jizzax',
      AppLang.ru: 'Джизак',
      AppLang.en: 'Jizzakh',
    },
    'region.syrdarya': {
      AppLang.uz: 'Sirdaryo',
      AppLang.ru: 'Сырдарья',
      AppLang.en: 'Syrdarya',
    },
    'region.karakalpakstan': {
      AppLang.uz: 'Qoraqalpog‘iston',
      AppLang.ru: 'Каракалпакстан',
      AppLang.en: 'Karakalpakstan',
    },
    'company.projects_count': {
      AppLang.uz: '{n} ta turar-joy majmuasi',
      AppLang.ru: '{n} жилой комплекс|{n} жилых комплекса|{n} жилых комплексов',
      AppLang.en: '{n} residential complex|{n} residential complexes',
    },
    'map.districts_count': {
      AppLang.uz: '{n} ta tuman va shahar',
      AppLang.ru: '{n} район и город|{n} района и города|{n} районов и городов',
      AppLang.en: '{n} districts and cities',
    },
    'home.nearby_prompt_title': {
      AppLang.uz: 'Yaqin atrofdagi e’lonlar',
      AppLang.ru: 'Объявления рядом',
      AppLang.en: 'Listings near you',
    },
    'home.nearby_prompt_body': {
      AppLang.uz: 'Joylashuvingiz bo‘yicha yaqin uylarni ko‘rsatamiz',
      AppLang.ru: 'Покажем жильё рядом с вами',
      AppLang.en: 'We’ll show homes close to you',
    },
    'home.nearby_prompt_action': {
      AppLang.uz: 'Ko‘rsatish',
      AppLang.ru: 'Показать',
      AppLang.en: 'Show',
    },
    'wallet.to_pay': {
      AppLang.uz: 'To‘lanadigan summa: {sum} so‘m',
      AppLang.ru: 'К оплате: {sum} сум',
      AppLang.en: 'Amount to pay: {sum} UZS',
    },
    'profile.change_photo': {
      AppLang.uz: 'Rasmni o‘zgartirish',
      AppLang.ru: 'Изменить фото',
      AppLang.en: 'Change photo',
    },
    'profile.avatar_updated': {
      AppLang.uz: 'Profil rasmi yangilandi',
      AppLang.ru: 'Фото профиля обновлено',
      AppLang.en: 'Profile photo updated',
    },
    'account.remove_device_q': {
      AppLang.uz: 'Qurilmani o‘chirasizmi?',
      AppLang.ru: 'Удалить устройство?',
      AppLang.en: 'Remove this device?',
    },
    'account.remove_device_body': {
      AppLang.uz: 'Bu qurilmaga endi bildirishnomalar kelmaydi.',
      AppLang.ru: 'На это устройство больше не будут приходить уведомления.',
      AppLang.en: 'This device will no longer receive notifications.',
    },
    'chat.today': {
      AppLang.uz: 'Bugun',
      AppLang.ru: 'Сегодня',
      AppLang.en: 'Today',
    },
    'chat.yesterday': {
      AppLang.uz: 'Kecha',
      AppLang.ru: 'Вчера',
      AppLang.en: 'Yesterday',
    },
    'chat.send_failed': {
      AppLang.uz:
          'Xabar yuborilmadi. Internetni tekshirib, qayta urinib ko‘ring.',
      AppLang.ru: 'Сообщение не отправлено. Проверьте интернет и повторите.',
      AppLang.en: 'Message not sent. Check your connection and try again.',
    },
    'add_listing.title_starts_with_letter': {
      AppLang.uz:
          'Sarlavha harf yoki raqam bilan boshlanishi kerak (emoji va belgilarsiz)',
      AppLang.ru:
          'Заголовок должен начинаться с буквы или цифры (без эмодзи и символов)',
      AppLang.en:
          'Title must start with a letter or digit (no emoji or symbols)',
    },
    'add_listing.max_photos': {
      AppLang.uz: 'Ko‘pi bilan {n} ta rasm qo‘shish mumkin',
      AppLang.ru: 'Можно добавить не более {n} фото',
      AppLang.en: 'You can add up to {n} photos',
    },
    'add_listing.camera_failed': {
      AppLang.uz: 'Kamerani ochib bo‘lmadi. Ilovaga kamera ruxsatini bering.',
      AppLang.ru: 'Не удалось открыть камеру. Разрешите доступ к камере.',
      AppLang.en: 'Could not open the camera. Please allow camera access.',
    },
    'add_listing.floor_gt_total': {
      AppLang.uz: 'Qavat jami qavatlar sonidan katta bo‘lishi mumkin emas',
      AppLang.ru: 'Этаж не может быть больше этажности дома',
      AppLang.en: 'Floor cannot exceed the total number of floors',
    },
    'add_listing.uploading_photos': {
      AppLang.uz: 'Rasmlar yuklanmoqda {done}/{total}',
      AppLang.ru: 'Загрузка фото {done}/{total}',
      AppLang.en: 'Uploading photos {done}/{total}',
    },
    'add_listing.photos_failed': {
      AppLang.uz:
          '{n} ta rasm yuklanmadi. Ularni keyinroq e’longa qo‘shishingiz mumkin.',
      AppLang.ru:
          '{n} фото не загрузились. Их можно добавить к объявлению позже.',
      AppLang.en:
          '{n} photos failed to upload. You can add them to the listing later.',
    },
    'add_listing.publish': {
      AppLang.uz: 'E’lonni joylash',
      AppLang.ru: 'Опубликовать',
      AppLang.en: 'Publish listing',
    },
    'add_listing.area_out_of_range': {
      AppLang.uz: 'Maydon 5 dan 100 000 m² gacha bo‘lishi kerak',
      AppLang.ru: 'Площадь должна быть от 5 до 100 000 м²',
      AppLang.en: 'Area must be between 5 and 100,000 m²',
    },
    'add_listing.rooms_out_of_range': {
      AppLang.uz: 'Xonalar soni 0 dan 50 gacha bo‘lishi kerak',
      AppLang.ru: 'Количество комнат — от 0 до 50',
      AppLang.en: 'Rooms must be between 0 and 50',
    },
    'master.rating_label_5': {
      AppLang.uz: 'A’lo darajada!',
      AppLang.ru: 'Отлично!',
      AppLang.en: 'Excellent!',
    },
    'master.rating_label_4': {
      AppLang.uz: 'Yaxshi',
      AppLang.ru: 'Хорошо',
      AppLang.en: 'Good',
    },
    'master.rating_label_3': {
      AppLang.uz: 'O‘rtacha',
      AppLang.ru: 'Средне',
      AppLang.en: 'Average',
    },
    'master.rating_label_2': {
      AppLang.uz: 'Qoniqarsiz',
      AppLang.ru: 'Неудовлетворительно',
      AppLang.en: 'Poor',
    },
    'master.rating_tap': {
      AppLang.uz: 'Baholash uchun yulduzchani bosing',
      AppLang.ru: 'Нажмите на звезду, чтобы оценить',
      AppLang.en: 'Tap a star to rate',
    },
    'master.rating_label_1': {
      AppLang.uz: 'Yomon',
      AppLang.ru: 'Плохо',
      AppLang.en: 'Bad',
    },
    'cat.desc_estates': {
      AppLang.uz: 'Sotuv va ijara e’lonlari',
      AppLang.ru: 'Продажа и аренда жилья',
      AppLang.en: 'Homes for sale and rent',
    },
    'cat.desc_newbuilds': {
      AppLang.uz: 'Quruvchilardan yangi uylar',
      AppLang.ru: 'Новостройки от застройщиков',
      AppLang.en: 'New homes from developers',
    },
    'cat.desc_masters': {
      AppLang.uz: 'Ta’mir va qurilish ustalari',
      AppLang.ru: 'Мастера ремонта и стройки',
      AppLang.en: 'Repair and building pros',
    },
    'cat.desc_jobs': {
      AppLang.uz: 'Ustalar uchun buyurtmalar',
      AppLang.ru: 'Заказы для мастеров',
      AppLang.en: 'Jobs for pros',
    },
    'cat.desc_companies': {
      AppLang.uz: 'Qurilish kompaniyalari',
      AppLang.ru: 'Строительные компании',
      AppLang.en: 'Construction companies',
    },
    'cat.desc_news': {
      AppLang.uz: 'Yangiliklar va foydali maqolalar',
      AppLang.ru: 'Новости и полезные статьи',
      AppLang.en: 'News and useful articles',
    },
    'cat.desc_wallet': {
      AppLang.uz: 'Balans, to‘ldirish va reklama',
      AppLang.ru: 'Баланс, пополнение и реклама',
      AppLang.en: 'Balance, top-up and ads',
    },
    'cat.desc_map': {
      AppLang.uz: 'Viloyat va tumanlar bo‘yicha',
      AppLang.ru: 'По регионам и районам',
      AppLang.en: 'Browse by region',
    },
    'estate.fact_rooms': {
      AppLang.uz: 'xona',
      AppLang.ru: 'комн.',
      AppLang.en: 'rooms',
    },
    'estate.fact_area': {
      AppLang.uz: 'maydon',
      AppLang.ru: 'площадь',
      AppLang.en: 'area',
    },
    'estate.fact_floor': {
      AppLang.uz: 'qavat',
      AppLang.ru: 'этаж',
      AppLang.en: 'floor',
    },
    'estate.fact_plot': {
      AppLang.uz: 'sotix',
      AppLang.ru: 'соток',
      AppLang.en: 'ares',
    },
    'master.price': {
      AppLang.uz: 'Xizmat narxi',
      AppLang.ru: 'Стоимость услуг',
      AppLang.en: 'Service price',
    },
    'estate.my_empty': {
      AppLang.uz:
          'Hali e’lon joylamagansiz. Birinchi e’loningizni hoziroq joylang!',
      AppLang.ru: 'У вас пока нет объявлений. Разместите первое прямо сейчас!',
      AppLang.en: 'You have no listings yet. Post your first one now!',
    },
    'chat.no_messages': {
      AppLang.uz: 'Hali xabar yo‘q',
      AppLang.ru: 'Сообщений пока нет',
      AppLang.en: 'No messages yet',
    },
    'account.device_sessions': {
      AppLang.uz: '{n} marta ulangan, oxirgisi:',
      AppLang.ru: 'Подключений: {n}, последнее:',
      AppLang.en: 'Connected {n} times, last:',
    },
    'chat.empty_hint': {
      AppLang.uz:
          'Hali suhbat yo‘q. Ustaga yoki e’lon egasiga yozing — suhbat shu yerda paydo bo‘ladi.',
      AppLang.ru:
          'Пока нет чатов. Напишите мастеру или владельцу объявления — чат появится здесь.',
      AppLang.en:
          'No chats yet. Message a pro or a listing owner — the chat will appear here.',
    },
    'chat.find_masters': {
      AppLang.uz: 'Ustalarni ko‘rish',
      AppLang.ru: 'Смотреть мастеров',
      AppLang.en: 'Browse pros',
    },
    'estate.per_month': {AppLang.uz: 'oy', AppLang.ru: 'мес', AppLang.en: 'mo'},
    'estate.per_day': {
      AppLang.uz: 'kun',
      AppLang.ru: 'сутки',
      AppLang.en: 'day',
    },
    'account.this_device': {
      AppLang.uz: 'Shu qurilma',
      AppLang.ru: 'Это устройство',
      AppLang.en: 'This device',
    },
    'profile.currency_rate_note': {
      AppLang.uz:
          'Narxlar dollarda saqlanadi. So‘mga o‘girishda taxminiy kurs ishlatiladi: 1 \$ ≈ {rate} so‘m.',
      AppLang.ru:
          'Цены хранятся в долларах. Для перевода в сумы используется примерный курс: 1 \$ ≈ {rate} сум.',
      AppLang.en:
          'Prices are stored in USD. An approximate rate is used for UZS: 1 \$ ≈ {rate} UZS.',
    },
    'profile.rights': {
      AppLang.uz: 'Barcha huquqlar himoyalangan.',
      AppLang.ru: 'Все права защищены.',
      AppLang.en: 'All rights reserved.',
    },
    'search.popular_list': {
      AppLang.uz:
          'Toshkent|Kvartira|Ijara|Hovli uy|Santexnik|Elektrik|Malyar|Kafelchi|Yangi bino|Ofis',
      AppLang.ru:
          'Ташкент|Квартира|Аренда|Дом|Сантехник|Электрик|Маляр|Плиточник|Новостройка|Офис',
      AppLang.en:
          'Tashkent|Apartment|Rent|House|Plumber|Electrician|Painter|Tiler|New building|Office',
    },
    'master.no_reviews_owner': {
      AppLang.uz:
          'Hali sharhlar yo‘q. Mijozlar ishingizdan keyin baho qoldiradi.',
      AppLang.ru:
          'Пока нет отзывов. Клиенты оставят оценку после вашей работы.',
      AppLang.en: 'No reviews yet. Clients will rate you after your work.',
    },
    'support.topics': {
      AppLang.uz:
          'E’lon joylash|Hisobga kirish|Hamyon va tangalar|Usta profili|Shikoyat|Taklif',
      AppLang.ru:
          'Размещение объявления|Вход в аккаунт|Кошелёк и монеты|Профиль мастера|Жалоба|Предложение',
      AppLang.en:
          'Posting a listing|Signing in|Wallet & coins|Pro profile|Complaint|Suggestion',
    },
    'room.total_price': {
      AppLang.uz: 'Umumiy narx',
      AppLang.ru: 'Общая стоимость',
      AppLang.en: 'Total price',
    },
    'room.builder_info': {
      AppLang.uz: 'Quruvchi ma’lumoti',
      AppLang.ru: 'Информация о застройщике',
      AppLang.en: 'Developer info',
    },
    'room.completion': {
      AppLang.uz: 'Topshirilish',
      AppLang.ru: 'Сдача',
      AppLang.en: 'Completion',
    },
    'room.builder_note': {
      AppLang.uz:
          'Bo‘lib to‘lash, ipoteka va chegirmalar shartlarini sotuv bo‘limidan aniqlashtiring.',
      AppLang.ru:
          'Условия рассрочки, ипотеки и скидок уточняйте в отделе продаж.',
      AppLang.en:
          'Check installment, mortgage and discount terms with the sales office.',
    },
    'room.floor_n': {
      AppLang.uz: '{n}-qavat',
      AppLang.ru: '{n} этаж',
      AppLang.en: 'Floor {n}',
    },
    'room.block_n': {
      AppLang.uz: '{n}-blok',
      AppLang.ru: 'Блок {n}',
      AppLang.en: 'Block {n}',
    },
    'common.sum': {AppLang.uz: 'so‘m', AppLang.ru: 'сум', AppLang.en: 'UZS'},
    'filter.sort': {
      AppLang.uz: 'Saralash',
      AppLang.ru: 'Сортировка',
      AppLang.en: 'Sort',
    },
    'filter.sort_newest': {
      AppLang.uz: 'Yangilari',
      AppLang.ru: 'Новые',
      AppLang.en: 'Newest',
    },
    'filter.sort_cheapest': {
      AppLang.uz: 'Arzonlari',
      AppLang.ru: 'Дешевле',
      AppLang.en: 'Cheapest',
    },
    'filter.sort_expensive': {
      AppLang.uz: 'Qimmatlari',
      AppLang.ru: 'Дороже',
      AppLang.en: 'Most expensive',
    },
    'filter.sort_popular': {
      AppLang.uz: 'Ommabop',
      AppLang.ru: 'Популярные',
      AppLang.en: 'Popular',
    },
    'filter.any_region': {
      AppLang.uz: 'Barcha hududlar',
      AppLang.ru: 'Все регионы',
      AppLang.en: 'All regions',
    },
    'common.sms': {
      AppLang.uz: 'SMS yozish',
      AppLang.ru: 'Написать SMS',
      AppLang.en: 'Send SMS',
    },
    'jobs.empty': {
      AppLang.uz:
          'Hozircha ish e’lonlari yo‘q. Tez orada yangilari qo‘shiladi.',
      AppLang.ru: 'Пока нет вакансий. Скоро появятся новые.',
      AppLang.en: 'No job posts yet. New ones are coming soon.',
    },
    'jobs.empty_filtered': {
      AppLang.uz: 'Bu so‘rov bo‘yicha ish topilmadi',
      AppLang.ru: 'По этому запросу ничего не найдено',
      AppLang.en: 'No jobs match this search',
    },
    'jobs.browse_masters': {
      AppLang.uz: 'Ustalarni ko‘rish',
      AppLang.ru: 'Смотреть мастеров',
      AppLang.en: 'Browse masters',
    },
    'jobs.add': {
      AppLang.uz: 'Ish e’lonini joylash',
      AppLang.ru: 'Разместить заказ',
      AppLang.en: 'Post a job',
    },
    'jobs.add_short': {
      AppLang.uz: 'E’lon berish',
      AppLang.ru: 'Разместить',
      AppLang.en: 'Post',
    },
    'jobs.title_hint': {
      AppLang.uz: 'Masalan: Hammomga santexnik kerak',
      AppLang.ru: 'Например: нужен сантехник в ванную',
      AppLang.en: 'E.g. Plumber needed for bathroom',
    },
    'jobs.desc_hint': {
      AppLang.uz: 'Qanday ish, hajmi, muddati va boshqa talablar',
      AppLang.ru: 'Какая работа, объём, сроки и другие требования',
      AppLang.en: 'What needs doing, scope, deadline and other details',
    },
    'jobs.enter_description': {
      AppLang.uz: 'Ish tavsifini yozing',
      AppLang.ru: 'Опишите работу',
      AppLang.en: 'Describe the job',
    },
    'jobs.specialization': {
      AppLang.uz: 'Qaysi usta kerak',
      AppLang.ru: 'Какой мастер нужен',
      AppLang.en: 'Which specialist you need',
    },
    'jobs.budget_hint': {
      AppLang.uz: 'Bo‘sh qoldirsangiz — kelishiladi',
      AppLang.ru: 'Оставьте пустым — договорная',
      AppLang.en: 'Leave empty for negotiable',
    },
    'jobs.remote': {
      AppLang.uz: 'Masofaviy ish',
      AppLang.ru: 'Удалённая работа',
      AppLang.en: 'Remote job',
    },
    'jobs.remote_hint': {
      AppLang.uz: 'Joyga borish shart emas (masalan, loyiha chizish)',
      AppLang.ru: 'Выезд не нужен (например, проектирование)',
      AppLang.en: 'No site visit needed (e.g. design work)',
    },
    'jobs.address_hint': {
      AppLang.uz: 'Ko‘cha, uy, mo‘ljal',
      AppLang.ru: 'Улица, дом, ориентир',
      AppLang.en: 'Street, building, landmark',
    },
    'jobs.photos_hint': {
      AppLang.uz: 'Ish joyi yoki muammo rasmi — kamida 1 ta, ko‘pi bilan 8 ta',
      AppLang.ru: 'Фото объекта или проблемы — от 1 до 8',
      AppLang.en: 'Photo of the site or issue — 1 to 8 photos',
    },
    'jobs.posted_success': {
      AppLang.uz: 'Ish e’loningiz joylandi. Ustalar siz bilan bog‘lanadi.',
      AppLang.ru: 'Ваш заказ опубликован. Мастера свяжутся с вами.',
      AppLang.en: 'Your job is posted. Specialists will contact you.',
    },
    'jobs.add_photo_failed': {
      AppLang.uz: 'Rasm yuklanmadi',
      AppLang.ru: 'Не удалось загрузить фото',
      AppLang.en: 'Photo upload failed',
    },
    'jobs.delete_photo_q': {
      AppLang.uz: 'Rasmni o‘chirasizmi?',
      AppLang.ru: 'Удалить фото?',
      AppLang.en: 'Delete this photo?',
    },
    'jobs.photos': {
      AppLang.uz: 'Rasmlar',
      AppLang.ru: 'Фото',
      AppLang.en: 'Photos',
    },
    'news.empty': {
      AppLang.uz:
          'Hozircha maqolalar yo‘q. Tez orada foydali maslahatlar chiqadi.',
      AppLang.ru: 'Пока нет статей. Скоро появятся полезные советы.',
      AppLang.en: 'No articles yet. Helpful tips are coming soon.',
    },
    'news.empty_category': {
      AppLang.uz: 'Bu bo‘limda hozircha maqola yo‘q',
      AppLang.ru: 'В этом разделе пока нет статей',
      AppLang.en: 'No articles in this category yet',
    },
    'common.retry': {
      AppLang.uz: 'Qayta urinish',
      AppLang.ru: 'Повторить',
      AppLang.en: 'Retry',
    },
    'common.loading': {
      AppLang.uz: 'Yuklanmoqda…',
      AppLang.ru: 'Загрузка…',
      AppLang.en: 'Loading…',
    },
    'common.empty': {
      AppLang.uz: 'Ma’lumot yo‘q',
      AppLang.ru: 'Нет данных',
      AppLang.en: 'No data',
    },
    'common.all': {AppLang.uz: 'Hammasi', AppLang.ru: 'Все', AppLang.en: 'All'},
    'common.search': {
      AppLang.uz: 'Qidirish',
      AppLang.ru: 'Поиск',
      AppLang.en: 'Search',
    },
    'common.filter': {
      AppLang.uz: 'Filtr',
      AppLang.ru: 'Фильтр',
      AppLang.en: 'Filter',
    },
    'common.apply': {
      AppLang.uz: 'Qo‘llash',
      AppLang.ru: 'Применить',
      AppLang.en: 'Apply',
    },
    'common.reset': {
      AppLang.uz: 'Tozalash',
      AppLang.ru: 'Сбросить',
      AppLang.en: 'Reset',
    },
    'common.cancel': {
      AppLang.uz: 'Bekor qilish',
      AppLang.ru: 'Отмена',
      AppLang.en: 'Cancel',
    },
    'common.save': {
      AppLang.uz: 'Saqlash',
      AppLang.ru: 'Сохранить',
      AppLang.en: 'Save',
    },
    'common.call': {
      AppLang.uz: 'Qo‘ng‘iroq',
      AppLang.ru: 'Позвонить',
      AppLang.en: 'Call',
    },
    'common.share': {
      AppLang.uz: 'Ulashish',
      AppLang.ru: 'Поделиться',
      AppLang.en: 'Share',
    },
    'common.from': {AppLang.uz: 'dan', AppLang.ru: 'от', AppLang.en: 'from'},
    'common.currency': {
      AppLang.uz: 'so‘m',
      AppLang.ru: 'сум',
      AppLang.en: 'UZS',
    },
    'common.error': {
      AppLang.uz: 'Xatolik yuz berdi',
      AppLang.ru: 'Произошла ошибка',
      AppLang.en: 'Something went wrong',
    },
    'common.forbidden': {
      AppLang.uz: 'Bu bo‘limga ruxsat yo‘q',
      AppLang.ru: 'Нет доступа к этому разделу',
      AppLang.en: 'You do not have access to this section',
    },
    'job.safety_note': {
      AppLang.uz:
          'Ish beruvchi bilan xavfsiz kelishuv: Bajariladigan ish hajmi, muddat va to‘lov tartibini oldindan aniq kelishib oling.',
      AppLang.ru:
          'Безопасная договорённость с работодателем: заранее согласуйте объём работ, сроки и порядок оплаты.',
      AppLang.en:
          'Agree on a safe deal with the employer: confirm the scope of work, deadline and payment terms in advance.',
    },
    'wallet.no_data': {
      AppLang.uz: 'Hamyon ma’lumotlari topilmadi',
      AppLang.ru: 'Данные кошелька не найдены',
      AppLang.en: 'Wallet data not found',
    },
    'master.edit_profile': {
      AppLang.uz: 'Usta profilini tahrirlash',
      AppLang.ru: 'Редактировать профиль мастера',
      AppLang.en: 'Edit pro profile',
    },
    'master.work_type': {
      AppLang.uz: 'Ish turi',
      AppLang.ru: 'Формат работы',
      AppLang.en: 'Work type',
    },
    'master.bio_hint': {
      AppLang.uz: 'Qanday ishlarni bajarasiz, tajribangiz, ish hududingiz…',
      AppLang.ru: 'Какие работы выполняете, опыт, район работы…',
      AppLang.en: 'What you do, your experience, service area…',
    },
    'master.single': {
      AppLang.uz: 'Yakka usta',
      AppLang.ru: 'Индивидуальный мастер',
      AppLang.en: 'Solo master',
    },
    'master.rate_btn': {
      AppLang.uz: 'Baho berish',
      AppLang.ru: 'Оценить',
      AppLang.en: 'Rate',
    },
    'master.no_reviews': {
      AppLang.uz: 'Hali sharhlar yo‘q. Birinchi bo‘lib baho bering!',
      AppLang.ru: 'Отзывов пока нет. Оцените первым!',
      AppLang.en: 'No reviews yet. Be the first to rate!',
    },
    'master.socials': {
      AppLang.uz: 'Ijtimoiy tarmoqlar',
      AppLang.ru: 'Социальные сети',
      AppLang.en: 'Social networks',
    },
    'master.rate_hint_title': {
      AppLang.uz: 'Xizmat sifatini baholang',
      AppLang.ru: 'Оцените качество услуги',
      AppLang.en: 'Rate the quality of service',
    },
    'master.rate_hint_sub': {
      AppLang.uz:
          'Sizning fikringiz boshqa mijozlarga to‘g‘ri tanlov qilishda yordam beradi',
      AppLang.ru:
          'Ваше мнение поможет другим клиентам сделать правильный выбор',
      AppLang.en: 'Your opinion helps other clients make the right choice',
    },
    'master.rate_submit': {
      AppLang.uz: 'Bahoni yuborish',
      AppLang.ru: 'Отправить оценку',
      AppLang.en: 'Submit rating',
    },
    're.new_building': {
      AppLang.uz: 'Yangi bino',
      AppLang.ru: 'Новостройка',
      AppLang.en: 'New building',
    },
    're.secondary': {
      AppLang.uz: 'Ikkilamchi bino',
      AppLang.ru: 'Вторичное жильё',
      AppLang.en: 'Secondary building',
    },
    're.seller': {
      AppLang.uz: 'Kim joylashtirdi',
      AppLang.ru: 'Кто разместил',
      AppLang.en: 'Posted by',
    },
    're.apartment_type': {
      AppLang.uz: 'Kvartira turi',
      AppLang.ru: 'Тип квартиры',
      AppLang.en: 'Apartment type',
    },
    're.property_type': {
      AppLang.uz: 'Mulk turi',
      AppLang.ru: 'Тип недвижимости',
      AppLang.en: 'Property type',
    },
    're.rooms': {
      AppLang.uz: 'Xonalar soni',
      AppLang.ru: 'Количество комнат',
      AppLang.en: 'Rooms',
    },
    're.floors': {
      AppLang.uz: 'Uyning qavatlari soni',
      AppLang.ru: 'Количество этажей',
      AppLang.en: 'Floors',
    },
    're.land_area': {
      AppLang.uz: 'Yer maydoni, sotix',
      AppLang.ru: 'Площадь участка, сотих',
      AppLang.en: 'Land area, sotix',
    },
    're.deal_type': {
      AppLang.uz: 'Bitim turi',
      AppLang.ru: 'Тип сделки',
      AppLang.en: 'Deal type',
    },
    'currency.uzs': {
      AppLang.uz: 'So‘m (UZS)',
      AppLang.ru: 'Сум (UZS)',
      AppLang.en: 'Som (UZS)',
    },
    'currency.usd': {
      AppLang.uz: 'Dollar (USD)',
      AppLang.ru: 'Доллар (USD)',
      AppLang.en: 'US Dollar (USD)',
    },
    'cat.apartment': {
      AppLang.uz: 'Kvartira',
      AppLang.ru: 'Квартира',
      AppLang.en: 'Apartment',
    },
    'cat.house': {
      AppLang.uz: 'Hovli-uy',
      AppLang.ru: 'Частный дом',
      AppLang.en: 'Cottage',
    },
    'cat.rent': {AppLang.uz: 'Ijara', AppLang.ru: 'Аренда', AppLang.en: 'Rent'},
    'cat.new_building': {
      AppLang.uz: 'Yangi bino',
      AppLang.ru: 'Новостройка',
      AppLang.en: 'New building',
    },
    'cat.dacha': {AppLang.uz: 'Dacha', AppLang.ru: 'Дача', AppLang.en: 'Dacha'},
    'cat.daily': {
      AppLang.uz: 'Sutkalik',
      AppLang.ru: 'Посуточно',
      AppLang.en: 'Daily rent',
    },
    'cat.land': {
      // Bosh sahifa ikonkasi ostida "Yer uchastkasi" kesilib qolardi.
      AppLang.uz: 'Uchastka',
      AppLang.ru: 'Участок',
      AppLang.en: 'Land',
    },
    'cat.office': {
      AppLang.uz: 'Ofis',
      AppLang.ru: 'Офис',
      AppLang.en: 'Office',
    },
    'cat.retail': {
      AppLang.uz: 'Savdo maydoni',
      AppLang.ru: 'Торговое помещение',
      AppLang.en: 'Retail space',
    },
    'cat.garage': {
      AppLang.uz: 'Garaj / ombor',
      AppLang.ru: 'Гараж / склад',
      AppLang.en: 'Garage / warehouse',
    },
    'home.for_you_title': {
      AppLang.uz: 'Siz uchun tavsiyalar',
      AppLang.ru: 'Рекомендации для вас',
      AppLang.en: 'Recommended for you',
    },
    'common.ok': {AppLang.uz: 'OK', AppLang.ru: 'OK', AppLang.en: 'OK'},
    'support.intro': {
      AppLang.uz:
          'ProHome qo‘llab-quvvatlash xizmati. Savol yoki muammoingizni yozing — administratorlar javobi shu yerda chiqadi.',
      AppLang.ru:
          'Служба поддержки ProHome. Опишите вопрос или проблему — ответ администратора появится здесь.',
      AppLang.en:
          'ProHome support. Describe your question or issue — the reply from administrators will appear here.',
    },
    'support.title': {
      AppLang.uz: 'Yordam',
      AppLang.ru: 'Поддержка',
      AppLang.en: 'Support',
    },
    'support.empty': {
      AppLang.uz: 'Savolingizni yozing, administratorlar javob berishadi.',
      AppLang.ru: 'Напишите ваш вопрос, администраторы ответят.',
      AppLang.en: 'Write your question, administrators will reply.',
    },
    'support.hint': {
      AppLang.uz: 'Xabar yozing…',
      AppLang.ru: 'Напишите сообщение...',
      AppLang.en: 'Write a message...',
    },
    'support.pick_source': {
      AppLang.uz: 'Rasm manbasini tanlang',
      AppLang.ru: 'Выберите источник фото',
      AppLang.en: 'Choose photo source',
    },
    'master.rate_title': {
      AppLang.uz: 'Ustaga baho berish',
      AppLang.ru: 'Оценить мастера',
      AppLang.en: 'Rate the master',
    },
    'master.rate_thanks': {
      AppLang.uz: 'Bahoingiz qabul qilindi. Rahmat!',
      AppLang.ru: 'Ваша оценка принята! Спасибо.',
      AppLang.en: 'Your rating was accepted! Thank you.',
    },
    'common.back': {
      AppLang.uz: 'Orqaga',
      AppLang.ru: 'Назад',
      AppLang.en: 'Back',
    },
    'common.close': {
      AppLang.uz: 'Yopish',
      AppLang.ru: 'Закрыть',
      AppLang.en: 'Close',
    },
    'common.clear_search': {
      AppLang.uz: 'Qidiruvni tozalash',
      AppLang.ru: 'Очистить поиск',
      AppLang.en: 'Clear search',
    },
    'common.success': {
      AppLang.uz: 'Muvaffaqiyatli',
      AppLang.ru: 'Успешно',
      AppLang.en: 'Success',
    },
    'common.not_found': {
      AppLang.uz: 'Ma’lumot topilmadi',
      AppLang.ru: 'Не найдено',
      AppLang.en: 'Not found',
    },
    'common.view_all': {
      AppLang.uz: 'Barchasi',
      AppLang.ru: 'Смотреть все',
      AppLang.en: 'View all',
    },
    'common.results': {
      AppLang.uz: 'ta natija',
      AppLang.ru: 'результатов',
      AppLang.en: 'results',
    },
    'common.view_list': {
      AppLang.uz: 'Ro‘yxat ko‘rinishi',
      AppLang.ru: 'Список',
      AppLang.en: 'List view',
    },
    'common.view_grid': {
      AppLang.uz: 'Katak ko‘rinishi',
      AppLang.ru: 'Сетка',
      AppLang.en: 'Grid view',
    },
    'common.understood': {
      AppLang.uz: 'Tushunarli',
      AppLang.ru: 'Понятно',
      AppLang.en: 'Understood',
    },

    'update.title': {
      AppLang.uz: 'Ilovani yangilang',
      AppLang.ru: 'Обновите приложение',
      AppLang.en: 'Update required',
    },
    'update.required_body': {
      AppLang.uz:
          'ProHome’ning yangi versiyasi chiqdi. Ilovadan to‘liq foydalanishni davom ettirish uchun uni yangilang.',
      AppLang.ru:
          'Вышла новая версия ProHome. Обновите приложение, чтобы продолжить.',
      AppLang.en:
          'A new version of ProHome is available. Please update to continue.',
    },
    'update.optional_title': {
      AppLang.uz: 'Yangi versiya',
      AppLang.ru: 'Новая версия',
      AppLang.en: 'New version',
    },
    'update.optional_body': {
      AppLang.uz: 'Yangi versiya mavjud — yangilab oling.',
      AppLang.ru: 'Доступна новая версия приложения.',
      AppLang.en: 'A new version is available.',
    },
    'update.action': {
      AppLang.uz: 'Yangilash',
      AppLang.ru: 'Обновить',
      AppLang.en: 'Update',
    },
    'update.later': {
      AppLang.uz: 'Keyinroq',
      AppLang.ru: 'Позже',
      AppLang.en: 'Later',
    },
    'update.flexible_ready_body': {
      AppLang.uz: 'Yangi versiya yuklab olindi — o‘rnatish uchun tayyor.',
      AppLang.ru: 'Новая версия загружена — готова к установке.',
      AppLang.en: 'A new version has been downloaded — ready to install.',
    },
    'update.install': {
      AppLang.uz: 'O‘rnatish',
      AppLang.ru: 'Установить',
      AppLang.en: 'Install',
    },

    'wallet.title': {
      AppLang.uz: 'Hamyon',
      AppLang.ru: 'Кошелёк',
      AppLang.en: 'Wallet',
    },
    'wallet.coin_name': {
      AppLang.uz: 'tanga',
      AppLang.ru: 'монет',
      AppLang.en: 'coins',
    },
    'wallet.balance': {
      AppLang.uz: 'Balansingiz',
      AppLang.ru: 'Ваш баланс',
      AppLang.en: 'Your balance',
    },
    'wallet.streak': {
      AppLang.uz: 'kun ketma-ket',
      AppLang.ru: 'дн. подряд',
      AppLang.en: 'days in a row',
    },
    'wallet.record': {
      AppLang.uz: 'Rekord',
      AppLang.ru: 'Рекорд',
      AppLang.en: 'Best',
    },
    'wallet.topup': {
      AppLang.uz: 'To‘ldirish',
      AppLang.ru: 'Пополнить',
      AppLang.en: 'Top up',
    },
    'wallet.enter_amount': {
      AppLang.uz: 'Mablag‘ miqdorini kiriting',
      AppLang.ru: 'Введите сумму',
      AppLang.en: 'Enter the amount',
    },
    'wallet.history': {
      AppLang.uz: 'Tarix',
      AppLang.ru: 'История',
      AppLang.en: 'History',
    },
    'wallet.recent': {
      AppLang.uz: 'So‘nggi amallar',
      AppLang.ru: 'Последние операции',
      AppLang.en: 'Recent activity',
    },
    'wallet.no_tx': {
      AppLang.uz: 'Hali amallar yo‘q',
      AppLang.ru: 'Операций пока нет',
      AppLang.en: 'No activity yet',
    },
    'wallet.earn_title': {
      AppLang.uz: 'Qanday ko‘paytirish mumkin',
      AppLang.ru: 'Как заработать',
      AppLang.en: 'How to earn',
    },
    'wallet.earn_signup': {
      AppLang.uz: 'Ro‘yxatdan o‘tish bonusi',
      AppLang.ru: 'Бонус за регистрацию',
      AppLang.en: 'Sign-up bonus',
    },
    'wallet.earn_signup_d': {
      AppLang.uz: 'Ro‘yxatdan o‘tganingizda bir marta avtomatik beriladi',
      AppLang.ru: 'Начисляется один раз при регистрации',
      AppLang.en: 'Credited once when you sign up',
    },
    'wallet.earn_daily': {
      AppLang.uz: 'Har kuni kirish',
      AppLang.ru: 'Ежедневный вход',
      AppLang.en: 'Daily visit',
    },
    'wallet.earn_daily_d': {
      AppLang.uz:
          'Har kuni ilovaga kiring va bonus oling — ketma-ket kunlar soni oshgan sari bonus ham o‘sadi',
      AppLang.ru: 'Заходите каждый день — бонус и серия растут',
      AppLang.en: 'Open the app every day — bonus and streak grow',
    },
    'wallet.earn_invite': {
      AppLang.uz: 'Do‘stni taklif qilish',
      AppLang.ru: 'Пригласить друга',
      AppLang.en: 'Invite a friend',
    },
    'wallet.earn_invite_d': {
      AppLang.uz:
          'Do‘stingiz kodingiz bilan ro‘yxatdan o‘tsa, sizga bonus beriladi',
      AppLang.ru:
          'Если друг зарегистрируется по вашему коду — вы получите бонус',
      AppLang.en: 'When a friend signs up with your code, you get a bonus',
    },
    'wallet.earn_topup': {
      AppLang.uz: 'Sotib olish',
      AppLang.ru: 'Купить',
      AppLang.en: 'Buy',
    },
    'wallet.earn_topup_d': {
      AppLang.uz:
          'Hamyonni to‘ldirish — so‘rov yuborasiz, tekshirilgach tasdiqlanadi',
      AppLang.ru: 'Покупка за деньги — отправьте заявку, админ подтвердит',
      AppLang.en: 'Buy with money — send a request, credited after review',
    },
    'wallet.spend_title': {
      AppLang.uz: 'Nimaga ishlatish mumkin',
      AppLang.ru: 'На что потратить',
      AppLang.en: 'What it’s for',
    },
    'wallet.spend_boost': {
      AppLang.uz: 'E’loningizni eng tepaga chiqarish',
      AppLang.ru: 'Поднять объявление в топ',
      AppLang.en: 'Boost your listing to the top',
    },
    'wallet.spend_boost_d': {
      AppLang.uz:
          'Uy-joy, ish e’loni yoki usta profilingiz tanlangan kunlar davomida eng boshida «TOP» belgisi bilan ko‘rinadi',
      AppLang.ru:
          'Ваше объявление, вакансия или профиль мастера показывается первым в списках с меткой «TOP»',
      AppLang.en:
          'Your listing, job or master profile shows first in lists with a "TOP" badge',
    },
    'wallet.per_day': {
      AppLang.uz: '1 kun',
      AppLang.ru: '1 день',
      AppLang.en: '1 day',
    },
    'wallet.my_listings': {
      AppLang.uz: 'E’lonlarimni ochish',
      AppLang.ru: 'Мои объявления',
      AppLang.en: 'My listings',
    },
    'wallet.invite_title': {
      AppLang.uz: 'Taklif kodingiz',
      AppLang.ru: 'Ваш код приглашения',
      AppLang.en: 'Your invite code',
    },
    'wallet.copy': {
      AppLang.uz: 'Nusxalash',
      AppLang.ru: 'Копировать',
      AppLang.en: 'Copy',
    },
    'wallet.copied': {
      AppLang.uz: 'Nusxalandi',
      AppLang.ru: 'Скопировано',
      AppLang.en: 'Copied',
    },
    'wallet.invite': {
      AppLang.uz: 'Taklif qilish',
      AppLang.ru: 'Пригласить',
      AppLang.en: 'Invite',
    },
    'wallet.invite_text': {
      AppLang.uz:
          'ProHome ilovasida ro‘yxatdan o‘ting va mening taklif kodimni kiriting:',
      AppLang.ru: 'Зарегистрируйтесь в ProHome и введите мой код:',
      AppLang.en: 'Sign up on ProHome and enter my invite code:',
    },
    'wallet.login_needed': {
      AppLang.uz: 'Hamyondan foydalanish uchun tizimga kiring',
      AppLang.ru: 'Войдите, чтобы пользоваться кошельком',
      AppLang.en: 'Log in to use your wallet',
    },
    'wallet.topup_title': {
      AppLang.uz: 'Hamyonni to‘ldirish',
      AppLang.ru: 'Пополнение кошелька',
      AppLang.en: 'Top up wallet',
    },
    'wallet.topup_hint': {
      AppLang.uz:
          'So‘rov yuboring — administrator to‘lovni tekshiradi va tasdiqlangach tangalar balansingizga tushadi. Narx yoki to‘lov usuli bo‘yicha savol bo‘lsa, Profil → Yordam bo‘limiga yozing.',
      AppLang.ru:
          'Отправьте заявку — администратор проверит оплату, и монеты поступят на баланс. Вопросы о цене и способе оплаты — в Профиль → Помощь.',
      AppLang.en:
          'Send a request — an admin reviews the payment and coins are credited once approved. Questions about price or payment — Profile → Help.',
    },
    'wallet.amount': {
      AppLang.uz: 'Miqdor',
      AppLang.ru: 'Количество',
      AppLang.en: 'Amount',
    },
    'wallet.note': {
      AppLang.uz: 'Izoh (ixtiyoriy)',
      AppLang.ru: 'Комментарий (необязательно)',
      AppLang.en: 'Note (optional)',
    },
    'wallet.send': {
      AppLang.uz: 'So‘rov yuborish',
      AppLang.ru: 'Отправить заявку',
      AppLang.en: 'Send request',
    },
    'wallet.topup_sent': {
      AppLang.uz:
          'So‘rov yuborildi. Tekshiruvdan so‘ng balansingizga qo‘shiladi.',
      AppLang.ru: 'Заявка отправлена. Сумма поступит после подтверждения.',
      AppLang.en: 'Request sent. It will be credited after approval.',
    },
    'wallet.boost': {
      AppLang.uz: 'Tepaga chiqarish',
      AppLang.ru: 'Поднять в топ',
      AppLang.en: 'Boost',
    },
    'wallet.boost_title': {
      AppLang.uz: 'E’lonni tepaga chiqarish',
      AppLang.ru: 'Поднять в топ',
      AppLang.en: 'Boost to the top',
    },
    'wallet.boost_days': {
      AppLang.uz: 'Necha kunga?',
      AppLang.ru: 'На сколько дней?',
      AppLang.en: 'For how many days?',
    },
    'wallet.days': {AppLang.uz: 'kun', AppLang.ru: 'дн.', AppLang.en: 'days'},
    'wallet.cost': {
      AppLang.uz: 'Narxi',
      AppLang.ru: 'Стоимость',
      AppLang.en: 'Cost',
    },
    'wallet.active_until': {
      AppLang.uz: 'Hozir TOPda, tugash vaqti:',
      AppLang.ru: 'Сейчас в топе до:',
      AppLang.en: 'In TOP until:',
    },
    'wallet.extends': {
      AppLang.uz: 'Yangi kunlar mavjud muddatga qo‘shiladi',
      AppLang.ru: 'Новые дни добавятся к текущему сроку',
      AppLang.en: 'New days are added to the current period',
    },
    'wallet.not_enough': {
      AppLang.uz: 'Balans yetarli emas',
      AppLang.ru: 'Недостаточно средств',
      AppLang.en: 'Not enough balance',
    },
    'wallet.boost_done': {
      AppLang.uz: 'Tayyor! E’lon TOPga chiqarildi',
      AppLang.ru: 'Готово! Объявление поднято в топ',
      AppLang.en: 'Done! Boosted to the top',
    },
    'wallet.pay': {
      AppLang.uz: 'To‘lash',
      AppLang.ru: 'Оплатить',
      AppLang.en: 'Pay',
    },
    'wallet.tx_signup': {
      AppLang.uz: 'Ro‘yxatdan o‘tish bonusi',
      AppLang.ru: 'Бонус за регистрацию',
      AppLang.en: 'Sign-up bonus',
    },
    'wallet.tx_referral': {
      AppLang.uz: 'Taklif bonusi',
      AppLang.ru: 'Бонус за приглашение',
      AppLang.en: 'Referral bonus',
    },
    'wallet.tx_daily': {
      AppLang.uz: 'Kunlik bonus',
      AppLang.ru: 'Ежедневный бонус',
      AppLang.en: 'Daily bonus',
    },
    'wallet.tx_topup': {
      AppLang.uz: 'Hamyon to‘ldirildi',
      AppLang.ru: 'Пополнение',
      AppLang.en: 'Top-up',
    },
    'wallet.tx_boost': {
      AppLang.uz: 'TOPga chiqarish',
      AppLang.ru: 'Поднятие в топ',
      AppLang.en: 'Boost',
    },
    'wallet.tx_admin': {
      AppLang.uz: 'Admin tuzatishi',
      AppLang.ru: 'Корректировка',
      AppLang.en: 'Adjustment',
    },
    'wallet.tx_other': {
      AppLang.uz: 'Amal',
      AppLang.ru: 'Операция',
      AppLang.en: 'Transaction',
    },
    'profile.update_success': {
      AppLang.uz: 'Profil ma’lumotlaringiz muvaffaqiyatli yangilandi.',
      AppLang.ru: 'Данные профиля успешно обновлены.',
      AppLang.en: 'Your profile has been updated successfully.',
    },
    'profile.wallet': {
      AppLang.uz: 'Hamyon',
      AppLang.ru: 'Кошелёк',
      AppLang.en: 'Wallet',
    },

    'nav.home': {
      AppLang.uz: 'Asosiy',
      AppLang.ru: 'Главная',
      AppLang.en: 'Home',
    },
    'nav.catalog': {
      AppLang.uz: 'Katalog',
      AppLang.ru: 'Каталог',
      AppLang.en: 'Catalog',
    },
    'nav.market': {
      AppLang.uz: 'Bozor',
      AppLang.ru: 'Маркет',
      AppLang.en: 'Market',
    },
    'nav.favorites': {
      AppLang.uz: 'Saqlangan',
      AppLang.ru: 'Избранное',
      AppLang.en: 'Saved',
    },
    'nav.chats': {
      AppLang.uz: 'Suhbatlar',
      AppLang.ru: 'Чаты',
      AppLang.en: 'Chats',
    },
    'nav.profile': {
      AppLang.uz: 'Profil',
      AppLang.ru: 'Профиль',
      AppLang.en: 'Profile',
    },
    'cat.subtitle': {
      AppLang.uz: 'Bo‘limlar va xizmatlar',
      AppLang.ru: 'Разделы и услуги',
      AppLang.en: 'Categories & services',
    },
    'fav.subtitle': {
      AppLang.uz: 'Sevimlilar to‘plami',
      AppLang.ru: 'Избранные объявления',
      AppLang.en: 'Saved items',
    },
    'map.subtitle': {
      AppLang.uz: 'Viloyatlar xaritasi',
      AppLang.ru: 'Карта регионов',
      AppLang.en: 'Regions map',
    },
    'profile.subtitle': {
      AppLang.uz: 'Shaxsiy kabinet',
      AppLang.ru: 'Личный кабинет',
      AppLang.en: 'Personal account',
    },

    'home.search_hint': {
      AppLang.uz: 'Uy, usta yoki ish qidiring',
      AppLang.ru: 'Жильё, мастера или работа',
      AppLang.en: 'Homes, pros or jobs',
    },
    'home.greeting': {
      AppLang.uz: 'Salom, {name}',
      AppLang.ru: 'Здравствуйте, {name}',
      AppLang.en: 'Hello, {name}',
    },
    'home.sec_recommended': {
      AppLang.uz: 'Siz uchun tavsiyalar',
      AppLang.ru: 'Рекомендуем вам',
      AppLang.en: 'Recommended for you',
    },
    'home.sec_recent': {
      AppLang.uz: 'Oxirgi ko‘rilganlar',
      AppLang.ru: 'Недавно просмотренные',
      AppLang.en: 'Recently viewed',
    },
    'home.sec_nearby': {
      AppLang.uz: 'Yaqin atrofingizda',
      AppLang.ru: 'Рядом с вами',
      AppLang.en: 'Near you',
    },
    'home.sec_similar_estates': {
      AppLang.uz: 'O‘xshash e’lonlar',
      AppLang.ru: 'Похожие объявления',
      AppLang.en: 'Similar listings',
    },
    'home.sec_similar_masters': {
      AppLang.uz: 'O‘xshash ustalar',
      AppLang.ru: 'Похожие мастера',
      AppLang.en: 'Similar pros',
    },
    'home.sec_fresh_estates': {
      AppLang.uz: 'Yangi e’lonlar',
      AppLang.ru: 'Свежие объявления',
      AppLang.en: 'Fresh listings',
    },
    'home.sec_rent': {
      AppLang.uz: 'Ijaraga beriladi',
      AppLang.ru: 'Сдаётся в аренду',
      AppLang.en: 'For rent',
    },
    'home.sec_new_builds': {
      AppLang.uz: 'Yangi binolar',
      AppLang.ru: 'Новостройки',
      AppLang.en: 'New builds',
    },
    'home.sec_top_masters': {
      AppLang.uz: 'Top ustalar',
      AppLang.ru: 'Лучшие мастера',
      AppLang.en: 'Top pros',
    },
    'home.sec_jobs': {
      AppLang.uz: 'Ish e’lonlari',
      AppLang.ru: 'Вакансии',
      AppLang.en: 'Jobs',
    },
    'home.sec_news': {
      AppLang.uz: 'Yangiliklar',
      AppLang.ru: 'Новости',
      AppLang.en: 'News',
    },
    'home.sec_feed': {
      AppLang.uz: 'Barcha e’lonlar',
      AppLang.ru: 'Все объявления',
      AppLang.en: 'All listings',
    },
    'home.brand_tagline': {
      AppLang.uz: 'Uy-joy, ustalar va ish — hammasi bir joyda.',
      AppLang.ru: 'Жильё, мастера и работа — всё в одном месте.',
      AppLang.en: 'Homes, pros and jobs — all in one place.',
    },

    'intent.buy': {
      AppLang.uz: 'Uy olish',
      AppLang.ru: 'Купить',
      AppLang.en: 'Buy home',
    },
    'intent.sell': {
      AppLang.uz: 'Uy sotish',
      AppLang.ru: 'Продать',
      AppLang.en: 'Sell home',
    },
    'intent.find_master': {
      AppLang.uz: 'Usta topish',
      AppLang.ru: 'Найти мастера',
      AppLang.en: 'Find a pro',
    },
    'intent.become_master': {
      AppLang.uz: 'Usta bo‘lish',
      AppLang.ru: 'Стать мастером',
      AppLang.en: 'Become a pro',
    },

    'map.title': {AppLang.uz: 'Xarita', AppLang.ru: 'Карта', AppLang.en: 'Map'},
    'map.pick_region': {
      AppLang.uz: 'Viloyatni tanlang',
      AppLang.ru: 'Выберите регион',
      AppLang.en: 'Choose a region',
    },
    'map.pick_district': {
      AppLang.uz: 'Tuman yoki shaharni tanlang',
      AppLang.ru: 'Выберите район или город',
      AppLang.en: 'Choose a district or city',
    },
    'map.open_map': {
      AppLang.uz: 'Xaritada ochish',
      AppLang.ru: 'Открыть на карте',
      AppLang.en: 'Open on map',
    },
    'notif.read_all': {
      AppLang.uz: 'Hammasi o‘qildi',
      AppLang.ru: 'Прочитать все',
      AppLang.en: 'Read all',
    },
    'filter.area_range': {
      AppLang.uz: 'Maydon (m²)',
      AppLang.ru: 'Площадь (м²)',
      AppLang.en: 'Area (m²)',
    },
    'filter.map_area': {
      AppLang.uz: 'Xaritadagi hudud',
      AppLang.ru: 'Область на карте',
      AppLang.en: 'Map area',
    },
    'map.search_here': {
      AppLang.uz: 'Shu hududda qidirish',
      AppLang.ru: 'Искать в этом районе',
      AppLang.en: 'Search in this area',
    },
    'map.listings_here': {
      AppLang.uz: 'Shu yerdagi e’lonlar',
      AppLang.ru: 'Объявления здесь',
      AppLang.en: 'Listings here',
    },
    'map.pick_point_title': {
      AppLang.uz: 'Xaritadan joyni belgilang',
      AppLang.ru: 'Укажите место на карте',
      AppLang.en: 'Mark the location on the map',
    },
    'map.pick_point_select': {
      AppLang.uz: 'Tanlash',
      AppLang.ru: 'Выбрать',
      AppLang.en: 'Select',
    },
    'map.location_permission_denied': {
      AppLang.uz: 'Joylashuvga ruxsat berilmadi',
      AppLang.ru: 'Доступ к геолокации не предоставлен',
      AppLang.en: 'Location permission was not granted',
    },
    'map.location_service_disabled': {
      AppLang.uz: 'Joylashuv xizmati (GPS) o‘chirilgan',
      AppLang.ru: 'Служба геолокации (GPS) отключена',
      AppLang.en: 'Location service (GPS) is turned off',
    },
    'map.location_detect_failed': {
      AppLang.uz: 'Joylashuvni aniqlab bo‘lmadi',
      AppLang.ru: 'Не удалось определить местоположение',
      AppLang.en: 'Could not detect your location',
    },

    'cat.estates': {
      AppLang.uz: 'Ko‘chmas mulk',
      AppLang.ru: 'Недвижимость',
      AppLang.en: 'Real estate',
    },
    'cat.newbuilds': {
      AppLang.uz: 'Yangi binolar',
      AppLang.ru: 'Новостройки',
      AppLang.en: 'New builds',
    },
    'cat.masters': {
      AppLang.uz: 'Ustalar',
      AppLang.ru: 'Мастера',
      AppLang.en: 'Pros',
    },
    'cat.jobs': {
      AppLang.uz: 'Ishlar',
      AppLang.ru: 'Работа',
      AppLang.en: 'Jobs',
    },
    'cat.companies': {
      AppLang.uz: 'Quruvchilar',
      AppLang.ru: 'Застройщики',
      AppLang.en: 'Developers',
    },
    'cat.news': {AppLang.uz: 'Blog', AppLang.ru: 'Блог', AppLang.en: 'Blog'},

    'estate.rooms': {
      AppLang.uz: 'xona',
      AppLang.ru: 'комн.',
      AppLang.en: 'rooms',
    },
    'estate.floor': {
      AppLang.uz: 'qavat',
      AppLang.ru: 'этаж',
      AppLang.en: 'floor',
    },
    'estate.area': {
      AppLang.uz: 'maydon',
      AppLang.ru: 'площадь',
      AppLang.en: 'area',
    },
    'add_listing.cat_new_apt': {
      AppLang.uz: 'Yangi binoda kvartira',
      AppLang.ru: 'Квартира в новостройке',
      AppLang.en: 'Apartment in a new building',
    },
    'add_listing.cat_secondary_apt': {
      AppLang.uz: 'Ikkilamchi kvartira',
      AppLang.ru: 'Вторичная квартира',
      AppLang.en: 'Resale apartment',
    },
    'add_listing.cat_house': {
      AppLang.uz: 'Hovli-uy',
      AppLang.ru: 'Частный дом',
      AppLang.en: 'House',
    },
    'add_listing.cat_cottage': {
      AppLang.uz: 'Kottej',
      AppLang.ru: 'Коттедж',
      AppLang.en: 'Cottage',
    },
    'add_listing.cat_dacha': {
      AppLang.uz: 'Dacha',
      AppLang.ru: 'Дача',
      AppLang.en: 'Dacha',
    },
    'add_listing.cat_daily': {
      AppLang.uz: 'Sutkalik ijara',
      AppLang.ru: 'Посуточная аренда',
      AppLang.en: 'Daily rental',
    },
    'add_listing.cat_land': {
      AppLang.uz: 'Yer uchastkasi',
      AppLang.ru: 'Участок',
      AppLang.en: 'Land plot',
    },
    'add_listing.cat_office': {
      AppLang.uz: 'Ofis',
      AppLang.ru: 'Офис',
      AppLang.en: 'Office',
    },
    'add_listing.cat_building': {
      AppLang.uz: 'Bino',
      AppLang.ru: 'Здание',
      AppLang.en: 'Building',
    },
    'add_listing.cat_garage': {
      AppLang.uz: 'Garaj / ombor',
      AppLang.ru: 'Гараж / склад',
      AppLang.en: 'Garage / warehouse',
    },
    'add_listing.cat_retail': {
      AppLang.uz: 'Savdo maydoni',
      AppLang.ru: 'Торговая площадь',
      AppLang.en: 'Retail space',
    },
    'add_listing.select_region_first': {
      AppLang.uz: 'Avval hududni tanlang — xarita o‘sha joyda ochiladi',
      AppLang.ru: 'Сначала выберите регион — карта откроется там',
      AppLang.en: 'Choose the region first — the map will open there',
    },
    'add_listing.point_far': {
      AppLang.uz:
          'Belgilangan nuqta tanlangan hududdan uzoqda. Tekshirib ko‘ring.',
      AppLang.ru: 'Точка далеко от выбранного региона. Проверьте, пожалуйста.',
      AppLang.en: 'The pin is far from the selected region. Please check it.',
    },
    'account.boost_deleted': {
      AppLang.uz: 'o‘chirilgan',
      AppLang.ru: 'удалено',
      AppLang.en: 'deleted',
    },
    'support.reason_required': {
      AppLang.uz: 'Shikoyat sababini yozing',
      AppLang.ru: 'Напишите причину жалобы',
      AppLang.en: 'Please write the reason',
    },
    'auth.otp_resent': {
      AppLang.uz: 'Yangi kod yuborildi',
      AppLang.ru: 'Новый код отправлен',
      AppLang.en: 'New code sent',
    },
    'auth.otp_expired': {
      AppLang.uz: 'Kod muddati o‘tdi. Yangi kod so‘rang',
      AppLang.ru: 'Срок действия кода истёк. Запросите новый код',
      AppLang.en: 'The code has expired. Request a new one',
    },
    'auth.not_registered_title': {
      AppLang.uz: 'Raqam topilmadi',
      AppLang.ru: 'Номер не найден',
      AppLang.en: 'Number not found',
    },
    'auth.not_registered_body': {
      AppLang.uz:
          'Bu raqam bilan hisob ochilmagan bo‘lishi mumkin. Ro‘yxatdan o‘tasizmi?',
      AppLang.ru:
          'Возможно, с этим номером ещё нет аккаунта. Зарегистрироваться?',
      AppLang.en: 'There may be no account with this number yet. Sign up?',
    },
    'auth.reset_done_login': {
      AppLang.uz: 'Parol o‘zgartirildi. Endi yangi parol bilan kiring.',
      AppLang.ru: 'Пароль изменён. Теперь войдите с новым паролем.',
      AppLang.en: 'Password changed. Now sign in with the new password.',
    },
    'auth.otp_wrong': {
      AppLang.uz: 'Kod noto‘g‘ri yoki muddati o‘tgan. Qayta kiriting.',
      AppLang.ru: 'Неверный или просроченный код. Введите ещё раз.',
      AppLang.en: 'Wrong or expired code. Please try again.',
    },
    'master.rate_need_contact': {
      AppLang.uz: 'Baho berish uchun avval ustaga chatda yozing.',
      AppLang.ru: 'Чтобы оценить мастера, сначала напишите ему в чате.',
      AppLang.en: 'To rate this master, message them in chat first.',
    },
    'master.report': {
      AppLang.uz: 'Shikoyat qilish',
      AppLang.ru: 'Пожаловаться',
      AppLang.en: 'Report',
    },
    'master.report_text': {
      AppLang.uz: 'Shikoyat: usta №{id} «{name}». Sabab: ',
      AppLang.ru: 'Жалоба: мастер №{id} «{name}». Причина: ',
      AppLang.en: 'Report: master #{id} "{name}". Reason: ',
    },
    'profile.guest_benefits': {
      AppLang.uz: 'Kiring: e’lon joylash, saqlanganlar, chat va bonuslar',
      AppLang.ru: 'Войдите: объявления, избранное, чат и бонусы',
      AppLang.en: 'Sign in for listings, favorites, chat and bonuses',
    },
    'auth.password_manage': {
      AppLang.uz: 'Parol o‘rnatish / o‘zgartirish',
      AppLang.ru: 'Установить / сменить пароль',
      AppLang.en: 'Set / change password',
    },
    'auth.current_password_required': {
      AppLang.uz: 'Joriy parolni kiriting',
      AppLang.ru: 'Введите текущий пароль',
      AppLang.en: 'Enter your current password',
    },
    'auth.change_password': {
      AppLang.uz: 'Parolni o‘zgartirish',
      AppLang.ru: 'Сменить пароль',
      AppLang.en: 'Change password',
    },
    'auth.password_old_short': {
      AppLang.uz:
          'Parol endi kamida 8 belgi bo‘lishi kerak. Eski qisqa parol bo‘lsa, «Parolni unutdingizmi?» orqali yangilang.',
      AppLang.ru:
          'Пароль теперь от 8 символов. Если старый короче — обновите его через «Забыли пароль?».',
      AppLang.en:
          'Passwords now need 8+ characters. If yours is shorter, reset it via “Forgot password?”.',
    },
    'estate.deal_sale': {
      AppLang.uz: 'Sotuvda',
      AppLang.ru: 'Продажа',
      AppLang.en: 'Sale',
    },
    'estate.deal_rent': {
      AppLang.uz: 'Ijaraga',
      AppLang.ru: 'Аренда',
      AppLang.en: 'Rent',
    },
    'badge.new': {AppLang.uz: 'YANGI', AppLang.ru: 'НОВОЕ', AppLang.en: 'NEW'},
    'estate.type_apartment': {
      AppLang.uz: 'Kvartira',
      AppLang.ru: 'Квартира',
      AppLang.en: 'Apartment',
    },
    'estate.type_house': {
      AppLang.uz: 'Hovli-uy',
      AppLang.ru: 'Дом',
      AppLang.en: 'House',
    },
    'estate.type_office': {
      AppLang.uz: 'Ofis',
      AppLang.ru: 'Офис',
      AppLang.en: 'Office',
    },
    'estate.type_new_building': {
      AppLang.uz: 'Yangi bino',
      AppLang.ru: 'Новостройка',
      AppLang.en: 'New building',
    },
    'estate.type_dacha': {
      AppLang.uz: 'Dacha',
      AppLang.ru: 'Дача',
      AppLang.en: 'Dacha',
    },
    'estate.type_daily': {
      AppLang.uz: 'Sutkalik',
      AppLang.ru: 'Посуточно',
      AppLang.en: 'Daily rental',
    },
    'estate.type_land': {
      AppLang.uz: 'Yer uchastkasi',
      AppLang.ru: 'Участок',
      AppLang.en: 'Land',
    },
    'estate.type_garage': {
      AppLang.uz: 'Garaj / ombor',
      AppLang.ru: 'Гараж / склад',
      AppLang.en: 'Garage / warehouse',
    },
    'estate.type_retail': {
      AppLang.uz: 'Savdo maydoni',
      AppLang.ru: 'Коммерция',
      AppLang.en: 'Retail',
    },
    'estate.description': {
      AppLang.uz: 'Tavsif',
      AppLang.ru: 'Описание',
      AppLang.en: 'Description',
    },
    'estate.on_map': {
      AppLang.uz: 'Xaritada',
      AppLang.ru: 'На карте',
      AppLang.en: 'On map',
    },
    'estate.contact': {
      AppLang.uz: 'Bog‘lanish',
      AppLang.ru: 'Контакты',
      AppLang.en: 'Contact',
    },
    'estate.views': {
      AppLang.uz: 'ko‘rish',
      AppLang.ru: 'просмотров',
      AppLang.en: 'views',
    },
    'estate.likes': {
      AppLang.uz: 'yoqtirish',
      AppLang.ru: 'лайков',
      AppLang.en: 'likes',
    },
    'estate.add': {
      AppLang.uz: 'E’lon berish',
      AppLang.ru: 'Разместить объявление',
      AppLang.en: 'Post a listing',
    },
    'estate.plot': {
      AppLang.uz: 'sotix',
      AppLang.ru: 'сот.',
      AppLang.en: 'acres',
    },
    'estate.sqm': {AppLang.uz: 'm²', AppLang.ru: 'м²', AppLang.en: 'm²'},

    'filter.deal': {
      AppLang.uz: 'Bitim turi',
      AppLang.ru: 'Тип сделки',
      AppLang.en: 'Deal type',
    },
    'filter.type': {
      AppLang.uz: 'Mulk turi',
      AppLang.ru: 'Тип недвижимости',
      AppLang.en: 'Property type',
    },
    'filter.price': {
      AppLang.uz: 'Narx',
      AppLang.ru: 'Цена',
      AppLang.en: 'Price',
    },
    'filter.rooms': {
      AppLang.uz: 'Xonalar soni',
      AppLang.ru: 'Комнат',
      AppLang.en: 'Rooms',
    },
    'filter.price_min': {
      AppLang.uz: 'dan',
      AppLang.ru: 'от',
      AppLang.en: 'min',
    },
    'filter.invalid_price_range': {
      AppLang.uz: '«dan» qiymati «gacha» qiymatidan katta bo‘lmasligi kerak',
      AppLang.ru: 'Значение «от» не может быть больше значения «до»',
      AppLang.en: 'The “from” value cannot be greater than the “to” value',
    },
    'filter.price_max': {
      AppLang.uz: 'gacha',
      AppLang.ru: 'до',
      AppLang.en: 'max',
    },
    'filter.region': {
      AppLang.uz: 'Hudud',
      AppLang.ru: 'Регион',
      AppLang.en: 'Region',
    },

    'master.experience': {
      AppLang.uz: 'yil tajriba',
      AppLang.ru: 'лет опыта',
      AppLang.en: 'yrs exp.',
    },
    'master.exp_title': {
      AppLang.uz: 'Ish tajribasi',
      AppLang.ru: 'Опыт работы',
      AppLang.en: 'Work experience',
    },
    'master.free_now': {
      AppLang.uz: 'Hozir bo‘sh',
      AppLang.ru: 'Свободен',
      AppLang.en: 'Available',
    },
    'master.team': {
      AppLang.uz: 'Jamoa (brigada)',
      AppLang.ru: 'Бригада',
      AppLang.en: 'Team',
    },
    'master.busy': {
      AppLang.uz: 'Band',
      AppLang.ru: 'Занят',
      AppLang.en: 'Busy',
    },
    'master.portfolio': {
      AppLang.uz: 'Ishlari',
      AppLang.ru: 'Работы',
      AppLang.en: 'Portfolio',
    },
    'master.reviews': {
      AppLang.uz: 'Sharhlar',
      AppLang.ru: 'Отзывы',
      AppLang.en: 'Reviews',
    },
    'master.write': {
      AppLang.uz: 'Yozish',
      AppLang.ru: 'Написать',
      AppLang.en: 'Message',
    },
    'master.skills': {
      AppLang.uz: 'Ko‘nikmalar',
      AppLang.ru: 'Навыки',
      AppLang.en: 'Skills',
    },

    'jobs.mine': {
      AppLang.uz: 'Mening ish e’lonlarim',
      AppLang.ru: 'Мои заказы',
      AppLang.en: 'My job posts',
    },
    'jobs.mine_empty': {
      AppLang.uz: 'Bu holatda ish e’lonlaringiz yo‘q',
      AppLang.ru: 'Нет заказов с этим статусом',
      AppLang.en: 'No job posts with this status',
    },
    'job.status_in_progress': {
      AppLang.uz: 'Jarayonda',
      AppLang.ru: 'В работе',
      AppLang.en: 'In progress',
    },
    'job.status_completed': {
      AppLang.uz: 'Usta topildi',
      AppLang.ru: 'Мастер найден',
      AppLang.en: 'Specialist found',
    },
    'job.status_cancelled': {
      AppLang.uz: 'Bekor qilingan',
      AppLang.ru: 'Отменён',
      AppLang.en: 'Cancelled',
    },
    'estate.boost_only_active': {
      AppLang.uz:
          'E’lon faol bo‘lgach (moderatsiyadan o‘tgach) TOPga chiqarish mumkin.',
      AppLang.ru:
          'Поднять в ТОП можно после того, как объявление станет активным.',
      AppLang.en: 'You can boost the listing once it is active (approved).',
    },
    'estate.status_ACTIVE': {
      AppLang.uz: 'Qayta faollashtirish',
      AppLang.ru: 'Снова активировать',
      AppLang.en: 'Reactivate',
    },
    'estate.status_SOLD': {
      AppLang.uz: 'Sotildi / ijaraga berildi deb belgilash',
      AppLang.ru: 'Отметить как продано / сдано',
      AppLang.en: 'Mark as sold / rented',
    },
    'estate.status_ARCHIVED': {
      AppLang.uz: 'Arxivga olish',
      AppLang.ru: 'В архив',
      AppLang.en: 'Archive',
    },
    'estate.delete_q': {
      AppLang.uz: 'E’lon o‘chirilsinmi? Buni qaytarib bo‘lmaydi.',
      AppLang.ru: 'Удалить объявление? Это действие необратимо.',
      AppLang.en: 'Delete this listing? This cannot be undone.',
    },
    'estate.deleted': {
      AppLang.uz: 'E’lon o‘chirildi',
      AppLang.ru: 'Объявление удалено',
      AppLang.en: 'Listing deleted',
    },
    'estate.status_changed': {
      AppLang.uz: 'E’lon holati yangilandi',
      AppLang.ru: 'Статус объявления обновлён',
      AppLang.en: 'Listing status updated',
    },
    'estate.manage': {
      AppLang.uz: 'E’lonni boshqarish',
      AppLang.ru: 'Управление объявлением',
      AppLang.en: 'Manage listing',
    },
    'wallet.boost_confirm_title': {
      AppLang.uz: 'To‘lovni tasdiqlang',
      AppLang.ru: 'Подтвердите оплату',
      AppLang.en: 'Confirm payment',
    },
    'wallet.boost_confirm_body': {
      AppLang.uz:
          'Hamyoningizdan {cost} yechiladi va e’lon {days} kun TOPda turadi.',
      AppLang.ru:
          'С кошелька спишется {cost}, объявление будет в ТОПе {days} дн.',
      AppLang.en:
          '{cost} will be charged and the listing stays on TOP for {days} days.',
    },
    'filter.reset_all': {
      AppLang.uz: 'Filtrlarni tozalash',
      AppLang.ru: 'Сбросить фильтры',
      AppLang.en: 'Clear filters',
    },
    'map.no_listings': {
      AppLang.uz: 'Hozircha e’lon yo‘q',
      AppLang.ru: 'Пока нет объявлений',
      AppLang.en: 'No listings yet',
    },
    'notif.read_all_done': {
      AppLang.uz: 'Hammasi o‘qilgan deb belgilandi',
      AppLang.ru: 'Все отмечены прочитанными',
      AppLang.en: 'All marked as read',
    },
    'estate.st_active': {
      AppLang.uz: 'Faol',
      AppLang.ru: 'Активно',
      AppLang.en: 'Active',
    },
    'estate.st_pending': {
      AppLang.uz: 'Moderatsiyada',
      AppLang.ru: 'На модерации',
      AppLang.en: 'In review',
    },
    'estate.st_sold': {
      AppLang.uz: 'Sotilgan',
      AppLang.ru: 'Продано',
      AppLang.en: 'Sold',
    },
    'estate.st_archived': {
      AppLang.uz: 'Arxivda',
      AppLang.ru: 'В архиве',
      AppLang.en: 'Archived',
    },
    'estate.st_rejected': {
      AppLang.uz: 'Rad etilgan',
      AppLang.ru: 'Отклонено',
      AppLang.en: 'Rejected',
    },
    'estate.report': {
      AppLang.uz: 'Shikoyat',
      AppLang.ru: 'Пожаловаться',
      AppLang.en: 'Report',
    },
    'estate.report_text': {
      AppLang.uz: 'Shikoyat: e’lon №{id} «{title}». Sabab: ',
      AppLang.ru: 'Жалоба: объявление №{id} «{title}». Причина: ',
      AppLang.en: 'Report: listing #{id} "{title}". Reason: ',
    },
    'estate.seller_unknown': {
      AppLang.uz: 'E’lon muallifi',
      AppLang.ru: 'Автор объявления',
      AppLang.en: 'Listing author',
    },
    'add_listing.amenities_optional': {
      AppLang.uz: 'Ixtiyoriy: ta’mir, gaz, isitish, suv va boshqalar',
      AppLang.ru: 'Необязательно: ремонт, газ, отопление, вода и др.',
      AppLang.en: 'Optional: renovation, gas, heating, water, etc.',
    },
    'add_listing.amenities_picked': {
      AppLang.uz: '{n} ta qulaylik tanlangan',
      AppLang.ru: 'Выбрано удобств: {n}',
      AppLang.en: '{n} amenities selected',
    },
    'add_listing.amenities_open': {
      AppLang.uz: 'Ochish ',
      AppLang.ru: 'Открыть ',
      AppLang.en: 'Open ',
    },
    'master.sort_rating': {
      AppLang.uz: 'Reyting bo‘yicha',
      AppLang.ru: 'По рейтингу',
      AppLang.en: 'By rating',
    },
    'auth.password_hint': {
      AppLang.uz: 'Parolingizni kiriting',
      AppLang.ru: 'Введите пароль',
      AppLang.en: 'Enter your password',
    },
    'auth.agree_prefix': {
      AppLang.uz: 'Davom etib, rozilik bildirasiz: ',
      AppLang.ru: 'Продолжая, вы принимаете ',
      AppLang.en: 'By continuing you accept the ',
    },
    'auth.agree_and': {
      AppLang.uz: ' va ',
      AppLang.ru: ' и ',
      AppLang.en: ' and ',
    },
    'auth.agree_suffix': {AppLang.uz: '', AppLang.ru: '', AppLang.en: ''},
    'room.other_in_project': {
      AppLang.uz: 'Shu loyihadagi boshqa xonadonlar',
      AppLang.ru: 'Другие квартиры в этом проекте',
      AppLang.en: 'Other units in this project',
    },
    'account.remove_others': {
      AppLang.uz: 'Boshqa qurilmalarni o‘chirish',
      AppLang.ru: 'Удалить другие устройства',
      AppLang.en: 'Remove other devices',
    },
    'account.remove_others_body': {
      AppLang.uz:
          '{n} ta boshqa qurilma ro‘yxatdan o‘chiriladi va ularga bildirishnomalar kelmaydi.',
      AppLang.ru:
          'Остальные устройства ({n}) будут удалены и перестанут получать уведомления.',
      AppLang.en:
          'Other devices ({n}) will be removed and stop receiving notifications.',
    },
    'profile.rate_app': {
      AppLang.uz: 'Ilovani baholash',
      AppLang.ru: 'Оценить приложение',
      AppLang.en: 'Rate the app',
    },
    'profile.contact_support': {
      AppLang.uz: 'Yordamga yozish',
      AppLang.ru: 'Написать в поддержку',
      AppLang.en: 'Contact support',
    },
    'auth.gate_listing': {
      AppLang.uz:
          'E’lon berish uchun tizimga kiring.\nKirgach: e’loningizni bepul joylaysiz, xaridorlar sizga qo‘ng‘iroq qiladi yoki chatda yozadi, e’lonni istalgan vaqt yopasiz.',
      AppLang.ru:
          'Войдите, чтобы разместить объявление.\nПосле входа: бесплатное размещение, звонки и сообщения от покупателей, управление объявлением.',
      AppLang.en:
          'Sign in to post a listing.\nThen: free posting, calls and chat messages from buyers, manage your listing any time.',
    },
    'auth.gate_job': {
      AppLang.uz:
          'Ish e’lonini joylash uchun tizimga kiring.\nKirgach: ustalar sizga o‘zi bog‘lanadi, e’lon holatini kuzatasiz va istalgan vaqt yopasiz.',
      AppLang.ru:
          'Войдите, чтобы разместить заказ.\nПосле входа: мастера сами свяжутся с вами, вы управляете статусом заказа.',
      AppLang.en:
          'Sign in to post a job.\nThen: masters contact you directly and you control the job status.',
    },
    'auth.gate_support': {
      AppLang.uz:
          'Yordam xizmatiga yozish uchun tizimga kiring.\nKirgach: savolingizga administratorlar shu yerda javob beradi.',
      AppLang.ru:
          'Войдите, чтобы написать в поддержку.\nПосле входа администраторы ответят вам здесь.',
      AppLang.en:
          'Sign in to message support.\nThen: our team will reply to you right here.',
    },
    'add_listing.point_marked': {
      AppLang.uz: 'Xaritada belgilandi ✓',
      AppLang.ru: 'Отмечено на карте ✓',
      AppLang.en: 'Marked on the map ✓',
    },
    'job.status_prefix': {
      AppLang.uz: 'Holat',
      AppLang.ru: 'Статус',
      AppLang.en: 'Status',
    },
    'estate.edit': {
      AppLang.uz: 'E’lonni tahrirlash',
      AppLang.ru: 'Редактировать объявление',
      AppLang.en: 'Edit listing',
    },
    'estate.edit_save': {
      AppLang.uz: 'O‘zgarishlarni saqlash',
      AppLang.ru: 'Сохранить изменения',
      AppLang.en: 'Save changes',
    },
    'estate.edit_saved': {
      AppLang.uz: 'E’lon yangilandi',
      AppLang.ru: 'Объявление обновлено',
      AppLang.en: 'Listing updated',
    },
    'newbuilds.projects': {
      AppLang.uz: 'Loyihalar',
      AppLang.ru: 'Проекты',
      AppLang.en: 'Projects',
    },
    'newbuilds.units_for_sale': {
      AppLang.uz: 'Sotuvdagi xonadonlar',
      AppLang.ru: 'Квартиры в продаже',
      AppLang.en: 'Units for sale',
    },
    'newbuilds.all_projects': {
      AppLang.uz: 'Barchasi',
      AppLang.ru: 'Все',
      AppLang.en: 'All',
    },
    'job.change_status': {
      AppLang.uz: 'Holatni o‘zgartirish',
      AppLang.ru: 'Изменить статус',
      AppLang.en: 'Change status',
    },
    'job.delete_q': {
      AppLang.uz: 'Ish e’lonini o‘chirasizmi? Buni qaytarib bo‘lmaydi.',
      AppLang.ru: 'Удалить заказ? Это нельзя отменить.',
      AppLang.en: 'Delete this job post? This cannot be undone.',
    },
    'job.deleted': {
      AppLang.uz: 'Ish e’loni o‘chirildi',
      AppLang.ru: 'Заказ удалён',
      AppLang.en: 'Job post deleted',
    },
    'job.status_changed': {
      AppLang.uz: 'Holat yangilandi',
      AppLang.ru: 'Статус обновлён',
      AppLang.en: 'Status updated',
    },
    'job.status_open': {
      AppLang.uz: 'Ochiq',
      AppLang.ru: 'Открыт',
      AppLang.en: 'Open',
    },
    'job.budget_sum': {
      AppLang.uz: 'Byudjet (so‘m)',
      AppLang.ru: 'Бюджет (сум)',
      AppLang.en: 'Budget (UZS)',
    },
    'job.employer': {
      AppLang.uz: 'Ish beruvchi',
      AppLang.ru: 'Заказчик',
      AppLang.en: 'Employer',
    },
    'job.budget': {
      AppLang.uz: 'Byudjet',
      AppLang.ru: 'Бюджет',
      AppLang.en: 'Budget',
    },
    'job.respond': {
      AppLang.uz: 'Bog‘lanish',
      AppLang.ru: 'Откликнуться',
      AppLang.en: 'Respond',
    },

    'auth.pending_deletion_title': {
      AppLang.uz: 'Hisobingiz o‘chirishga belgilangan',
      AppLang.ru: 'Аккаунт помечен на удаление',
      AppLang.en: 'Your account is marked for deletion',
    },
    'auth.pending_deletion_body': {
      AppLang.uz:
          'Hisobni tiklab, avvalgidek davom etishingiz yoki uni butunlay yopib, shu raqam bilan yangidan boshlashingiz mumkin.',
      AppLang.ru:
          'Можно восстановить аккаунт и продолжить как раньше или закрыть его навсегда и начать заново с этим номером.',
      AppLang.en:
          'Restore the account and continue as before, or close it for good and start over with this number.',
    },
    'auth.restore_account': {
      AppLang.uz: 'Hisobni tiklash',
      AppLang.ru: 'Восстановить аккаунт',
      AppLang.en: 'Restore account',
    },
    'auth.start_over': {
      AppLang.uz: 'Yangidan boshlash',
      AppLang.ru: 'Начать заново',
      AppLang.en: 'Start over',
    },
    'auth.start_over_warning': {
      AppLang.uz:
          'Eski hisob, e’lonlar va ma’lumotlar butunlay yopiladi. Buni qaytarib bo‘lmaydi.',
      AppLang.ru:
          'Старый аккаунт, объявления и данные будут закрыты навсегда. Это нельзя отменить.',
      AppLang.en:
          'The old account, listings and data will be closed for good. This cannot be undone.',
    },
    'auth.start_over_done': {
      AppLang.uz:
          'Eski hisob yopildi. Endi shu raqam bilan yangidan ro‘yxatdan o‘tishingiz mumkin.',
      AppLang.ru:
          'Старый аккаунт закрыт. Теперь можно зарегистрироваться заново с этим номером.',
      AppLang.en:
          'The old account is closed. You can now sign up again with this number.',
    },
    'auth.confirm_with_code': {
      AppLang.uz: 'Tasdiqlash uchun raqamingizga SMS kod yuboramiz.',
      AppLang.ru: 'Для подтверждения отправим SMS-код на ваш номер.',
      AppLang.en: 'We will text a code to your number to confirm.',
    },
    'auth.send_code': {
      AppLang.uz: 'Kod yuborish',
      AppLang.ru: 'Отправить код',
      AppLang.en: 'Send code',
    },
    'story.open': {
      AppLang.uz: 'Batafsil',
      AppLang.ru: 'Подробнее',
      AppLang.en: 'Learn more',
    },
    'common.delete': {
      AppLang.uz: 'O‘chirish',
      AppLang.ru: 'Удалить',
      AppLang.en: 'Delete',
    },
    'account.section': {
      AppLang.uz: 'Faollik va maxfiylik',
      AppLang.ru: 'Активность и приватность',
      AppLang.en: 'Activity & privacy',
    },
    'account.blocked': {
      AppLang.uz: 'Bloklanganlar',
      AppLang.ru: 'Заблокированные',
      AppLang.en: 'Blocked users',
    },
    'account.blocked_empty': {
      AppLang.uz:
          'Hech kimni bloklamagansiz. Chatda ⋯ → «Bloklash» orqali bloklash mumkin.',
      AppLang.ru:
          'Вы никого не блокировали. Заблокировать можно в чате: ⋯ → «Заблокировать».',
      AppLang.en: 'You haven\'t blocked anyone. Block from a chat: ⋯ → Block.',
    },
    'account.block': {
      AppLang.uz: 'Bloklash',
      AppLang.ru: 'Заблокировать',
      AppLang.en: 'Block',
    },
    'account.unblock': {
      AppLang.uz: 'Blokdan chiqarish',
      AppLang.ru: 'Разблокировать',
      AppLang.en: 'Unblock',
    },
    'account.block_q': {
      AppLang.uz: '{name} bloklansinmi?',
      AppLang.ru: 'Заблокировать {name}?',
      AppLang.en: 'Block {name}?',
    },
    'account.unblock_q': {
      AppLang.uz: '{name} blokdan chiqarilsinmi?',
      AppLang.ru: 'Разблокировать {name}?',
      AppLang.en: 'Unblock {name}?',
    },
    'account.block_body': {
      AppLang.uz:
          'Ikkalangiz ham bir-biringizga yoza olmaysiz va yangi chat ocha olmaysiz.',
      AppLang.ru: 'Вы оба не сможете писать друг другу и открывать новый чат.',
      AppLang.en:
          'Neither of you will be able to message each other or start a new chat.',
    },
    'account.devices': {
      AppLang.uz: 'Faol qurilmalar',
      AppLang.ru: 'Активные устройства',
      AppLang.en: 'Active devices',
    },
    'account.devices_empty': {
      AppLang.uz: 'Bildirishnoma oladigan qurilma yo‘q.',
      AppLang.ru: 'Нет устройств, получающих уведомления.',
      AppLang.en: 'No devices receive notifications.',
    },
    'account.device_since': {
      AppLang.uz: 'Ulangan:',
      AppLang.ru: 'Подключено:',
      AppLang.en: 'Since',
    },
    'account.boosts': {
      AppLang.uz: 'Faol reklamalar',
      AppLang.ru: 'Активное продвижение',
      AppLang.en: 'Active boosts',
    },
    'account.boosts_empty': {
      AppLang.uz: 'Hozir tepaga chiqarilgan e’lon yo‘q.',
      AppLang.ru: 'Сейчас нет продвигаемых объявлений.',
      AppLang.en: 'Nothing is boosted right now.',
    },
    'account.boost_estate': {
      AppLang.uz: 'E’lon',
      AppLang.ru: 'Объявление',
      AppLang.en: 'Listing',
    },
    'account.boost_job': {
      AppLang.uz: 'Ish',
      AppLang.ru: 'Работа',
      AppLang.en: 'Job',
    },
    'account.boost_master': {
      AppLang.uz: 'Usta profili',
      AppLang.ru: 'Профиль мастера',
      AppLang.en: 'Pro profile',
    },
    'account.boost_news': {
      AppLang.uz: 'Yangilik',
      AppLang.ru: 'Новость',
      AppLang.en: 'News',
    },
    'account.boost_days_left': {
      AppLang.uz: '{n} kun qoldi',
      AppLang.ru: 'Осталось {n} дн.',
      AppLang.en: '{n} days left',
    },
    'account.boost_last_day': {
      AppLang.uz: 'Bugun tugaydi',
      AppLang.ru: 'Заканчивается сегодня',
      AppLang.en: 'Ends today',
    },
    'account.days': {AppLang.uz: 'kun', AppLang.ru: 'дн.', AppLang.en: 'days'},
    'account.until': {
      AppLang.uz: 'tugaydi',
      AppLang.ru: 'до',
      AppLang.en: 'until',
    },
    'account.my_reviews': {
      AppLang.uz: 'Mening sharhlarim',
      AppLang.ru: 'Мои отзывы',
      AppLang.en: 'My reviews',
    },
    'account.my_reviews_empty': {
      AppLang.uz: 'Hali hech bir ustaga sharh yozmagansiz.',
      AppLang.ru: 'Вы ещё не оставляли отзывов мастерам.',
      AppLang.en: 'You haven\'t reviewed any pros yet.',
    },
    'account.master': {
      AppLang.uz: 'Usta',
      AppLang.ru: 'Мастер',
      AppLang.en: 'Pro',
    },
    'account.delete_review_q': {
      AppLang.uz: 'Sharh o‘chirilsinmi?',
      AppLang.ru: 'Удалить отзыв?',
      AppLang.en: 'Delete review?',
    },
    'master.profile_visible': {
      AppLang.uz: 'Profil mijozlarga ko‘rinadi',
      AppLang.ru: 'Профиль виден клиентам',
      AppLang.en: 'Profile is visible to clients',
    },
    'master.profile_hidden': {
      AppLang.uz: 'Profil yashirilgan',
      AppLang.ru: 'Профиль скрыт',
      AppLang.en: 'Profile is hidden',
    },
    'master.profile_hidden_hint': {
      AppLang.uz:
          'Yashirilsa ham ma’lumotlar saqlanadi — profil faqat ro‘yxat va qidiruvda ko‘rinmaydi',
      AppLang.ru:
          'Данные не удаляются — профиль просто не показывается в списке и поиске',
      AppLang.en:
          'Nothing is deleted — the profile just stops appearing in lists and search',
    },
    'news.delete_q': {
      AppLang.uz: 'Yangilik o‘chirilsinmi?',
      AppLang.ru: 'Удалить новость?',
      AppLang.en: 'Delete this post?',
    },
    'action.call_failed': {
      AppLang.uz: 'Qo‘ng‘iroq qilib bo‘lmadi',
      AppLang.ru: 'Не удалось позвонить',
      AppLang.en: 'Couldn\'t place the call',
    },
    'action.telegram_not_found': {
      AppLang.uz: 'Telegram topilmadi',
      AppLang.ru: 'Telegram не найден',
      AppLang.en: 'Telegram not found',
    },
    'action.open_failed': {
      AppLang.uz: 'Ochib bo‘lmadi',
      AppLang.ru: 'Не удалось открыть',
      AppLang.en: 'Couldn\'t open',
    },
    'error.generic_retry': {
      AppLang.uz: 'Xatolik yuz berdi. Qayta urinib ko‘ring.',
      AppLang.ru: 'Произошла ошибка. Попробуйте ещё раз.',
      AppLang.en: 'Something went wrong. Please try again.',
    },
    'error.no_internet': {
      AppLang.uz: 'Internet bilan aloqa yo‘q',
      AppLang.ru: 'Нет подключения к интернету',
      AppLang.en: 'No internet connection',
    },
    're.realtor_agency': {
      AppLang.uz: 'Rieltor / Agentlik',
      AppLang.ru: 'Риелтор / агентство',
      AppLang.en: 'Realtor / agency',
    },
    're.floor': {AppLang.uz: 'Qavat', AppLang.ru: 'Этаж', AppLang.en: 'Floor'},
    're.area_m2': {
      AppLang.uz: 'Maydon, m²',
      AppLang.ru: 'Площадь, м²',
      AppLang.en: 'Area, m²',
    },
    'master.years': {
      AppLang.uz: '{n} yil',
      AppLang.ru: '{n} год|{n} года|{n} лет',
      AppLang.en: '{n} yr|{n} yrs',
    },
    'master.rating_new': {
      AppLang.uz: 'Yangi',
      AppLang.ru: 'Новый',
      AppLang.en: 'New',
    },
    'master.rating': {
      AppLang.uz: 'Reyting',
      AppLang.ru: 'Рейтинг',
      AppLang.en: 'Rating',
    },
    'master.views': {
      AppLang.uz: 'Ko‘rishlar',
      AppLang.ru: 'Просмотры',
      AppLang.en: 'Views',
    },
    'common.user': {
      AppLang.uz: 'Foydalanuvchi',
      AppLang.ru: 'Пользователь',
      AppLang.en: 'User',
    },
    'profile.join': {
      AppLang.uz: 'Qo‘shilish',
      AppLang.ru: 'Присоединиться',
      AppLang.en: 'Join',
    },
    'photo.camera': {
      AppLang.uz: 'Kameradan suratga olish',
      AppLang.ru: 'Сделать фото',
      AppLang.en: 'Take a photo',
    },
    'photo.gallery': {
      AppLang.uz: 'Galereyadan tanlash',
      AppLang.ru: 'Выбрать из галереи',
      AppLang.en: 'Choose from gallery',
    },
    'auth.login': {
      AppLang.uz: 'Kirish',
      AppLang.ru: 'Вход',
      AppLang.en: 'Sign in',
    },
    'auth.login_subtitle': {
      AppLang.uz: 'Telefon raqamingiz orqali tez va xavfsiz kiring',
      AppLang.ru: 'Быстрый и безопасный вход по номеру телефона',
      AppLang.en: 'Sign in quickly and securely with your phone number',
    },
    'auth.logout': {
      AppLang.uz: 'Chiqish',
      AppLang.ru: 'Выйти',
      AppLang.en: 'Sign out',
    },
    'auth.register': {
      AppLang.uz: 'Ro‘yxatdan o‘tish',
      AppLang.ru: 'Регистрация',
      AppLang.en: 'Sign up',
    },
    'auth.phone': {
      AppLang.uz: 'Telefon raqami',
      AppLang.ru: 'Номер телефона',
      AppLang.en: 'Phone number',
    },
    'auth.phone_hint': {
      AppLang.uz: '+998 90 123 45 67',
      AppLang.ru: '+998 90 123 45 67',
      AppLang.en: '+998 90 123 45 67',
    },
    'auth.continue': {
      AppLang.uz: 'Davom etish',
      AppLang.ru: 'Продолжить',
      AppLang.en: 'Continue',
    },
    'auth.otp_title': {
      AppLang.uz: 'Tasdiqlash kodi',
      AppLang.ru: 'Код подтверждения',
      AppLang.en: 'Verification code',
    },
    'auth.otp_sent': {
      AppLang.uz: 'raqamiga 6 xonali tasdiqlash kodi yuborildi',
      AppLang.ru: 'на номер отправлен 6-значный проверочный код',
      AppLang.en: 'a 6-digit verification code was sent to',
    },
    'auth.otp_resend': {
      AppLang.uz: 'Kodni qayta yuborish',
      AppLang.ru: 'Отправить код снова',
      AppLang.en: 'Resend code',
    },
    'auth.google': {
      AppLang.uz: 'Google orqali kirish',
      AppLang.ru: 'Войти через Google',
      AppLang.en: 'Continue with Google',
    },
    'auth.apple': {
      AppLang.uz: 'Apple orqali kirish',
      AppLang.ru: 'Войти через Apple',
      AppLang.en: 'Sign in with Apple',
    },
    'auth.apple_failed': {
      AppLang.uz:
          'Apple orqali kirib bo‘lmadi. Qayta urinib ko‘ring yoki SMS-kod bilan kiring.',
      AppLang.ru:
          'Не удалось войти через Apple. Попробуйте ещё раз или войдите по SMS-коду.',
      AppLang.en: 'Couldn’t sign in with Apple. Try again or use an SMS code.',
    },
    'auth.google_failed': {
      AppLang.uz:
          'Google orqali kirib bo‘lmadi. Qayta urinib ko‘ring yoki SMS-kod bilan kiring.',
      AppLang.ru:
          'Не удалось войти через Google. Попробуйте ещё раз или войдите по SMS-коду.',
      AppLang.en: 'Couldn’t sign in with Google. Try again or use an SMS code.',
    },
    'auth.google_link_title': {
      AppLang.uz: 'Hisobni bog‘lash',
      AppLang.ru: 'Привязать аккаунт',
      AppLang.en: 'Link account',
    },
    'auth.google_link_body': {
      AppLang.uz:
          'Bu email bilan ProHome hisobi mavjud. Google’ni bog‘lash uchun joriy parolingizni kiriting.',
      AppLang.ru:
          'С этим email уже есть аккаунт ProHome. Введите текущий пароль, чтобы привязать Google.',
      AppLang.en:
          'A ProHome account already uses this email. Enter its current password to link Google.',
    },
    'auth.google_link_action': {
      AppLang.uz: 'Bog‘lash',
      AppLang.ru: 'Привязать',
      AppLang.en: 'Link',
    },
    'auth.current_password': {
      AppLang.uz: 'ProHome’dagi joriy parol',
      AppLang.ru: 'Текущий пароль ProHome',
      AppLang.en: 'Current ProHome password',
    },
    'auth.set_password': {
      AppLang.uz: 'Parol o‘rnatish',
      AppLang.ru: 'Установить пароль',
      AppLang.en: 'Set password',
    },
    'auth.set_password_hint': {
      AppLang.uz:
          'Telefon raqami va parol bilan ham kira olishingiz uchun parol o‘rnating',
      AppLang.ru: 'Установите пароль, чтобы входить по номеру и паролю',
      AppLang.en: 'Set a password to also sign in with your phone and password',
    },
    'auth.password_min8': {
      AppLang.uz: 'Kamida 8 ta belgi',
      AppLang.ru: 'Минимум 8 символов',
      AppLang.en: 'At least 8 characters',
    },
    'auth.passwords_mismatch': {
      AppLang.uz: 'Parollar mos kelmadi',
      AppLang.ru: 'Пароли не совпадают',
      AppLang.en: 'Passwords do not match',
    },
    'auth.password_set_success': {
      AppLang.uz: 'Parol o‘rnatildi',
      AppLang.ru: 'Пароль установлен',
      AppLang.en: 'Password set',
    },
    'auth.or': {AppLang.uz: 'yoki', AppLang.ru: 'или', AppLang.en: 'or'},
    'auth.verify_phone': {
      AppLang.uz: 'Telefon raqamni tasdiqlash',
      AppLang.ru: 'Подтвердить номер телефона',
      AppLang.en: 'Verify phone number',
    },
    'auth.verify_phone_hint': {
      AppLang.uz:
          'Ustalar va xaridorlar siz bilan bog‘lanishi uchun telefon raqamingizni tasdiqlang',
      AppLang.ru:
          'Подтвердите номер, чтобы мастера и покупатели могли с вами связаться',
      AppLang.en: 'Verify your phone so specialists and buyers can reach you',
    },
    'common.confirm': {
      AppLang.uz: 'Tasdiqlash',
      AppLang.ru: 'Подтвердить',
      AppLang.en: 'Confirm',
    },
    'auth.password': {
      AppLang.uz: 'Parol',
      AppLang.ru: 'Пароль',
      AppLang.en: 'Password',
    },
    'auth.welcome_title': {
      AppLang.uz: 'ProHome’ga xush kelibsiz',
      AppLang.ru: 'Добро пожаловать в ProHome',
      AppLang.en: 'Welcome to ProHome',
    },
    'auth.phone_number': {
      AppLang.uz: 'Telefon raqami',
      AppLang.ru: 'Номер телефона',
      AppLang.en: 'Phone number',
    },
    'auth.login_with_password': {
      AppLang.uz: 'Parol bilan kirish',
      AppLang.ru: 'Войти по паролю',
      AppLang.en: 'Sign in with password',
    },
    'auth.login_with_otp': {
      AppLang.uz: 'SMS-kod bilan kirish',
      AppLang.ru: 'Войти по SMS',
      AppLang.en: 'Sign in with SMS',
    },
    'auth.first_name': {
      AppLang.uz: 'Ism',
      AppLang.ru: 'Имя',
      AppLang.en: 'First name',
    },
    'auth.last_name': {
      AppLang.uz: 'Familiya',
      AppLang.ru: 'Фамилия',
      AppLang.en: 'Last name',
    },
    'auth.need_login': {
      AppLang.uz: 'Bu bo‘lim uchun tizimga kiring',
      AppLang.ru: 'Войдите, чтобы продолжить',
      AppLang.en: 'Sign in to continue',
    },
    'auth.no_account': {
      AppLang.uz: 'Hisobingiz yo‘qmi?',
      AppLang.ru: 'Нет аккаунта?',
      AppLang.en: 'No account yet?',
    },
    'auth.has_account': {
      AppLang.uz: 'Hisobingiz bormi?',
      AppLang.ru: 'Уже есть аккаунт?',
      AppLang.en: 'Already have an account?',
    },
    'auth.register_subtitle': {
      AppLang.uz: 'Hisob yaratish uchun ma’lumotlaringizni kiriting',
      AppLang.ru: 'Введите свои данные, чтобы создать аккаунт',
      AppLang.en: 'Enter your details to create an account',
    },
    'auth.password_optional': {
      AppLang.uz: 'Parol (ixtiyoriy)',
      AppLang.ru: 'Пароль (необязательно)',
      AppLang.en: 'Password (optional)',
    },
    'auth.enter_password': {
      AppLang.uz: 'Parolni kiriting',
      AppLang.ru: 'Введите пароль',
      AppLang.en: 'Enter your password',
    },
    'auth.enter_phone_full': {
      AppLang.uz: 'Telefon raqamini to‘liq kiriting',
      AppLang.ru: 'Введите номер телефона полностью',
      AppLang.en: 'Enter your full phone number',
    },
    'auth.enter_otp_6digits': {
      AppLang.uz: '6 xonali kodni to‘liq kiriting',
      AppLang.ru: 'Введите 6-значный код подтверждения',
      AppLang.en: 'Enter the 6-digit confirmation code',
    },
    'auth.enter_name': {
      AppLang.uz: 'Ismingizni kiriting',
      AppLang.ru: 'Введите ваше имя',
      AppLang.en: 'Enter your name',
    },
    'register_flow.create_account_title': {
      AppLang.uz: 'Hisob yaratish',
      AppLang.ru: 'Создание аккаунта',
      AppLang.en: 'Create account',
    },
    'register_flow.create_account_subtitle': {
      AppLang.uz:
          'ProHome imkoniyatlaridan to‘liq foydalanish uchun ro‘yxatdan o‘ting',
      AppLang.ru:
          'Зарегистрируйтесь, чтобы использовать все возможности ProHome',
      AppLang.en: 'Sign up to use all of ProHome’s features',
    },
    'register_flow.send_code': {
      AppLang.uz: 'Kod yuborish',
      AppLang.ru: 'Отправить код',
      AppLang.en: 'Send code',
    },
    'register_flow.otp_subtitle': {
      AppLang.uz:
          '{phone} raqamiga yuborilgan 6 xonali tasdiqlash kodini kiriting',
      AppLang.ru:
          'Введите 6-значный код подтверждения, отправленный на номер {phone}',
      AppLang.en: 'Enter the 6-digit confirmation code sent to {phone}',
    },
    'register_flow.resend_code_timer': {
      AppLang.uz: 'Kodni qayta yuborish (00:{sec})',
      AppLang.ru: 'Отправить код снова (00:{sec})',
      AppLang.en: 'Resend code (00:{sec})',
    },
    'register_flow.info_title': {
      AppLang.uz: 'Ma’lumotlaringiz',
      AppLang.ru: 'Ваши данные',
      AppLang.en: 'Your information',
    },
    'register_flow.info_subtitle': {
      AppLang.uz: 'Ism va familiyangizni kiriting',
      AppLang.ru: 'Введите ваше имя и фамилию',
      AppLang.en: 'Enter your first and last name',
    },
    'register_flow.security_title': {
      AppLang.uz: 'Xavfsizlik',
      AppLang.ru: 'Безопасность',
      AppLang.en: 'Security',
    },
    'register_flow.security_subtitle': {
      AppLang.uz: 'Hisobingizni parol bilan himoyalashingiz mumkin (ixtiyoriy)',
      AppLang.ru: 'Вы можете защитить аккаунт паролем (необязательно)',
      AppLang.en: 'You can protect your account with a password (optional)',
    },
    'register_flow.password_hint': {
      AppLang.uz: 'Parol (kamida 8 ta belgi)',
      AppLang.ru: 'Пароль (минимум 8 символов)',
      AppLang.en: 'Password (at least 8 characters)',
    },
    'auth.guest': {
      AppLang.uz: 'Mehmon',
      AppLang.ru: 'Гость',
      AppLang.en: 'Guest',
    },
    'auth.forgot_password': {
      AppLang.uz: 'Parolni unutdingizmi?',
      AppLang.ru: 'Забыли пароль?',
      AppLang.en: 'Forgot password?',
    },
    'auth.reset_password_title': {
      AppLang.uz: 'Parolni tiklash',
      AppLang.ru: 'Восстановление пароля',
      AppLang.en: 'Reset password',
    },
    'auth.reset_password_subtitle': {
      AppLang.uz:
          'Telefon raqamingizga yuborilgan kod tasdiqlangandan so‘ng yangi parol o‘rnatasiz',
      AppLang.ru:
          'После подтверждения кода, отправленного на ваш номер, вы установите новый пароль',
      AppLang.en:
          'After confirming the code sent to your number, set a new password',
    },
    'auth.new_password': {
      AppLang.uz: 'Yangi parol',
      AppLang.ru: 'Новый пароль',
      AppLang.en: 'New password',
    },
    'auth.confirm_password': {
      AppLang.uz: 'Parolni takrorlang',
      AppLang.ru: 'Повторите пароль',
      AppLang.en: 'Confirm password',
    },
    'auth.reset_password_action': {
      AppLang.uz: 'Parolni saqlash',
      AppLang.ru: 'Сохранить пароль',
      AppLang.en: 'Save password',
    },
    'auth.reset_password_success': {
      AppLang.uz: 'Parolingiz muvaffaqiyatli yangilandi',
      AppLang.ru: 'Пароль успешно обновлён',
      AppLang.en: 'Your password has been updated',
    },
    'auth.password_too_short': {
      AppLang.uz: 'Parol kamida 8 belgidan iborat bo‘lishi kerak',
      AppLang.ru: 'Пароль должен содержать минимум 8 символов',
      AppLang.en: 'Password must be at least 8 characters',
    },
    'auth.passwords_dont_match': {
      AppLang.uz: 'Parollar bir xil emas',
      AppLang.ru: 'Пароли не совпадают',
      AppLang.en: 'Passwords do not match',
    },
    'auth.enter_phone_first': {
      AppLang.uz: 'Avval telefon raqamini to‘liq kiriting',
      AppLang.ru: 'Сначала введите номер телефона полностью',
      AppLang.en: 'Enter your full phone number first',
    },
    'auth.telegram_code_title': {
      AppLang.uz: 'Telegram orqali kirish',
      AppLang.ru: 'Вход через Telegram',
      AppLang.en: 'Sign in via Telegram',
    },
    'auth.telegram_code_subtitle': {
      AppLang.uz:
          'Botimizga yozib, tasdiqlash kodini olasiz, so‘ng uni shu yerga kiriting',
      AppLang.ru:
          'Напишите нашему боту, чтобы получить код подтверждения, затем введите его здесь',
      AppLang.en:
          'Message our bot to get a confirmation code, then enter it here',
    },
    'auth.telegram_open_bot': {
      AppLang.uz: 'Bot bilan chat ochish',
      AppLang.ru: 'Открыть чат с ботом',
      AppLang.en: 'Open bot chat',
    },
    'auth.telegram_code_hint': {
      AppLang.uz: 'Kodni kiriting',
      AppLang.ru: 'Введите код',
      AppLang.en: 'Enter code',
    },

    'profile.become_master': {
      AppLang.uz: 'Usta bo‘lish',
      AppLang.ru: 'Стать мастером',
      AppLang.en: 'Become a pro',
    },
    'become_master.photo_title': {
      AppLang.uz: 'Profil rasmi',
      AppLang.ru: 'Фото профиля',
      AppLang.en: 'Profile photo',
    },
    'become_master.photo_hint': {
      AppLang.uz: 'Yuzingiz aniq ko‘ringan rasm — mijozlar ishonchi uchun',
      AppLang.ru: 'Фото, где хорошо видно лицо, — для доверия клиентов',
      AppLang.en: 'A clear photo of your face helps clients trust you',
    },
    'become_master.photo_change': {
      AppLang.uz: 'Rasmni almashtirish',
      AppLang.ru: 'Изменить фото',
      AppLang.en: 'Change photo',
    },
    'become_master.photo_required': {
      AppLang.uz: 'Profil rasmini qo‘shing',
      AppLang.ru: 'Добавьте фото профиля',
      AppLang.en: 'Add a profile photo',
    },
    'become_master.already_master': {
      AppLang.uz: 'Siz allaqachon usta sifatida ro‘yxatdan o‘tgansiz.',
      AppLang.ru: 'Вы уже зарегистрированы как мастер.',
      AppLang.en: 'You are already registered as a pro.',
    },
    'home.my_master_profile_short': {
      AppLang.uz: 'Usta profilim',
      AppLang.ru: 'Мой профиль',
      AppLang.en: 'My pro profile',
    },
    'profile.my_master_profile': {
      AppLang.uz: 'Mening usta profilim',
      AppLang.ru: 'Мой профиль мастера',
      AppLang.en: 'My pro profile',
    },
    'profile.my_listings': {
      AppLang.uz: 'Mening e’lonlarim',
      AppLang.ru: 'Мои объявления',
      AppLang.en: 'My listings',
    },
    'profile.notifications': {
      AppLang.uz: 'Bildirishnomalar',
      AppLang.ru: 'Уведомления',
      AppLang.en: 'Notifications',
    },
    'notif.mark_all_read': {
      AppLang.uz: 'Hammasi o‘qildi',
      AppLang.ru: 'Прочитать все',
      AppLang.en: 'Mark all read',
    },
    'notif.empty': {
      AppLang.uz: 'Yangi bildirishnomalar yo‘q',
      AppLang.ru: 'Новых уведомлений нет',
      AppLang.en: 'No notifications yet',
    },
    'profile.language': {
      AppLang.uz: 'Til',
      AppLang.ru: 'Язык',
      AppLang.en: 'Language',
    },
    'profile.currency': {
      AppLang.uz: 'Valyuta',
      AppLang.ru: 'Валюта',
      AppLang.en: 'Currency',
    },
    'profile.theme': {
      AppLang.uz: 'Mavzu',
      AppLang.ru: 'Тема',
      AppLang.en: 'Theme',
    },
    'profile.theme_system': {
      AppLang.uz: 'Tizim',
      AppLang.ru: 'Система',
      AppLang.en: 'System',
    },
    'profile.theme_light': {
      AppLang.uz: 'Yorug‘',
      AppLang.ru: 'Светлая',
      AppLang.en: 'Light',
    },
    'profile.theme_dark': {
      AppLang.uz: 'Tungi',
      AppLang.ru: 'Тёмная',
      AppLang.en: 'Dark',
    },
    'profile.edit': {
      AppLang.uz: 'Profilni tahrirlash',
      AppLang.ru: 'Редактировать профиль',
      AppLang.en: 'Edit profile',
    },
    'profile.feedback': {
      AppLang.uz: 'Telegram hamjamiyat',
      AppLang.ru: 'Сообщество в Telegram',
      AppLang.en: 'Telegram community',
    },
    'profile.privacy': {
      AppLang.uz: 'Maxfiylik siyosati',
      AppLang.ru: 'Политика конфиденциальности',
      AppLang.en: 'Privacy Policy',
    },
    'profile.terms': {
      AppLang.uz: 'Foydalanish qoidalari',
      AppLang.ru: 'Условия использования',
      AppLang.en: 'Terms of Use',
    },
    'profile.about': {
      AppLang.uz: 'Ilova haqida',
      AppLang.ru: 'О приложении',
      AppLang.en: 'About',
    },
    'profile.delete_account': {
      AppLang.uz: 'Hisobni o‘chirish',
      AppLang.ru: 'Удалить аккаунт',
      AppLang.en: 'Delete account',
    },
    'profile.delete_account_confirm': {
      AppLang.uz:
          'Haqiqatan ham hisobingizni butunlay o‘chirib tashlamoqchimisiz? Ushbu amal barcha ma’lumotlaringizni o‘chiradi va uni ortga qaytarib bo‘lmaydi.',
      AppLang.ru:
          'Вы уверены, что хотите удалить свой аккаунт? Это действие удалит все ваши данные и не может быть отменено.',
      AppLang.en:
          'Are you sure you want to permanently delete your account? This action will erase all your data and cannot be undone.',
    },

    'fav.empty': {
      AppLang.uz: 'Hali saqlangan e’lon yo‘q',
      AppLang.ru: 'Пока нет избранного',
      AppLang.en: 'Nothing saved yet',
    },
    'fav.empty_estates': {
      AppLang.uz: 'Saqlangan uy-joylar yo‘q',
      AppLang.ru: 'Нет сохранённой недвижимости',
      AppLang.en: 'No saved properties',
    },
    'fav.empty_masters': {
      AppLang.uz: 'Saqlangan ustalar yo‘q',
      AppLang.ru: 'Нет сохранённых мастеров',
      AppLang.en: 'No saved specialists',
    },
    'fav.empty_jobs': {
      AppLang.uz: 'Saqlangan ish e’lonlari yo‘q',
      AppLang.ru: 'Нет сохранённых вакансий',
      AppLang.en: 'No saved jobs',
    },
    'fav.explore_estates': {
      AppLang.uz: 'E’lonlarni ko‘rish',
      AppLang.ru: 'Смотреть объявления',
      AppLang.en: 'Browse properties',
    },
    'fav.explore_masters': {
      AppLang.uz: 'Ustalarni topish',
      AppLang.ru: 'Найти мастеров',
      AppLang.en: 'Find specialists',
    },
    'fav.explore_jobs': {
      AppLang.uz: 'Ishlarni ko‘rish',
      AppLang.ru: 'Смотреть вакансии',
      AppLang.en: 'Browse jobs',
    },
    'fav.added': {
      AppLang.uz: 'Saqlanganlarga qo‘shildi',
      AppLang.ru: 'Добавлено в избранное',
      AppLang.en: 'Added to saved',
    },
    'fav.removed': {
      AppLang.uz: 'Saqlanganlardan olib tashlandi',
      AppLang.ru: 'Удалено из избранного',
      AppLang.en: 'Removed from saved',
    },
    'fav.add_action': {
      AppLang.uz: 'Saqlanganlarga qo‘shish',
      AppLang.ru: 'Добавить в избранное',
      AppLang.en: 'Add to saved',
    },
    'fav.remove_action': {
      AppLang.uz: 'Saqlanganlardan olib tashlash',
      AppLang.ru: 'Удалить из избранного',
      AppLang.en: 'Remove from saved',
    },

    'search.empty_estates': {
      AppLang.uz: 'Mos keluvchi uy-joylar topilmadi',
      AppLang.ru: 'Подходящих объектов не найдено',
      AppLang.en: 'No matching properties found',
    },
    'search.empty_masters': {
      AppLang.uz: 'Mos keluvchi ustalar topilmadi',
      AppLang.ru: 'Подходящих мастеров не найдено',
      AppLang.en: 'No matching specialists found',
    },
    'search.empty_jobs': {
      AppLang.uz: 'Mos keluvchi ishlar topilmadi',
      AppLang.ru: 'Подходящих вакансий не найдено',
      AppLang.en: 'No matching jobs found',
    },
    'search.try_different': {
      AppLang.uz: 'Boshqa so‘z yoki filtrlarni sinab ko‘ring',
      AppLang.ru: 'Попробуйте изменить запрос или фильтры',
      AppLang.en: 'Try different keywords or filters',
    },

    'chat.empty': {
      AppLang.uz: 'Suhbatlar yo‘q',
      AppLang.ru: 'Нет чатов',
      AppLang.en: 'No chats',
    },
    'chat.empty_thread': {
      AppLang.uz: 'Muloqotni boshlash uchun xabar yozing',
      AppLang.ru: 'Напишите сообщение, чтобы начать диалог',
      AppLang.en: 'Send a message to start the conversation',
    },
    'chat.message_hint': {
      AppLang.uz: 'Xabar yozing…',
      AppLang.ru: 'Сообщение…',
      AppLang.en: 'Message…',
    },
    'chat.photo': {AppLang.uz: 'Rasm', AppLang.ru: 'Фото', AppLang.en: 'Photo'},

    'market.title': {
      AppLang.uz: 'Bozor',
      AppLang.ru: 'Маркет',
      AppLang.en: 'Market',
    },
    'market.subtitle': {
      AppLang.uz: 'OLX, Uzum va boshqa manbalardan e’lonlar',
      AppLang.ru: 'Объявления из OLX, Uzum и др.',
      AppLang.en: 'Listings from OLX, Uzum & more',
    },
    'market.source_prohome': {
      AppLang.uz: 'ProHome',
      AppLang.ru: 'ProHome',
      AppLang.en: 'ProHome',
    },
    'market.source_olx': {
      AppLang.uz: 'OLX',
      AppLang.ru: 'OLX',
      AppLang.en: 'OLX',
    },
    'market.source_wenny': {
      AppLang.uz: 'Joymee / Wenny',
      AppLang.ru: 'Joymee / Wenny',
      AppLang.en: 'Joymee / Wenny',
    },
    'market.open_source': {
      AppLang.uz: 'Manbada ochish',
      AppLang.ru: 'Открыть в источнике',
      AppLang.en: 'Open in source',
    },

    'hero.detail': {
      AppLang.uz: 'Batafsil',
      AppLang.ru: 'Подробнее',
      AppLang.en: 'Details',
    },

    'become_master.title': {
      AppLang.uz: 'Usta bo‘ling',
      AppLang.ru: 'Стать мастером',
      AppLang.en: 'Become a pro',
    },
    'become_master.subtitle': {
      AppLang.uz:
          'Mijozlar sizni topsin — mutaxassisligingiz, tajribangiz va narxingizni kiriting.',
      AppLang.ru: 'Клиенты найдут вас — укажите специальность, опыт и цену.',
      AppLang.en:
          'Clients will find you — specify your specialty, experience and price.',
    },
    'become_master.enter_phone_valid': {
      AppLang.uz: 'Telefon raqamini to‘g‘ri kiriting',
      AppLang.ru: 'Введите корректный номер телефона',
      AppLang.en: 'Enter a valid phone number',
    },
    'become_master.enter_otp': {
      AppLang.uz: 'Tasdiqlash kodini kiriting',
      AppLang.ru: 'Введите код подтверждения',
      AppLang.en: 'Enter the confirmation code',
    },
    'become_master.enter_first_name': {
      AppLang.uz: 'Ismni kiriting',
      AppLang.ru: 'Введите имя',
      AppLang.en: 'Enter your first name',
    },
    'become_master.enter_last_name': {
      AppLang.uz: 'Familiyani kiriting',
      AppLang.ru: 'Введите фамилию',
      AppLang.en: 'Enter your last name',
    },
    'become_master.select_specialization': {
      AppLang.uz: 'Mutaxassislikni tanlang',
      AppLang.ru: 'Выберите специальность',
      AppLang.en: 'Select a specialization',
    },
    'become_master.enter_experience': {
      AppLang.uz: 'Tajribani (yil) kiriting',
      AppLang.ru: 'Укажите стаж (лет)',
      AppLang.en: 'Enter your experience (years)',
    },
    'become_master.select_skill': {
      AppLang.uz: 'Kamida bitta ko‘nikma tanlang',
      AppLang.ru: 'Выберите хотя бы один навык',
      AppLang.en: 'Select at least one skill',
    },
    'become_master.congrats_title': {
      AppLang.uz: 'Tabriklaymiz!',
      AppLang.ru: 'Поздравляем!',
      AppLang.en: 'Congratulations!',
    },
    'become_master.congrats_body': {
      AppLang.uz: 'Siz usta sifatida muvaffaqiyatli ro‘yxatdan o‘tdingiz.',
      AppLang.ru: 'Вы успешно зарегистрированы как мастер.',
      AppLang.en: 'You have successfully registered as a pro.',
    },
    'become_master.referral_code': {
      AppLang.uz: 'Taklif kodi (ixtiyoriy)',
      AppLang.ru: 'Реферальный код (необязательно)',
      AppLang.en: 'Referral code (optional)',
    },
    'become_master.experience_years': {
      AppLang.uz: 'Tajriba (yil)',
      AppLang.ru: 'Опыт (лет)',
      AppLang.en: 'Experience (years)',
    },
    'become_master.price_sum': {
      AppLang.uz: 'Narx (so‘m)',
      AppLang.ru: 'Цена (сум)',
      AppLang.en: 'Price (UZS)',
    },
    'become_master.specialization_field': {
      AppLang.uz: 'MUTAXASSISLIK YO‘NALISHI',
      AppLang.ru: 'НАПРАВЛЕНИЕ СПЕЦИАЛЬНОСТИ',
      AppLang.en: 'SPECIALIZATION FIELD',
    },
    'become_master.selected_profession': {
      AppLang.uz: 'Tanlangan kasb',
      AppLang.ru: 'Выбранная профессия',
      AppLang.en: 'Selected profession',
    },
    'become_master.select_direction': {
      AppLang.uz: 'Yo‘nalishni tanlang',
      AppLang.ru: 'Выберите направление',
      AppLang.en: 'Select a field',
    },
    'become_master.direction_example': {
      AppLang.uz: 'Masalan: Santexnika, Mebel, Elektr…',
      AppLang.ru: 'Например: Сантехника, Мебель, Электрика...',
      AppLang.en: 'E.g.: Plumbing, Furniture, Electrical...',
    },
    'become_master.profession_direction': {
      AppLang.uz: 'Kasb yo‘nalishi',
      AppLang.ru: 'Направление профессии',
      AppLang.en: 'Profession field',
    },
    'become_master.search_hint': {
      AppLang.uz: 'Qidirish…',
      AppLang.ru: 'Поиск...',
      AppLang.en: 'Search...',
    },
    'become_master.exact_skills_field': {
      AppLang.uz: 'ANIQ KO‘NIKMALAR',
      AppLang.ru: 'ТОЧНЫЕ НАВЫКИ',
      AppLang.en: 'EXACT SKILLS',
    },
    'become_master.select_at_least_one': {
      AppLang.uz: 'Kamida bittasini tanlang',
      AppLang.ru: 'Выберите хотя бы один',
      AppLang.en: 'Select at least one',
    },
    'become_master.selected_count': {
      AppLang.uz: '{n} ta',
      AppLang.ru: 'Выбрано: {n}',
      AppLang.en: '{n} selected',
    },
    'become_master.exact_skills_title': {
      AppLang.uz: 'Aniq ko‘nikmalar',
      AppLang.ru: 'Точные навыки',
      AppLang.en: 'Exact skills',
    },
    'become_master.exact_skills_hint': {
      AppLang.uz:
          'Ko‘nikmalarni tanlash uchun avval kasb yo‘nalishini belgilang',
      AppLang.ru: 'Чтобы выбрать навыки, сначала укажите направление профессии',
      AppLang.en: 'To select skills, first choose a profession field',
    },

    'add_listing.pick_image_failed': {
      AppLang.uz: 'Rasm tanlab bo‘lmadi',
      AppLang.ru: 'Не удалось выбрать изображение',
      AppLang.en: 'Could not pick an image',
    },
    'add_listing.enter_title': {
      AppLang.uz: 'Sarlavhani kiriting',
      AppLang.ru: 'Введите заголовок',
      AppLang.en: 'Enter a title',
    },
    'add_listing.enter_price': {
      AppLang.uz: 'Narxni kiriting',
      AppLang.ru: 'Введите цену',
      AppLang.en: 'Enter a price',
    },
    'add_listing.select_region': {
      AppLang.uz: 'Hududni tanlang',
      AppLang.ru: 'Выберите регион',
      AppLang.en: 'Select a region',
    },
    'add_listing.mark_point_required': {
      AppLang.uz: 'Xaritadan aniq joyni belgilang (majburiy)',
      AppLang.ru: 'Укажите точную точку на карте (обязательно)',
      AppLang.en: 'Mark the exact point on the map (required)',
    },
    'add_listing.enter_floor_valid': {
      AppLang.uz: 'Qavatni to‘g‘ri kiriting',
      AppLang.ru: 'Укажите этаж корректно',
      AppLang.en: 'Enter a valid floor number',
    },
    'add_listing.enter_total_floors_valid': {
      AppLang.uz: 'Jami qavatni to‘g‘ri kiriting',
      AppLang.ru: 'Укажите этажность корректно',
      AppLang.en: 'Enter a valid total floor count',
    },
    'add_listing.enter_area': {
      AppLang.uz: 'Maydonni kiriting',
      AppLang.ru: 'Введите площадь',
      AppLang.en: 'Enter the area',
    },
    'add_listing.enter_rooms': {
      AppLang.uz: 'Xonalar sonini kiriting',
      AppLang.ru: 'Укажите количество комнат',
      AppLang.en: 'Enter the number of rooms',
    },
    'add_listing.add_at_least_one_photo': {
      AppLang.uz: 'Kamida 1 ta rasm qo‘shing',
      AppLang.ru: 'Добавьте хотя бы 1 фото',
      AppLang.en: 'Add at least 1 photo',
    },
    'add_listing.posted_success': {
      AppLang.uz:
          'E’loningiz moderatsiyaga yuborildi. Tasdiqlangach hamma ko‘radi.',
      AppLang.ru:
          'Объявление отправлено на модерацию. После проверки его увидят все.',
      AppLang.en:
          'Your listing was sent for review. Everyone will see it once approved.',
    },
    'add_listing.deal_and_category': {
      AppLang.uz: 'Bitim va toifa',
      AppLang.ru: 'Сделка и категория',
      AppLang.en: 'Deal & category',
    },
    'filter.posted_by': {
      AppLang.uz: 'Kim joylashtirgan',
      AppLang.ru: 'Кто разместил',
      AppLang.en: 'Posted by',
    },
    'filter.only_new_buildings': {
      AppLang.uz: 'Faqat yangi binolar',
      AppLang.ru: 'Только новостройки',
      AppLang.en: 'New builds only',
    },
    'add_listing.posted_by': {
      AppLang.uz: 'Kim joylashtiryapti',
      AppLang.ru: 'Кто размещает',
      AppLang.en: 'Posted by',
    },
    'add_listing.posted_owner': {
      AppLang.uz: 'Egasi',
      AppLang.ru: 'Собственник',
      AppLang.en: 'Owner',
    },
    'add_listing.posted_realtor': {
      AppLang.uz: 'Rieltor',
      AppLang.ru: 'Риелтор',
      AppLang.en: 'Realtor',
    },
    'add_listing.building_condition': {
      AppLang.uz: 'Bino holati',
      AppLang.ru: 'Тип дома',
      AppLang.en: 'Building',
    },
    'add_listing.building_secondary': {
      AppLang.uz: 'Ikkilamchi',
      AppLang.ru: 'Вторичка',
      AppLang.en: 'Resale',
    },
    'add_listing.building_new': {
      AppLang.uz: 'Yangi bino',
      AppLang.ru: 'Новостройка',
      AppLang.en: 'New build',
    },
    'add_listing.property_category': {
      AppLang.uz: 'Ko‘chmas mulk toifasi',
      AppLang.ru: 'Категория недвижимости',
      AppLang.en: 'Property category',
    },
    'add_listing.address': {
      AppLang.uz: 'Manzil',
      AppLang.ru: 'Адрес',
      AppLang.en: 'Address',
    },
    'add_listing.exact_map_point': {
      AppLang.uz: 'Xaritadagi aniq nuqta *',
      AppLang.ru: 'Точная точка на карте *',
      AppLang.en: 'Exact point on the map *',
    },
    'add_listing.tap_to_pick_on_map': {
      AppLang.uz: 'Xaritadan tanlash uchun bosing',
      AppLang.ru: 'Нажмите, чтобы выбрать на карте',
      AppLang.en: 'Tap to pick a point on the map',
    },
    'add_listing.characteristics': {
      AppLang.uz: 'Xususiyatlari',
      AppLang.ru: 'Характеристики',
      AppLang.en: 'Characteristics',
    },
    'add_listing.area_sqm': {
      AppLang.uz: 'Maydon (m²)',
      AppLang.ru: 'Площадь (м²)',
      AppLang.en: 'Area (m²)',
    },
    'add_listing.rooms_count': {
      AppLang.uz: 'Xonalar soni',
      AppLang.ru: 'Количество комнат',
      AppLang.en: 'Number of rooms',
    },
    'add_listing.living_area_sqm': {
      AppLang.uz: 'Yashash maydoni (m²)',
      AppLang.ru: 'Жилая площадь (м²)',
      AppLang.en: 'Living area (m²)',
    },
    'add_listing.floor': {
      AppLang.uz: 'Qavat',
      AppLang.ru: 'Этаж',
      AppLang.en: 'Floor',
    },
    'add_listing.total_floors': {
      AppLang.uz: 'Jami qavat',
      AppLang.ru: 'Этажность',
      AppLang.en: 'Total floors',
    },
    'add_listing.plot_size_sotix': {
      AppLang.uz: 'Yer maydoni (sotix)',
      AppLang.ru: 'Площадь участка (сотки)',
      AppLang.en: 'Plot size (acres)',
    },
    'add_listing.amenities': {
      AppLang.uz: 'Qulayliklar',
      AppLang.ru: 'Удобства',
      AppLang.en: 'Amenities',
    },
    'add_listing.repair': {
      AppLang.uz: 'Ta’mir holati',
      AppLang.ru: 'Ремонт',
      AppLang.en: 'Renovation',
    },
    'add_listing.gas': {
      AppLang.uz: 'Gaz',
      AppLang.ru: 'Газ',
      AppLang.en: 'Gas',
    },
    'add_listing.heating': {
      AppLang.uz: 'Isitish tizimi',
      AppLang.ru: 'Отопление',
      AppLang.en: 'Heating',
    },
    'add_listing.water_supply': {
      AppLang.uz: 'Suv ta’minoti',
      AppLang.ru: 'Водоснабжение',
      AppLang.en: 'Water supply',
    },
    'add_listing.sewage': {
      AppLang.uz: 'Kanalizatsiya',
      AppLang.ru: 'Канализация',
      AppLang.en: 'Sewage',
    },
    'add_listing.electricity_supply': {
      AppLang.uz: 'Elektr ta’minoti',
      AppLang.ru: 'Электроснабжение',
      AppLang.en: 'Electricity supply',
    },
    'add_listing.parking': {
      AppLang.uz: 'Avtoturargoh',
      AppLang.ru: 'Парковка',
      AppLang.en: 'Parking',
    },
    'add_listing.building_type': {
      AppLang.uz: 'Uy turi',
      AppLang.ru: 'Тип дома',
      AppLang.en: 'Building type',
    },
    'add_listing.photos': {
      AppLang.uz: 'Rasmlar',
      AppLang.ru: 'Фото',
      AppLang.en: 'Photos',
    },
    'add_listing.title_and_description': {
      AppLang.uz: 'Sarlavha va tavsif',
      AppLang.ru: 'Заголовок и описание',
      AppLang.en: 'Title & description',
    },
    'add_listing.title_field': {
      AppLang.uz: 'Sarlavha',
      AppLang.ru: 'Заголовок',
      AppLang.en: 'Title',
    },
    'add_listing.generate_description': {
      AppLang.uz: 'Qulayliklar asosida tavsif yaratish',
      AppLang.ru: 'Создать описание на основе удобств',
      AppLang.en: 'Generate description from amenities',
    },
    'add_listing.price_and_contact': {
      AppLang.uz: 'Narx va aloqa',
      AppLang.ru: 'Цена и контакты',
      AppLang.en: 'Price & contact',
    },
    'add_listing.currency': {
      AppLang.uz: 'Valyuta',
      AppLang.ru: 'Валюта',
      AppLang.en: 'Currency',
    },
    'add_listing.price_uzs': {
      AppLang.uz: 'Narx (so‘m)',
      AppLang.ru: 'Цена (сум)',
      AppLang.en: 'Price (UZS)',
    },
    'add_listing.price_note': {
      AppLang.uz: 'Narx izohi',
      AppLang.ru: 'Комментарий к цене',
      AppLang.en: 'Price note',
    },
    'add_listing.price_note_hint': {
      AppLang.uz: 'Masalan: Kelishiladi',
      AppLang.ru: 'Например: Торг уместен',
      AppLang.en: 'E.g. Negotiable',
    },
    'add_listing.price_usd': {
      AppLang.uz: 'Narx (USD)',
      AppLang.ru: 'Цена (USD)',
      AppLang.en: 'Price (USD)',
    },
    'add_listing.required_badge': {
      AppLang.uz: 'Majburiy',
      AppLang.ru: 'Обязательно',
      AppLang.en: 'Required',
    },
    'add_listing.add_photo': {
      AppLang.uz: 'Rasm qo‘shish',
      AppLang.ru: 'Добавить фото',
      AppLang.en: 'Add photo',
    },
    'add_listing.main_badge': {
      AppLang.uz: 'Asosiy',
      AppLang.ru: 'Главное',
      AppLang.en: 'Main',
    },
    'add_listing.add_short': {
      AppLang.uz: 'Qo‘shish',
      AppLang.ru: 'Добавить',
      AppLang.en: 'Add',
    },
    'add_listing.remove_photo': {
      AppLang.uz: 'Rasmni olib tashlash',
      AppLang.ru: 'Удалить фото',
      AppLang.en: 'Remove photo',
    },
    'add_listing.subtitle': {
      AppLang.uz:
          'Ma’lumotlarni to‘ldiring — e’loningiz moderatsiyadan so‘ng chop etiladi.',
      AppLang.ru:
          'Заполните данные — объявление будет размещено после модерации.',
      AppLang.en:
          'Fill in the details — your listing will be posted after moderation.',
    },

    'master.safe_advice_title': {
      AppLang.uz: 'Xavfsiz kelishuv maslahati',
      AppLang.ru: 'Совет по безопасной сделке',
      AppLang.en: 'Safe deal advice',
    },
    'master.safe_advice_body': {
      AppLang.uz:
          'Ish boshlashdan oldin xizmat haqi, muddat va materiallar bo‘yicha usta bilan to‘liq kelishib oling.',
      AppLang.ru:
          'Перед началом работы договоритесь с мастером об оплате, сроках и материалах.',
      AppLang.en:
          'Before starting work, agree with the pro on payment, timeline and materials.',
    },
    'master.free_status_free': {
      AppLang.uz: 'Hozir buyurtmalar uchun bo‘shman',
      AppLang.ru: 'Свободен для заказов',
      AppLang.en: 'Available for orders',
    },
    'master.free_status_busy': {
      AppLang.uz: 'Hozir bandman',
      AppLang.ru: 'Занят',
      AppLang.en: 'Busy',
    },
    'master.profile_subtitle': {
      AppLang.uz: 'Mijozlar profilingizda shu holatni ko‘rishadi',
      AppLang.ru: 'Клиенты увидят этот статус в вашем профиле',
      AppLang.en: 'Clients will see this status on your profile',
    },
    'master.photo_source': {
      AppLang.uz: 'Rasm manbasini tanlang',
      AppLang.ru: 'Выберите источник фото',
      AppLang.en: 'Choose photo source',
    },
    'master.add_work': {
      AppLang.uz: 'Rasm qo‘shish',
      AppLang.ru: 'Добавить фото',
      AppLang.en: 'Add photo',
    },
    'master.portfolio_empty': {
      AppLang.uz:
          'Qilgan ishlaringiz rasmlarini qo‘shing — mijozlar ko‘proq ishonadi',
      AppLang.ru: 'Добавьте фото своих работ — клиенты будут больше доверять',
      AppLang.en: 'Add photos of your work — clients will trust you more',
    },
    'master.delete_work_q': {
      AppLang.uz: 'Bu rasmni o‘chirasizmi?',
      AppLang.ru: 'Удалить это фото?',
      AppLang.en: 'Delete this photo?',
    },
    'master.delete': {
      AppLang.uz: 'O‘chirish',
      AppLang.ru: 'Удалить',
      AppLang.en: 'Delete',
    },

    'profile.about_version': {
      AppLang.uz: 'Versiya {version} (Build {build})',
      AppLang.ru: 'Версия {version} (Сборка {build})',
      AppLang.en: 'Version {version} (Build {build})',
    },

    'news.read_minutes': {
      AppLang.uz: '{minutes} daqiqa o‘qish',
      AppLang.ru: '{minutes} мин чтения',
      AppLang.en: '{minutes} min read',
    },
    'news.share_button': {
      AppLang.uz: 'Ushbu maqolani ulashish',
      AppLang.ru: 'Поделиться этой статьей',
      AppLang.en: 'Share this article',
    },

    'filter.available': {
      AppLang.uz: 'Sotuvda',
      AppLang.ru: 'В продаже',
      AppLang.en: 'For sale',
    },
    'filter.unavailable': {
      AppLang.uz: 'Band',
      AppLang.ru: 'Занято',
      AppLang.en: 'Unavailable',
    },
    'room.block_label': {
      AppLang.uz: 'Blok',
      AppLang.ru: 'Блок',
      AppLang.en: 'Block',
    },
    'room.status_label': {
      AppLang.uz: 'Holati',
      AppLang.ru: 'Статус',
      AppLang.en: 'Status',
    },
    'room.on_sale': {
      AppLang.uz: 'Sotuvda',
      AppLang.ru: 'В продаже',
      AppLang.en: 'On sale',
    },
    'room.reserved': {
      AppLang.uz: 'Band',
      AppLang.ru: 'Забронировано',
      AppLang.en: 'Reserved',
    },
    'room.unit_label': {
      AppLang.uz: 'Xonadon',
      AppLang.ru: 'Квартира',
      AppLang.en: 'Unit',
    },

    'job.negotiable': {
      AppLang.uz: 'Kelishilgan',
      AppLang.ru: 'Договорная',
      AppLang.en: 'Negotiable',
    },

    'search.recent_searches': {
      AppLang.uz: 'Oxirgi qidiruvlar',
      AppLang.ru: 'Последние поиски',
      AppLang.en: 'Recent searches',
    },
    'search.clear_history': {
      AppLang.uz: 'Tozalash',
      AppLang.ru: 'Очистить',
      AppLang.en: 'Clear',
    },
    'search.popular_tags': {
      AppLang.uz: 'Ommabop qidiruvlar',
      AppLang.ru: 'Популярные запросы',
      AppLang.en: 'Popular searches',
    },

    'mortgage.title': {
      AppLang.uz: 'Ipoteka kalkulyatori',
      AppLang.ru: 'Ипотечный калькулятор',
      AppLang.en: 'Mortgage calculator',
    },
    'mortgage.entry_d': {
      AppLang.uz: 'Oylik to‘lov va to‘lov grafigi',
      AppLang.ru: 'Ежемесячный платёж и график',
      AppLang.en: 'Monthly payment and schedule',
    },
    'mortgage.monthly': {
      AppLang.uz: 'Oylik to‘lov',
      AppLang.ru: 'Ежемесячный платёж',
      AppLang.en: 'Monthly payment',
    },
    'mortgage.sum': {AppLang.uz: 'so‘m', AppLang.ru: 'сум', AppLang.en: 'UZS'},
    'mortgage.price': {
      AppLang.uz: 'Uy narxi',
      AppLang.ru: 'Стоимость жилья',
      AppLang.en: 'Property price',
    },
    'mortgage.down': {
      AppLang.uz: 'Boshlang‘ich to‘lov',
      AppLang.ru: 'Первоначальный взнос',
      AppLang.en: 'Down payment',
    },
    'mortgage.term': {
      AppLang.uz: 'Muddat',
      AppLang.ru: 'Срок',
      AppLang.en: 'Term',
    },
    'mortgage.years_n': {
      AppLang.uz: '{n} yil',
      AppLang.ru: '{n} г.',
      AppLang.en: '{n} yr',
    },
    'mortgage.rate': {
      AppLang.uz: 'Yillik foiz stavkasi',
      AppLang.ru: 'Годовая процентная ставка',
      AppLang.en: 'Annual interest rate',
    },
    'mortgage.loan': {
      AppLang.uz: 'Kredit summasi',
      AppLang.ru: 'Сумма кредита',
      AppLang.en: 'Loan amount',
    },
    'mortgage.overpay': {
      AppLang.uz: 'Ortiqcha to‘lov (foizlar)',
      AppLang.ru: 'Переплата (проценты)',
      AppLang.en: 'Total interest',
    },
    'mortgage.total': {
      AppLang.uz: 'Jami xarajat',
      AppLang.ru: 'Общая стоимость',
      AppLang.en: 'Total cost',
    },
    'mortgage.schedule': {
      AppLang.uz: 'To‘lov grafigi',
      AppLang.ru: 'График платежей',
      AppLang.en: 'Payment schedule',
    },
    'mortgage.principal_part': {
      AppLang.uz: 'Asosiy qarz',
      AppLang.ru: 'Основной долг',
      AppLang.en: 'Principal',
    },
    'mortgage.interest_part': {
      AppLang.uz: 'Foiz',
      AppLang.ru: 'Проценты',
      AppLang.en: 'Interest',
    },
    'mortgage.remaining': {
      AppLang.uz: 'Qoldiq',
      AppLang.ru: 'Остаток',
      AppLang.en: 'Balance',
    },
    'mortgage.rate_source': {
      AppLang.uz: 'Standart stavka: {bank} «{product}», {date} holatiga.',
      AppLang.ru: 'Ставка по умолчанию: {bank} «{product}» на {date}.',
      AppLang.en: 'Default rate: {bank} “{product}” as of {date}.',
    },
    'mortgage.disclaimer': {
      AppLang.uz: 'Hisob taxminiy. Aniq shartlarni bankdan so‘rang.',
      AppLang.ru: 'Расчёт приблизительный. Точные условия уточняйте в банке.',
      AppLang.en: 'This is an estimate. Ask your bank for exact terms.',
    },
    'mortgage.enter_price': {
      AppLang.uz: 'Hisoblash uchun uy narxini kiriting',
      AppLang.ru: 'Введите стоимость жилья для расчёта',
      AppLang.en: 'Enter the property price to calculate',
    },
    'mortgage.err_down': {
      AppLang.uz: 'Boshlang‘ich to‘lov uy narxidan katta bo‘lmasin',
      AppLang.ru: 'Взнос не может превышать стоимость жилья',
      AppLang.en: 'Down payment can’t exceed the price',
    },
    'mortgage.err_rate': {
      AppLang.uz: 'Foiz stavkasi 0 dan 100 gacha bo‘lsin',
      AppLang.ru: 'Ставка должна быть от 0 до 100',
      AppLang.en: 'Rate must be between 0 and 100',
    },
    'mortgage.err_price': {
      AppLang.uz: 'Uy narxi 1 trillion so‘mdan oshmasin',
      AppLang.ru: 'Стоимость не должна превышать 1 трлн сумов',
      AppLang.en: 'Price can’t exceed 1 trillion UZS',
    },
    'mortgage.err_failed': {
      AppLang.uz: 'Hisoblab bo‘lmadi',
      AppLang.ru: 'Не удалось рассчитать',
      AppLang.en: 'Couldn’t calculate',
    },
    'fav.empty_newbuilds': {
      AppLang.uz: 'Saqlangan yangi binolar yo‘q',
      AppLang.ru: 'Нет сохранённых новостроек',
      AppLang.en: 'No saved new builds',
    },
    'fav.explore_newbuilds': {
      AppLang.uz: 'Yangi binolarni ko‘rish',
      AppLang.ru: 'Смотреть новостройки',
      AppLang.en: 'Browse new builds',
    },
    'wallet.voucher': {
      AppLang.uz: 'Vaucher',
      AppLang.ru: 'Ваучер',
      AppLang.en: 'Voucher',
    },
    'wallet.referrals': {
      AppLang.uz: 'Taklif qilinganlar',
      AppLang.ru: 'Приглашённые',
      AppLang.en: 'Invited people',
    },
    'wallet.referrals_d': {
      AppLang.uz: 'Kodingiz bilan ro‘yxatdan o‘tganlar',
      AppLang.ru: 'Кто зарегистрировался по вашему коду',
      AppLang.en: 'People who signed up with your code',
    },
    'wallet.referrals_empty': {
      AppLang.uz: 'Kodingiz bilan hali hech kim ro‘yxatdan o‘tmagan',
      AppLang.ru: 'По вашему коду ещё никто не зарегистрировался',
      AppLang.en: 'No one has signed up with your code yet',
    },
    'wallet.referral_unnamed': {
      AppLang.uz: 'Foydalanuvchi',
      AppLang.ru: 'Пользователь',
      AppLang.en: 'User',
    },
    'login.telegram': {
      AppLang.uz: 'Telegram orqali kirish',
      AppLang.ru: 'Войти через Telegram',
      AppLang.en: 'Sign in via Telegram',
    },
  };
}
