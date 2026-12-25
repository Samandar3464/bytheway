package uz.bytheway.riderequest;

import java.util.UUID;

/**
 * @param releasedBy kelishuvni bekor qilgan haydovchi, unga bu yo'lovchi yana taklif qilinmaydi
 */
public record RideRequestReopened(UUID requestId, UUID passengerId, UUID releasedBy) {}
