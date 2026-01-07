# Add Test Data to Firestore

## Method 1: Through Firebase Console (Easiest)

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project: **my-porfolio-4a6f8**
3. Click **Firestore Database**
4. Click **Start collection**
5. Collection ID: `contacts`
6. Click **Next**
7. Document ID: Leave auto-generated
8. Add these fields:

```
Field: name          Type: string    Value: John Doe
Field: email         Type: string    Value: john@example.com  
Field: subject       Type: string    Value: Project Inquiry
Field: message       Type: string    Value: Hi, I'm interested in your web development services. Could we schedule a call?
Field: company       Type: string    Value: Tech Solutions Inc
Field: createdAt     Type: timestamp Value: (click "Set to current time")
```

9. Click **Save**
10. Repeat to add more contacts with different data

## Method 2: Sample Data to Add

Here are some realistic test contacts you can add:

### Contact 1:
```
name: "Sarah Johnson"
email: "sarah.johnson@designco.com"
subject: "Website Redesign"
message: "Hello! I found your portfolio online and I'm impressed with your work. We're looking to redesign our company website. Would you be available for a consultation?"
company: "Design Co"
createdAt: (current timestamp)
```

### Contact 2:
```
name: "Mike Chen"
email: "m.chen@startup.io"
subject: "Mobile App Development"
message: "Hi there! We're a startup looking for a developer to build our mobile app. Your portfolio shows exactly the kind of quality we're looking for."
company: "Startup.io"
createdAt: (current timestamp)
```

### Contact 3:
```
name: "Emma Wilson"
email: "emma@freelancer.com"
subject: "Collaboration Opportunity"
message: "Hey! I'm a designer and I'd love to collaborate on some projects. Your development skills would complement my design work perfectly."
company: null (leave empty)
createdAt: (current timestamp)
```

### Contact 4:
```
name: "David Rodriguez"
email: "david.r@bigcorp.com"
subject: "Enterprise Solution"
message: "We need a custom web application for our internal processes. After reviewing your portfolio, we believe you'd be a great fit. Let's discuss!"
company: "BigCorp Solutions"
createdAt: (current timestamp)
```

## Quick Test

After adding the data:
1. Run your Flutter app: `flutter run`
2. You should see the contacts appear
3. Test the search functionality
4. Try clicking on contacts to see details
5. Check the statistics card

The app should now work perfectly! 🎉 