-- AFRICA BUSINESS SARL

CREATE DATABASE IF NOT EXISTS africa_business
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE africa_business;

CREATE TABLE service (
  id_service INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  libelle VARCHAR(80) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE employe (
  id_employe INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_service INT UNSIGNED NOT NULL,
  identifiant_interne VARCHAR(30) NOT NULL UNIQUE,
  nom VARCHAR(80) NOT NULL,
  prenoms VARCHAR(120) NOT NULL,
  adresse VARCHAR(255),
  telephone VARCHAR(30),
  fonction VARCHAR(80) NOT NULL,
  actif BOOLEAN NOT NULL DEFAULT TRUE,
  CONSTRAINT fk_employe_service FOREIGN KEY (id_service) REFERENCES service(id_service)
) ENGINE=InnoDB;

CREATE TABLE utilisateur (
  id_utilisateur INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_employe INT UNSIGNED NOT NULL UNIQUE,
  identifiant VARCHAR(80) NOT NULL UNIQUE,
  mot_de_passe_hash VARCHAR(255) NOT NULL,
  role_app ENUM('DIRECTION','COMMERCIAL','ACHATS','MAGASIN','COMPTABILITE','RH') NOT NULL,
  actif BOOLEAN NOT NULL DEFAULT TRUE,
  CONSTRAINT fk_utilisateur_employe FOREIGN KEY (id_employe) REFERENCES employe(id_employe)
) ENGINE=InnoDB;

CREATE TABLE client (
  id_client INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nom VARCHAR(120) NOT NULL,
  prenoms VARCHAR(120),
  telephone VARCHAR(30),
  email VARCHAR(160),
  adresse VARCHAR(255),
  actif BOOLEAN NOT NULL DEFAULT TRUE,
  date_creation DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE fournisseur (
  id_fournisseur INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  raison_sociale VARCHAR(160) NOT NULL,
  telephone VARCHAR(30),
  email VARCHAR(160),
  adresse VARCHAR(255),
  actif BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;

CREATE TABLE categorie (
  id_categorie INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  libelle VARCHAR(80) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE produit (
  id_produit INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_categorie INT UNSIGNED NOT NULL,
  reference VARCHAR(50) NOT NULL UNIQUE,
  designation VARCHAR(160) NOT NULL,
  prix_vente DECIMAL(12,2) NOT NULL,
  seuil_alerte INT UNSIGNED NOT NULL DEFAULT 0,
  actif BOOLEAN NOT NULL DEFAULT TRUE,
  CONSTRAINT chk_produit_prix CHECK (prix_vente >= 0),
  CONSTRAINT fk_produit_categorie FOREIGN KEY (id_categorie) REFERENCES categorie(id_categorie)
) ENGINE=InnoDB;

CREATE TABLE vente (
  id_vente BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_client INT UNSIGNED NOT NULL,
  id_commercial INT UNSIGNED NOT NULL,
  date_vente DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  statut ENUM('VALIDEE','ANNULEE') NOT NULL DEFAULT 'VALIDEE',
  CONSTRAINT fk_vente_client FOREIGN KEY (id_client) REFERENCES client(id_client),
  CONSTRAINT fk_vente_commercial FOREIGN KEY (id_commercial) REFERENCES employe(id_employe),
  INDEX idx_vente_date (date_vente),
  INDEX idx_vente_commercial (id_commercial)
) ENGINE=InnoDB;

CREATE TABLE ligne_vente (
  id_vente BIGINT UNSIGNED NOT NULL,
  id_produit INT UNSIGNED NOT NULL,
  quantite INT UNSIGNED NOT NULL,
  prix_unitaire DECIMAL(12,2) NOT NULL,
  PRIMARY KEY (id_vente, id_produit),
  CONSTRAINT chk_ligne_vente_quantite CHECK (quantite > 0),
  CONSTRAINT chk_ligne_vente_prix CHECK (prix_unitaire >= 0),
  CONSTRAINT fk_lv_vente FOREIGN KEY (id_vente) REFERENCES vente(id_vente),
  CONSTRAINT fk_lv_produit FOREIGN KEY (id_produit) REFERENCES produit(id_produit)
) ENGINE=InnoDB;

CREATE TABLE facture (
  id_facture BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_vente BIGINT UNSIGNED NOT NULL UNIQUE,
  numero VARCHAR(40) NOT NULL UNIQUE,
  date_emission DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  statut ENUM('EMISE','ANNULEE') NOT NULL DEFAULT 'EMISE',
  CONSTRAINT fk_facture_vente FOREIGN KEY (id_vente) REFERENCES vente(id_vente)
) ENGINE=InnoDB;

CREATE TABLE paiement (
  id_paiement BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_facture BIGINT UNSIGNED NOT NULL,
  id_employe INT UNSIGNED NOT NULL,
  date_paiement DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  montant DECIMAL(12,2) NOT NULL,
  mode_paiement ENUM('ESPECES','MOBILE_MONEY','VIREMENT','CARTE','AUTRE') NOT NULL,
  reference VARCHAR(100),
  CONSTRAINT chk_paiement_montant CHECK (montant > 0),
  CONSTRAINT fk_paiement_facture FOREIGN KEY (id_facture) REFERENCES facture(id_facture),
  CONSTRAINT fk_paiement_employe FOREIGN KEY (id_employe) REFERENCES employe(id_employe),
  INDEX idx_paiement_date (date_paiement)
) ENGINE=InnoDB;

CREATE TABLE commande_fournisseur (
  id_commande BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_fournisseur INT UNSIGNED NOT NULL,
  id_employe INT UNSIGNED NOT NULL,
  date_commande DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  statut ENUM('BROUILLON','ENVOYEE','PARTIELLE','RECUE','ANNULEE') NOT NULL DEFAULT 'BROUILLON',
  CONSTRAINT fk_cf_fournisseur FOREIGN KEY (id_fournisseur) REFERENCES fournisseur(id_fournisseur),
  CONSTRAINT fk_cf_employe FOREIGN KEY (id_employe) REFERENCES employe(id_employe)
) ENGINE=InnoDB;

CREATE TABLE ligne_commande (
  id_commande BIGINT UNSIGNED NOT NULL,
  id_produit INT UNSIGNED NOT NULL,
  quantite_commandee INT UNSIGNED NOT NULL,
  quantite_recue INT UNSIGNED NOT NULL DEFAULT 0,
  prix_achat DECIMAL(12,2) NOT NULL,
  PRIMARY KEY (id_commande, id_produit),
  CONSTRAINT chk_lc_qte CHECK (quantite_commandee > 0 AND quantite_recue <= quantite_commandee),
  CONSTRAINT chk_lc_prix CHECK (prix_achat >= 0),
  CONSTRAINT fk_lc_commande FOREIGN KEY (id_commande) REFERENCES commande_fournisseur(id_commande),
  CONSTRAINT fk_lc_produit FOREIGN KEY (id_produit) REFERENCES produit(id_produit)
) ENGINE=InnoDB;

CREATE TABLE mouvement_stock (
  id_mouvement BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_produit INT UNSIGNED NOT NULL,
  id_employe INT UNSIGNED NOT NULL,
  type_mouvement ENUM('ENTREE','SORTIE','AJUSTEMENT_POSITIF','AJUSTEMENT_NEGATIF') NOT NULL,
  quantite INT UNSIGNED NOT NULL,
  date_mouvement DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  source_type ENUM('VENTE','COMMANDE','INVENTAIRE') NOT NULL,
  source_id BIGINT UNSIGNED,
  CONSTRAINT chk_mouvement_quantite CHECK (quantite > 0),
  CONSTRAINT fk_ms_produit FOREIGN KEY (id_produit) REFERENCES produit(id_produit),
  CONSTRAINT fk_ms_employe FOREIGN KEY (id_employe) REFERENCES employe(id_employe),
  INDEX idx_mouvement_produit_date (id_produit, date_mouvement)
) ENGINE=InnoDB;

CREATE VIEW v_stock AS
SELECT p.id_produit, p.reference, p.designation, p.seuil_alerte,
       COALESCE(SUM(CASE
         WHEN m.type_mouvement IN ('ENTREE','AJUSTEMENT_POSITIF') THEN m.quantite
         WHEN m.type_mouvement IN ('SORTIE','AJUSTEMENT_NEGATIF') THEN -m.quantite
         ELSE 0 END), 0) AS quantite_disponible
FROM produit p
LEFT JOIN mouvement_stock m ON m.id_produit = p.id_produit
GROUP BY p.id_produit, p.reference, p.designation, p.seuil_alerte;

-- 1. Les cinq produits les plus vendus
SELECT p.id_produit, p.reference, p.designation, SUM(lv.quantite) AS quantite_vendue
FROM ligne_vente lv
JOIN vente v ON v.id_vente = lv.id_vente AND v.statut = 'VALIDEE'
JOIN produit p ON p.id_produit = lv.id_produit
GROUP BY p.id_produit, p.reference, p.designation
ORDER BY quantite_vendue DESC
LIMIT 5;

-- 2. Clients ayant effectue moins de trois achats
SELECT c.id_client, c.nom, c.prenoms, COUNT(v.id_vente) AS nombre_achats
FROM client c
LEFT JOIN vente v ON v.id_client = c.id_client AND v.statut = 'VALIDEE'
GROUP BY c.id_client, c.nom, c.prenoms
HAVING COUNT(v.id_vente) < 3;

-- 3. Montant total des ventes par commercial
SELECT e.id_employe, e.nom, e.prenoms,
       COALESCE(SUM(lv.quantite * lv.prix_unitaire), 0) AS montant_ventes
FROM employe e
LEFT JOIN vente v ON v.id_commercial = e.id_employe AND v.statut = 'VALIDEE'
LEFT JOIN ligne_vente lv ON lv.id_vente = v.id_vente
GROUP BY e.id_employe, e.nom, e.prenoms;

-- 4. Fournisseurs actifs
SELECT id_fournisseur, raison_sociale, telephone, email, adresse
FROM fournisseur WHERE actif = TRUE ORDER BY raison_sociale;

-- 5. Produits jamais vendus
SELECT p.id_produit, p.reference, p.designation
FROM produit p
WHERE NOT EXISTS (
  SELECT 1 FROM ligne_vente lv
  JOIN vente v ON v.id_vente = lv.id_vente
  WHERE lv.id_produit = p.id_produit AND v.statut = 'VALIDEE'
);

-- 6. Factures impayees ou partiellement payees
SELECT f.id_facture, f.numero, f.date_emission,
       tot.montant_facture, COALESCE(paye.montant_paye, 0) AS montant_paye,
       tot.montant_facture - COALESCE(paye.montant_paye, 0) AS solde
FROM facture f
JOIN vente v ON v.id_vente = f.id_vente AND v.statut = 'VALIDEE'
JOIN (
  SELECT id_vente, SUM(quantite * prix_unitaire) AS montant_facture
  FROM ligne_vente GROUP BY id_vente
) tot ON tot.id_vente = v.id_vente
LEFT JOIN (
  SELECT id_facture, SUM(montant) AS montant_paye
  FROM paiement GROUP BY id_facture
) paye ON paye.id_facture = f.id_facture
WHERE f.statut = 'EMISE'
  AND tot.montant_facture > COALESCE(paye.montant_paye, 0);

-- 7. Montant total des paiements recus
SELECT COALESCE(SUM(montant), 0) AS total_paiements_recus FROM paiement;

-- 8. Ventes entre deux dates inclusives
SET @date_debut = '2026-01-01 00:00:00';
SET @date_fin = '2026-12-31 23:59:59';
SELECT v.id_vente, v.date_vente, c.nom AS client, e.nom AS commercial,
       SUM(lv.quantite * lv.prix_unitaire) AS montant
FROM vente v
JOIN client c ON c.id_client = v.id_client
JOIN employe e ON e.id_employe = v.id_commercial
JOIN ligne_vente lv ON lv.id_vente = v.id_vente
WHERE v.statut = 'VALIDEE' AND v.date_vente BETWEEN @date_debut AND @date_fin
GROUP BY v.id_vente, v.date_vente, c.nom, e.nom
ORDER BY v.date_vente;

-- 9. Meilleur client selon le montant cumule de ses achats
SELECT c.id_client, c.nom, c.prenoms,
       SUM(lv.quantite * lv.prix_unitaire) AS montant_achats
FROM client c
JOIN vente v ON v.id_client = c.id_client AND v.statut = 'VALIDEE'
JOIN ligne_vente lv ON lv.id_vente = v.id_vente
GROUP BY c.id_client, c.nom, c.prenoms
ORDER BY montant_achats DESC
LIMIT 1;

-- 10. Chiffre d'affaires par commercial, selon les ventes validees
SELECT e.id_employe, e.nom, e.prenoms,
       COALESCE(SUM(lv.quantite * lv.prix_unitaire), 0) AS chiffre_affaires
FROM employe e
LEFT JOIN vente v ON v.id_commercial = e.id_employe AND v.statut = 'VALIDEE'
LEFT JOIN ligne_vente lv ON lv.id_vente = v.id_vente
GROUP BY e.id_employe, e.nom, e.prenoms;

-- Comptes a creer par un administrateur apres remplacement des secrets.
CREATE USER IF NOT EXISTS 'ab_direction'@'localhost' IDENTIFIED BY 'A_REMPLACER_SECRET_UNIQUE';
CREATE USER IF NOT EXISTS 'ab_commercial'@'localhost' IDENTIFIED BY 'A_REMPLACER_SECRET_UNIQUE';
CREATE USER IF NOT EXISTS 'ab_achats'@'localhost' IDENTIFIED BY 'A_REMPLACER_SECRET_UNIQUE';
CREATE USER IF NOT EXISTS 'ab_magasin'@'localhost' IDENTIFIED BY 'A_REMPLACER_SECRET_UNIQUE';
CREATE USER IF NOT EXISTS 'ab_comptabilite'@'localhost' IDENTIFIED BY 'A_REMPLACER_SECRET_UNIQUE';
CREATE USER IF NOT EXISTS 'ab_rh'@'localhost' IDENTIFIED BY 'A_REMPLACER_SECRET_UNIQUE';

GRANT SELECT ON africa_business.* TO 'ab_direction'@'localhost';
GRANT SELECT, INSERT, UPDATE ON africa_business.client TO 'ab_commercial'@'localhost';
GRANT SELECT, INSERT, UPDATE ON africa_business.vente TO 'ab_commercial'@'localhost';
GRANT SELECT, INSERT, UPDATE ON africa_business.ligne_vente TO 'ab_commercial'@'localhost';
GRANT SELECT ON africa_business.produit TO 'ab_commercial'@'localhost';
GRANT SELECT, INSERT, UPDATE ON africa_business.commande_fournisseur TO 'ab_achats'@'localhost';
GRANT SELECT, INSERT, UPDATE ON africa_business.ligne_commande TO 'ab_achats'@'localhost';
GRANT SELECT ON africa_business.fournisseur TO 'ab_achats'@'localhost';
GRANT SELECT, INSERT, UPDATE ON africa_business.produit TO 'ab_magasin'@'localhost';
GRANT SELECT, INSERT ON africa_business.mouvement_stock TO 'ab_magasin'@'localhost';
GRANT SELECT, INSERT ON africa_business.facture TO 'ab_comptabilite'@'localhost';
GRANT SELECT, INSERT ON africa_business.paiement TO 'ab_comptabilite'@'localhost';
GRANT SELECT, INSERT, UPDATE ON africa_business.employe TO 'ab_rh'@'localhost';
GRANT SELECT ON africa_business.service TO 'ab_rh'@'localhost';

-- Sauvegarde complete depuis un terminal: mysqldump --single-transaction --routines --triggers africa_business > africa_business.sql
-- Restauration de test: CREATE DATABASE africa_business_test CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
-- mysql africa_business_test < africa_business.sql

