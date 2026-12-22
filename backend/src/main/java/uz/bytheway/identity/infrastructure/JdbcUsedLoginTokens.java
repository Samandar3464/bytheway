package uz.bytheway.identity.infrastructure;

import java.time.Instant;
import java.time.ZoneOffset;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;
import uz.bytheway.identity.application.UsedLoginTokens;

@Repository
class JdbcUsedLoginTokens implements UsedLoginTokens {

    private final JdbcClient jdbc;

    JdbcUsedLoginTokens(JdbcClient jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public boolean markUsed(String tokenHash, Instant now) {
        return jdbc.sql(
                                "insert into used_login_tokens (token_hash, used_at) values (?, ?)"
                                        + " on conflict do nothing")
                        .params(tokenHash, now.atOffset(ZoneOffset.UTC))
                        .update()
                == 1;
    }

    @Override
    public void deleteUsedBefore(Instant threshold) {
        jdbc.sql("delete from used_login_tokens where used_at < ?")
                .param(threshold.atOffset(ZoneOffset.UTC))
                .update();
    }
}
