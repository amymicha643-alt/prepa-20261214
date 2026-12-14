INSERT INTO moto VALUES (1,'1234 TBA'),(2,'5678 TBB'),(3,'9012 TBC'),(4,'3456 TBD');
INSERT INTO livreur VALUES (1,'Rakoto'),(2,'Rabe'),(3,'Randria'),(4,'Rasoa');
INSERT INTO depot VALUES (1,'Andraharo'),(2,'Anosizato');
INSERT INTO zone VALUES (1,'Analakely'),(2,'Ivandry'),(3,'Ankorondrano'),(4,'67Ha');

INSERT INTO trajet VALUES (1,1,1,12),(2,1,2,10),(3,2,1,9),(4,2,2,18),(5,1,3,14),(6,1,4,8),(7,2,3,11),(8,2,4,15);

INSERT INTO versement_minimum VALUES (1,'2026-11-01',40000),(2,'2026-11-01',40000),(3,'2026-11-01',35000),(4,'2026-11-01',35000);
INSERT INTO taux VALUES ('2026-11-01',25,8);

INSERT INTO panne (moto_id,date_debut,date_fin) VALUES
(3,'2026-12-03','2026-12-05'),
(2,'2026-12-12',NULL),
(4,'2026-11-28','2026-12-02');

INSERT INTO tournee (moto_id,livreur_id,trajet_id,debut,fin,recette,carburant) VALUES
(1,1,1,'2026-11-05 08:00','2026-11-05 09:00',28000,5000),
(1,1,5,'2026-11-05 10:00','2026-11-05 11:00',20000,4000),
(4,4,6,'2026-11-05 08:00','2026-11-05 08:45',15000,3000),
(2,3,7,'2026-11-06 08:00','2026-11-06 09:00',26000,4000),
(2,3,8,'2026-11-06 10:00','2026-11-06 11:15',19000,5000);

INSERT INTO tournee (moto_id,livreur_id,trajet_id,debut,fin,recette,carburant) VALUES
(1,1,1,'2026-12-01 08:00','2026-12-01 09:00',25000,5000),
(1,1,2,'2026-12-01 10:00','2026-12-01 11:00',22000,4000),
(2,2,3,'2026-12-01 08:30','2026-12-01 09:15',18000,4000),
(3,3,4,'2026-12-01 09:00','2026-12-01 10:30',36000,7000),
(1,2,4,'2026-12-02 08:00','2026-12-02 09:30',30000,7000),
(2,1,1,'2026-12-02 08:00','2026-12-02 09:00',45000,5000);

INSERT INTO taux VALUES ('2026-12-10',30,10);
INSERT INTO tournee (moto_id,livreur_id,trajet_id,debut,fin,recette,carburant) VALUES
(1,3,1,'2026-12-10 08:00','2026-12-10 09:00',48000,5000),
(2,1,2,'2026-12-10 08:00','2026-12-10 09:00',20000,4000);