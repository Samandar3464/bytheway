package uz.bytheway.driver.application;

import java.util.Arrays;
import java.util.HexFormat;
import java.util.Optional;

/** Rasm turi fayl nomi yoki sarlavhadan emas, uning birinchi baytlaridan aniqlanadi. */
public enum ImageFormat {
    JPEG("image/jpeg", "ffd8ff"),
    PNG("image/png", "89504e470d0a1a0a");

    private final String mediaType;
    private final byte[] signature;

    ImageFormat(String mediaType, String signatureHex) {
        this.mediaType = mediaType;
        this.signature = HexFormat.of().parseHex(signatureHex);
    }

    public static Optional<ImageFormat> detect(byte[] content) {
        return Arrays.stream(values()).filter(format -> format.matches(content)).findFirst();
    }

    public String mediaType() {
        return mediaType;
    }

    private boolean matches(byte[] content) {
        return content.length > signature.length
                && Arrays.equals(content, 0, signature.length, signature, 0, signature.length);
    }
}
