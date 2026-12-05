# Omifit

## Daily calorie estimate

The calorie calculator, accessible from the signed-in home page, estimates
adult daily maintenance calories using the
Mifflin-St Jeor equation multiplied by the chosen activity level. Enter height
in centimetres, weight in kilograms, age (18-120), and the formula's sex and
activity options. Results are estimates, not medical advice or a record of
food consumed; they are not saved and will be cleared when inputs change or
the calculator is closed.

## Email authentication setup

The app uses Firebase Authentication's email/password accounts and built-in
email verification links. It does not need Cloud Functions, Firestore, Resend,
or a paid subscription for this flow. Firebase's free tier has usage and email
sending limits.

1. Open the [Firebase console](https://console.firebase.google.com/) and select
   the `omnifit-53afe` project.
2. Open **Build > Authentication**, click **Get started** if needed, and enable
   **Email/Password** under **Sign-in method**.
3. Stop and restart the app after installing or removing native Flutter plugins.
4. Sign up using an email address you can access. Open the verification link in
   the email, return to the app, and tap **I've verified my email**. Then sign
   in with the same email and password. Check spam or use **Resend verification
   email** if needed. If email delivery fails, the account remains unverified;
   sign in with that account and retry sending the email.

Firebase can issue a session before an email is verified. Hiding app screens
alone does not protect data: Firestore, Storage, and backend resources must
independently require a verified email, such as checking
`request.auth.token.email_verified == true` in applicable security rules.
Review all matching rules, including wildcard rules.

## Tests

Run `flutter test`. Widget tests use a fake authentication service and do not
send real emails. End-to-end testing requires Email/Password to be enabled in
Firebase and access to a real email address.
