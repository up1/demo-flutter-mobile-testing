# Test Cases

## Test Case 1: Login with valid email and password
**Preconditions:**
- User is on the login screen

**Steps:**
1. Enter a valid email address in the email field
2. Enter a valid password in the password field
3. Tap the "Sign In" button

| Email | Password |
| --- | --- |
| `maya@moden.app` | `moden2026` |

**Expected Result:**
- User is successfully logged in
- User's session is created
- Token is stored in the token store
- User is redirected to the dashboard screen
  - MUST show message "Welcome, Maya"