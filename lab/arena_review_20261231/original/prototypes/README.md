# Isolierte Prototypen

Die Python-Dateien wurden ausschließlich in separaten Laborumgebungen entwickelt. SQL-Prototypen verwenden wegwerfbare Datenbanken und synthetische Daten. `privileged_cleanup_prototype.py` ist destruktiv nur für die benannten Arena-Testdatenbanken gedacht; es entfernt zusätzlich alle gefundenen Konten mit den Mustern `arena_` oder `lab_` und darf nicht auf einem anderen Zielsystem ausgeführt werden. Details und Grenzen stehen in `documentation/PROTOTYPE_CATALOG_DE.md`.
