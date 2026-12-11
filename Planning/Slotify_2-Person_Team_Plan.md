# Slotify — 2-Person Team Kickoff Plan

*For two beginners building together. Based on the existing 8-week Slotify work plan.*

---

## 1. The Split: Frontend Owner vs Backend Owner

With two total beginners, the biggest risk isn't skill — it's **context-switching**. If you both touch UI and database logic interchangeably every day, you'll spend more time re-orienting than building. Instead, each person "owns" a layer end-to-end and you pair up at the integration points.

| | **Person A — Frontend & Design** | **Person B — Backend & Data** |
|---|---|---|
| Owns | Flutter UI, screens, navigation, Figma | Firebase Auth, Firestore schema, booking logic |
| Learns first | Flutter widgets, layouts, state | Firestore, security rules, queries |
| Ships | What the user sees and taps | What makes it actually work |

You still pair together every week to wire the two sides together — that's where you'll learn the most from each other.

*(If you'd rather split by feature/role — e.g. one of you owns the whole Shopkeeper side, the other owns Customer + Admin — that also works. The layer split above is just easier for two people with no prior experience, since each of you only has to learn one new toolset deeply.)*

---

## 2. Before Week 1: One-Time Setup (do this together, same call)

1. Create a shared **GitHub repo** (private is fine) — this is your single source of truth for code.
2. Create a shared **Firebase project** — both of you get added as owners.
3. Create a shared **Figma file** — free tier is enough for two people.
4. Pick a lightweight task tracker — a Trello board or Notion table with columns *To Do / Doing / Done* works well for a 2-person team. Don't overbuild this.
5. Set a **recurring sync**: two 30-minute calls a week (e.g. Monday kickoff, Thursday integration check) plus a daily 5-minute async check-in (a WhatsApp/Discord message: "yesterday / today / blockers").
6. Both install **Flutter SDK + VS Code (or Android Studio)** — even the backend owner needs to run the app locally to test their logic.

---

## 3. Week-by-Week Plan

### Week 1 — Research & Learning Foundations
- **Both:** Talk to 5–10 salon/barbershop owners about how they currently handle bookings, what breaks, what they'd want. Write up notes together.
- **Person A:** Work through a Flutter fundamentals tutorial — widgets, layouts, navigation between screens.
- **Person B:** Work through a Firebase fundamentals tutorial — Authentication, Firestore basics, reading/writing documents.
- **End of week:** A shared doc of interview findings + a "Hello World" Flutter app that reads one value from Firestore. Small, but proves your two worlds connect.

### Week 2 — Plan & Design
- **Both:** Review interview notes, lock the first-version feature list (sign-up/login, shop profile, staff & hours, live slots, book/cancel/reschedule, dashboard, history & reminders, double-booking protection).
- **Person A:** Build Figma wireframes for the core screens across all three roles (use the existing screen list as your checklist).
- **Person B:** Design the Firestore data model — collections for `users`, `shops`, `services`, `staff`, `slots`, `bookings` — and write down field names before any code is written.
- **Sync:** Walk through the Figma screens and the data model together and check they actually match — e.g. every field shown on a screen needs to exist in the schema.

### Week 3 — Project Setup & Login
- **Both:** Initialize the Flutter project and connect it to Firebase (Auth, Firestore, Cloud Messaging).
- **Person A:** Build the sign-up/login screens and role-based navigation (Admin / User / Shopkeeper land on different home screens).
- **Person B:** Build the Firebase Auth logic — sign-up, login, storing role on the user document.
- **Pair session:** Wire the login UI to the auth logic. Goal: all three roles can create an account and log in.

### Week 4 — Shopkeeper Tools
- **Person A:** Shop profile UI, services & pricing screens, staff management screens.
- **Person B:** Firestore CRUD logic for shops/services/staff, plus the working-hours → available-slot generation logic (this is the trickiest logic in the whole app — start it early).
- **Pair session:** A shopkeeper account can create a shop, add a service, add a staff member with working hours.

### Week 5 — User Booking
- **Person A:** Shop browsing/search UI, shop details page, the booking flow (service → staff → date → time), confirmation screen.
- **Person B:** Query logic for available slots, writing a booking to Firestore, and double-booking protection (reject a slot that's already taken).
- **Pair session:** Full test — a customer account books a real appointment against a real shop created in Week 4.

### Week 6 — Admin & Management
- **Person A:** Admin dashboard UI, shop approval screen, cancel/reschedule UI for customers.
- **Person B:** Admin backend logic (approve/reject/suspend shops, user management), cancel/reschedule/history logic.
- **Pair session:** Full role loop test — Admin approves shop → Shopkeeper opens slots → Customer books → Customer cancels.

### Week 7 — Testing
- **Both:** Test role permissions, booking flows, slot conflicts, error states, and notification reminders — together, on the same call, trying to break each other's work.
- **Person A:** Fix UI bugs, polish rough screens.
- **Person B:** Fix backend bugs — edge cases like double-booking, past-date booking, deleted staff with existing bookings.
- Keep a running bug list in your tracker; don't fix silently, log it so you both see progress.

### Week 8 — Launch Prep
- **Both:** Burn down remaining bugs from Week 7's list.
- **Person A:** Visual polish, record the demo walkthrough video.
- **Person B:** Seed realistic demo data, write a short technical README (what's built, what's not, known limitations).
- **Both:** Rehearse the demo/presentation together at least twice before showing anyone.

---

## 4. Ways of Working That Actually Matter for Two People

- **Git basics:** Work on separate branches (`frontend`, `backend`, or per-feature) and merge into `main` weekly at your Thursday sync, not daily — fewer, calmer merges beat constant small ones for a 2-person team.
- **Don't let one person silently block the other.** If Person A needs a Firestore field that doesn't exist yet, that's a same-day Slack message, not a Thursday surprise.
- **Write down the data model once, in one place, and treat it as the contract between you.** Most 2-person app project friction comes from frontend and backend quietly assuming different field names.
- **Pair on the hard 20%:** slot-generation logic, double-booking protection, and role-based routing are worth doing together rather than solo, even though they technically belong to one owner.

---

## 5. Your Concrete Next Steps (this week)

1. Both — do the one-time setup in Section 2 on a single call.
2. Both — line up your 5–10 shopkeeper interviews for Week 1 research.
3. Person A — start a Flutter basics tutorial today.
4. Person B — start a Firebase/Firestore basics tutorial today.
5. Book your two recurring weekly sync slots on both calendars now, before momentum fades.
