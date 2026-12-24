package uz.bytheway.feedback.infrastructure;

import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.Collection;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.support.PageableExecutionUtils;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;
import uz.bytheway.feedback.RatingSummary;
import uz.bytheway.feedback.domain.Rating;
import uz.bytheway.feedback.domain.Ratings;

@Repository
class JdbcRatings implements Ratings {

    private final JdbcClient jdbc;

    JdbcRatings(JdbcClient jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public boolean add(Rating rating) {
        return jdbc.sql(
                                """
                                insert into ratings
                                    (booking_id, author_id, rated_id, score, comment, created_at)
                                values (:booking, :author, :rated, :score, :comment, :createdAt)
                                on conflict (booking_id, author_id) do nothing
                                """)
                        .param("booking", rating.bookingId())
                        .param("author", rating.authorId())
                        .param("rated", rating.ratedId())
                        .param("score", rating.score())
                        .param("comment", rating.comment())
                        .param("createdAt", rating.createdAt().atOffset(ZoneOffset.UTC))
                        .update()
                == 1;
    }

    @Override
    public Map<UUID, RatingSummary> summarize(Collection<UUID> ratedIds) {
        Map<UUID, RatingSummary> summaries = new HashMap<>();
        jdbc.sql(
                        """
                        select rated_id, round(avg(score), 1) as average, count(*) as total
                        from ratings where rated_id = any(:ids) group by rated_id
                        """)
                .param("ids", ratedIds.toArray(UUID[]::new))
                .query(row -> {
                    summaries.put(
                            row.getObject("rated_id", UUID.class),
                            new RatingSummary(row.getDouble("average"), row.getInt("total")));
                });
        return summaries;
    }

    @Override
    public Page<Rating> findReceived(UUID ratedId, Pageable pageable) {
        List<Rating> received =
                jdbc.sql(
                                """
                                select booking_id, author_id, rated_id, score, comment, created_at
                                from ratings where rated_id = :rated
                                order by created_at desc, booking_id
                                limit :size offset :offset
                                """)
                        .param("rated", ratedId)
                        .param("size", pageable.getPageSize())
                        .param("offset", pageable.getOffset())
                        .query((row, number) ->
                                new Rating(
                                        row.getObject("booking_id", UUID.class),
                                        row.getObject("author_id", UUID.class),
                                        row.getObject("rated_id", UUID.class),
                                        row.getInt("score"),
                                        row.getString("comment"),
                                        row.getObject("created_at", OffsetDateTime.class)
                                                .toInstant()))
                        .list();
        return PageableExecutionUtils.getPage(received, pageable, () -> countReceived(ratedId));
    }

    private long countReceived(UUID ratedId) {
        return jdbc.sql("select count(*) from ratings where rated_id = :rated")
                .param("rated", ratedId)
                .query(Long.class)
                .single();
    }

    @Override
    public Map<UUID, Integer> findScores(UUID authorId, Collection<UUID> bookingIds) {
        Map<UUID, Integer> scores = new HashMap<>();
        jdbc.sql(
                        """
                        select booking_id, score from ratings
                        where author_id = :author and booking_id = any(:ids)
                        """)
                .param("author", authorId)
                .param("ids", bookingIds.toArray(UUID[]::new))
                .query(row -> {
                    scores.put(row.getObject("booking_id", UUID.class), row.getInt("score"));
                });
        return scores;
    }
}
