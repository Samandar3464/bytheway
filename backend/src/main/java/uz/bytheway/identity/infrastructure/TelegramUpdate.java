package uz.bytheway.identity.infrastructure;

import com.fasterxml.jackson.annotation.JsonProperty;

/** Telegram xabarining kirish uchun kerakli qismi. */
record TelegramUpdate(@JsonProperty("update_id") long id, Message message) {

    record Message(Sender from, Chat chat, String text, Contact contact) {}

    record Sender(
            long id,
            @JsonProperty("first_name") String firstName,
            @JsonProperty("last_name") String lastName,
            @JsonProperty("language_code") String languageCode) {}

    record Chat(String type) {}

    record Contact(
            @JsonProperty("phone_number") String phoneNumber,
            @JsonProperty("user_id") Long userId) {}
}
