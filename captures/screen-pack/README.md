# Screen pack: all services and journeys (2 Dec 2026)

Built for Aditya's request to the design team: "Live App UI Screenshots – All Services & User Journeys". The screens are grouped into eight modules: Login, Main Dashboard, Banking, Recharges & Bills, Spice Pay, Accept Payments, Government Services and SHG Services. `INDEX.csv` tags each screen with its source:

- **Rebuilt from APK** (29): copy, layouts and assets come from v6.6.62. Names, amounts and IDs are invented. Home-section placement is server-driven (`init/v2`), so the Spice Pay, Accept Payments, Government and SHG tile rows are approximated. The welcome-carousel copy is a placeholder because the real carousel is server-hosted. The SHG intro is a server WebView.
- **Prototype (APK-based)**: from flows 09–14.
- **Live capture (staging)**: from the 13 Oct session.

To rebuild: `python3 scripts/render/screen-pack/build.py`, then `node shoot.mjs` (paths inside point to the scratchpad).
