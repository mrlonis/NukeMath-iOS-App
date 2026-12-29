# Submission checklist for 1.0

What's left before Nuke Math goes to App Review, as of 2026-12-28. The listing text is in [listing.md](listing.md).

## Claude can do

- [ ] Privacy manifest: [PR 8](https://github.com/mrlonis/NukeMath-iOS-App/pull/8) is open and needs Matthew's review.
- [ ] Support and privacy policy pages: [PR 10](https://github.com/mrlonis/NukeMath-iOS-App/pull/10) is open and needs Matthew's review.
- [ ] Link the privacy policy and a contact option inside the app, in a separate PR once the pages are live.
      App Review Guidelines 5.1.1(i) and 1.5 ask for both in the app, and the app has neither today.
- [ ] Optional: set `ITSAppUsesNonExemptEncryption` to `NO`, so App Store Connect skips the encryption questions.

## Needs Matthew's Mac

Do these after the changes above are merged.

- [ ] Run `scripts/dev.sh test` with an iOS 18 simulator installed. CI skips iOS 18, so there's no iOS 18 run on record
      for PR 6 (power-level tip) or PR 7 (last box time).
- [ ] Try the app on an iPad, with VoiceOver, and at the largest text size. The listing mentions all three.
- [ ] Take the screenshots listed in listing.md: two iPhone sizes and the 13-inch iPad.
- [ ] Archive version 1.0 (build 1) in Xcode 27.3 and upload it. That meets Apple's current minimum of Xcode 26.
- [ ] Install the uploaded build from TestFlight on a real iPhone and check it once.

## Needs Matthew's Apple account

Can start now:

- [ ] Merge [PR 10](https://github.com/mrlonis/NukeMath-iOS-App/pull/10), then turn on GitHub Pages in [Settings > Pages](https://github.com/mrlonis/NukeMath-iOS-App/settings/pages)
      with the `main` branch and the `/docs` folder.
- [ ] Confirm the Apple Developer Program membership is active and the latest agreement is signed under Business.
      Apple won't let you add an app until it is.
- [ ] Create the app record. This is what confirms the name "Nuke Math" is available. A web search found no app using it,
      but that isn't proof.
- [ ] Declare EU trader status under Business > Agreements > Compliance. Without it, Apple removes apps from the EU store.

Once the listing is approved and the build is uploaded:

- [ ] Enter the listing text, screenshots, support and privacy URLs, and App Review contact details.
- [ ] Answer the app privacy, age rating, content rights and encryption questions. Suggested answers are in listing.md.
- [ ] Set the price to free and choose countries. Apple also offers iPhone and iPad apps on Apple silicon Macs and
      Apple Vision Pro unless you opt out.
- [ ] Choose the build and submit it for review.

## Sources

- [Upcoming requirements](https://developer.apple.com/support/upcoming-requirements/)
- [Submitting apps](https://developer.apple.com/app-store/submitting/)
- [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)
- [Add a new app](https://developer.apple.com/help/app-store-connect/create-an-app-record/add-a-new-app/)
- [Submit an app](https://developer.apple.com/help/app-store-connect/manage-submissions-to-app-review/submit-an-app/)
- [EU trader requirements](https://developer.apple.com/help/app-store-connect/manage-compliance-information/manage-european-union-digital-services-act-trader-requirements/)
- [Encryption export regulations](https://developer.apple.com/documentation/security/complying-with-encryption-export-regulations)
