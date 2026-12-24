export interface Setting {
  name: string;
  value: number;
  min: number;
  max: number;
}

interface SettingText {
  title: string;
  unit: string;
  /** O'zgarsa, kimga qanday ta'sir qilishi. */
  effect: string;
  isWhole?: boolean;
}

const TEXTS: Record<string, SettingText> = {
  DRIVER_RADIUS_DEFAULT_KM: {
    title: 'Odatdagi radius',
    unit: 'km',
    effect: 'Haydovchi radius yozmasa, shu qiymat olinadi',
  },
  DRIVER_RADIUS_MIN_KM: {
    title: 'Eng kichik radius',
    unit: 'km',
    effect:
      "Haydovchi bundan kichik radius yoza olmaydi. Ilovadagi surgich hozircha 0,5–10 km bo'lib qoladi",
  },
  DRIVER_RADIUS_MAX_KM: {
    title: 'Eng katta radius',
    unit: 'km',
    effect:
      "Haydovchi bundan katta radius yoza olmaydi. Ilovadagi surgich hozircha 0,5–10 km bo'lib qoladi",
  },
  TIME_WINDOW_MINUTES: {
    title: 'Vaqt oynasi',
    unit: 'daqiqa',
    effect: "Yo'lovchi aytgan vaqtdan shuncha oldin yoki keyin kelgan mashina ham mos keladi",
  },
  OFFER_PLANNED_TRIP_MINUTES: {
    title: 'Taklif muddati, safar boshlanmagan',
    unit: 'daqiqa',
    effect: 'Shu vaqtda javob berilmasa, narx taklifi eskiradi',
  },
  OFFER_ACTIVE_TRIP_MINUTES: {
    title: "Taklif muddati, haydovchi yo'lda",
    unit: 'daqiqa',
    effect: 'Shu vaqtda javob berilmasa, narx taklifi eskiradi',
  },
  NO_SHOW_WAIT_MINUTES: {
    title: 'Kutish vaqti',
    unit: 'daqiqa',
    effect: "Haydovchi shuncha kutgandan keyin yo'lovchini kelmadi deb belgilay oladi",
  },
  MAP_USERS_ALERT: {
    title: 'Xarita ogohlantirishi',
    unit: 'kishi',
    effect:
      'Bir kunda shuncha kishi xarita ochsa, bosh administratorlarga Telegramdan xabar boradi',
    isWhole: true,
  },
};

/** Serverda yangi sozlama chiqsa, panel yangilanguncha u o'z nomi bilan ko'rinadi. */
export const textOf = (name: string): SettingText =>
  TEXTS[name] ?? { title: name, unit: '', effect: '' };

/** Jurnaldagi "NOMI: eski → yangi" yozuvi. */
export function describeChange(change: string) {
  const [name = '', values = ''] = change.split(': ');
  const { title, unit } = textOf(name);
  return `${title}: ${values} ${unit}`.trim();
}
