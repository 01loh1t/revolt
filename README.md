# ReVolt

**Know what your CEB bill really costs, and what solar could save your family.**

A phone-first web app for Mauritian households: it breaks a CEB electricity bill down band by band, checks whether rooftop solar pays off under the 2026 government scheme, and works out how long a home battery lasts in a cyclone power cut. Built in 24 hours at a hackathon (Theme: *Powered to Live Better*, Mauritius, November 2026).

**Live app:** <https://revolt-p1bu.onrender.com> (open it on a phone, no account needed)
*Free hosting plan: the first load after a quiet spell can take up to a minute while the server wakes up.*

![Bill calculator, solar check and cyclone mode](docs/screenshots/revolt-screens.png)

> The app started as "Power Check", so the code folders are still called `PowerCheck.Api` and `PowerCheck.Web`. Same app.

---

## The problem
On **1 May 2026** CEB electricity rates went up by **about 15%** (General Notice No. 473 of 2026). An average Mauritian home uses about **201.5 kWh a month** (Statistics Mauritius, 2025). At 200 kWh, a tariff 110 bill went from **Rs 1,058.25 to Rs 1,216.75**: Rs 158.50 more a month, **Rs 1,902 more a year**.

Families see one total on the bill, but not *why* it is so high: the price per kWh climbs band by band. Solar is pushed as the answer, but the 2026 household scheme is hard to judge: a 25% grant capped at Rs 75,000, a processing fee, and a **different tariff once you have solar** (prosumer tariff 150A, with its own minimum charge). And every cyclone season the grid goes down, and ordinary rooftop solar switches off with it.

## What it does
| Screen | What you get |
|---|---|
| **Bill calculator** | Type the kWh from your CEB bill: the bill **band by band** with the real 2026 CEB rates, the minimum charge, and a tariff picker (110 / 110A / 120 / 140). |
| **Solar check** | Your bill **today vs with solar** under the 2026 scheme: the solar home's bill on **prosumer tariff 150A**, monthly savings, install cost **after the 25% grant, incl. the Rs 2,000 fee**, payback time, the **export credit shown separately** (not counted in savings), and every assumption with its source. |
| **Cyclone mode** | Tick the appliances to keep running and for how many hours: **how long a 5 kWh home battery lasts** in a power cut (e.g. fridge + Wi-Fi + one LED light: *up to about 4.1 days*). Plus a **48-hour wind outlook** from OpenWeather turned into battery advice, and a line in Kreol. |
| **My readings** | Save each month's kWh: the bill for that month (priced with the tariff **in force that month**), a 6-month chart and the trend. |

Example: 200 kWh a month, tariff 110 → **Rs 1,216.75** today. With a 2 kWp system: **Rs 211.60** a month (tariff 150A), **saves Rs 1,005.15 a month**, cost after grant and fee Rs 155,750, back in about 13 years.

### Why cyclones
In a cyclone the CEB grid goes down, and grid-tied rooftop solar is required to switch off with it (CEB SSDG Grid Code, sections 2.5.1 and 2.5.2). **Only a battery keeps the fridge cold.** The wind outlook uses the WMO Beaufort scale on sustained wind, gives **battery advice only**, and always points to MMS for official warnings. If OpenWeather can't be reached, it shows a real saved forecast and says so, so the page never breaks.

## Tech stack
| Part | Technology |
|---|---|
| Website (phone first) | **Blazor** (Interactive Server) + **MudBlazor**, .NET 10 |
| API | **ASP.NET Core minimal API**, .NET 10, Swagger |
| Database | **SQLite** with **EF Core** migrations, seeded from the CSV files in `data/seed/` on start |
| Weather | OpenWeather API (key kept in user secrets / app settings, never in the repo) |
| Tests | **xUnit** data integrity tests (36), API checks in CI, manual test cases |
| CI | **GitHub Actions** on every pull request |
| Hosting | **Docker** on **Render** (free plan); an Azure App Service script is included too |

```
Phone browser ──► Website (Blazor Server) ──► API (/api/...) ──► SQLite (seeded from data/seed)
                                                  └──► OpenWeather (wind outlook, saved forecast if offline)
```
Endpoints and rules are defined in **[`docs/api-contract.md`](docs/api-contract.md)**.

## Data sources
Every number in the app comes from an official or checkable source, stored in [`data/seed/`](data/seed/) and loaded into the database. The full list, with links, retrieval dates and the checks done on every file, is in **[`data/sources/README.md`](data/sources/README.md)**.

| Data | Source |
|---|---|
| 2026 tariffs and minimum charges | CEB, "Tariffs & Rates" ([ceb.mu/tariffs](https://ceb.mu/tariffs)); General Notice No. 473 of 2026 |
| 2023 tariffs and minimum charges | CEB tariff schedule; General Notice No. 1804 of 2022 |
| Prosumer tariffs 150A / 150B (homes with solar) | General Notice No. 473 of 2026, Appendix VIII, pp. 2230–2231 |
| 2026 household solar scheme | CEB Household Rooftop Solar PV Scheme leaflet, revised July 2026 |
| Solar system prices, panel ageing | CEB "Solar PV Comparison" price guide ([ceb.mu/pv_calculator](https://ceb.mu/pv_calculator)) |
| Solar output in Mauritius | PVGIS 5.3, European Commission JRC (113.71 kWh per kWp per month) |
| Households and average use | Statistics Mauritius, Energy and Water Statistics 2025, Table 11 |
| Cyclone mode: appliances, battery, inverter | Courts Mammouth (fridge energy label), Huawei LUNA2000 / SUN2000 datasheets, Virginia Tech BSE-301NP, US FTC, TP-Link |
| Cyclone mode: wind | OpenWeather 5-day / 3-hour forecast; Met Office Beaufort scale |

Known limits shown on screen: the CST charge above 500 kWh is "pending URA approval"; battery time is "up to" (a new, fully charged battery); system prices are CEB estimates.

## Testing
- **CI on every pull request** ([`.github/workflows/ci.yml`](.github/workflows/ci.yml)): builds everything, runs the **36 data integrity tests** on `data/seed/`, starts the API on a fresh database and checks **16 real results**, e.g. 200 kWh = Rs 1,216.75 and 200 kWh + 3 kWp with solar = Rs 211.60.
- **Manual test cases** in [`tests/test-cases/`](tests/test-cases/) for the bill, solar, readings and cyclone screens, with expected values worked out from the seed data, run on iPhone and Android.
- **One-command local check**: [`scripts/check-app.ps1`](scripts/check-app.ps1).

## How the work was run
- Feature branches → **`submain`** (integration, tested) → **`main`** (working demo), both protected: pull request required, no force push.
- 18 key decisions logged with times in **[`docs/decision-log.md`](docs/decision-log.md)**.
- Feature freeze tagged **`v1-demo`**; after it, only bug fixes, docs and deployment.

## How to run

### You need
- **.NET 10 SDK** (`dotnet --version` should show `10.x`)
- **Git**

### 1. Get the code
```bash
git clone https://github.com/01loh1t/revolt.git
cd revolt
```

> The website gets all its numbers from the API, so start the API (step 2) before the website (step 3).

### 2. Start the API (terminal 1)
```bash
dotnet run --project backend/PowerCheck.Api
```
- Wait for `Now listening on: http://localhost:5012`.
- On first start it creates `app.db` and fills it from `data/seed/`.
- Check: <http://localhost:5012/health> shows `{"status":"ok"}`. All endpoints: <http://localhost:5012/swagger>.
- Optional live wind data: `dotnet user-secrets set "OpenWeather:ApiKey" "<your key>" --project backend/PowerCheck.Api`. Without a key it uses the saved real forecast.

### 3. Start the website (terminal 2)
```bash
dotnet run --project frontend/PowerCheck.Web
```
Open <http://localhost:5062>. The website calls the API at `ApiBaseUrl` in `frontend/PowerCheck.Web/appsettings.json`. `"UseMockApi": true` shows built-in sample data, only for working on the layout without the API.

### Or: Visual Studio
Open `PowerCheck.slnx` → right-click the solution → **Configure Startup Projects…** → **Multiple startup projects**, set **PowerCheck.Api** (first) and **PowerCheck.Web** to **Start** → **Ctrl+F5**.

### 4. Check everything works (one command)
```bash
powershell -ExecutionPolicy Bypass -File scripts\check-app.ps1
```
Builds, starts both apps with real data, checks the key numbers, opens the site, and stops both when you press Enter.

### Open it on a phone
`scripts\phone-test.ps1 -Tunnel` (needs `devtunnel`) prints an `https://...devtunnels.ms` link that works on any network. Without `-Tunnel` it prints a same-Wi-Fi link.

### Reset the database
Stop the API, delete `backend/PowerCheck.Api/app.db*`, start it again: it reseeds from `data/seed/`.

## Deploy
**Render (live app):** the repo has a [`Dockerfile`](Dockerfile) and a [`render.yaml`](render.yaml) Blueprint. One free web service runs both apps: the API on an internal port and the website on the public one. On Render: **New → Blueprint**, pick this repo, optionally set `OpenWeather__ApiKey`, deploy.

**Azure App Service (alternative):** [`scripts/deploy-azure.ps1`](scripts/deploy-azure.ps1) creates two Linux App Service apps (API and website), publishes both, sets `ApiBaseUrl` and WebSockets (needed by Blazor Server), and checks the bill for 200 kWh.

## Limits and future ideas
- **Login per household**, so each family keeps its own readings (today readings are one shared list for the demo).
- **Three-phase homes**: the API supports tariff 150B (`phase: "three"`); the screen assumes single-phase.
- Compare panel sizes side by side and share a result.

## AI use
Built with **Claude (Anthropic)** as a coding assistant. On the backend, I gave Claude the team's agreed API contract and the data lead's sources, and it wrote much of the endpoint and calculation code from them. I decided the rules (the bill never goes below the CEB minimum charge, the export credit stays out of savings, battery time is "up to about") and tested every endpoint in Swagger and Postman against the official figures before each pull request. When prosumer tariff 150A turned up in the Gazette, I had the solar maths rebuilt around it and re-checked the result (200 kWh + 3 kWp = Rs 211.60).

**Every number in the app comes from the sourced files in `data/`, not from AI.**

## Team
Built in 24 hours by a team of five. **My role: backend lead** (API, bill and solar calculations, readings and cyclone endpoints, OpenWeather outlook). Worked closely with **Anikait Vihaan Seetohul** (data lead) and **Rohini Devi Beegoo** (frontend).

## Repo layout
| Folder / file | Use |
|---|---|
| `backend/PowerCheck.Api/` | API: endpoints, calculations, database, seeder |
| `frontend/PowerCheck.Web/` | Phone-first website (Blazor + MudBlazor) |
| `data/seed/` | All figures as CSV, loaded into the database |
| `data/sources/` | Source list, checks and raw downloads (PVGIS, OpenWeather, NASA POWER) |
| `tests/PowerCheck.DataTests/` | 36 automated data integrity tests (run in CI) |
| `tests/test-cases/` | Manual test cases with expected results |
| `scripts/` | `check-app.ps1`, `phone-test.ps1`, `deploy-azure.ps1` |
| `Dockerfile`, `render.yaml`, `deploy/` | Container and Render setup for the live app |
| `docs/api-contract.md` | API endpoints, rules and change history |
| `docs/decision-log.md` | Key decisions with times |
| `docs/logo/` | ReVolt logo files |
