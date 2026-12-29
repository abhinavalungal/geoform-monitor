# GeoMonitor

**Data quality and reporting follow-up, automated.** GeoMonitor syncs data from two APIs into PostgreSQL and tells an operations team which vessels need action, who owns them and what is wrong with their regulatory data, without anyone checking vessel by vessel. It also follows error fixes, vessel handovers, regulatory status and contract deliverables.

## Results

- **In use:** GeoServe's emission team works with it.
- **Always recent:** vessel reports refresh three times a day, and data-quality errors every hour.
- **58 automated tests** cover the business rules.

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

### Skills used in this project

| Area | Skills and highlights |
|---|---|
| **Backend** | ![Full-Stack Development](https://img.shields.io/badge/Full--Stack_Development-1f6feb?style=flat-square) ![JavaScript](https://img.shields.io/badge/JavaScript-1f6feb?style=flat-square) ![Node.js](https://img.shields.io/badge/Node.js-1f6feb?style=flat-square) ![REST API Development](https://img.shields.io/badge/REST_API_Development-1f6feb?style=flat-square)<br>Netlify serverless functions, connected to DNV Veracity and Microsoft Graph |
| **Data** | ![PostgreSQL](https://img.shields.io/badge/PostgreSQL-0f766e?style=flat-square) ![SQL & Database Design](https://img.shields.io/badge/SQL_%26_Database_Design-0f766e?style=flat-square) ![Indexing](https://img.shields.io/badge/Indexing-0f766e?style=flat-square)<br>Vessel, data-quality, handover and regulatory tables on Supabase |
| **Security** | ![Authentication & Authorization](https://img.shields.io/badge/Authentication_%26_Authorization-b45309?style=flat-square) ![JWT](https://img.shields.io/badge/JWT-b45309?style=flat-square) ![OAuth2](https://img.shields.io/badge/OAuth2-b45309?style=flat-square)<br>Supabase sign-in, admin checks and client-credentials tokens |
| **Quality** | ![Testing](https://img.shields.io/badge/Testing-475569?style=flat-square) ![Performance](https://img.shields.io/badge/Performance-475569?style=flat-square)<br>58 automated tests on the business rules; vessel responses are cached |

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
    A["Vessel forms API"] -->|3x daily| I["Ingest job: dedupe and upsert"]
    B["DNV Veracity API"] -->|hourly| S["Sync job: verify and reconcile"]
    I --> C[(PostgreSQL)]
    S --> C
    T["Team entries: handovers, status, deliverables"] --> C
    I -->|new voyage| G["Email to PIC"]
    C --> E["Overview, Vessel Tracker, PIC Monitor"]
    C --> F["Data Quality and Error Solver"]
    C --> H["Vessel Dictionary and Deliverables"]
```

### Data pipelines

| Job | What happens |
|---|---|
| **Form ingest** | A scheduled serverless function fetches up to 15 vessels at once over a 45-day window, keeps one row per vessel and date, upserts, prunes old rows and logs the run. The window is wide because approvals are often signed off weeks after the report date |
| **Voyage change** | Each run compares the latest voyage number with the stored one and emails the person in charge when it changes. A day with no voyage never overwrites it |
| **Error sync** | Signs in with OAuth 2.0 and reads the DNV datasets in parallel, 1,000 rows a page. Repeated rows are dropped by hash and the total is checked against what DNV reports |
| **Reconcile** | DNV only returns checks that are still failing, so an error is resolved when it is missing from a **complete** read. A partial read closes nothing and is logged |
| **History** | A daily snapshot of open errors feeds the trends. Every sync run is recorded, so the dashboard shows when data last arrived |

### Approval status

- Every active vessel is **current** (approved up to 6 days ago), **overdue** (more than 6 days) or has **no usable date**.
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
- **Honest trends:** errors that existed before tracking began count as the opening balance, not as new.
- **Early warning:** unusual spikes in new errors and errors that come back are flagged.
- **Turnaround:** median and average time from raised to resolved.

**Built with:** JavaScript, Netlify Functions (Node.js), PostgreSQL, Supabase, DNV Veracity API and Microsoft Graph email.

## Screenshots

Sensitive values are masked. In order: Vessel Tracker, PIC Monitor, Data Quality, Vessel handovers. Click one to see it full size.

<p align="center">
<a href="docs/screens/geomonitor-2-vessel-tracker.png"><img src="docs/screens/geomonitor-2-vessel-tracker.png" width="49%" align="top" alt="Vessel Tracker"></a>
<a href="docs/screens/geomonitor-3-pic-monitor.png"><img src="docs/screens/geomonitor-3-pic-monitor.png" width="49%" align="top" alt="PIC Monitor"></a>
<a href="docs/screens/geomonitor-4-data-quality.png"><img src="docs/screens/geomonitor-4-data-quality.png" width="49%" align="top" alt="Data Quality"></a>
<a href="docs/screens/geomonitor-5-handover.png"><img src="docs/screens/geomonitor-5-handover.png" width="49%" align="top" alt="Vessel handovers, shown with made-up data"></a>
</p>

*The handover screen is shown with made-up data.*
