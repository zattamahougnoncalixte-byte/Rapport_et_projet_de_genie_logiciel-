# AFRICA BUSINESS SARL

Travail de génie logiciel  
Étudiant : ZATTA Mahougnon Calixte  
Enseignant : Dr CAPO-CHICHI Gilbert  
Sujet : Mise en place d’un dispositif de gestion d’une entreprise

## Contenu du dossier

1. 01_Analyse_fonctionnelle.pdf : besoins, acteurs, opérations, rapports, hypothèses et limites.
2. 02_Modelisation_UML.pdf : synthèse et liens directs vers les diagrammes éditables Lucid.
3. 03_Conception_base_donnees.pdf : MCD, MLD, MPD et administration.
4. 04_script_mysql.sql : schéma MySQL, contraintes, vue de stock, dix requêtes demandées et privilèges par rôle.
5. logo_unstim.jpeg et logo_ensgmm.jpeg : logos employés sur les pages de garde.

## Diagrammes Lucid

Les liens ci-dessous donnent ? toute personne qui les poss?de des droits de lecture et de modification, sans compte ni date d?expiration. Ouvre le lien du diagramme souhait?.

| N° | Diagramme | Document Lucid |
|---:|---|---|
| 1 | Cas d’utilisation | [Ouvrir le dossier UML, page 1](https://lucid.app/lucidchart/00e4162c-44e5-4a0a-aaf8-882cabed001b/edit?invitationId=inv_0ef21c84-74d2-4961-9b7a-091b47de01b0&referringApp=chatgpt |
| 2 | Classes | [Ouvrir le dossier UML, page 2](https://lucid.app/lucidchart/7ab2050a-3d70-4894-ad28-42a0d86c9b7f/edit?invitationId=inv_ffb55417-dd7f-4c1d-b339-f0ba7b19c67c&referringApp=chatgpt |
| 3 | Séquence de vente | [Ouvrir le diagramme de séquence](https://lucid.app/lucidchart/d62d11fc-897e-47ba-81f5-edd67d31b432/edit?invitationId=inv_c8bc6f75-822d-4d5c-8d74-2c435ed2a8ac&referringApp=chatgpt |
| 4 | Activité : approvisionnement | [Ouvrir le dossier UML, page 3](https://lucid.app/lucidchart/f4ed7962-60c8-45c4-8231-97f8999210d0/edit?invitationId=inv_775821ce-5602-4863-8a91-e72cbd52aba6&referringApp=chatgpt |
| 5 | Activité : paiement | [Ouvrir le dossier UML, page 4](https://lucid.app/lucidchart/f4ed7962-60c8-45c4-8231-97f8999210d0/edit?invitationId=inv_775821ce-5602-4863-8a91-e72cbd52aba6&referringApp=chatgpt |
| 6 | Activité : commande fournisseur | [Ouvrir le dossier UML, page 5](https://lucid.app/lucidchart/f4ed7962-60c8-45c4-8231-97f8999210d0/edit?invitationId=inv_775821ce-5602-4863-8a91-e72cbd52aba6&referringApp=chatgpt |
| 7 | Composants | [Ouvrir le dossier UML, page 6](https://lucid.app/lucidchart/f4ed7962-60c8-45c4-8231-97f8999210d0/edit?invitationId=inv_775821ce-5602-4863-8a91-e72cbd52aba6&referringApp=chatgpt |
| 8 | Déploiement | [Ouvrir le dossier UML, page 7](https://lucid.app/lucidchart/f4ed7962-60c8-45c4-8231-97f8999210d0/edit?invitationId=inv_775821ce-5602-4863-8a91-e72cbd52aba6&referringApp=chatgpt |
| 9 | MCD relationnel | [Ouvrir le MCD, pages 1 à 3](https://lucid.app/lucidchart/d39e670d-b85d-4f79-8bd0-55daea338307/edit?invitationId=inv_ef89649f-bf3d-4edc-a324-97c1c311c1eb&referringApp=chatgpt |

L’énoncé récapitule cinq types de diagrammes UML, mais décrit trois scénarios d’activité séparément. Ils sont donc numérotés 4, 5 et 6. Le MCD est présenté à part comme diagramme de données.

## Utilisation du script MySQL

Prérequis : un serveur MySQL 8.0 ou supérieur, un compte autorisé à créer une base, des tables, des utilisateurs et des privilèges, ainsi qu’un client en ligne de commande.

1. Remplace les mots de passe d’exemple dans la section des comptes par des secrets uniques avant exécution. Ne réutilise pas ces secrets ailleurs.
2. Exécute le script avec un compte administrateur dans un environnement de développement ou de test.
3. Les requêtes s’exécutent sur les données présentes dans les tables. Aucune donnée nominative réelle n’est incluse.
4. Pour rechercher les ventes d’une autre période, modifie les valeurs de date_debut et date_fin.
5. Les exemples CRUD sont laissés en commentaires pour être adaptés aux identifiants et données de l’instance.

La base n’a pas été déployée depuis cette session, car aucun serveur MySQL n’y est connecté. La création effective des comptes, l’exécution, la sauvegarde et la restauration sont donc à réaliser sur une instance autorisée.

## Sauvegarde et restauration

À exécuter dans un terminal où les outils MySQL sont installés. Le compte doit avoir les droits adaptés. Évite d’inscrire le mot de passe directement dans l’historique du terminal.

Sauvegarde complète :

    mysqldump --single-transaction --routines --triggers africa_business > africa_business.sql

Créer la base de test puis restaurer :

    mysql -e "CREATE DATABASE africa_business_test CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;"

    mysql africa_business_test < africa_business.sql

Après restauration, vérifie les tables, les nombres d’enregistrements et le solde des stocks avant tout usage.

## Principes de modélisation

- Le stock disponible est calculé depuis les mouvements d’entrée, sortie et ajustement.
- La vente et ses mouvements de stock doivent être écrits dans une même transaction applicative.
- Une facture correspond à une vente et peut recevoir plusieurs paiements.
- Les montants dus proviennent des lignes de vente; les paiements sont agrégés séparément pour éviter les doubles comptes.
- La devise, la fiscalité, les remises, les avoirs et les échéances ne sont pas précisés dans l’énoncé. Ces extensions restent à définir par l’entreprise.
- Le compte d’application doit avoir des privilèges limités à son rôle; les sauvegardes doivent être protégées et testées par restauration.

## Référence

Les exigences fonctionnelles et le scénario de vente sont repris de exercice.pdf, le document fourni pour le devoir. Les hypothèses ajoutées sont indiquées dans le document d’analyse.



