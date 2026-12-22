# Z3 Coupé Garage

Kleine Web-App (PWA) für ein BMW Z3 Coupé: Mängel, Wartung mit automatischen Fälligkeiten, Werkstatttermine, Teileliste, Waschablauf, Kosten, Fahrtenbuch und Belege mit Texterkennung.

- Alle Daten werden **auf dem Gerät** mit einem gemeinsamen Passwort verschlüsselt (PBKDF2 + AES-GCM).
- Optionaler Abgleich über Supabase: dort liegen nur verschlüsselte Daten (`supabase-setup.sql`).
- Texterkennung läuft lokal im Browser (Tesseract.js), PDFs über pdf.js.
- Keine Daten in diesem Repository.
