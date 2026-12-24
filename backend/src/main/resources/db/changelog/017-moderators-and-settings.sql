--liquibase formatted sql

--changeset bytheway:017-moderator-role

alter table users
    drop constraint users_role_check,
    add constraint users_role_check check (role in ('USER', 'MODERATOR', 'ADMIN'));

create index users_administrators_idx on users (role) where role <> 'USER';

--changeset bytheway:017-setting-changes

alter table admin_actions
    alter column target_id drop not null,
    add column change varchar(200),
    drop constraint admin_actions_action_check,
    add constraint admin_actions_action_check check (action in (
        'DRIVER_APPROVED',
        'DRIVER_REJECTED',
        'DRIVER_REVOKED',
        'USER_BLOCKED',
        'USER_UNBLOCKED',
        'PHOTO_REMOVED',
        'COMPLAINT_RESOLVED',
        'TRIP_CANCELLED',
        'RIDE_REQUEST_CANCELLED',
        'BOOKING_CANCELLED',
        'MODERATOR_APPOINTED',
        'MODERATOR_DISMISSED',
        'SETTING_CHANGED'
    )),
    add constraint admin_actions_target_check
        check ((action = 'SETTING_CHANGED') = (target_id is null and change is not null));
