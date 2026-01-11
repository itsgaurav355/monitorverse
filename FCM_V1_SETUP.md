# FCM v1 API Setup Guide - Universal Push Notifications
## Follow @gaurav.build for more 
## 🔧 **Complete Setup for FCM v1 API**

Since FCM Legacy API is disabled, we need to use FCM v1 API with a service account. This guide will walk you through setting up push notifications for **any website or application** using Firebase Cloud Messaging.

---

## 📋 **What is a Service Account JSON?**

A **Service Account JSON** is a credential file from Firebase that contains:
- `project_id`: Your Firebase project ID
- `private_key`: A private key for authentication
- `client_email`: Email address of the service account
- `type`: Always `"service_account"`
- Other metadata fields

This file allows your server (Next.js, Express, etc.) to authenticate with Firebase and send push notifications to mobile apps or web browsers.

**⚠️ Important:** Keep this file secret! Never commit it to Git or expose it publicly.

---

## 🚀 **Step-by-Step Setup**

### **Step 1: Get Service Account Key from Firebase**

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project (or create a new one)
3. Click the **gear icon** ⚙️ next to "Project Overview"
4. Select **"Project settings"**
5. Go to the **"Service accounts"** tab
6. Click **"Generate new private key"** button
7. A dialog will appear - click **"Generate key"**
8. A JSON file will be downloaded (e.g., `your-project-firebase-adminsdk-xxxxx.json`)

### **Step 2: Prepare the Service Account JSON**

The downloaded JSON file looks like this:
```json
{
  "type": "service_account",
  "project_id": "your-project-id",
  "private_key_id": "abc123...",
  "private_key": "-----BEGIN PRIVATE KEY-----\n...\n-----END PRIVATE KEY-----\n",
  "client_email": "firebase-adminsdk-xxxxx@your-project.iam.gserviceaccount.com",
  "client_id": "123456789",
  "auth_uri": "https://accounts.google.com/o/oauth2/auth",
  "token_uri": "https://oauth2.googleapis.com/token",
  "auth_provider_x509_cert_url": "https://www.googleapis.com/oauth2/v1/certs",
  "client_x509_cert_url": "https://www.googleapis.com/robot/v1/metadata/x509/..."
}
```

### **Step 3: Add Environment Variables**

Create or update your `.env.local` file in the project root:

```env
# Firebase Project ID
FCM_PROJECT_ID=your-project-id

# Service Account JSON as a single-line string
# Copy the ENTIRE JSON content and paste it here as one line
FCM_SERVICE_ACCOUNT_KEY={"type":"service_account","project_id":"your-project-id","private_key_id":"abc123...","private_key":"-----BEGIN PRIVATE KEY-----\n...\n-----END PRIVATE KEY-----\n","client_email":"firebase-adminsdk-xxxxx@your-project.iam.gserviceaccount.com",...}
```

**💡 Tip:** To convert the JSON file to a single line:
- **Windows PowerShell:**
  ```powershell
  (Get-Content path/to/your-service-account.json -Raw) -replace "`r`n", "" | Set-Content -Path temp.json
  ```
- **Mac/Linux:**
  ```bash
  cat your-service-account.json | tr -d '\n' > temp.json
  ```
- **Or manually:** Copy the entire JSON and remove all line breaks

**⚠️ Important Notes:**
- The `FCM_SERVICE_ACCOUNT_KEY` must be a **valid JSON string** (all on one line)
- Make sure `.env.local` is in your `.gitignore` (it should be by default)
- Never commit this file to version control
- For production, use your hosting platform's environment variable settings (Vercel, Netlify, etc.)

### **Step 4: Enable FCM API**

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Select your Firebase project
3. Go to **"APIs & Services"** > **"Library"**
4. Search for **"Firebase Cloud Messaging API"**
5. Click **"Enable"**

### **Step 5: Install Required Dependencies**

For Next.js projects:
```bash
npm install google-auth-library
```

For other Node.js projects:
```bash
npm install google-auth-library
```

---

## 🎯 **How It Works**

1. **Event occurs** on your website (form submission, order placed, user action, etc.)
2. **Server-side code** calls FCM v1 API with service account authentication
3. **FCM sends notification** to subscribed devices (via topic or token)
4. **Mobile app or web app** receives the push notification

---

## 💻 **Implementation Examples**

### **Example 1: Contact Form Notifications**

Send notifications when someone submits a contact form:

```typescript
// app/api/send-notification/route.ts (Next.js)
import { NextRequest, NextResponse } from 'next/server';
import { sendFCMNotificationToTopic } from '@/lib/fcm-service';

export async function POST(request: NextRequest) {
  try {
    const formData = await request.json();
    
    const notification = {
      title: "New Contact Form Submission",
      body: `${formData.name} sent a message`,
      data: {
        name: formData.name,
        email: formData.email,
        message: formData.message,
        timestamp: new Date().toISOString(),
        type: 'contact_form'
      }
    };

    const fcmResponse = await sendFCMNotificationToTopic(
      notification, 
      'contact_notifications' // Your topic name
    );
    
    return NextResponse.json({ 
      success: fcmResponse.success,
      message: fcmResponse.message 
    });
  } catch (error) {
    return NextResponse.json({ 
      success: false, 
      error: error instanceof Error ? error.message : 'Unknown error' 
    }, { status: 500 });
  }
}
```

### **Example 2: E-commerce Order Notifications**

Notify admins when a new order is placed:

```typescript
// After saving order to database
const notification = {
  title: "New Order Received",
  body: `Order #${orderId} - $${totalAmount}`,
  data: {
    orderId: orderId,
    customerName: customerName,
    totalAmount: totalAmount.toString(),
    timestamp: new Date().toISOString(),
    type: 'new_order',
    action: 'view_order'
  }
};

await sendFCMNotificationToTopic(notification, 'admin_orders');
```

### **Example 3: User Activity Notifications**

Send notifications for user-specific events:

```typescript
// Notify user about account activity
const notification = {
  title: "Security Alert",
  body: "New login detected from a new device",
  data: {
    userId: userId,
    device: deviceInfo,
    timestamp: new Date().toISOString(),
    type: 'security_alert',
    action: 'review_security'
  }
};

await sendFCMNotificationToTopic(notification, `user_${userId}`);
```

### **Example 4: Blog/Content Notifications**

Notify subscribers about new content:

```typescript
// When publishing a new blog post
const notification = {
  title: "New Article Published",
  body: post.title,
  data: {
    postId: post.id,
    author: post.author,
    category: post.category,
    timestamp: new Date().toISOString(),
    type: 'new_content',
    action: 'read_article'
  }
};

await sendFCMNotificationToTopic(notification, 'blog_subscribers');
```

### **Example 5: Express.js Server**

For non-Next.js applications:

```javascript
// server.js
const express = require('express');
const { sendFCMNotificationToTopic } = require('./lib/fcm-service');

const app = express();
app.use(express.json());

app.post('/api/notify', async (req, res) => {
  try {
    const { title, body, topic, data } = req.body;
    
    const result = await sendFCMNotificationToTopic(
      { title, body, data },
      topic || 'default_topic'
    );
    
    res.json(result);
  } catch (error) {
    res.status(500).json({ 
      success: false, 
      error: error.message 
    });
  }
});

app.listen(3000);
```

---

## 📱 **Mobile App Setup**

### **Flutter**

```dart
import 'package:firebase_messaging/firebase_messaging.dart';

// Initialize Firebase Messaging
FirebaseMessaging messaging = FirebaseMessaging.instance;

// Request permission (iOS)
NotificationSettings settings = await messaging.requestPermission(
  alert: true,
  badge: true,
  sound: true,
);

// Get FCM token
String? token = await messaging.getToken();
print('FCM Token: $token');

// Subscribe to topic
await messaging.subscribeToTopic('contact_notifications');
await messaging.subscribeToTopic('admin_orders');

// Handle foreground messages
FirebaseMessaging.onMessage.listen((RemoteMessage message) {
  print('Got a message whilst in the foreground!');
  print('Message data: ${message.data}');
  
  if (message.notification != null) {
    print('Message also contained a notification: ${message.notification}');
  }
});

// Handle background messages
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('Handling a background message: ${message.messageId}');
}
```

### **React Native**

```javascript
import messaging from '@react-native-firebase/messaging';

// Request permission (iOS)
const authStatus = await messaging().requestPermission();
const enabled =
  authStatus === messaging.AuthorizationStatus.AUTHORIZED ||
  authStatus === messaging.AuthorizationStatus.PROVISIONAL;

if (enabled) {
  console.log('Authorization status:', authStatus);
}

// Get FCM token
const token = await messaging().getToken();
console.log('FCM Token:', token);

// Subscribe to topic
await messaging().subscribeToTopic('contact_notifications');
await messaging().subscribeToTopic('admin_orders');

// Handle foreground messages
messaging().onMessage(async remoteMessage => {
  console.log('A new FCM message arrived!', JSON.stringify(remoteMessage));
});

// Handle background/quit state messages
messaging().setBackgroundMessageHandler(async remoteMessage => {
  console.log('Message handled in the background!', remoteMessage);
});
```

### **Web (JavaScript)**

```javascript
import { initializeApp } from 'firebase/app';
import { getMessaging, getToken, onMessage } from 'firebase/messaging';

// Initialize Firebase
const app = initializeApp(firebaseConfig);
const messaging = getMessaging(app);

// Request permission and get token
async function requestNotificationPermission() {
  try {
    const permission = await Notification.requestPermission();
    if (permission === 'granted') {
      const token = await getToken(messaging, {
        vapidKey: 'YOUR_VAPID_KEY' // Get from Firebase Console
      });
      console.log('FCM Token:', token);
      return token;
    }
  } catch (error) {
    console.error('Error getting token:', error);
  }
}

// Handle foreground messages
onMessage(messaging, (payload) => {
  console.log('Message received:', payload);
  // Show notification
  new Notification(payload.notification.title, {
    body: payload.notification.body,
    icon: '/icon.png'
  });
});
```

---

## 🔔 **Notification Delivery Methods**

### **1. Topic-Based Notifications** (Recommended for Broadcast)

Send to all devices subscribed to a topic:

```typescript
await sendFCMNotificationToTopic(
  {
    title: "Announcement",
    body: "Important update available"
  },
  'announcements' // Topic name
);
```

**Use cases:**
- Broadcast messages to all users
- Category-based notifications (e.g., "sports", "tech", "news")
- Admin notifications
- Public announcements

### **2. Token-Based Notifications** (For Individual Users)

Send to specific device tokens (requires storing tokens in your database):

```typescript
// You'll need to extend fcm-service.ts to support token-based sending
async function sendFCMNotificationToToken(
  notification: FCMNotification,
  token: string
): Promise<FCMResponse> {
  // Similar implementation but use 'token' instead of 'topic' in message payload
  const message = {
    message: {
      token: token, // Instead of topic
      notification: { ... },
      data: { ... }
    }
  };
  // ... rest of implementation
}
```

**Use cases:**
- User-specific notifications
- Personal messages
- Account alerts
- Transaction notifications

---

## 🔍 **Troubleshooting**

### Error: "FCM_SERVICE_ACCOUNT_KEY environment variable is not set"
- Make sure `.env.local` exists in the project root
- Verify the variable name is exactly `FCM_SERVICE_ACCOUNT_KEY`
- Restart your dev server after adding environment variables
- For production, check your hosting platform's environment variable settings

### Error: "FCM_SERVICE_ACCOUNT_KEY is not valid JSON"
- Check that the JSON is on a single line
- Verify all quotes are properly escaped
- Make sure there are no extra characters or line breaks
- Use a JSON validator to check the format

### Error: "Failed to get access token"
- Verify the service account JSON is correct
- Check that FCM API is enabled in Google Cloud Console
- Ensure the service account has proper permissions
- Verify the project ID matches your Firebase project

### Error: "FCM API error: 403 Forbidden"
- Ensure Firebase Cloud Messaging API is enabled
- Check that the service account has "Firebase Cloud Messaging Admin" role
- Verify you're using the correct project ID

### Notifications not received
- Verify your mobile/web app is subscribed to the correct topic
- Check that FCM is properly configured in your mobile app
- Test with Firebase Console's "Send test message" feature first
- Verify notification permissions are granted (especially on iOS)
- Check device token is valid and not expired

### Topic subscription issues
- Topic names must match exactly (case-sensitive)
- Topics can only contain lowercase letters, numbers, and hyphens/underscores
- Maximum topic name length is 100 characters
- Wait a few seconds after subscribing before sending messages

---

## ✅ **Testing**

### **1. Test via API Route**

```bash
curl -X POST http://localhost:3000/api/send-notification \
  -H "Content-Type: application/json" \
  -d '{
    "title": "Test Notification",
    "body": "This is a test message",
    "topic": "test_topic"
  }'
```

### **2. Test with Firebase Console**

1. Go to Firebase Console > Cloud Messaging
2. Click "Send test message"
3. Enter your FCM token or select a topic
4. Send a test notification

### **3. Verify in Your App**

1. Check server logs for success/error messages
2. Verify notification appears on your mobile/web app
3. Check notification data payload is correct
4. Test both foreground and background message handling

---

## 🎨 **Best Practices**

1. **Topic Naming**: Use descriptive, consistent topic names (e.g., `user_notifications`, `admin_alerts`, `content_updates`)

2. **Error Handling**: Always handle notification failures gracefully - don't let notification errors break your main functionality

3. **Rate Limiting**: Be mindful of FCM rate limits (no specific limit, but avoid spam)

4. **Data Payload**: Keep data payloads small and meaningful - FCM has a 4KB message limit

5. **Notification Content**: 
   - Keep titles short (40-50 characters)
   - Keep body text concise (100-200 characters)
   - Include actionable data in the `data` field

6. **Security**: 
   - Never expose service account keys in client-side code
   - Use environment variables for all sensitive data
   - Implement proper authentication for notification endpoints

7. **Testing**: Test notifications in both foreground and background states

---

## 📚 **Additional Resources**

- [FCM v1 API Documentation](https://firebase.google.com/docs/cloud-messaging/migrate-v1)
- [Firebase Console](https://console.firebase.google.com/)
- [Google Cloud Console](https://console.cloud.google.com/)
- [FCM Message Types](https://firebase.google.com/docs/cloud-messaging/concept-options)

---

**🎉 Once configured, your website can send push notifications to mobile apps and web browsers for any event or user action!**
