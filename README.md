# GeoMonitor

**Emission reporting follow-up, automated.** GeoMonitor tells a maritime emissions team which vessels need action, who owns them and what is wrong with their regulatory data, without anyone checking vessel by vessel. It also follows error fixes, vessel handovers, regulatory status and contract deliverables.

> This page describes the current GeoMonitor, whose source is private. The code here is an [early version](#about-the-code-in-this-repository).

![Overview](docs/screens/geomonitor-1-overview.png)

## What it tracks

| Area | What you can see |
|---|---|
| Report approvals | Whether each vessel is current, overdue or has no date |
| Regulatory data errors | New, resolved and recurring errors, and how long each has been open |
| Error fixes | Who reported it, the root cause, the corrective action and who resolved it |
| Vessel handovers | Vessels taken over, handed over or renamed, with date, person in charge (PIC) and the other company |
| Emission services | Services per vessel, service period, PIC and backup PIC |
| Regulatory status | IMO DCS, IMO CII, EU MRV, EU ETS, UK MRV, UK ETS and FuelEU, by year |
| Deliverables | What each customer contract covers |
| Team workload | Vessels and approval rate per PIC |
| Gaps | Open remarks, and vessels missing an IMO number, PIC or department |
| Account changes | A log of administrative actions |

What each person sees and can change depends on their role and department.

## My role

I shaped the Overview, Vessel Tracker, PIC Monitor and Data Quality workflows, aligned the source data, and contributed to sync, validation, missing-IMO fallback and data-quality monitoring. I also built the vessel handover, regulatory status and contract deliverables features.

## The problem

- Overdue and missing approvals were hard to spot across a fleet.
- Vessel status, approval age and follow-up context were spread across records.
- Workload and performance were hard to compare between people in charge (PICs).
- Regulatory data errors, new and resolved, had no clear view.

## What is now automatic

| Job | How GeoMonitor handles it |
|---|---|
| Finding the latest approval for each vessel | Vessel forms are pulled **three times a day**, so nobody works from yesterday's picture |
| Checking regulatory data errors | DNV Veracity checks sync **every hour** for IMO DCS / CII, EU MRV, UK MRV and FuelEU Maritime |
| Noticing that an error was fixed | It is marked resolved when DNV stops reporting it, and reopened if it returns |
| Noticing a new voyage | Voyage numbers are compared on each refresh and the PIC is emailed |
| Deciding what to look at first | Vessels are ranked by severity, number of errors and how long they have been open |
| Explaining an error to someone | One click gives the finding, evidence, recommended action and documented fix |

## How it works

```mermaid
flowchart LR
    A[Vessel reporting forms] -->|3x daily| C[(PostgreSQL)]
    B[DNV Veracity checks] -->|hourly| C
    C --> D[Status and error rules]
    D --> E[Overview, Vessel Tracker, PIC Monitor]
    D --> F[Data Quality and Error Solver]
    A -->|new voyage| G[Email to PIC]
    T[Team entries: handovers, status, deliverables] --> C
    C --> H[Vessel Dictionary and Deliverables]
```

### Approval status
- Every active vessel is **current** (approved up to 6 days ago), **overdue** (more than 6 days) or has **no usable date**.
- Forms are re-read over a 45-day window, so approvals signed off late are still picked up.
- Fleet health rolls up by department (Emission, Performance, Pool), principal and PIC.

### Data quality
The unit is a **vessel-period**: one vessel, in one regulation, for one reporting period.

```mermaid
flowchart LR
    A[DNV reports a failing check] --> B[Open: Errors]
    B --> C[Team records root cause and fix]
    C --> D{DNV still reports it?}
    D -->|yes| B
    D -->|no, period still open| E[Pending]
    D -->|no, period ended| F[Clean]
```

- **Clean is strict:** nothing failing *and* the reporting period has ended. Until then it stays Pending.
- **No false fixes:** errors are only closed after a complete read of the dataset. A partial or failed sync closes nothing and is logged.
- **Honest trends:** errors that existed before tracking began count as the opening balance, not as new.
- **Early warning:** unusual spikes in new errors and errors that come back are flagged.
- **Turnaround:** median and average time from raised to resolved.

**Built with:** JavaScript, Netlify Functions (Node.js), PostgreSQL, Supabase, DNV Veracity API and Microsoft Graph email.

## Screenshots

Sensitive values are masked.

![Vessel Tracker](docs/screens/geomonitor-2-vessel-tracker.png)
![PIC Monitor](docs/screens/geomonitor-3-pic-monitor.png)
![Data Quality](docs/screens/geomonitor-4-data-quality.png)

![Vessel handovers, shown with made-up data](docs/screens/geomonitor-5-handover.png)

*The handover screen is shown with made-up data.*

## About the code in this repository

An early single-page version in `index.html` (Chart.js, PapaParse, SheetJS): fleet overview, vessel tracker with inline editing, PIC and issue views, Excel / CSV import and export. With no database set, it runs on a made-up fleet and keeps edits in your browser.

To connect Supabase: run `schema.sql`, add Row Level Security policies that match your sign-in, then set `SB_URL` and `SB_ANON` (publishable key) in `index.html`.
