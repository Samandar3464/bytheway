package uz.bytheway.identity.application;

import java.util.Optional;

/** Kirish boti. {@code chatId} foydalanuvchining Telegram ID'si bilan bir xil. */
public interface LoginBot {

    /** Bot hozir ishlamayotgan bo'lsa, bo'sh. */
    Optional<String> username();

    /** Xabar yetmagan bo'lsa {@code false}, masalan odam botni to'xtatib qo'ygan. */
    boolean send(String chatId, String text);

    /** Xabar ostida raqamni ulashish tugmasi chiqadi. */
    boolean askPhone(String chatId, String text, String buttonText);
}
