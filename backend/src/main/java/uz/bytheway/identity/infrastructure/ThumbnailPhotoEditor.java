package uz.bytheway.identity.infrastructure;

import java.awt.image.BufferedImage;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.util.Iterator;
import javax.imageio.ImageIO;
import javax.imageio.ImageReader;
import javax.imageio.stream.ImageInputStream;
import net.coobird.thumbnailator.Thumbnails;
import net.coobird.thumbnailator.geometry.Positions;
import org.springframework.stereotype.Component;
import uz.bytheway.identity.application.PhotoEditor;
import uz.bytheway.shared.BusinessException;
import uz.bytheway.shared.ImageFormat;

/** Rasm qayta chiziladi: burilishi to'g'rilanadi, EXIF esa yangi faylga o'tmaydi. */
@Component
class ThumbnailPhotoEditor implements PhotoEditor {

    private static final int SIDE = 512;
    private static final double QUALITY = 0.85;

    /** Kichik fayl ham ochilganda xotirani to'ldirishi mumkin, shuning uchun oldin o'lchanadi. */
    private static final long MAX_PIXELS = 16_000_000;

    @Override
    public byte[] toProfilePhoto(byte[] original) {
        if (ImageFormat.detect(original).isEmpty()) {
            throw unsupported();
        }
        try {
            requireReasonableSize(original);
            ByteArrayOutputStream photo = new ByteArrayOutputStream();
            Thumbnails.of(new ByteArrayInputStream(original))
                    .crop(Positions.CENTER)
                    .size(SIDE, SIDE)
                    .imageType(BufferedImage.TYPE_INT_RGB)
                    .outputFormat("jpg")
                    .outputQuality(QUALITY)
                    .toOutputStream(photo);
            return photo.toByteArray();
        } catch (IOException exception) {
            throw unsupported();
        }
    }

    private static void requireReasonableSize(byte[] original) throws IOException {
        try (ImageInputStream input =
                ImageIO.createImageInputStream(new ByteArrayInputStream(original))) {
            Iterator<ImageReader> readers = ImageIO.getImageReaders(input);
            if (!readers.hasNext()) {
                throw unsupported();
            }
            ImageReader reader = readers.next();
            try {
                reader.setInput(input);
                if ((long) reader.getWidth(0) * reader.getHeight(0) > MAX_PIXELS) {
                    throw new BusinessException(
                            BusinessException.Kind.INVALID,
                            "PHOTO_TOO_LARGE",
                            "Rasm o'lchami juda katta");
                }
            } finally {
                reader.dispose();
            }
        }
    }

    private static BusinessException unsupported() {
        return new BusinessException(
                BusinessException.Kind.INVALID,
                "PHOTO_FORMAT_UNSUPPORTED",
                "Faqat JPEG yoki PNG rasm qabul qilinadi");
    }
}
