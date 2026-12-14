INSERT INTO moto VALUES (1,'1234 TBA'),(2,'5678 TBB'),(3,'9012 TBC');
INSERT INTO livreur VALUES (1,'Rakoto'),(2,'Rabe'),(3,'Randria');
INSERT INTO depot VALUES (1,'Andraharo'),(2,'Anosizato');
INSERT INTO zone VALUES (1,'Analakely'),(2,'Ivandry');
INSERT INTO trajet VALUES (1,1,1,12),(2,1,2,10),(3,2,1,9),(4,2,2,18);
INSERT INTO versement_minimum VALUES (1,'2026-12-01',40000),(2,'2026-12-01',40000),(3,'2026-12-01',35000);
INSERT INTO taux VALUES ('2026-12-01',25,8);
INSERT INTO panne (moto_id,date_debut,date_fin) VALUES (3,'2026-12-03','2026-12-05'),(2,'2026-12-12',NULL);
INSERT INTO tournee (moto_id,livreur_id,trajet_id,debut,fin,recette,carburant) VALUES
(1,1,1,'2026-12-01 08:00','2026-12-01 09:00',25000,5000),
(1,1,2,'2026-12-01 10:00','2026-12-01 11:00',22000,4000),
(2,2,3,'2026-12-01 08:30','2026-12-01 09:15',18000,4000),
(3,3,4,'2026-12-01 09:00','2026-12-01 10:30',36000,7000),
(1,2,4,'2026-12-02 08:00','2026-12-02 09:30',30000,7000),
(2,1,1,'2026-12-02 08:00','2026-12-02 09:00',45000,5000);
-- Changement de taux : les salaires d'avant le 10/12 ne bougent pas
INSERT INTO taux VALUES ('2026-12-10',30,10);
INSERT INTO tournee (moto_id,livreur_id,trajet_id,debut,fin,recette,carburant) VALUES
(1,3,1,'2026-12-10 08:00','2026-12-10 09:00',48000,5000),
(2,1,2,'2026-12-10 08:00','2026-12-10 09:00',20000,4000);
