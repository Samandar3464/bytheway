export const formatTime = (instant: string) =>
  new Date(instant).toLocaleString('ru-RU', { dateStyle: 'short', timeStyle: 'short' });

/** O'zbekiston raqami guruhlab yoziladi, boshqa davlatniki o'zgarmaydi. */
export const formatPhone = (phone: string) =>
  phone.replace(/^\+998(\d{2})(\d{3})(\d{2})(\d{2})$/, '+998 $1 $2 $3 $4');
