package uz.bytheway.feedback.domain;

import java.util.Collection;
import java.util.Map;
import java.util.UUID;
import uz.bytheway.feedback.RatingSummary;

public interface Ratings {

    /**
     * @return bu kelishuvni muallif oldin baholagan bo'lsa, {@code false}
     */
    boolean add(Rating rating);

    Map<UUID, RatingSummary> summarize(Collection<UUID> ratedIds);

    /** Kelishuv bo'yicha muallif qo'ygan ball. */
    Map<UUID, Integer> findScores(UUID authorId, Collection<UUID> bookingIds);
}
