# App Store listing draft (1.0, English U.S.)

Draft for Matthew to review. Nothing here has been entered in App Store Connect.
Limits come from Apple's help pages, checked 2026-12-28 (see Sources). Text in code blocks is what gets pasted.

## Name (limit 30)

```
Nuke Math
```

## Subtitle (limit 30)

```
Microwave Time Converter
```

## Promotional text (limit 170, can change any time without a new version)

```
The box says 4:00 at 1100W, but your microwave is 950W. Nuke Math does the math and gives you an estimated time for your microwave: 4:38.
```

## Description (limit 4,000, plain text only)

```
The box says 4 minutes at 1100 watts. Your microwave is 950 watts. So how long should dinner go in for?

Nuke Math works it out. Pick the wattage and time printed on the box, and it shows an estimated cook time for your own microwave.

HOW IT WORKS
• Set your microwave's wattage once. It's usually on a sticker inside the door or on the back.
• Tap the wattage on the box, or choose Other for one that isn't listed.
• Spin the wheels to the time on the box.
• Read your converted time in big, clear numbers, along with how it compares to the box.

MADE FOR THE KITCHEN
• One simple screen, with the answer at the top
• Any wattage from 500 to 1500 watts, in steps of 50
• Remembers your microwave and the last box you entered
• Supports VoiceOver and larger text sizes
• Works on iPhone and iPad, with no internet connection needed

JUST THE APP
No ads, no in-app purchases, no account and no tracking. Nuke Math doesn't collect any data.

GOOD TO KNOW
Times are estimates. Nuke Math uses a simple ratio between wattages, and real results vary by microwave, food and container. Big jumps between wattages are less accurate, so check food early and add time in short bursts.

Always follow the package instructions, including stirring and standing time, and make sure food reaches the internal temperature listed on the package. Nuke Math is a convenience tool and does not guarantee food safety.
```

## Keywords (limit 100 bytes, commas with no spaces)

```
wattage,watts,cook,cooking,calculator,conversion,power,adjust,reheat,leftovers,frozen,meal,kitchen
```

These leave out words already in the name and subtitle. "Timer" is left out because the app doesn't have one.

## Other fields

| Field | Draft | Notes |
|---|---|---|
| Primary category | Food & Drink | Matches the category set in the Xcode project |
| Secondary category | Utilities | Optional |
| Copyright | `2026 Matthew Lonis` | Apple adds the © symbol |
| SKU | `nukemath-ios` | Only you see it. It can't change once the app is added |
| Bundle ID | `com.mrlonis.NukeMath` | From the Xcode project. It can't change after the first upload |
| Price | Free | |
| What's New | None | Apple doesn't offer this field for a first version |
| Marketing URL | Leave blank | Optional |
| Support URL | **Needs a page** | Required. It must lead to real contact information. Text below |
| Privacy policy URL | **Needs a page** | Required even though the app collects nothing. Text below |
| License agreement | Apple's standard EULA | The default |

## Questionnaire answers

| Section | Suggested answer | Why |
|---|---|---|
| App privacy | Data Not Collected | No networking, analytics or third-party code. Settings stay in the app's own storage |
| Content rights | No third-party content | |
| Encryption | None used | The code has no encryption or networking |
| Age rating | No or None to everything, which should give 4+ | See the note below |
| EU trader status | **Yours to decide** | It's a legal self-assessment. Apple's "not a trader" option needs no contact details |

One age rating question needs your judgment. "Health or Wellness Topics" covers "self-care or lifestyle
recommendations", and a yes puts the app in the 9+ tier. The food temperature tips read as cooking directions rather
than wellness advice, so the suggested answer is No. Apple's page doesn't mention food safety either way.

## App Review information

Contact name, email and phone are needed from Matthew. Leave "Sign-in required" off. Notes (limit 4,000 bytes):

```
Nuke Math converts the cook time printed on a food package from the package's microwave wattage to the user's own. No account, sign-in or internet connection is needed.

To try it:
1. On first launch, set a microwave wattage, such as 950, and tap Save.
2. Under "Box says", tap 1100W.
3. Set "Box time" to 4 min 0 sec. The card at the top shows 4:38.

"Other…" accepts box wattages that aren't listed. The info button and the note at the bottom of the screen open "Why Convert?", which explains that times are estimates and tells people to check that food is fully cooked.

The app collects no data. It saves the wattages and the last box time on the device.
```

## Screenshots

Captions are optional overlay text. Apple says screenshots should show the app in use, so the first-launch screen isn't one of them.

| # | Screen | Caption |
|---|---|---|
| 1 | 950W microwave, 1100W box, 4:00, showing 4:38 | Box time in. Your time out. |
| 2 | Same microwave, 700W box, showing a shorter time | Longer or shorter, it does the math. |
| 3 | Other wattage sheet at 850W | Odd wattage? No problem. |
| 4 | Settings sheet at 950W | Set your microwave once. |
| 5 | Why Convert? sheet | Times are estimates. See why. |

| Set | Portrait size in pixels | Needed? |
|---|---|---|
| iPhone, medium Dynamic Island | 1206 × 2622 or 1179 × 2556 | Required |
| iPhone, large Dynamic Island | 1320 × 2868, 1290 × 2796 or 1260 × 2736 | Required, unless you supply the older large Face ID size |
| iPad 13-inch | 2064 × 2752 or 2048 × 2732 | Required, because the app runs on iPad |
| iPhone Duo | 1398 × 2034 outer, 2007 × 2853 inner | Not listed as required yet. Required from April 2027 for apps built with the iOS 27.1 SDK or later |

Each set takes 1 to 10 images, PNG or JPEG, with no transparency.

## Support page text

```
Nuke Math Support

Nuke Math converts microwave cook times between wattages on iPhone and iPad.

Questions, problems or ideas? Email [CONTACT EMAIL].

Where do I find my microwave's wattage?
Usually on a sticker inside the door or on the back.

How do I change my microwave's wattage?
Tap the wattage at the top right of the main screen.

Food came out underdone. What should I do?
Add time in short bursts and check it again. Converted times are estimates, and older microwaves can put out less power than their label says. If it happens often, try setting your microwave's wattage a little lower in Settings.

Does a converted time mean my food is safe to eat?
No. Follow the package instructions and make sure food reaches the internal temperature listed. Nuke Math is a convenience tool and does not guarantee food safety.
```

## Privacy policy text

```
Nuke Math Privacy Policy

Effective [DATE]

Nuke Math does not collect, share or sell any personal data. It has no accounts, ads, analytics or tracking, and it doesn't connect to the internet.

What the app saves
The app saves your microwave's wattage, the last box wattage and the last box time on your device so you don't have to enter them again. I can't see them. If you back up your device, they may be included in that backup.

Keeping and deleting it
These settings stay until you delete the app, which removes them from your device.

Information from Apple
Apple may give me app statistics and crash reports from people who chose in their device settings to share analytics with app developers. Apple's privacy policy covers that information.

If you contact me
If you email me, I use your address and message only to reply and to fix the problem. You can ask me to delete them at any time.

Changes
If this policy changes, I'll post the new version here with a new date.

Contact
Matthew Lonis, [CONTACT EMAIL]
```

## Sources

- [App information](https://developer.apple.com/help/app-store-connect/reference/app-information/app-information/)
- [Platform version information](https://developer.apple.com/help/app-store-connect/reference/platform-version-information/)
- [Creating your product page](https://developer.apple.com/app-store/product-page/)
- [Screenshot specifications](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/)
- [Age ratings values and definitions](https://developer.apple.com/help/app-store-connect/reference/app-information/age-ratings-values-and-definitions/)
- [App privacy details](https://developer.apple.com/app-store/app-privacy-details/)
- [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)
