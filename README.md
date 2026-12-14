# Wiremit mobile practical

A Flutter app for Android, built in stages. The finished app will have a home dashboard, adding a card to Google Wallet, and an identity check with a document photo and a liveness selfie. All data is mocked.

- DECISIONS.md: a dated log of decisions, dead ends and changes of mind
- AI_USAGE.md: how AI tools were used

- White on the brand green has a contrast of only 2.1:1, so button text is navy (7.5:1). 
 Green text on cream would be 2.0:1, so links use a darker green, `#1B7430` (5.5:1).

- Navigation widget was taken from https://m3.material.io/components/navigation-bar/overview, it was a quick move instead of manually code the entire bottom navigation bar. Changes were made to suit the design.
- Photos are encrypted with AES-GCM 256 before being stored in the app's private folder. The key is in secure storage, separate from the files.
- Temporary files from the camera and file picker are deleted once read.
- Encrypted photos and their key are deleted on submit, when the customer leaves the flow, and at app start in case the app was killed.
- Screenshots and app-switcher previews are blocked on the card, wallet and identity screens.
- Card details need the phone's lock, and hide when the app loses focus.
- Android backup is off. Nothing leaves the device.
- The button follows Google's "Add to Google Wallet" layout: black pill, fixed wording, mark on the left, at least 48 dp high. The mark is a stand-in drawn in code. Google's official button asset must replace it before release. The Apple version is in the gallery only. Provisioning is simulated.
- Identity does not block adding the card.
- Limits, names and transactions are invented sample data.
- The liveness check passes by itself. There is no face detection.
- 



What l did not manage to do due to the limit given to the project:

- Revealing card details with a fingerprint or PIN has not been tested on a real phone.
- Uploading a document file has not been tested on a real phone.
- The release build is signed with the debug key.