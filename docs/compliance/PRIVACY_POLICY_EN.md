# Privacy Policy · Lovable Little Artist

**Effective date:** August 28, 2026
**Last updated:** August 28, 2026
**Application:** Lovable Little Artist (Android application ID / iOS bundle ID: `com.lovableartist.littleartist`)
**Developer:** [Developer Name] (individual developer)
**Contact:** [privacy@example.com]

> TODO before submission: replace `[Developer Name]` and `[privacy@example.com]` with real values, then publish this document at a stable public HTTPS URL. Both the App Store and Google Play require a directly reachable web page — attachments and login-gated pages are rejected.

---

## 1. In one sentence

Lovable Little Artist is a drawing app for children aged 3–8. **We do not collect, transmit, or sell any personal information.** Everything a child creates stays on the device. There are no ads, no social community, no third-party analytics SDKs, and no sign-up flow.

## 2. Information we do not collect

We collect none of the following — not a single item:

- Name, birthday, gender, avatar, home address
- Email address, phone number, or any contact details
- Accounts or credentials (the app has no registration or login)
- Device identifiers, advertising identifiers (IDFA / GAID), IP addresses
- Precise or coarse location
- Contacts, call logs, SMS, calendar
- Microphone recordings, camera input, or existing photos in the photo library
- Behavioural analytics, crash logs, or performance telemetry

## 3. What the app stores on the device

All of the following is stored **inside the app's private sandbox on the device**. It never leaves the device and is not readable by the developer or any third party:

| Data | Contents | Location |
|---|---|---|
| Artwork | PNG images and stroke data | App private documents directory |
| Artwork metadata | Title, creation time, favourite flag, source module | JSON file in the app private directory |
| Lesson progress | Identifiers of completed lessons | Same as above |
| Drawing drafts | Unfinished canvases | Same as above |
| Animation theater projects | Scenes, actions, motion paths | Same as above |
| Preferences | Sound toggle, age band, difficulty, language | Same as above / system SharedPreferences |
| Cumulative usage time | A local counter shown only in the Parent Center | Same as above |

Uninstalling the app deletes all of it. **This version has no cloud backup**, so uninstalling or switching devices will lose the artwork. Please use the export function to save pieces to the system photo library beforehand.

## 4. System permissions

The Android build declares **no permissions at all** in `AndroidManifest.xml`.

The iOS build requests the following only when a child actively taps "save to photos":

- `NSPhotoLibraryAddUsageDescription` — to **write** the child's drawing into the photo library
- `NSPhotoLibraryUsageDescription` — required on iOS below 14 to write into a named album

We **only write** to the photo library. We never read, scan, or upload existing photos.

## 5. Network access

Every core feature — free drawing, colouring, daily challenges, guided lessons, the gallery, and the animation theater — works **fully offline**. The app contains no networking code and calls no server endpoints of ours.

One clarification: the app uses the operating system's built-in Text-to-Speech to read interface text and lesson guidance aloud. Speech synthesis is performed by Android / iOS system components. If the user has selected a cloud-based speech engine in their system settings, the spoken text for that utterance may be sent by the operating system to that engine's provider (for example Google or Apple). This behaviour is governed by the operating system and the user's own system settings; it does not pass through any server of ours, and we cannot read its contents. You can disable this entirely by turning off sound in the Parent Center.

## 6. Third-party SDKs and advertising

- **No third-party advertising SDKs.** The app shows no ads.
- **No third-party analytics, attribution, or measurement SDKs.**
- **No social SDKs.** There is no user-to-user interaction, no public gallery, no comments.
- **No in-app purchases** as of this version.

The open-source Flutter plugins in use exist purely to deliver local functionality: `path_provider` (locating local directories), `gal` (writing to the photo library), `flutter_tts` (invoking system speech synthesis), `image` (local image processing), `intl` and `flutter_localizations` (localisation), and `flutter_riverpod` (state management). None of them collect user data.

## 7. Children's privacy

This app is designed primarily for children. We follow:

- The Children's Online Privacy Protection Act (COPPA), United States
- Article 8 of the General Data Protection Regulation (GDPR-K), European Union
- The provisions of the Personal Information Protection Law of the People's Republic of China concerning minors under fourteen
- Apple's App Store Review Guidelines for the Kids Category (1.3 and 5.1.4)
- Google Play's Families Policy

Because we collect no personal information, **no parental consent for data processing is required**. There is no behavioural advertising and no disclosure of information to third parties.

**Parental gate:** actions that leave the app (such as opening external links) and the parent settings area are protected by a verification step that requires adult-level ability to pass.

## 8. Parental rights and how to exercise them

Because all data is local, parents can manage everything directly on the device:

- **Review** — see every piece in the app's Gallery; see usage statistics in the Parent Center
- **Delete one artwork** — from the artwork detail screen
- **Delete everything** — uninstall the app, or clear app data via system Settings → Apps → Storage
- **Export** — save a PNG to the system photo library from the artwork detail screen

We hold none of your data, so we cannot look it up or delete it on your behalf. Control rests entirely with you.

## 9. Data security

Artwork and settings live in the operating system's private application sandbox and are protected by system-level isolation from other apps. Since there is no data transmission and no server-side storage, there is no transmission or cloud-breach exposure. We recommend also setting a screen lock on the device to prevent physical access by others.

## 10. Changes to this policy

If a future version introduces new capabilities — for example cloud artwork backup or a family subscription — we will update this policy **before** that feature ships, revise the effective date, and notify parents prominently inside the app. For any new feature that collects personal information, we will obtain verifiable parental consent before collection begins.

## 11. Contact us

For any question about this policy or your child's data:

**Email:** [privacy@example.com]

We aim to respond within 7 business days.

---

*A Chinese version of this policy is available in `PRIVACY_POLICY_ZH.md`. In case of ambiguity between the two, the Chinese version prevails.*
