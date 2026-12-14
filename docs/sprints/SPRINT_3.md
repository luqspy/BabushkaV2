# Sprint 3 — Geofencing & Map (report)

**Date:** 11 December 2026  **Status:** Complete, waiting for review
**Module (plan §4):** Geofencing & Map (team mapping: Raza)

## Deliverables

| # | Deliverable | Where |
|---|-------------|-------|
| 1 | **Opt-in location sharing.** Off until the senior turns **Location** on for a family member (Sprint 1 permissions). The phone's own permission is asked only from **My location**, after explaining why ("Babushka uses it only to show your family where you are, and to add it to an SOS"). If it was refused, the screen says where to turn it on and opens the phone settings | `app/lib/features/location/my_location_screen.dart` |
| 2 | **The senior always knows.** The home screen has a **My location** card that says "Only you can see where you are" or "Aminah can see where you are". While sharing, Android shows a permanent "Babushka is sharing your location" notification. **Stop sharing with everyone** (confirmed) turns Location off on every link and records the withdrawn consent | `senior_home_screen.dart`, `my_location_screen.dart` |
| 3 | **Sending positions.** While shared and allowed, the phone sends a position when the senior moves about 50 m, and at least every 15 minutes, with accuracy and battery level. Nothing is sent when no one is allowed to see it, and the database refuses positions that are not shared | `app/lib/core/location/location_sharer.dart`, `location_service.dart` |
| 4 | **Caregiver: where they are, in words.** Mak Siti's page says "At Home" or "1.2 km from Home", "Last seen 5 minutes ago. Battery 64%", or that she does not share her location | `location_section.dart` |
| 5 | **Map screen.** Opened from the **Location** card on the caregiver's summary of the senior, which shows where she is in one line ("At Home", "⚠ Mak Siti left Home today at 3:10 PM"). The screen has the map (when a Google Maps key is set) with her position, safe places as circles or drawn shapes and any SOS pin, plus "Accurate to about 20 m.", *and* the same in words: **Get directions** (Google Maps), **Call**, each safe place with "Here now / Not here", and her arrivals and departures over the last 7 days | `senior_map_screen.dart`, `zone_map.dart` |
| 6 | **Safe places.** Caregivers with location access add, change and remove them (removing asks first). The place can be set by tapping the map, **Use where Mak Siti is**, **Use where I am now**, or typing an address (phone app). Sizes are Small (100 m), Medium (300 m) or Large (1 km). Where a map is shown, **Draw my own shape** instead: tap 3–12 corners in order, with **Undo last corner** and **Start again** (no freehand gesture); crossing sides, shapes thinner than about 50 m and shapes over 5 km are refused with a plain explanation, and the list says "Own shape". The senior sees the list read-only | `zone_list_screen.dart`, `zone_form_screen.dart` |
| 7 | **Leave / arrive alerts.** The server decides when she enters or leaves a place, and the caregiver gets "Mak Siti left Home today at 3:10 PM" as a banner with **See on map** and **Call** (it stays until she arrives somewhere), on her card, and as a phone notification with vibration while the app is open. Arrivals notify without the banner | `caregiver_home_screen.dart`, migration |
| 8 | **SOS with location.** If the phone already allows location, the SOS carries the position (it never asks for permission during an emergency). The senior's screen says "Your location was sent with the alert" or that it was not; the caregiver's SOS card shows **See on map** | `sos_screen.dart`, `caregiver_senior_screen.dart` |
| 9 | **Live updates.** The caregiver's screens change by themselves when a new position, arrival, departure or safe-place change arrives (Supabase Realtime) | `locationChanges` in `supabase_backend.dart` |
| 10 | **Database.** Zone detection in a trigger (server-side, so a phone cannot fake an arrival), with a margin so GPS wobble at the edge does not flap and vague fixes (> 250 m) are ignored; drawn shapes (`geofences.boundary`) are checked (`boundary_problem()`), get their middle and size from their corners, and use inside-the-shape plus distance-to-the-nearest-side (`boundary_position()`) with the same margin; the server stamps the time; zones cannot be moved to another senior; `created_by` set by the database; changes to a zone reset its state; every zone add/change/remove is audited; `raise_sos()` takes an optional position; positions **and** arrive/leave history older than **30 days** are deleted nightly by `pg_cron` | `supabase/migrations/20261211000008_location_sharing.sql` |
| 11 | English and Bahasa Melayu for every new string (103 strings) | `app/lib/l10n/` |

Link permissions (Sprint 1) now warn the senior when Location is on for someone but the
phone is not sharing yet, with an **Allow location** button.

## Honest demo alternatives

**Google Maps key: web only so far.** On 11 December the team added a Maps JavaScript
API key (free tier, restricted to `http://localhost:8088/*`), so the web build draws a
real Google map. The Android and iOS keys are not created yet; until they are, the phone
apps show the clearly labelled panel ("No map in this version… Where they are is written
below.") and still work, because every map action has a non-map alternative (words, Get
directions, Use where … is). Adding them is configuration only: see "Google Maps key"
in `docs/SETUP.md`.

**Push notifications (FCM)** are still not connected (see Sprint 2). Leave/arrive alerts
reach a caregiver whose app is open; a closed app gets nothing yet. The Edge Function
for push would also send `geofence_events`.

**Background sharing.** Positions are sent while the app is running, including in the
background on Android thanks to the "sharing your location" foreground notification.
If the phone or the user closes the app completely, sharing stops until it is opened
again; the caregiver then sees "Last seen 3 hours ago", never a stale "At Home". The app
does not ask for "Allow all the time", which Google Play reviews strictly.

**Address search** uses the phone's built-in geocoder (free, no key) and so is not
available on the web; the web form says so and offers the other ways.

## Decisions for review

- **SOS location goes to everyone alerted**, including caregivers the senior has not
  given Location to. In an emergency we judged it better that whoever is alerted can
  find her. Those caregivers get a Google Maps link instead of the in-app map. If the
  team prefers, this is a one-line change in `raise_sos()`.
- Zone detection runs on the server, not the phone, so a missing or fake app cannot
  claim an arrival, and caregivers' screens agree with each other.

## Verification

| Check | Result |
|-------|--------|
| `flutter analyze` | No issues |
| `flutter test` | **184 / 184 passed** (30 new, `location_test.dart`; the total includes the Sprint 2 tests added on 11 Dec): drawn shapes (usable, too few corners, crossing, too thin, too big; middle and size; inside an L-shape, distance to the nearest side), leaving and arriving for a drawn shape (no alert 10 m past its edge), a drawn place listed as "Own shape" and kept as it is when edited without a map; distance and wording ("1 km", "230 m"); the smaller of two overlapping places wins; the away alert lasts until an arrival; sharing off by default (nothing sent); permission asked only after the explanation, consent recorded, first position sent with battery; small moves not sent, 400 m sent; Stop sharing (confirmed, consent withdrawn, nothing more sent); permission refused for good opens settings; the hint on link permissions; caregiver without access told plainly; "At Home" with last seen and battery; leaving home → banner, card and phone alert, then gone after arriving; the map screen in words without a key; adding a place (name and place required, Use where … is, Large), address search, the web note, Use where I am now, changing the size and removing (confirmed); SOS with and without location and the caregiver's See on map; every Sprint 3 screen at 360dp with extra-large text in EN and BM; Flutter's tap-target, label and contrast checks in both colour modes |
| `supabase test db` | **90 / 90 passed** (36 new, in `location_test.sql`, including drawn shapes: refused shapes, middle and size filled in, leaving, the edge margin and arriving; the total includes the Sprint 2 tests added on 11 Dec) |
| Real stack in the browser (web build + local Supabase, 375px wide) | As Mak Siti: **My location** said "Aminah can see where you are", listed Home and Klinik Kesihatan, and (location blocked in the browser) "Open phone settings". Positions inserted as Mak Siti: the database wrote "exit Home"; as Aminah the home screen showed "Mak Siti left Home today at 2:51 AM. Last seen just now. Battery 63%." with See on map and Call; the map screen showed the no-map panel and everything in words. A position back home changed the open screen **live** to "At Home", "Here now" and "arrived at Home". Added "Masjid Jamek" (Small) with Use where Mak Siti is: saved with radius 100 m, `created_by` Aminah, and a `zone.added` audit row |
| Drawing a safe place in the browser (11 Dec, web key) | As Aminah: chose **Draw my own shape**, tapped 4 corners ("4 corners so far", the shape filled in after the third, a tap inside the shape also counted), used **Undo last corner** and **Start again**, saved. The database stored the 4 corners with the middle and size filled in (352 m); the list said "Own shape" and **See on map** drew the shape. Positions sent inside → outside → inside gave "left" then "arrived". The test place and positions were then removed. Two quick clicks less than a second apart are taken by Google's map as a double-click, so only one corner is added |
| Real Google map in the browser (11 Dec, web key) | As Aminah, **See on map** drew the Google map around USM with Mak Siti's pin at Home, both safe places as green circles, "At Home", "Last seen just now. Battery 64%." and "Accurate to about 15 m.". On **Add a safe place**, tapping the map gave "Where you tapped on the map" with the circle drawn there, and **Use where Mak Siti is** moved the circle to her position. The note reads "use a position or tap the map" |

Bugs found and fixed during the sprint:

- The location check could stay on a spinner forever if the browser's permission query
  failed; it now treats that as "not allowed yet".
- A stale web build cache left the location plugin unregistered on the web
  (`MissingPluginException`). Clearing `.dart_tool/flutter_build` fixed it; noted for
  anyone who sees it.
- Two positions saved in the same instant could show the older battery level; the
  newest row now wins ties (also for "left one place and entered another" at once).
- "Large (1.0 km)" now reads "Large (1 km)".
- The safe-place size used purple Material chips; it now uses the app's own choice
  cards (green, tick and "Selected"). The web note no longer says "tap the map" when
  there is no map.
- The guard on zones erased `created_by` for rows written by the seed (no signed-in user).

## Not in this sprint / notes

- **Not run on a phone yet** (still no Android SDK licences on this machine, and iOS
  needs a Mac). GPS, the foreground notification, background sending, the native map
  and address search are written to the plugins' setup guides and tested with fakes.
- **Drawing a safe place needs a map**, so it works on the web only until the phone keys
  exist. A drawn place opened where there is no map keeps its shape (the name can still
  be changed, or the place removed). Address search and "Use where … is" still make circles.
- **The phone map has not been drawn**: only the web key exists. On the web map, pin
  colours are ignored by Google, so safe places are shown as circles only (the phone
  apps add a faded green pin).
- iOS background location uses `UIBackgroundModes: location` with "While using"
  permission; untested.
- Statuses such as "Last seen 5 minutes ago" update when new data arrives or the screen
  reopens, not on a timer.
- The 7-day history on the map screen is a list; a drawn trail on the map is not built.
