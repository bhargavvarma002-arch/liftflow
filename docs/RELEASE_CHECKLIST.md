# LiftFlow release checklist

The app is in development, not store-ready. Complete and validate the full PRD and security review before release.

- Finalize product identifiers, app icons, versioning and approved branding. Replace example application/bundle IDs and configure separate development and production projects.
- Configure and test Google Auth consent and callbacks and the privacy-preserving Apple sign-in option on real iOS/Android devices. Review account linking, local data isolation and account deletion.
- Publish real privacy/terms/support URLs and verify user data export, deletion, retention and store privacy/data-safety declarations.
- Complete the remaining timed/distance logging, full catalog, progression/regeneration, concurrent routine-version conflicts, advanced analytics and full help. Verify the new account-deletion and two-device sync integrations against an isolated hosted project. Verify ownership, replay, tombstones and conflicts; exercise implemented session editing, charts, body history, share cards and reminders on devices.
- Complete backend authorization/RLS, AI rate limiting and payload validation; keep private keys server-side. Run security tests against an isolated project and review migrations before any approved deployment.
- Configure RevenueCat, Apple/Google store products, prices and billing test users. Verify sandbox purchase, restore, cancel, expiration, refunds and webhook replay; ensure premium cannot be granted by an editable client value.
- Run full unit/widget/integration and migration tests, accessibility checks and Android/iOS device tests. Verify release artifacts, signatures, crash behavior and offline recovery. Keep account and workout data accessible after subscription expiry.
- On Google Play, configure secure signing, Play App Signing fingerprints, test tracks, billing and data-safety disclosures. On Apple, configure signing/provisioning, App Store Connect products, privacy disclosures, TestFlight and guideline 4.8 login compliance.
- Obtain explicit owner approval before merging, deploying hosted services or publishing to stores.
