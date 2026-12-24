package uz.bytheway.feedback.domain;

import java.util.Collection;
import java.util.Map;
import java.util.UUID;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import uz.bytheway.feedback.RatingSummary;

public interface Ratings {

    /**
     * @return bu kelishuvni muallif oldin baholagan bo'lsa, {@code false}
     */
    boolean add(Rating rating);

    Map<UUID, RatingSummary> summarize(Collection<UUID> ratedIds);

    /** Odamga qo'yilgan baholar, eng yangisi birinchi. */
    Page<Rating> findReceived(UUID ratedId, Pageable pageable);

    /**
     * Hamma odamga qo'yilgan, balli {@code maxScore} dan oshmagan baholar, eng yangisi birinchi.
     */
    Page<Rating> findUpTo(int maxScore, Pageable pageable);

    /** Kelishuv bo'yicha muallif qo'ygan ball. */
    Map<UUID, Integer> findScores(UUID authorId, Collection<UUID> bookingIds);
}
