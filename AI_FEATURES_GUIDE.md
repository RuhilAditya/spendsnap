# SpendSnap - AI Features & Receipt Scanning Guide

## Overview
This document covers the two new advanced features added to SpendSnap:
1. **AI-Enabled Analytics** - AI-powered financial insights and recommendations
2. **Receipt Scanning** - OCR-based receipt scanning to automatically create transactions

---

## Feature 1: AI-Enabled Analytics

### What is it?
AI-Enabled Analytics uses Google's Generative AI (Gemini) to analyze your spending patterns and provide personalized financial insights and recommendations.

### Key Features

#### 1. Financial Health Score (0-100)
- **Real-time calculation** based on:
  - Budget adherence (how well you stick to budgets)
  - Goal progress (how you're tracking towards financial goals)
  - Overall spending patterns
- **Color-coded**: Green (85+), Orange (50-84), Red (<50)
- **Message-based**: Personalized guidance based on your score

#### 2. Smart Insights Categories

**Critical Alerts** 🔴
- Immediate attention needed
- Examples: Significant budget overruns, goals at risk

**Warnings** 🟠
- Action recommended soon
- Examples: Approaching budget limits, slowing goal progress

**Info & Recommendations** 🔵
- General insights and tips
- Examples: Spending patterns, optimization suggestions

### Types of Insights Generated

1. **Spending Pattern Analysis**
   - Category-wise spending breakdown
   - Monthly trends
   - Unusual spending patterns

2. **Budget Health Assessment**
   - Budget status by category
   - Overspend warnings
   - Remaining budget insights

3. **Savings Potential**
   - Areas to cut expenses
   - Savings opportunities
   - Personalized strategies

4. **Goal Progress Tracking**
   - Goal status updates
   - Timeline assessments
   - Motivation and action plans

### How to Access

1. **From Analytics Screen**
   - Tap the ✨ (sparkles) icon in the AppBar
   - Alternatively, look for "AI Insights" button

2. **Automatic Updates**
   - Insights refresh when you open the screen
   - Manual refresh available via the refresh icon
   - Insights auto-refresh if older than 1 hour

### Using Insights

**Confidence Score**
- Each insight shows a 0-100% confidence score
- Higher scores = more reliable recommendations
- Tap insights for more details

**Actionable Recommendations**
- Every insight includes specific actions you can take
- Follow recommendations to improve financial health
- Track score improvement over time

### Technical Details

**Models Used**
- Google Generative AI (Gemini 1.5 Flash)
- Fast, cost-effective, real-time analysis

**Data Privacy**
- Analysis happens on-device and in-transit
- Only your own transaction data is analyzed
- No personal data stored in AI system

**Configuration Required**
- Add your Google Generative AI API key in `AIAnalyticsService`
- Free tier available at: https://ai.google.dev/

---

## Feature 2: Receipt Scanning

### What is it?
Receipt Scanning uses OCR (Optical Character Recognition) to automatically extract transaction details from receipt images, saving you time on data entry.

### Key Features

#### 1. Dual Input Methods
- **Camera**: Take a photo directly in the app
- **Gallery**: Choose existing receipt images from your phone

#### 2. Smart Data Extraction

**Automatically Detects**:
- ✅ Total amount/price
- ✅ Vendor/merchant name
- ✅ Likely expense category
- ✅ Full receipt text

**Category Detection**:
- Analyzes merchant name and keywords
- Suggests categories: Food, Transport, Entertainment, Shopping, Health, Utilities, Education, Other

**Amount Recognition**:
- Finds amounts in multiple formats
- Supports: ₹, $, decimal points
- Handles formatted numbers with commas

#### 3. Easy Editing
- Review all extracted details
- Modify any field before saving
- See the full extracted text for verification

### How to Use

#### Step 1: Open Receipt Scanner
- Go to **Expenses** → **Add Expense** button
- Tap **"Scan Receipt"** (blue button)

#### Step 2: Capture Receipt
- **"Take Photo"**: Use device camera
- **"Choose from Gallery"**: Select existing image

#### Step 3: Review Extracted Data
- Modal sheet shows all extracted information
- Details displayed:
  - Amount (auto-filled, editable)
  - Category (suggested, changeable)
  - Description/Vendor (pre-filled)
  - Full extracted text (expandable)

#### Step 4: Confirm & Save
- Review all fields
- Edit if needed
- Tap **"Save Transaction"**
- Transaction created and synced to Firebase

### Extraction Examples

**Restaurant Receipt**
```
Input: Receipt from "Pizza Hut"
Output:
- Amount: ₹599.99
- Category: Food
- Vendor: Pizza Hut
```

**Fuel Station Receipt**
```
Input: Receipt from "Shell Fuel Station"
Output:
- Amount: ₹1500.00
- Category: Transport
- Vendor: Shell Fuel Station
```

**Pharmacy Receipt**
```
Input: Receipt from "Medicine Store"
Output:
- Amount: ₹450.50
- Category: Health
- Vendor: Medicine Store
```

### Accuracy Tips

**For Best Results**:
1. ✅ Use good lighting
2. ✅ Ensure receipt is flat and unfolded
3. ✅ Avoid blurry or angled photos
4. ✅ Make sure amount is clearly visible
5. ✅ Keep receipt text horizontal (not rotated)

**Handling Errors**:
- If amount not detected: Enter manually
- If category wrong: Select from dropdown
- If text not extracted: Check image quality
- If vendor not recognized: Edit description manually

### Technical Details

**Technology Stack**:
- **Image Input**: Camera and Gallery via `image_picker`
- **OCR Engine**: Google ML Kit Text Recognition
- **Category Detection**: Keyword matching with merchant analysis
- **Amount Recognition**: Regex pattern matching with currency support

**Supported Formats**:
- Image types: JPG, PNG, WebP
- Device cameras: Front and rear
- Gallery images: All standard formats

---

## Architecture

### New Files Created

```
lib/
├── models/
│   ├── ai_insight_model.dart          # AI insight data structure
├── services/
│   ├── ai_analytics_service.dart      # AI analysis engine
│   ├── receipt_scanning_service.dart  # OCR processing
├── providers/
│   ├── ai_analytics_provider.dart     # AI insights state management
│   ├── receipt_scanning_provider.dart # Receipt scanner state management
└── screens/
    ├── analytics/
    │   └── ai_insights_screen.dart    # AI insights UI
    └── transactions/
        └── receipt_scanner_screen.dart # Receipt scanner UI
```

### Updated Files

```
lib/
├── main.dart                          # Added new providers
├── pubspec.yaml                       # Added new dependencies
└── screens/
    ├── analytics/
    │   └── analytics_page.dart        # Added AI insights button
    └── transactions/
        └── add_expense_screen.dart    # Added scan receipt button
```

### New Dependencies

```yaml
google_ml_kit: ^0.18.0              # OCR & text recognition
image_picker: ^1.1.1                # Camera & gallery access
google_generative_ai: ^0.4.2        # AI insights generation
image: ^4.2.0                       # Image processing
```

---

## Setup Instructions

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Configure Google Generative AI
1. Get API key from: https://ai.google.dev/
2. Update `AIAnalyticsService` class:
   ```dart
   static const String _apiKey = 'YOUR_API_KEY_HERE';
   ```

### 3. Update Android Permissions
In `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
```

### 4. Update iOS Permissions
In `ios/Runner/Info.plist`:
```xml
<key>NSCameraUsageDescription</key>
<string>SpendSnap needs camera access to scan receipts</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>SpendSnap needs photo library access to select receipt images</string>
```

### 5. Build & Run
```bash
flutter run
```

---

## Future Enhancements

### AI Analytics
- [ ] Historical trend analysis
- [ ] Predictive spending forecasts
- [ ] Personalized saving goals
- [ ] Investment recommendations
- [ ] Multi-language support

### Receipt Scanning
- [ ] Batch receipt scanning
- [ ] Receipt image storage
- [ ] Multi-item line itemization
- [ ] Barcode scanning
- [ ] Receipt sharing with others
- [ ] Offline OCR capabilities

### Integration
- [ ] AI insights in home screen widget
- [ ] Receipt templates for common merchants
- [ ] Smart receipt categorization learning
- [ ] Receipt comparison across merchants

---

## Troubleshooting

### AI Insights Not Generating
- Check Google Generative AI API key
- Ensure API is enabled in Google Cloud Console
- Verify internet connection
- Check if transactions exist in the database

### Receipt Scanning Not Working
- Verify camera permissions granted
- Check image quality (bright, unblurry)
- Ensure text is readable on receipt
- Try different receipt angles

### Poor Category Detection
- Ensure merchant name is clearly visible
- Try manual category selection
- Report patterns to improve detection

### Amount Not Detected
- Verify total amount is clearly visible
- Check for multiple amounts (receipt might show subtotal)
- Manually enter if detection fails

---

## Best Practices

### For AI Analytics
1. Add transactions consistently for better insights
2. Set up budgets to get budget-related insights
3. Create financial goals for goal-tracking insights
4. Review insights regularly (at least weekly)
5. Act on recommendations to improve health score

### For Receipt Scanning
1. Always verify extracted data before saving
2. Edit fields that look incorrect
3. Use high-quality, well-lit receipt photos
4. Keep receipts organized for future reference
5. Test with different receipt formats

---

## FAQ

**Q: Is my financial data safe?**
A: Yes. Data stays on your device and Firebase. AI analysis uses only your data locally or through encrypted API calls.

**Q: Do I need internet for receipt scanning?**
A: Yes, for text recognition and category detection. Offline support coming soon.

**Q: How often should I check AI insights?**
A: Weekly is recommended for actionable insights. Insights auto-refresh if older than 1 hour.

**Q: Can I scan multiple receipts at once?**
A: Currently one at a time. Batch scanning coming in future updates.

**Q: What if the AI recommendation is wrong?**
A: You can manually edit any field. Feedback helps improve accuracy.

**Q: Is the Gemini API free?**
A: Free tier available with usage limits. Check Google AI pricing for your needs.

---

## Support

For issues or questions:
1. Check the troubleshooting section above
2. Review the Technical Details section
3. Check image/receipt quality
4. Verify API configuration
5. Contact support with error messages

---

**Last Updated**: May 2026
**Version**: 1.0.0
**Compatible With**: Flutter 3.11.5+
