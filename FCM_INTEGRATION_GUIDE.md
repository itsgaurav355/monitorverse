# Firebase Cloud Messaging (FCM) Integration for MonitorVerse
## Follow @gaurav.build for more 
This document explains how Firebase Cloud Messaging (FCM) has been integrated into your MonitorVerse app to receive notifications when new contact requests are submitted through your portfolio.

## 🚀 Features Implemented

- ✅ FCM service initialization and configuration
- ✅ Local notifications for foreground messages
- ✅ Background message handling
- ✅ Notification permissions for Android and iOS
- ✅ Test notification functionality
- ✅ Topic-based messaging support
- ✅ Device token management

## 📱 App Integration

### Dependencies Added
- `firebase_messaging: ^15.1.3`
- `flutter_local_notifications: ^18.0.1`

### Files Created/Modified
- `lib/services/fcm_service.dart` - Main FCM service
- `lib/utils/notification_test_helper.dart` - Testing utilities
- `lib/main.dart` - FCM initialization
- `android/app/src/main/AndroidManifest.xml` - Android permissions
- `ios/Runner/AppDelegate.swift` - iOS configuration
- `ios/Runner/Info.plist` - iOS permissions
- `android/app/src/main/res/values/colors.xml` - Notification colors

## 🔧 Setup Instructions

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Firebase Console Setup
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project: `my-porfolio-4a6f8`
3. Go to Project Settings > Cloud Messaging
4. Note your Server Key (for backend integration)

### 3. Test Notifications
1. Run the app: `flutter run`
2. Tap the notification icon (🔔) in the app bar
3. Copy the FCM token for backend integration
4. Send a test notification

## 🔗 Backend Integration

### Option 1: Firebase Admin SDK (Recommended)
Use the provided `backend_fcm_example.py` script:

```python
# Install dependencies
pip install firebase-admin

# Set up service account key
# Download from Firebase Console > Project Settings > Service Accounts

# Send notification when new contact is added
send_contact_notification("John Doe", "john@example.com", "Hello!")
```

### Option 2: HTTP API
Send notifications using Firebase's HTTP API:

```bash
curl -X POST https://fcm.googleapis.com/fcm/send \
  -H "Authorization: key=YOUR_SERVER_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "to": "DEVICE_FCM_TOKEN",
    "notification": {
      "title": "New Contact Request",
      "body": "You have received a new contact request from John Doe"
    },
    "data": {
      "type": "new_contact",
      "contact_name": "John Doe",
      "contact_email": "john@example.com"
    }
  }'
```

### Option 3: Topic-based Messaging
Send to all devices subscribed to a topic:

```python
# Subscribe device to topic
await fcmService.subscribeToTopic('new_contacts')

# Send to all subscribed devices
message = messaging.Message(
    notification=messaging.Notification(
        title="New Contact Request",
        body="You have received a new contact request"
    ),
    topic='new_contacts'
)
```

## 📋 Notification Types

### 1. New Contact Request
- **Title**: "New Contact Request"
- **Body**: "You have received a new contact request from [Name]"
- **Data**: Contact details (name, email, message)

### 2. Test Notification
- **Title**: "New Contact Request"
- **Body**: "You have received a new contact request from Test User"
- **Data**: Test data for verification

## 🎯 Integration with Portfolio Contact Form

### Webhook Integration
When someone submits your portfolio contact form, trigger a notification:

```python
def handle_contact_form_submission(form_data):
    # Save contact to database
    contact_id = save_contact(form_data)
    
    # Send notification
    send_contact_notification(
        contact_name=form_data['name'],
        contact_email=form_data['email'],
        contact_message=form_data['message']
    )
```

### Database Trigger
If using Firestore, set up a Cloud Function:

```javascript
exports.sendContactNotification = functions.firestore
    .document('contacts/{contactId}')
    .onCreate(async (snap, context) => {
        const contact = snap.data();
        
        // Send FCM notification
        const message = {
            notification: {
                title: 'New Contact Request',
                body: `You have received a new contact request from ${contact.name}`
            },
            data: {
                type: 'new_contact',
                contact_name: contact.name,
                contact_email: contact.email
            },
            topic: 'new_contacts'
        };
        
        return admin.messaging().send(message);
    });
```

## 🔍 Testing

### 1. Test Notification Button
- Open the app
- Tap the notification icon (🔔) in the app bar
- Tap "Send Test Notification"
- Verify notification appears

### 2. FCM Token Testing
- Copy the FCM token from the notification settings
- Use the backend script to send a test notification
- Verify the notification is received

### 3. Background Testing
- Send notification while app is in background
- Verify notification appears in system tray
- Tap notification to open app

## 🛠️ Troubleshooting

### Common Issues

1. **Notifications not appearing**
   - Check notification permissions
   - Verify FCM token is valid
   - Check Firebase project configuration

2. **Android notifications not showing**
   - Ensure `POST_NOTIFICATIONS` permission is granted
   - Check notification channel configuration
   - Verify `google-services.json` is up to date

3. **iOS notifications not working**
   - Check APNs certificates in Firebase Console
   - Verify iOS app configuration
   - Ensure proper entitlements

### Debug Steps

1. Check FCM token in app logs
2. Verify Firebase project settings
3. Test with Firebase Console messaging
4. Check device notification settings

## 📱 Platform-Specific Notes

### Android
- Requires `POST_NOTIFICATIONS` permission (API 33+)
- Uses notification channels for proper display
- Supports custom notification icons and colors

### iOS
- Requires APNs certificates in Firebase Console
- Needs proper entitlements for push notifications
- Background app refresh must be enabled

## 🔐 Security Considerations

1. **Server Key Protection**
   - Never expose server key in client-side code
   - Use Firebase Admin SDK for server-side operations
   - Implement proper authentication

2. **Token Management**
   - Store FCM tokens securely
   - Implement token refresh handling
   - Clean up invalid tokens

3. **Message Validation**
   - Validate notification data
   - Implement rate limiting
   - Sanitize user input

## 📈 Next Steps

1. **Set up your backend** using the provided Python script
2. **Integrate with your portfolio contact form**
3. **Test notifications** using the app's test functionality
4. **Deploy and monitor** notification delivery
5. **Add analytics** to track notification engagement

## 🆘 Support

If you encounter issues:
1. Check the Firebase Console for error logs
2. Verify all permissions are properly configured
3. Test with the provided backend script
4. Check device-specific notification settings

---

**Note**: Remember to replace placeholder values (FCM tokens, server keys) with your actual values before testing in production.
