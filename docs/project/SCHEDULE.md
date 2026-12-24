# Project schedule

Machine-readable version: [`schedule.csv`](schedule.csv) (one row per bar; import it into
Excel, Google Sheets, GanttProject or Mermaid to draw the Gantt chart).

## How commits map to the chart

Every commit subject starts with its task ID, e.g. `[S0-T05] Add senior-friendly design
system`. To list the commits for one bar:

```
git log --oneline --grep "\[S0-T05\]"
```

Commit dates are the real time the work was committed; they are not back- or forward-dated.
Sprint 0 was built and committed on 9 December 2026, so its tasks all sit on that day.
From Sprint 1, each task's commits land on the days the work is actually done, and new
task IDs (`S1-T01`, `S1-T02`, …) are added to `schedule.csv` as the sprint is planned.

## Plan (from 9 December 2026)

Assumptions, to adjust once the course deadlines are confirmed:

- Two-week sprints, built in the order of `IMPLEMENTATION_PLAN.md` §4.
- Sprint 2 gets three weeks because it spans the year-end break.
- Sprint 1 finished on 9 December, ahead of its planned 10–23 December slot.
- Sprint 2 was built on 10 December, ahead of its planned 24 December – 13 January slot
  (tasks `S2-T01` … `S2-T09` in `schedule.csv`). The later dates are left as planned
  (a buffer) until the team agrees to move them.
- Sprint 3 was built on 11 December, ahead of its planned 14–27 January slot
  (tasks `S3-T01` … `S3-T09`); its planned dates are also left as a buffer.
- Sprint 4 was built on 13 December, ahead of its planned 28 January – 10 February slot
  (tasks `S4-T01` … `S4-T09`); its planned dates are also left as a buffer.
- Sprint 5 was built on 14 December, ahead of its planned 11–24 February slot
  (tasks `S5-T01` … `S5-T09`); its planned dates are also left as a buffer.
- Sprint 5.5 (AI friend extensions: talk or type, memory book, nudges toward family) was
  added on 14 December as an extra sprint between 5 and 6 (tasks `S5.5-T01` … `S5.5-T08`,
  plan in `docs/sprints/SPRINT_5_5_PLAN.md`), owned by Luqmaan. It takes one week, so
  Sprints 6–8 moved back a week. The course submission is 28 December 2026, so these
  dates will be adjusted as the team sees fit.
  It was built on 14 December (`S5.5-T01` … `T08` done; the cited reminiscence studies
  are in `docs/research/REMINISCENCE_EVIDENCE.md`).
- Sprint 5.6 (reliable AI friend and memory notes: Gemini retries, Speak fixed, "Remember
  more", memory notes found by fixed rules) was added on 15 December after testing Sprint
  5.5 (tasks `S5.6-T01` … `S5.6-T09`, plan in `docs/sprints/SPRINT_5_6_PLAN.md`), owned by
  Luqmaan. It takes one week, so Sprints 6–8 moved back another week. It was built on
  15 December (report in `docs/sprints/SPRINT_5_6.md`).
- Sprint 5.7 (Kuro, a cat mascot for the AI friend and the courses, replacing Oyen) was
  added on 17 December (tasks `S5.7-T01` … `S5.7-T06`, plan in
  `docs/sprints/SPRINT_5_7_PLAN.md`), owned by Luqmaan. It takes one week, so Sprints 6–8
  moved back another week. It was built on 17 December (report in
  `docs/sprints/SPRINT_5_7.md`).
- Sprint 6 (Messaging: family chat, groups, report and block, the moderation queue) was
  built on 19 December (tasks `S6-T01` … `S6-T09`, plan and report in
  `docs/sprints/SPRINT_6_PLAN.md` and `SPRINT_6.md`).
- Sprint 6.1 (friend requests between older people, typing indicator, Sent / Delivered /
  Seen, and a Messages inbox) was added on 19 December at Luqmaan's request, to follow
  family chat (plan in `docs/sprints/SPRINT_6_1_PLAN.md`), owned by Luqmaan. It takes one
  week, so Sprints 7 and 8 moved back another week. It was built on 20 December (tasks
  `S6.1-T01` … `S6.1-T07`, report in `docs/sprints/SPRINT_6_1.md`).
- Sprint 7 (Admin web: dashboard, users and pausing, course editor, moderation additions,
  audit log) was planned and built on 21 December (tasks `S7-T01` … `S7-T09`, plan and
  report in `docs/sprints/SPRINT_7_PLAN.md` and `SPRINT_7.md`).
- Sprints 3, 4 and 6 only depend on Sprint 1, so with the team working in parallel they can
  overlap; the dates below are the sequential worst case.

| Sprint | Module | Owner | Start | End |
|--------|--------|-------|-------|-----|
| 0 | Foundation | Luqmaan | 9 Dec 2026 | 9 Dec 2026 (done) |
| 1 | Auth & Pairing | Luqmaan | 9 Dec 2026 | 9 Dec 2026 (done, ahead of the plan) |
| 2 | Health & Safety | Parisa | 24 Dec 2026 | 13 Jan 2027 (built 10 Dec 2026) |
| 3 | Geofencing & Map | Raza | 14 Jan 2027 | 27 Jan 2027 (built 11 Dec 2026) |
| 4 | Learning | Leena | 28 Jan 2027 | 10 Feb 2027 (built 13 Dec 2026) |
| 5 | AI | Numaan | 11 Feb 2027 | 24 Feb 2027 (built 14 Dec 2026) |
| 5.5 | AI friend extensions | Luqmaan | 25 Feb 2027 | 3 Mar 2027 (built 14 Dec 2026) |
| 5.6 | Reliable AI friend and memory notes | Luqmaan | 4 Mar 2027 | 10 Mar 2027 (built 15 Dec 2026) |
| 5.7 | Mascot (Kuro) | Luqmaan | 11 Mar 2027 | 17 Mar 2027 (built 17 Dec 2026) |
| 6 | Messaging | Numaan | 18 Mar 2027 | 31 Mar 2027 (built 19 Dec 2026) |
| 6.1 | Friends and live chat details | Luqmaan | 1 Apr 2027 | 7 Apr 2027 (built 20 Dec 2026) |
| 7 | Admin Web | Luqmaan | 8 Apr 2027 | 21 Apr 2027 (built 21 Dec 2026) |
| 8 | Integration & QA | Whole team | 22 Apr 2027 | 5 May 2027 |

```mermaid
gantt
  title Babushka! build plan
  dateFormat YYYY-MM-DD
  section Foundation
  Sprint 0 Foundation        :done, s0, 2026-12-09, 1d
  section Modules
  Sprint 1 Auth & Pairing    :done, s1, 2026-12-09, 1d
  Sprint 2 Health & Safety   :s2, 2026-12-24, 21d
  Sprint 3 Geofencing & Map  :s3, after s2, 14d
  Sprint 4 Learning          :s4, after s3, 14d
  Sprint 5 AI                :s5, after s4, 14d
  Sprint 5.5 AI friend extras :s55, after s5, 7d
  Sprint 5.6 AI fixes, notes  :s56, after s55, 7d
  Sprint 5.7 Mascot Kuro      :s57, after s56, 7d
  Sprint 6 Messaging         :s6, after s57, 14d
  Sprint 6.1 Friends, live chat :s61, after s6, 7d
  Sprint 7 Admin Web         :s7, after s61, 14d
  section Release
  Sprint 8 Integration & QA  :s8, after s7, 14d
```
