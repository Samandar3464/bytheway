package uz.bytheway.driver.infrastructure;

import java.io.IOException;
import java.io.UncheckedIOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.UUID;
import org.springframework.stereotype.Component;
import uz.bytheway.driver.application.DocumentStorage;

/** Bitta server uchun yetarli. Server ko'paysa, S3 mos adapterga almashtiriladi. */
@Component
class LocalDocumentStorage implements DocumentStorage {

    private final Path root;

    LocalDocumentStorage(DriverProperties properties) {
        root = properties.documentsDir().toAbsolutePath().normalize();
        try {
            Files.createDirectories(root);
        } catch (IOException exception) {
            throw new UncheckedIOException(exception);
        }
    }

    @Override
    public String store(byte[] content) {
        String key = UUID.randomUUID().toString();
        try {
            Files.write(pathOf(key), content);
            return key;
        } catch (IOException exception) {
            throw new UncheckedIOException(exception);
        }
    }

    @Override
    public byte[] load(String key) {
        try {
            return Files.readAllBytes(pathOf(key));
        } catch (IOException exception) {
            throw new UncheckedIOException(exception);
        }
    }

    @Override
    public void delete(String key) {
        try {
            Files.deleteIfExists(pathOf(key));
        } catch (IOException exception) {
            throw new UncheckedIOException(exception);
        }
    }

    private Path pathOf(String key) {
        return root.resolve(UUID.fromString(key).toString());
    }
}
