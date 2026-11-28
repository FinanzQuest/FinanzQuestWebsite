# Legal TODO

Status of Impressum and Datenschutz for finanzquest.app and the app
(app.finanzquest.app). Last updated: 2026-11-28.

## Done

- Impressum (`src/routes/impressum/+page.svelte`), § 5 DDG, complete
- Datenschutz for the landing page (`src/routes/datenschutz/+page.svelte`),
  no TODOs left
- Data processing agreement (AVV) with Hetzner signed

## Open

1. **App privacy policy at `https://app.finanzquest.app/datenschutz`.**
   The landing page already links there; the route does not exist yet
   (`frontend/app/` only has `(auth)`, `(dashboard)`, `error`).
   Prompt for a Claude Code session in the app repo: see below.
2. **Server: limit journal retention to 14 days.** The landing page's privacy
   policy promises that error log entries (IP, URI, user agent) are deleted
   after 14 days at the latest. Caddy has no access logs; 5xx errors go to the
   systemd journal, which currently has no time limit. In the server config:
   ```nix
   services.journald.extraConfig = ''
     MaxRetentionSec=14day
   '';
   ```
   then `nixos-rebuild switch`. If you pick another period, update
   section 3 of the Datenschutz page.
3. **Roles with schools (decision, ideally checked by a lawyer).** If teachers
   use the app on behalf of their school, FinanzQuest is usually the school's
   processor under Art. 28 GDPR: every school then needs a data processing
   agreement with you. Settle this before rolling out to schools.
4. **Inactive accounts:** decide on a retention period and deletion rule
   (needed for the app's privacy policy).

## Prompt for the app repo (`/home/johannes/FinanzQuest/frontend`)

```text
Aufgabe: Lege in der FinanzQuest-App eine Datenschutzerklärung unter der Route
/datenschutz an. Sie muss öffentlich erreichbar sein, also ohne Login. Die
Landingpage https://finanzquest.app/datenschutz verlinkt bereits auf
https://app.finanzquest.app/datenschutz.

Kontext
- Next.js-App unter app/ mit den Route-Gruppen (auth), (dashboard), error.
  Die Seite darf nicht hinter der Auth-Middleware liegen. Prüfe middleware.ts
  bzw. die Auth-Konfiguration und nimm /datenschutz ausdrücklich aus.
- Läuft auf einem eigenen Hetzner-Server (NixOS) hinter einem Host-Caddy.
  Der Vertrag zur Auftragsverarbeitung mit der Hetzner Online GmbH,
  Industriestr. 25, 91710 Gunzenhausen, ist abgeschlossen.
- Verantwortlicher: Johannes Till Schmidt, Lerchenfeldstraße 21, 80538 München,
  Tel. +49 177 6858496, kontakt@finanzquest.app
- Aufsichtsbehörde: Bayerisches Landesamt für Datenschutzaufsicht (BayLDA),
  Promenade 18, 91522 Ansbach
- Nutzer sind Schülerinnen und Schüler, oft minderjährig, sowie Lehrkräfte.
  Die App wird im Wirtschaftsunterricht eingesetzt.

Vorgehen
1. Ermittle aus dem Code, welche personenbezogenen Daten die App tatsächlich
   verarbeitet. Erfinde nichts, alles muss aus dem Code belegbar sein. Schau
   gezielt per Grep in: Datenbankschema/Models, Registrierung und Login
   (welche Felder?), Sessions/Cookies/localStorage, Lernfortschritt und
   Spielgeld-Depot, Kurs- bzw. Wertpapierdaten (welche externen APIs, werden
   dabei Nutzerdaten übertragen?), E-Mail-Versand, Logging, Fehler-Tracking,
   Analytics, extern geladene Fonts, Skripte oder CDNs. Lies keine Lockfiles
   und kein node_modules.
2. Schreibe die Datenschutzerklärung auf Deutsch, Code und Kommentare auf
   Englisch. Gliederung:
   Verantwortlicher · Überblick · Hosting (Hetzner, Auftragsverarbeitung) und
   Server-Logs · Benutzerkonto und Registrierung · Nutzung im Unterricht
   (Rolle der Schule/Lehrkraft, Klassen) · Lernfortschritt und
   Spielgeld-Simulation · Cookies und lokale Speicherung (nur technisch
   notwendige? Dann Rechtsgrundlage § 25 Abs. 2 TDDDG) · externe Dienste
   (nur die, die du im Code findest) · Speicherdauer und Löschung des Kontos ·
   Minderjährige · Rechte der Betroffenen (Art. 15–20, Widerspruch nach
   Art. 21 hervorgehoben, Beschwerderecht beim BayLDA) · Stand-Datum.
   Gib für jede Verarbeitung die Rechtsgrundlage nach Art. 6 DSGVO an.
3. Wo der Code eine Frage nicht beantwortet, setze [TODO: …], z. B. bei:
   - Rollenverteilung mit den Schulen: Ist FinanzQuest Auftragsverarbeiter
     der Schule oder selbst verantwortlich?
   - Speicherdauer inaktiver Konten
   - Speicherdauer der Server-Logs
4. Übernimm Layout und Styling der App für öffentliche Seiten (wie (auth)).
   Verlinke /datenschutz im Footer bzw. auf Login und Registrierung, und lege
   daneben einen Link auf https://finanzquest.app/impressum. Ein eigenes
   Impressum braucht die App nicht.
5. Prüfe mit Lint, Typecheck und Build des Projekts. Rufe /datenschutz
   ausgeloggt auf, die Seite muss ohne Redirect laden.

Antworte in höchstens 20 Zeilen: geänderte Dateien, gefundene
Datenverarbeitungen (mit Fundstelle im Code), die Liste aller [TODO]s.
Committe nichts.
```
