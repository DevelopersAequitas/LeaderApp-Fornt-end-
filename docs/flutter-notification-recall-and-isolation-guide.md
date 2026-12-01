# Flutter Integration Guide — Peers Global Member App & Leaders App
## Strict FCM Token Isolation, Notification Recall (`notification_recall`), & Form/Certification 3-Pulse Highlight

This guide documents the exact Flutter changes needed in **both** mobile apps to match the Laravel backend (`unity-app-new`):
1. **Peers Global Member App (Flutter)**
2. **Peers Global Leadership App (`LeaderApp-Fornt-end-`)**

---

## 1. Strict FCM Token & App Isolation Rules

Never share or cross-register push tokens between the two apps, even when the same user is logged into both apps on the same phone.

| App | Register Endpoint | Logout Cleanup Endpoint | Required Payload Fields |
|---|---|---|---|
| **Peers Global Member App** | `POST /api/v1/notifications/push-token` | Member logout endpoint | `token`, `platform`, `device_id`, `app_version` (backend tags `app = 'member'`) |
| **Leaders App** | `POST /api/leader/notifications/push-token` | `DELETE /api/leader/notifications/push-token` | `fcm_token` (or `token`), `platform`, `device_id`, `app_version`, `app: 'leader'` |

### Key Rules
- Always register/refresh the token on login **and** inside `FirebaseMessaging.instance.onTokenRefresh`.
- On **Leaders App** logout, always call `DELETE /api/leader/notifications/push-token` with `{ "fcm_token": currentToken }` before clearing the auth token.
- Member App notifications (`/api/v1/notifications`) automatically exclude Leadership notifications (`audience = 'leadership'`, `app = 'leader'`).
- Leaders App notifications (`/api/leader/notifications`) automatically exclude Member social notifications (`post_like`, `new_post`, `chat_message`, etc.).

---

## 2. Notification Recall (Revert from OS Tray + In-App Screen)

When a user unlikes a post in **Peers Global Member App** (or a pending leader request is withdrawn/resolved in **Leaders App**):
1. The backend soft-deletes the row from `app_notifications` so it disappears from the in-app Notification Screen and unread count.
2. The backend sends a **silent data-only** FCM message strictly to the target app's tokens:
   ```json
   {
     "type": "notification_recall",
     "recall_key": "post_like:<post_id>:<actor_id>:<recipient_id>",
     "app": "member"
   }
   ```

### Flutter Implementation (Both Apps)

#### Step A — Deterministic Notification ID Helper
Use a deterministic 32-bit FNV-1a hash (do **not** use Dart's `.hashCode`, which can vary across isolates/restarts):

```dart
int notificationIdFromKey(String key) {
  var hash = 0x811c9dc5;
  for (final unit in key.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7fffffff;
  }
  return hash;
}
```

#### Step B — Display Foreground/Local Notifications with `tag` & Deterministic ID
Whenever displaying a notification via `flutter_local_notifications` (the backend also sets `android.notification.tag = recall_key` and `apns-collapse-id = recall_key`):

```dart
final recallKey =
    (message.data['recall_key'] ?? message.data['dedupe_key'] ?? '').toString();

await localNotifications.show(
  recallKey.isNotEmpty ? notificationIdFromKey(recallKey) : message.hashCode,
  title,
  body,
  NotificationDetails(
    android: AndroidNotificationDetails(
      channelId,
      channelName,
      sound: const RawResourceAndroidNotificationSound('peers_woodblock'),
      tag: recallKey.isNotEmpty ? recallKey : null,
    ),
    iOS: DarwinNotificationDetails(
      sound: 'peers_woodblock.wav',
      threadIdentifier: recallKey.isNotEmpty ? recallKey : null,
    ),
  ),
  payload: jsonEncode(message.data),
);
```

#### Step C — Cancel OS Tray Notification on `notification_recall`
Handle `notification_recall` in **both** `FirebaseMessaging.onMessage` (foreground) and your top-level `@pragma('vm:entry-point')` `onBackgroundMessage` handler:

```dart
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (message.data['type'] == 'notification_recall') {
    final recallKey = (message.data['recall_key'] ?? '').toString();
    if (recallKey.isNotEmpty) {
      final plugin = FlutterLocalNotificationsPlugin();
      await plugin.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(),
        ),
      );
      await plugin.cancel(notificationIdFromKey(recallKey), tag: recallKey);
      await plugin.cancel(0, tag: recallKey); // Fallback if OS auto-displayed by tag
    }
    return;
  }
}
```

#### Step D — Sync In-App Notification Screen & Unread Badge
- **In foreground (`FirebaseMessaging.onMessage`):** When `message.data['type'] == 'notification_recall'`, remove the matching item from the notifications BLoC/state (or trigger a fresh fetch of `/api/v1/notifications` or `/api/leader/notifications`) and refresh the unread badge count.
- **On app resume (`AppLifecycleState.resumed`):** Trigger a silent refresh of the notification list and unread count so notifications recalled while backgrounded/closed are cleared immediately.

> **Platform Note (iOS):** If the user force-swipes the iOS app closed, iOS will not wake the app for background silent pushes. The in-app Notification Screen and unread count will still reflect the removal as soon as the app is opened.

---

## 3. Leaders App — Form/Certification Requests, Scores & 3-Pulse Highlight

When a member submits a Leadership or Entrepreneur Certification form:
- Backend dispatches `certification_submitted` to the **relative District Executive Director (DED)** (resolved via applicant's `circle_id`), **Country Director**, and **Super Admin**.
- Notification payload includes:
  - `screen`: `'/leader-activities'`
  - `category`: `'certifications'`
  - `approval_id` / `entity_id`: `<submission_uuid>`
  - `score`, `percentage`, `level`
- **Requests List (`GET /api/leader/pending-requests`):**
  - Returns `title`, `subtitle` (`Score: X · Y% · Level`), `badge_label` (`X pts (Y%)`), `details`, `score`, `percentage`, `level`, and `applicant_name`.
  - `LeaderActivityItemModel.fromJson` parses `applicant_name`, `details`, and `score`/`percentage` badge labels automatically.
- **Tap Navigation & 3-Pulse Highlight:**
  - `NotificationNavigator` routes `ActionCenterDestination` to `/leader-activities` with `approval_id` and `category`.
  - `LeaderActivitiesView` uses `NotificationListFocusController` + `NotificationHighlightWrapper` to scroll to the exact submission and pulse the highlight **3 times**.
