package uz.bytheway.identity.application;

import java.util.Collection;
import java.util.Locale;
import java.util.Map;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import uz.bytheway.identity.IdentityApi;
import uz.bytheway.identity.UserSummary;
import uz.bytheway.identity.domain.PersonalDetails;
import uz.bytheway.identity.domain.User;
import uz.bytheway.identity.domain.UserRepository;
import uz.bytheway.shared.BusinessException;

@Service
public class ProfileService implements IdentityApi {

    private final UserRepository users;

    ProfileService(UserRepository users) {
        this.users = users;
    }

    @Transactional(readOnly = true)
    public User get(UUID userId) {
        return find(userId);
    }

    @Transactional
    public User update(UUID userId, PersonalDetails details) {
        User user = find(userId);
        user.updateDetails(details);
        return user;
    }

    @Override
    @Transactional(readOnly = true)
    public Map<UUID, UserSummary> findUsers(Collection<UUID> ids) {
        return users.findAllById(ids).stream()
                .map(user ->
                        new UserSummary(user.id(), user.fullName(), user.phone(), user.photoId()))
                .collect(Collectors.toMap(UserSummary::id, Function.identity()));
    }

    @Override
    @Transactional(readOnly = true)
    public Locale languageOf(UUID userId) {
        return find(userId).language().locale();
    }

    private User find(UUID userId) {
        return users.findById(userId)
                .orElseThrow(() ->
                        new BusinessException(
                                BusinessException.Kind.NOT_FOUND,
                                "USER_NOT_FOUND",
                                "Foydalanuvchi topilmadi"));
    }
}
