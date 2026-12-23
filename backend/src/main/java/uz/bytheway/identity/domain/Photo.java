package uz.bytheway.identity.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import jakarta.persistence.Version;
import java.time.Instant;
import java.util.UUID;

/** O'zgarmaydi: yangi rasm yangi ID oladi, shuning uchun ilova uni cheklovsiz keshlaydi. */
@Entity
@Table(name = "photos")
public class Photo {

    @Id private UUID id;

    private byte[] content;

    @Column(name = "created_at")
    private Instant createdAt;

    @Version private Long version;

    protected Photo() {}

    public static Photo of(byte[] content, Instant now) {
        Photo photo = new Photo();
        photo.id = UUID.randomUUID();
        photo.content = content;
        photo.createdAt = now;
        return photo;
    }

    public UUID id() {
        return id;
    }

    public byte[] content() {
        return content;
    }
}
