package uz.bytheway.notification.infrastructure;

import com.fasterxml.jackson.annotation.JsonProperty;
import java.net.URI;
import java.security.GeneralSecurityException;
import java.security.KeyFactory;
import java.security.PrivateKey;
import java.security.spec.PKCS8EncodedKeySpec;
import java.util.Base64;

/** Firebase konsolidan yuklangan kalit faylining kerakli maydonlari. */
record ServiceAccount(
        @JsonProperty("project_id") String projectId,
        @JsonProperty("client_email") String clientEmail,
        @JsonProperty("private_key") String privateKeyPem,
        @JsonProperty("token_uri") URI tokenUri) {

    PrivateKey privateKey() {
        String encoded = privateKeyPem.replaceAll("-----[A-Z ]+-----|\\s", "");
        try {
            return KeyFactory.getInstance("RSA")
                    .generatePrivate(new PKCS8EncodedKeySpec(Base64.getDecoder().decode(encoded)));
        } catch (GeneralSecurityException | IllegalArgumentException exception) {
            // Sabab ilova qilinmaydi: uning matnida kalit bo'lagi bo'lishi mumkin
            throw new IllegalStateException("Firebase kalit fayli buzilgan");
        }
    }

    /** Record'ning odatdagi matnida maxfiy kalit ko'rinib qolardi. */
    @Override
    public String toString() {
        return "ServiceAccount[" + projectId + "]";
    }
}
