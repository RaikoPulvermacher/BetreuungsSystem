# Experimenteller Variantenvergleich

Stand: 2026-12-31. Dies ist eine Entscheidungsvorlage, keine bereits beschlossene Zielarchitektur. Die endgültige Auswahl bleibt bei der Projektverantwortlichen.

| Kriterium | V0: bestehende SQL-Prozedur mit frei übergebenem Actor | V1: zentrale App-Autorisierung + operationsgebundene simulierte Freigabe | V2: WebAuthn/FIDO2 + PKCS-#11-Hardwareadapter | V3: nur DB-RBAC/Trigger | V4: gewöhnlicher USB-Stick als Schlüssel |
|---|---|---|---|---|---|
| Sicherheitswirkung | `p_actor` nicht sitzungsgebunden; unzureichend allein | zentrale Chain und negative Tests simuliert; Produktiv-API offen | etablierte Hardware-/Credential-Prinzipien; Adapter noch nicht implementiert | Trigger schützen einzelne DML-Wege, nicht Actor- oder Admin-Lücken | kein gleichwertiger kryptografischer Hardwareschutz |
| Nachgewiesene Funktionsfähigkeit | isolierte Schwachstelle bestätigt | Labor-Unit-/Workflow-Tests bestanden | keine reale Hardware-/API-Abnahme | Migrationen/Trigger-Tests teilweise bestanden | nur Software-/USB-Unterscheidung simuliert |
| Core-Kompatibilität | vorhanden, aber sicherheitsrelevant zu überarbeiten | additive Anwendungsschicht über vorhandenem Core | additive Identity-/Hardware-Schicht | additive DB-Schutzschicht | keine Core-Lösung |
| Implementierungsaufwand | gering, aber riskant | mittel; API-, Tests und Migrationen nötig | hoch; Hardware-, Adapter- und Betriebsaufbau | gering, aber nicht ausreichend | gering, aber falsche Sicherheitsannahme |
| Hardwareanforderungen | keine | simuliert; später echte Schlüssel | spezialisierte kryptografische Schlüssel | keine | gewöhnlicher USB-Stick |
| Linux/MySQL | MySQL-Proben möglich | Python/API + MySQL | Linux + Hardware + MySQL-API | MySQL | dateibasiert, keine ausreichenden Garantien |
| Wartbarkeit/Modularität | Prozedurabhängig | zentral und modulübergreifend | standardbasiert, aber komplex | lokal, leicht zu umgehen | nicht modular sicher |
| Lizenzbedingungen | Projekt PORL; Fremdquellen prüfen | eigene Simulation; externe Prinzipien referenziert | W3C/FIDO/NIST/OASIS Quellen und Rechte beachten | Projekt/Migrationen | keine geeignete Lizenz-/Sicherheitslösung |
| Betriebskosten | niedrig, aber remediation nötig | mittel | hoch für Hardware, Schlüsselverwaltung und Tests | niedrig | niedrig, aber ungeeignet |
| Verbleibende Angriffsfläche |Actor-Spoofing, alternative Wege, Admin | API-/DB-Integration und Admin-Rechte | Adapter, Registrierung, Recovery, Betriebsprozess | privilegierte Admins und alternative Prozeduren | Kopieren/Verlust/kein Hardwareschutz |

## Empfehlung für das weitere experimentelle Vorgehen

1. **V1 als immediate additive Prototyp-Schicht:** zentrale Autorisierung und operationsgebundene Freigabe in der Anwendung, mit Regressionstests für alle Module. Sie ist bereits im Labor simuliert, aber nicht produktiv implementiert.
2. **V2 als Hardware-Zielvariante:** WebAuthn/FIDO2 bzw. PKCS-#11 nur nach separater Hardware-, Lizenz- und Betriebsprüfung. Keine Eigenbau-Kryptografie und keine Hardwareabnahme aus Simulationen ableiten.
3. **V3 als defense-in-depth:** additive Trigger-, Rechte- und Integritätsprüfungen, aber nicht als Ersatz für V1/V2.
4. **V0 nicht unverändert als Sicherheitsziel übernehmen:** Der isolierte `p_actor`-Befund und privilegierte `TRUNCATE` müssen adressiert werden.
5. **V4 nicht als kryptografischen Hardware-Schlüssel behandeln:** Ein gewöhnlicher USB-Datenträger ist kein gleichwertiger Ersatz für einen specializes Security Key.

## Offene Bewertungspunkte

- produktive API- und SQL-Integration von V1,
- reale Hardware-, Registrierung-, Verlust- und Rotationstests für V2,
- Backup-/Audit-Retention und privilegierte Administration,
- Lizenz- und Rechteprüfung vor einer Codeübernahme,
- Betriebskosten und Wartbarkeit auf produktionsnahen Servern.
