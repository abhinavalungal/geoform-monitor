# GeoMonitor (Geoform Monitor)

A web dashboard for following up vessel emission reports: which vessels are approved, which are overdue, who the person in charge (PIC) is, and what is blocking them.

## Features

- **Overview**: approval status by principal, PIC workload, approval date distribution, top reporting issues and vessels needing attention.
- **Vessel Tracker**: searchable fleet table with inline editing in Edit Mode.
- **PIC view**: status breakdown and approval rate per PIC.
- **Issues**: error heatmap, frequency ranking and month-on-month trend.
- **Analytics**: approval rate by principal, turnaround, and issues raised vs resolved.
- **Import and export**: upload Excel or CSV, export to CSV.
- **Audit history**: a log of manual edits.

## How it works

```mermaid
flowchart LR
    A[Excel / CSV upload] --> B[index.html dashboard]
    B <--> C[(Supabase: vessels, audit_log)]
```

- `index.html` is the whole front end (Chart.js, PapaParse, SheetJS). It reads and writes Supabase through its REST API.
- `netlify/functions/` holds a Node.js + PostgreSQL API. The current page does not call it.

## Setup

1. Create a Supabase project with `vessels` and `audit_log` tables. Do not rely on `schema.sql` as it stands: it is written in MySQL syntax and its columns differ from what the page uses. The page expects `field`, `old_val`, `new_val` and `by` in `audit_log` (plus `ts`), and also writes a `note` column to `vessels`.
2. Point the page at your project URL and **publishable (anon) key**, with Row Level Security enabled.
3. Serve the folder as a static site (for example on Netlify).

## Screenshots

These show a newer internal version of GeoMonitor. Data Quality, Vessel Dictionary, Deliverables, User Management and some Vessel Tracker columns are not in this repository. Sensitive values are masked.

![Overview](docs/screens/geomonitor-1-overview.png)
![Vessel Tracker](docs/screens/geomonitor-2-vessel-tracker.png)
![PIC Monitor](docs/screens/geomonitor-3-pic-monitor.png)
![Data Quality](docs/screens/geomonitor-4-data-quality.png)
