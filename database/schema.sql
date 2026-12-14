CREATE TABLE moto (id INTEGER PRIMARY KEY, immatriculation TEXT NOT NULL UNIQUE);
CREATE TABLE livreur (id INTEGER PRIMARY KEY, nom TEXT NOT NULL);
CREATE TABLE depot (id INTEGER PRIMARY KEY, nom TEXT NOT NULL UNIQUE);
CREATE TABLE zone (id INTEGER PRIMARY KEY, nom TEXT NOT NULL UNIQUE);
-- distance_km = aller + retour
CREATE TABLE trajet (
  id INTEGER PRIMARY KEY,
  depot_id INTEGER NOT NULL REFERENCES depot(id),
  zone_id INTEGER NOT NULL REFERENCES zone(id),
  distance_km REAL NOT NULL CHECK (distance_km > 0),
  UNIQUE (depot_id, zone_id));
CREATE TABLE tournee (
  id INTEGER PRIMARY KEY,
  moto_id INTEGER NOT NULL REFERENCES moto(id),
  livreur_id INTEGER NOT NULL REFERENCES livreur(id),
  trajet_id INTEGER NOT NULL REFERENCES trajet(id),
  debut TEXT NOT NULL, fin TEXT NOT NULL,
  recette INTEGER NOT NULL CHECK (recette >= 0),
  carburant INTEGER NOT NULL CHECK (carburant >= 0),
  CHECK (fin > debut));
CREATE TABLE panne (
  id INTEGER PRIMARY KEY,
  moto_id INTEGER NOT NULL REFERENCES moto(id),
  date_debut TEXT NOT NULL,
  date_fin TEXT,               -- NULL = toujours en panne
  CHECK (date_fin IS NULL OR date_fin >= date_debut));
CREATE TABLE versement_minimum (
  moto_id INTEGER NOT NULL REFERENCES moto(id),
  date_effet TEXT NOT NULL,
  montant INTEGER NOT NULL CHECK (montant >= 0),
  PRIMARY KEY (moto_id, date_effet));
CREATE TABLE taux (
  date_effet TEXT PRIMARY KEY,
  taux_haut REAL NOT NULL CHECK (taux_haut BETWEEN 0 AND 100),
  taux_bas REAL NOT NULL CHECK (taux_bas BETWEEN 0 AND 100));

CREATE TRIGGER tournee_controle BEFORE INSERT ON tournee BEGIN
  SELECT RAISE(ABORT, 'Moto ou livreur déjà en tournée sur ce créneau')
  WHERE EXISTS (SELECT 1 FROM tournee WHERE debut < NEW.fin AND fin > NEW.debut
    AND (moto_id = NEW.moto_id OR livreur_id = NEW.livreur_id));
  SELECT RAISE(ABORT, 'Une moto et un livreur restent associés toute la journée')
  WHERE EXISTS (SELECT 1 FROM tournee WHERE date(debut) = date(NEW.debut)
    AND (moto_id = NEW.moto_id) <> (livreur_id = NEW.livreur_id));
  SELECT RAISE(ABORT, 'Moto en panne à cette date')
  WHERE EXISTS (SELECT 1 FROM panne WHERE moto_id = NEW.moto_id
    AND date(NEW.debut) BETWEEN date_debut AND COALESCE(date_fin, '9999-12-31'));
END;

-- L'historique des paramètres protège les anciens salaires
CREATE TRIGGER taux_passe BEFORE INSERT ON taux
WHEN NEW.date_effet <= (SELECT MAX(date(debut)) FROM tournee)
BEGIN SELECT RAISE(ABORT, 'La date d''effet doit suivre la dernière tournée'); END;
CREATE TRIGGER minimum_passe BEFORE INSERT ON versement_minimum
WHEN NEW.date_effet <= (SELECT MAX(date(debut)) FROM tournee WHERE moto_id = NEW.moto_id)
BEGIN SELECT RAISE(ABORT, 'La date d''effet doit suivre la dernière tournée de la moto'); END;
CREATE TRIGGER taux_maj BEFORE UPDATE ON taux BEGIN SELECT RAISE(ABORT, 'Ajoutez une nouvelle ligne'); END;
CREATE TRIGGER taux_sup BEFORE DELETE ON taux BEGIN SELECT RAISE(ABORT, 'Historique protégé'); END;
CREATE TRIGGER minimum_maj BEFORE UPDATE ON versement_minimum BEGIN SELECT RAISE(ABORT, 'Ajoutez une nouvelle ligne'); END;
CREATE TRIGGER minimum_sup BEFORE DELETE ON versement_minimum BEGIN SELECT RAISE(ABORT, 'Historique protégé'); END;

CREATE VIEW v_jour AS
SELECT date(t.debut) AS jour, t.moto_id, t.livreur_id, m.immatriculation AS moto, l.nom AS livreur,
  SUM(j.distance_km) AS km, SUM(t.recette) AS recette, SUM(t.carburant) AS carburant
FROM tournee t JOIN moto m ON m.id = t.moto_id JOIN livreur l ON l.id = t.livreur_id
JOIN trajet j ON j.id = t.trajet_id
GROUP BY date(t.debut), t.moto_id, t.livreur_id;

CREATE VIEW v_salaire AS
SELECT x.jour, x.livreur, x.moto, x.recette AS versement, x.minimum,
  CASE WHEN x.recette >= x.minimum THEN r.taux_haut ELSE r.taux_bas END AS taux,
  ROUND(x.recette * CASE WHEN x.recette >= x.minimum THEN r.taux_haut ELSE r.taux_bas END / 100.0) AS salaire
FROM (SELECT v.*, (SELECT montant FROM versement_minimum WHERE moto_id = v.moto_id
        AND date_effet <= v.jour ORDER BY date_effet DESC LIMIT 1) AS minimum FROM v_jour v) x
JOIN taux r ON r.date_effet = (SELECT MAX(date_effet) FROM taux WHERE date_effet <= x.jour);

CREATE VIEW v_jour_panne AS
WITH RECURSIVE p(moto_id, jour, fin) AS (
  SELECT moto_id, date_debut, COALESCE(date_fin, date('now')) FROM panne
  UNION ALL SELECT moto_id, date(jour, '+1 day'), fin FROM p WHERE jour < fin)
SELECT DISTINCT moto_id, jour FROM p;
