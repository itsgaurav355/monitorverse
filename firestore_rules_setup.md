# Firestore Security Rules Setup

## Quick Fix (For Development/Testing)

1. Go to your [Firebase Console](https://console.firebase.google.com/)
2. Select your project: **my-porfolio**
3. Click on **Firestore Database** in the left sidebar
4. Click on the **Rules** tab
5. Replace the existing rules with this **temporary rule for testing**:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Allow read and write access to all documents for testing
    // ⚠️ WARNING: This is not secure for production!
    match /{document=**} {
      allow read, write: if true;
    }
  }
}
```

6. Click **Publish** to save the rules

## Production-Ready Rules (Recommended)

Once your app is working, replace with these more secure rules:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Allow read access to contacts collection
    match /contacts/{contactId} {
      allow read: if true;
      // Only allow write operations if you add authentication
      allow write: if request.auth != null;
    }
    
    // Deny access to all other collections
    match /{document=**} {
      allow read, write: if false;
    }
  }
}
```

## Even More Secure (With Authentication)

If you want to add user authentication later:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /contacts/{contactId} {
      // Only allow access to authenticated users
      allow read, write: if request.auth != null && 
                           request.auth.token.email.matches('.*@yourdomain.com');
    }
  }
}
```

## Test Data Structure

Make sure your Firestore has a collection called `contacts` with documents like this:

```json
{
  "name": "John Doe",
  "email": "john@example.com",
  "subject": "Project Inquiry", 
  "message": "Hi, I'm interested in your services...",
  "company": "ABC Corp",
  "createdAt": "2024-01-15T10:30:00Z"
}
```

## Steps Summary:

1. **Set temporary rules** (first code block above)
2. **Test your app** - it should now work
3. **Add some test data** to your contacts collection
4. **Update to production rules** when ready
5. **Add authentication** if needed for security

⚠️ **Important**: The temporary rules allow anyone to read/write your database. Only use this for development! 