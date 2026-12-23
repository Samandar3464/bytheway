/** Ilovadagi kabi: "90 123 45 67" ham, "+998 90 123-45-67" ham bir xil ko'rinishga keladi. */
export function toFullPhone(input: string) {
  const digits = input.replace(/\D/g, '');
  const isLocal = digits.length === 9 && !input.trimStart().startsWith('+');
  return isLocal ? `+998${digits}` : `+${digits}`;
}
