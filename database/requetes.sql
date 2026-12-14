-- 1. Motos et livreurs par jour, avec km, recette, carburant
SELECT jour, moto, livreur, km, recette, carburant FROM v_jour ORDER BY jour, moto;
-- 2. Bénéfice par moto
SELECT m.immatriculation AS moto, COALESCE(SUM(t.recette - t.carburant), 0) AS benefice
FROM moto m LEFT JOIN tournee t ON t.moto_id = m.id GROUP BY m.id ORDER BY benefice DESC;
-- 3. Bénéfice par jour
SELECT jour, SUM(recette - carburant) AS benefice FROM v_jour GROUP BY jour ORDER BY jour;
-- 4. Tournées les plus rentables par jour (ex aequo inclus)
SELECT jour, moto, livreur, depart, zone, benefice FROM (
  SELECT date(t.debut) AS jour, m.immatriculation AS moto, l.nom AS livreur,
    time(t.debut) AS depart, z.nom AS zone, t.recette - t.carburant AS benefice,
    RANK() OVER (PARTITION BY date(t.debut) ORDER BY t.recette - t.carburant DESC) AS rang
  FROM tournee t JOIN moto m ON m.id = t.moto_id JOIN livreur l ON l.id = t.livreur_id
  JOIN trajet j ON j.id = t.trajet_id JOIN zone z ON z.id = j.zone_id
) WHERE rang = 1 ORDER BY jour;
-- 5. Motos disponibles à une date
SELECT immatriculation AS moto FROM moto m WHERE NOT EXISTS (
  SELECT 1 FROM panne p WHERE p.moto_id = m.id
  AND :date BETWEEN p.date_debut AND COALESCE(p.date_fin, '9999-12-31'));
-- 6. Taux de pannes du mois (base 25 jours, plafonné à 100 %)
SELECT m.immatriculation AS moto, :mois AS mois, COUNT(p.jour) AS jours_en_panne,
  ROUND(MIN(100, COUNT(p.jour) * 100.0 / 25), 2) AS taux_pourcent
FROM moto m LEFT JOIN v_jour_panne p ON p.moto_id = m.id AND strftime('%Y-%m', p.jour) = :mois
GROUP BY m.id;
-- 7. Salaire journalier des livreurs
SELECT * FROM v_salaire ORDER BY jour, livreur;
