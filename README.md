# tution-fee-app
# Tuition Fee Manager

A Flutter mobile app to manage tuition fee records without a database.
All data is stored locally on the device using SharedPreferences.

---

## Features

- Add students and classes manually
- Record fee payments and deductions
- Receipt-style fee cards with name, class, amount, date, and status
- Finger-drawn digital signature on each record
- Summary dashboard showing total paid, deducted, and net balance
- Persistent local storage — data survives app restarts
- No internet connection required

---

## Screens

### Fee Records
- Lists all fee entries as receipt-style cards
- Shows total paid / deducted / net balance at the top
- Delete any record with confirmation dialog

### Add Fee
- Select student from dropdown (populated from Manage tab)
- Select class from dropdown (populated from Manage tab)
- Enter fee amount in rupees
- Pick date from date picker
- Toggle status between Paid and Deducted
- Draw digital signature with finger
- Save record

### Manage
- Add and remove student names
- Add and remove class / subject names
- Data feeds directly into the Add Fee dropdowns

---

## Tech Stack

- Flutter (Dart)
- SharedPreferences — local key-value storage
- intl — date and number formatting
- CustomPainter — signature pad and signature rendering

---

## Project Structure

lib/
└── main.dart       — entire app in a single file

---

## Setup

1. Install Flutter SDK
   https://flutter.dev/docs/get-started/install

2. Clone or create the project
   flutter create tuition_fee_app
   cd tuition_fee_app

3. Replace lib/main.dart with the provided file

4. Update pubspec.yaml dependencies:

   dependencies:
     flutter:
       sdk: flutter
     shared_preferences: ^2.2.2
     intl: ^0.19.0

5. Install dependencies
   flutter pub get

6. Run the app
   flutter run

---

## Android Build Requirements

Minimum SDK  : 21
Compile SDK  : 36
Java Version : 17
Kotlin JVM   : 17

If you get a JVM mismatch error, add this to android/app/build.gradle.kts:

   compileOptions {
       sourceCompatibility = JavaVersion.VERSION_17
       targetCompatibility = JavaVersion.VERSION_17
   }

   kotlinOptions {
       jvmTarget = "17"
   }

---

## How to Use

1. Go to the Manage tab
2. Add student names (e.g. Rahul, Anjali, Arjun)
3. Add classes (e.g. Class 10 - Maths, Class 9 - Science)
4. Go to Add Fee tab
5. Select student and class from dropdowns
6. Enter amount, pick date, choose Paid or Deducted
7. Sign with your finger in the signature box
8. Tap Save Fee Record
9. View all records in the Fee Records tab

---

## Data Storage

All data is saved locally using SharedPreferences in JSON format.
Three keys are used:

- students  — list of student names and IDs
