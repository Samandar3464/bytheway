import type { Person } from '../../core/api/page';
import type { Status } from '../../core/ui/Badge';

export type ActionKind =
  | 'DRIVER_APPROVED'
  | 'DRIVER_REJECTED'
  | 'DRIVER_REVOKED'
  | 'USER_BLOCKED'
  | 'USER_UNBLOCKED'
  | 'PHOTO_REMOVED'
  | 'COMPLAINT_RESOLVED'
  | 'TRIP_CANCELLED'
  | 'RIDE_REQUEST_CANCELLED'
  | 'BOOKING_CANCELLED'
  | 'MODERATOR_APPOINTED'
  | 'MODERATOR_DISMISSED'
  | 'SETTING_CHANGED';

export interface AdminAction {
  id: string;
  action: ActionKind;
  admin: Person;
  /** Sozlama o'zgarganda bo'sh. */
  targetId: string | null;
  /** Kelishuv ikki odamga tegishli, sozlama esa hech kimga, ularda bo'sh. */
  person: Person | null;
  reason: string | null;
  /** Sozlamaning nomi, eski va yangi qiymati. */
  change: string | null;
  createdAt: string;
}

export const ACTIONS: Record<ActionKind, Status> = {
  DRIVER_APPROVED: { text: 'Haydovchini tasdiqladi', tone: 'success' },
  DRIVER_REJECTED: { text: 'Arizani rad etdi', tone: 'danger' },
  DRIVER_REVOKED: { text: 'Haydovchi ruxsatini qaytarib oldi', tone: 'danger' },
  USER_BLOCKED: { text: 'Blokladi', tone: 'danger' },
  USER_UNBLOCKED: { text: 'Blokdan chiqardi', tone: 'success' },
  PHOTO_REMOVED: { text: 'Profil rasmini olib tashladi', tone: 'danger' },
  COMPLAINT_RESOLVED: { text: 'Shikoyatni yopdi', tone: 'neutral' },
  TRIP_CANCELLED: { text: 'Safarni bekor qildi', tone: 'danger' },
  RIDE_REQUEST_CANCELLED: { text: "Yo'lovchi e'lonini yopdi", tone: 'danger' },
  BOOKING_CANCELLED: { text: 'Kelishuvni bekor qildi', tone: 'danger' },
  MODERATOR_APPOINTED: { text: 'Moderator tayinladi', tone: 'success' },
  MODERATOR_DISMISSED: { text: 'Moderatorlikdan oldi', tone: 'danger' },
  SETTING_CHANGED: { text: "Sozlamani o'zgartirdi", tone: 'waiting' },
};
