package uz.bytheway.identity.infrastructure;

import java.util.List;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.context.SmartLifecycle;
import org.springframework.stereotype.Component;

/**
 * Yangi xabarlarni so'rab turadi. Telegram bitta botga bir vaqtda faqat bitta shunday so'rovga
 * ruxsat beradi, shuning uchun bitta kalit bilan bitta server ishlaydi.
 */
@Component
class TelegramUpdateLoop implements SmartLifecycle {

    private static final Logger log = LoggerFactory.getLogger(TelegramUpdateLoop.class);

    private final TelegramBotProperties properties;
    private final TelegramBotClient telegram;
    private final TelegramUpdateHandler handler;
    private volatile boolean running;
    private Thread worker;
    private long nextUpdate;

    TelegramUpdateLoop(
            TelegramBotProperties properties,
            TelegramBotClient telegram,
            TelegramUpdateHandler handler) {
        this.properties = properties;
        this.telegram = telegram;
        this.handler = handler;
    }

    @Override
    public void start() {
        if (!properties.enabled()) {
            log.warn("TELEGRAM_BOT_TOKEN berilmagan, hech kim kira olmaydi");
            return;
        }
        running = true;
        worker = Thread.ofVirtual().name("telegram-bot").start(this::run);
    }

    @Override
    public void stop() {
        running = false;
        if (worker != null) {
            worker.interrupt();
        }
    }

    @Override
    public boolean isRunning() {
        return running;
    }

    private void run() {
        while (running) {
            try {
                poll();
            } catch (TelegramApiException exception) {
                if (!running) {
                    return;
                }
                log.warn("Bot xabarlarini olib bo'lmadi. {}", exception.getMessage());
                pause();
            }
        }
    }

    private void poll() {
        if (telegram.username().isEmpty()) {
            telegram.loadUsername();
            log.info("Kirish boti ishga tushdi: @{}", telegram.username().orElseThrow());
        }
        List<TelegramUpdate> updates = telegram.updatesFrom(nextUpdate);
        for (TelegramUpdate update : updates) {
            nextUpdate = update.id() + 1;
            handle(update);
        }
    }

    /** Bitta buzuq xabar qolganlarini to'xtatib qo'ymaydi. */
    private void handle(TelegramUpdate update) {
        try {
            handler.handle(update);
        } catch (RuntimeException exception) {
            log.error("Bot xabari qayta ishlanmadi: {}", update.id(), exception);
        }
    }

    private void pause() {
        try {
            Thread.sleep(properties.retryDelay());
        } catch (InterruptedException exception) {
            Thread.currentThread().interrupt();
        }
    }
}
