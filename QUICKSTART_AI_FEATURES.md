# SpendSnap AI Features - Quick Start

## 🚀 Get Started in 5 Minutes

### Step 1: Setup API Keys (2 mins)
1. Get Google Generative AI key: https://ai.google.dev/
2. Open `lib/services/ai_analytics_service.dart`
3. Replace line: `static const String _apiKey = 'AIzaSyDemoKey';`
4. With your actual API key

### Step 2: Install Dependencies (1 min)
```bash
cd c:\Programming\spendsnap
flutter pub get
```

### Step 3: Update Permissions (1 min)
**Android** (`android/app/src/main/AndroidManifest.xml`):
```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
```

**iOS** (`ios/Runner/Info.plist`):
```xml
<key>NSCameraUsageDescription</key>
<string>SpendSnap needs camera to scan receipts</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>SpendSnap needs photos to select receipts</string>
```

### Step 4: Run App (1 min)
```bash
flutter run
```

---

## ✨ Feature 1: AI Insights

### Access
1. Open **Analytics** page
2. Tap the **✨ (sparkles)** icon in top-right
3. View your Financial Health Score

### What You Get
- **Health Score**: 0-100 (green/orange/red)
- **Critical Alerts**: Red 🔴 items needing action
- **Warnings**: Orange 🟠 items to watch
- **Tips**: Blue 🔵 recommendations
- **Confidence**: % accuracy for each insight

### Examples
- "Reduce food spending by 15% to meet budget"
- "You're on track to save ₹50,000 by Q3!"
- "Warning: Transport expenses up 30% this month"

---

## 📸 Feature 2: Receipt Scanner

### Access
1. Go to **Add Expense** 
2. Tap **"Scan Receipt"** button
3. Choose: **Take Photo** or **Choose from Gallery**

### What Gets Extracted
✅ Amount (e.g., ₹599.99)
✅ Category (e.g., Food, Transport)
✅ Vendor (e.g., Pizza Hut)
✅ Full receipt text (for verification)

### Save Transaction
1. Review extracted data
2. Edit any field if needed
3. Tap **"Save Transaction"**
4. Done! 🎉

---

## 📊 What Transactions to Add

For best AI insights, add transactions for:
- ✅ Daily purchases (food, transport)
- ✅ Monthly bills (utilities, subscriptions)  
- ✅ Shopping expenses (clothes, gadgets)
- ✅ Entertainment
- ✅ Income

---

## 🎯 Tips for Best Results

### AI Insights
- Add at least 10-20 transactions
- Set up 3-5 budgets
- Create 1-2 financial goals
- Check insights weekly

### Receipt Scanning
- Use **good lighting**
- Keep receipt **flat** (not folded)
- Ensure **amount is clear**
- Take photo **straight** (not angled)
- Check **text is horizontal**

---

## ⚡ Cool Things to Try

1. **Track your health score** - See it improve over weeks
2. **Follow recommendations** - Act on insights to raise score
3. **Batch scan receipts** - Save 5-10 receipts in a row
4. **Check spending patterns** - Get insights on what you spend most on
5. **Monitor goal progress** - AI predicts if you'll hit goals on time

---

## ❓ Common Q&A

**Q: My AI key shows error?**
A: Check that you replaced the demo key with your real one

**Q: Receipt amount not detected?**
A: Manually enter it - works just as well

**Q: No insights showing?**
A: Add more transactions + set budgets + refresh screen

**Q: Camera permission denied?**
A: Grant permission in Settings → SpendSnap → Camera

**Q: Can I edit AI recommendations?**
A: You can always edit fields - AI learns from patterns

---

## 🔧 Files to Know About

**AI Features:**
- `lib/services/ai_analytics_service.dart` - AI logic
- `lib/screens/analytics/ai_insights_screen.dart` - AI UI

**Receipt Scanner:**
- `lib/services/receipt_scanning_service.dart` - OCR logic
- `lib/screens/transactions/receipt_scanner_screen.dart` - Scanner UI

**Full Guide:**
- `AI_FEATURES_GUIDE.md` - Complete documentation

---

## 📞 Support

Read `AI_FEATURES_GUIDE.md` for:
- Detailed setup instructions
- Troubleshooting guide
- Technical architecture
- Advanced features
- Best practices

---

**Ready? Let's go!** 🚀

1. Add API key
2. Run `flutter pub get`
3. Run `flutter run`
4. Enjoy AI-powered finance! ✨
