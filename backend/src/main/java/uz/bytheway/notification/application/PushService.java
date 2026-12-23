package uz.bytheway.notification.application;

import java.util.List;
import java.util.Locale;
import java.util.UUID;
import org.springframework.context.MessageSource;
import org.springframework.context.event.EventListener;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import uz.bytheway.identity.IdentityApi;
import uz.bytheway.identity.UserBlocked;

@Service
public class PushService {

    private final PushDevices devices;
    private final PushGateway gateway;
    private final IdentityApi identity;
    private final MessageSource messages;

    PushService(
            PushDevices devices,
            PushGateway gateway,
            IdentityApi identity,
            MessageSource messages) {
        this.devices = devices;
        this.gateway = gateway;
        this.identity = identity;
        this.messages = messages;
    }

    /** Telefonga boshqa odam kirsa, u endi faqat yangi foydalanuvchining xabarlarini oladi. */
    public void register(UUID userId, String installationId) {
        devices.assign(installationId, userId);
    }

    /** Bloklash bilan bir tranzaksiyada: bloklangan telefonga xabar bormaydi. */
    @EventListener
    @Transactional(propagation = Propagation.MANDATORY)
    public void forget(UserBlocked event) {
        devices.removeAll(event.userId());
    }

    void send(UUID userId, Signal signal) {
        List<String> installations = devices.findByUser(userId);
        if (installations.isEmpty()) {
            return;
        }
        Locale language = identity.languageOf(userId);
        PushMessage message =
                new PushMessage(signal, messages.getMessage("push." + signal, null, language));
        for (String installationId : installations) {
            if (gateway.send(installationId, message) == PushGateway.Result.UNREGISTERED) {
                devices.remove(installationId);
            }
        }
    }
}
