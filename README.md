# Bhuwan Puri – Portfolio

Personal profile website (static HTML/CSS, no build step) for my transition into Data Analytics.

Live site: `https://<your-github-username>.github.io/` (or `/<repo-name>/`)

## Deploy on GitHub Pages

1. Create a GitHub repo. For a root URL (`https://<username>.github.io/`) name it `<username>.github.io`.
2. Push these files:
   ```
   git init
   git add .
   git commit -m "Add portfolio site"
   git branch -M main
   git remote add origin https://github.com/<username>/<repo>.git
   git push -u origin main
   ```
3. On GitHub: **Settings → Pages → Build and deployment → Source: Deploy from a branch → `main` / `/ (root)` → Save**.
4. Site is live in about a minute.

## What's included

- `index.html`, `style.css`: the site, with a light/dark toggle (follows the OS setting by default and remembers your choice).
- `Bhuwan_Puri_Resume.pdf`: linked from the "Download resume" button. Replace it with a newer file under the same name to update it.
- `projects/incident-sla-analysis/`: complete case study (synthetic data, 8 SQL queries, DAX measures, findings).
- `projects/sql-case-study/`: complete case study on the open Chinook database (10 SQL queries, findings, caveats).
- `projects/excel-sales-report/`: Excel workbook with a formula-driven summary and charts (synthetic data).

## Customize

- Add more projects as new cards in the Projects section of `index.html`.
- Add LinkedIn / GitHub links in the Contact section.
- Build the Power BI report from `measures.dax`, save screenshots in `projects/incident-sla-analysis/screenshots/`, and link them from that project's README.
