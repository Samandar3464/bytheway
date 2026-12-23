package uz.bytheway.notification.application;

/** Matnda ism, narx va manzil bo'lmaydi: u qulflangan ekranda ham ko'rinadi. */
public record PushMessage(Signal signal, String text) {}
