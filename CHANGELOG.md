# Changelog of ActiveHashcash

## 0.7.0 (2026-12-14)

- Use the highest reputation score for the penalty instead of summing categories
- Import NERD CESNET IP reputations (~ 400K new IPs)
- Import AbuseIPDB 100% confident
- Import NetAPI honeypot block lists (@slavaolesik #28)
- Relax default throttle windows to 15m/1h/1d

## 0.6.3 (2026-11-15)

- Make `Hashcash.setup()` idempotent so it can be called again after navigations #26
- Fix lost original submit button text with Turbo Drive #29

## 0.6.2 (2026-11-13)

- Fix #25 Stop adding lib/ to asset paths so Propshaft doesn't publish Ruby sources (@Spone)
- Fix #24 Web Worker breaking when hashcash.js is minified by renaming the outer `self` variable so worker `self` stays a free reference (@Spone)

## 0.6.1 (2026-11-11)

- Reject non-canonical stamps so one proof of work cannot be spent multiple times (@schmijos)
- Treat unparsable stamp dates as invalid hashcash instead of raising a server error (@schmijos)
- Cap stamp field lengths to prevent storage bloat and index overflow errors (@schmijos)

## 0.6.0 (2026-09-22)

- Penalize bad IPs reported by FireHOL lists. For this feature to do anything you must run the migration and schedule the sync job from a cron:

    ```
    rails active_hashcash:install:migrations
    rails db:migrate
    ```

    Then schedule `ActiveHashcash::Reputation::UpdateAllScoresJob.perform_later` anywhere from once per hour to once per day.

- Add `ActiveHashcash.throttle_rules` to slow down pushy IPs

## 0.5.0 (2026-08-08)

- Fix stamp date mismatch by using server date instead of client
- Replace SHA-1 with SHA-256 for proof-of-work stamps
- Mine stamps in a Web Worker using pure JS SHA-256 (keeps the main thread unblocked)
- Support SHA-1 fallback on the backend for backward compatibility (via the `ext` stamp field)

## 0.4.0 (2025-05-15)

- Prevent from password managers to submit the form before the stamp has been computed
- Added support for the "button" submit form tag
- Added Catalan language
- Added `base_controller_class` configuration option to allow specifying a custom base controller for the ActiveHashcash dashboard, enhancing flexibility in diverse application architectures.

## 0.3.2 (2024-08-29)

- Fix methods conflict by not including ActionView::Helpers::FormTagHelper
- Sanitize params by forcing as a String

## 0.3.1 - 2024-04-04

- Fix gem spec list files

## 0.3.0 - 2024-03-14

- Increase complexity automatically to slowdown brute force attacks
- Add mountable dashboard to list latest stamps and most frequent IP addresses
- Store stamps into the database instead of Redis
- Fix ActiveHashcash::Store#add? by converting stamp to a string

## 0.2.0 - 2022-08-02

- Add ActiveHashcash::Store#clean to removed expired stamps

## [0.1.1] - 2022-07-08

- Fix when hashcash param is nil

## [0.1.0] - 2022-07-01

- Initial release
