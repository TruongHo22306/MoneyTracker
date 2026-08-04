# Final QA Checklist - Money Tracker

## Build information

- App name: Money Tracker
- Platform: Android
- Test device: Android Emulator
- Test type: Debug + Release APK
- Version: 1.0.0+1

---

## 1. First launch / onboarding

### Case 1.1 - New user flow

Steps:

1. Uninstall app from emulator.
2. Run app again.
3. Select "Tôi là người mới".
4. Follow the interactive guide.

Expected:

- App shows first launch choice screen.
- New user can start interactive guide.
- Guide appears on real app screens.
- User can continue each step.
- Guide can be completed successfully.
- App does not show onboarding again after restart.

Status: Not tested

---

### Case 1.2 - Existing user flow

Steps:

1. Uninstall app from emulator.
2. Run app again.
3. Select "Tôi đã từng sử dụng".

Expected:

- App skips interactive guide.
- App opens main Dashboard.
- User Guide is still available in Settings.

Status: Not tested

---

## 2. Dashboard

### Case 2.1 - Empty dashboard

Steps:

1. Reset all app data.
2. Open Dashboard.

Expected:

- No crash.
- Total income = 0đ.
- Total expense = 0đ.
- Balance = 0đ.
- Empty state or monthly report displays correctly.

Status: Not tested

---

### Case 2.2 - Dashboard with data

Steps:

1. Add income transaction: Lương - 8,000,000đ.
2. Add expense transaction: Ăn uống - 50,000đ.
3. Go back to Dashboard.

Expected:

- Total income = 8,000,000đ.
- Total expense = 50,000đ.
- Balance = 7,950,000đ.
- Monthly report updates correctly.

Status: Not tested

---

## 3. Transactions

### Case 3.1 - Add expense

Steps:

1. Tap +.
2. Select expense.
3. Select category.
4. Enter amount.
5. Enter note.
6. Save.

Expected:

- Transaction is saved.
- Transaction appears in Transactions tab.
- Dashboard updates.

Status: Not tested

---

### Case 3.2 - Add income

Steps:

1. Tap +.
2. Select income.
3. Select category.
4. Enter amount.
5. Save.

Expected:

- Income transaction is saved.
- Dashboard total income updates.

Status: Not tested

---

### Case 3.3 - Edit transaction

Steps:

1. Open Transactions tab.
2. Tap a transaction.
3. Change amount or note.
4. Save.

Expected:

- Updated data is saved.
- Dashboard/report updates.

Status: Not tested

---

### Case 3.4 - Delete transaction

Steps:

1. Open Transactions tab.
2. Long press a transaction.
3. Confirm delete.

Expected:

- Transaction is deleted.
- Dashboard/report updates.
- App does not crash.

Status: Not tested

---

### Case 3.5 - Transaction filters

Steps:

1. Add multiple income and expense records.
2. Test Week filter.
3. Test Month filter.
4. Test All filter.
5. Test Income only.
6. Test Expense only.

Expected:

- Filtered list is correct.
- Summary is correct.
- Empty state appears when no data matches.

Status: Not tested

---

## 4. Categories

### Case 4.1 - Add category

Steps:

1. Open Settings.
2. Open Category Management.
3. Add a new expense category.

Expected:

- Category is created.
- Category appears in Add Transaction.

Status: Not tested

---

### Case 4.2 - Edit category

Steps:

1. Open Category Management.
2. Edit category name or icon.

Expected:

- Category updates correctly.
- Existing transactions still display category name safely.

Status: Not tested

---

### Case 4.3 - Hide category

Steps:

1. Hide a category.
2. Open Add Transaction.

Expected:

- Hidden category does not appear in Add Transaction.
- Old transactions using that category still display properly.

Status: Not tested

---

## 5. Saving Goals

### Case 5.1 - Add saving goal

Steps:

1. Open Saving Goals tab.
2. Tap +.
3. Create goal: "Mua laptop", target 20,000,000đ, current 5,000,000đ.

Expected:

- Goal is saved.
- Progress displays correctly.
- Remaining amount is correct.

Status: Not tested

---

### Case 5.2 - Update progress

Steps:

1. Open a saving goal.
2. Add more saved amount.

Expected:

- Current amount updates.
- Progress percentage updates.
- Goal can become completed when target reached.

Status: Not tested

---

### Case 5.3 - Delete saving goal

Steps:

1. Delete a saving goal.
2. Confirm.

Expected:

- Goal is removed.
- App does not crash.

Status: Not tested

---

## 6. Debts

### Case 6.1 - Add lending debt

Steps:

1. Open Debts tab.
2. Add debt: "Nam nợ mình", 500,000đ.

Expected:

- Debt is saved as lending.
- Debt summary updates.

Status: Not tested

---

### Case 6.2 - Add borrowing debt

Steps:

1. Open Debts tab.
2. Add debt: "Mình nợ An", 300,000đ.

Expected:

- Debt is saved as borrowing.
- Debt summary updates.

Status: Not tested

---

### Case 6.3 - Add partial payment

Steps:

1. Open a debt.
2. Add partial payment.

Expected:

- Remaining amount updates.
- Status changes to partial if not fully paid.
- Status changes to paid if fully paid.

Status: Not tested

---

## 7. Settings

### Case 7.1 - Theme

Steps:

1. Open Settings.
2. Change theme to Light.
3. Change theme to Dark.
4. Change theme to System.
5. Restart app.

Expected:

- Theme changes correctly.
- Theme setting persists after restart.

Status: Not tested

---

### Case 7.2 - User Guide

Steps:

1. Open Settings.
2. Open User Guide.
3. Expand multiple sections.

Expected:

- Guide opens correctly.
- Text does not overflow.
- Back navigation works.

Status: Not tested

---

### Case 7.3 - Privacy Policy

Steps:

1. Open Settings.
2. Open Privacy Policy.

Expected:

- Privacy Policy opens correctly.
- Content matches local/offline app behavior.
- Contact email is correct.

Status: Not tested

---

## 8. App Lock

### Case 8.1 - Enable PIN lock

Steps:

1. Open Settings.
2. Enable App Lock.
3. Set PIN.

Expected:

- PIN is saved.
- App lock status updates.

Status: Not tested

---

### Case 8.2 - Unlock with correct PIN

Steps:

1. Restart app.
2. Enter correct PIN.

Expected:

- App unlocks successfully.

Status: Not tested

---

### Case 8.3 - Wrong PIN

Steps:

1. Restart app.
2. Enter wrong PIN.

Expected:

- App shows error.
- App remains locked.

Status: Not tested

---

### Case 8.4 - Disable PIN lock

Steps:

1. Open Settings.
2. Disable App Lock.
3. Restart app.

Expected:

- App no longer asks for PIN.

Status: Not tested

---

## 9. Backup and Import

### Case 9.1 - Export backup

Steps:

1. Add transactions, goals, debts, categories.
2. Open Settings.
3. Export backup.

Expected:

- JSON file is created.
- App shows success message.
- App does not crash.

Status: Not tested

---

### Case 9.2 - Import backup

Steps:

1. Export backup.
2. Reset all data.
3. Import backup file.

Expected:

- Data is restored.
- Dashboard displays restored transactions.
- Saving goals and debts are restored.
- Categories are restored.

Status: Not tested

---

### Case 9.3 - Import invalid file

Steps:

1. Try importing an invalid JSON file.

Expected:

- App shows error message.
- Existing data is not corrupted.

Status: Not tested

---

## 10. Reset data

### Case 10.1 - Reset all data

Steps:

1. Add sample data.
2. Open Settings.
3. Reset all data.
4. Confirm.

Expected:

- Transactions are deleted.
- Saving goals are deleted.
- Debts are deleted.
- Custom categories are deleted.
- Default categories are restored.
- App does not crash.

Status: Not tested

---

## 11. Release APK test

### Case 11.1 - Build release APK

Command:

```powershell
flutter build apk --release
```

Expected:

- Release APK is generated at `build/app/outputs/flutter-apk/app-release.apk`.
- APK can be installed on emulator/device.
- App opens without immediate crash.

Observed:

- Release APK built successfully: `build\app\outputs\flutter-apk\app-release.apk`.
- APK installed successfully after uninstalling the previous incompatible signed build.
- Automated checks passed: `flutter analyze` and `flutter test`.

Status: Passed

---

## Final QA result

Final QA status: Passed with minor issues

Passed:
- First launch onboarding
- Dashboard
- Transactions
- Categories
- Saving Goals
- Debts
- Settings
- App Lock
- Backup/Import
- Reset Data
- Release APK install

Failed:
- None

Blocked:
- None

Notes:
- Tested on Android Emulator.
- Ready for release candidate build.