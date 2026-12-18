# Swachh Saathi (स्वच्छ साथी)

AI-based smart public toilet hygiene monitoring and maintenance platform.
Problem statement PS17 · Team The Merge Conflict

**Live app:** [your GitHub Pages link]

## The idea
We don't wait for people to complain that a toilet is dirty. We predict when it will need cleaning and send a cleaner before it gets dirty.

Each toilet gets a live **health score (0–100)** from four signals:
- **User feedback:** QR page (icons, text, voice note, photo), exit button panel, toll-free keypad line, attendant
- **Inspection records:** QR check-in, checklist, before and after photos, supervisor checks
- **Usage patterns:** door, lock and flush counts, peak hours, attention level
- **Sensors:** smell (MQ-135), water level, wet floor, humidity, bin, light, SOS. No cameras.

## Pages
| Page | What it does |
|---|---|
| Home | Live status of 10 real Pune public toilets |
| Toilet map | Pins coloured by score, find the nearest clean toilet |
| Report a problem | Every user can report: smartphone, basic phone or no phone |
| AI predictive cleaning | Predicts cleaning needs, frequent problems, maintenance, cleaning schedule |
| Dashboard | Admin view: key numbers, toilet cards, alerts, cleaners, tickets |
| Sensors | Live sensor readings and automatic fan and pump |
| Inspection records | Every cleaning with who, when, how long, photos and result |
| Worker | Cleaner app: tasks, QR start, checklist, photos, unsafe button |
| Supervisor | Assign cleaners, verify records, spot checks, repairs |

## Demo logins
| Role | ID | Password |
|---|---|---|
| Worker | C-07 | clean07 |
| Supervisor | S-01 | super01 |
| Admin | A-01 | admin01 |

## Tech
- **Frontend:** one HTML/CSS/JavaScript file (`index.html`), Leaflet map
- **Backend:** Supabase (PostgreSQL database, staff logins, live updates, row level security)
- **Database setup:** `swachh_saathi_supabase.sql`, then `swachh_saathi_staff.sql`

Toilet locations are real places in Pune. Usage and sensor readings are simulated for the demo until ESP32 sensor boxes are connected.
