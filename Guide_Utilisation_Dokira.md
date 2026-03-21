# Guide d'Utilisation Dokira 2.0

Bienvenue dans le guide officiel de **Dokira 2.0**, votre plateforme intégrée de gestion de santé. Ce document détaille les fonctionnalités disponibles pour chaque type d'utilisateur.

---

## 1. Interface Patient

L'interface patient est conçue pour simplifier le parcours de soin et centraliser toutes les informations médicales en un lieu sécurisé.

### 🏠 Tableau de Bord (Panel)
- **Vue d'ensemble** : Accès rapide aux prochains rendez-vous, messages non lus et statistiques de santé.
- **Micro-recherche** : Barre de recherche intelligente pour retrouver un médecin, un document ou une analyse en un clic.

### 👤 Mon Profil & Paramètres
- **Informations Personnelles** : Mise à jour de l'adresse, du téléphone et de la photo de profil.
- **Sécurité** : Gestion des accès et déconnexion sécurisée.
- **Multilingue** : Choix de la langue de l'interface (Français, Anglais, Espagnol) avec traduction instantanée.

### 📂 Dossier Médical de Nouvelle Génération
- **Historial Médico** : Centralisation des antécédents, allergies, groupe sanguin et traitements en cours.
- **Documents & Ordonnances** : Visualisation sous forme de cartes dynamiques. Téléchargement direct des ordonnances générées par les médecins.
- **Analyses & Résultats** : Section dédiée pour consulter et archiver les résultats de laboratoires et examens biologiques.
- **Injections** : Suivi rigoureux des vaccins et injections reçus.

### 📅 Gestion des Rendez-vous (Citas)
- **Recherche de Médecin** : Filtrage par spécialité et localisation pour prendre rendez-vous.
- **Suivi** : Liste organisée par statuts (En attente, Confirmés, Passés).
- **Flexibilité** : Possibilité d'annuler ou de modifier un rendez-vous selon les termes du médecin.

### 💬 Communication & IA
- **Messagerie Directe** : Messagerie sécurisée en temps réel pour échanger avec vos praticiens.
- **Visioconférences** : Module intégré pour les téléconsultations sans quitter la plateforme.
- **Chat IA** : Assistant santé intelligent pour poser des questions sur les symptômes ou comprendre des termes médicaux.

### 🆘 Aide & Support
- Accès aux guides tutoriels (Vidéos, PDF) mis en ligne par l'administration.

---

## 2. Interface Médecin

L'interface médecin (Dokira Pro) optimise la gestion du cabinet et le suivi thérapeutique des patients.

### 📊 Tableau de Bord Professionnel
- **KPIs** : Statistiques en temps réel sur le nombre de patients, les consultations du jour et les revenus générés.
- **Activité** : Journal des événements récents et notifications urgentes.

### 👥 Gestion des Patients
- **Base de Données** : Liste complète des patients suivis avec recherche rapide.
- **Fiche Patient Immédiate** : Accès au dossier complet, historique des consultations et notes cliniques d'un simple clic.
- **Ajout Manuel** : Possibilité d'inscrire de nouveaux patients manuellement lors d'une première consultation physique.

### 🗓️ Agenda & Consultations
- **Validation** : Système d'acceptation/refus des demandes de rendez-vous reçues.
- **Calendrier de Travail** : Vue calendaire de l'emploi du temps hebdomadaire.
- **Clôture de Session** : Génération automatique d'un compte-rendu à la fin de chaque consultation.

### 📝 Ordonnances & Documents Numériques
- **Générateur d'Ordonnances** : Formulaire intelligent pour créer des ordonnances numériques complexes.
- **Export PDF** : Conversion automatique en PDF sécurisé envoyé directement sur l'espace du patient.
- **Analyses & Laboratoires** : Prescription d'examens et suivi des résultats biologiques directement via l'interface.

### ⚙️ Profil Professionnel & Paramètres
- **Gestion du Cabinet** : Mise à jour de l'adresse professionnelle, de la spécialité et des coordonnées.
- **Expertise** : Affichage des années d'expérience, du numéro d'ordre et des langues parlées.
- **Tarification** : Gestion des tarifs de consultation affichés aux patients.

### 🤖 Assistant IA & Messagerie
- **Aide au Diagnostic (IA)** : Assistant IA pour aider à la rédaction de notes ou à la recherche d'informations cliniques.
- **Chat Patient** : Canal de communication sécurisé pour le suivi post-consultation.
- **Téléconsultation** : Visioconférence HD intégrée pour les consultations à distance.

---

## 3. Interface Administrateur

L'administrateur supervise le bon fonctionnement de la plateforme et valide les professionnels de santé.

### 🛡️ Supervision & Sécurité
- **Validation des Inscriptions** : Examen détaillé des dossiers de nouveaux médecins (diplômes, spécialités) avant approbation ou rejet (avec motif).
- **Nomination Admin** : Possibilité de promouvoir des utilisateurs au rang d'administrateur.
- **Zone de Danger** : Fonctions de maintenance et suppression de comptes conformément à la politique de rétention des données.

### 📈 Statistiques & Revenus Plateforme
- **Tableau de Bord Global** : Vue macro des revenus cumulés et du volume de consultations par mois.
- **Graphiques d'Évolution** : Analyse de croissance via des graphiques interactifs (Chart.js) sur 7, 30 ou 90 jours.
- **Revenus par Catégorie** : Détail du chiffre d'affaires par spécialité médicale.

### 📢 Communication & Contenu
- **Système d'Annonces** : Diffusion de messages ou notifications importantes à tous les utilisateurs (ou par rôle).
- **Messagerie Support** : Interface centrale pour répondre aux demandes des utilisateurs.
- **Gestion des Partenaires** : Annuaire des cliniques, pharmacies ou laboratoires partenaires.

### 🤖 Assistant IA Admin
- Pilotage de la plateforme assisté par IA pour générer des rapports ou obtenir des informations rapides sur la base de données.

---

## 4. Fonctionnalités Transverses (Nouveautés 2.0)

- **Internationalisation Complète** : Support dynamique du Français, de l'Anglais et de l'Espagnol sur TOUTES les interfaces (back-office et front-office).
- **Module IA Universel** : Intégration de modèles de langage (LLM) adaptés à chaque rôle pour l'assistance à la décision.
- **Mode Sombre / Design Premium** : Interface moderne "Glassmorphism" optimisée pour le confort visuel.
- **Notifications en Temps Réel** : Système d'alertes instantanées pour les messages, rendez-vous et validations.

---

## 5. Déploiement & Configuration Technique

### A. Pré-requis communs
- Accès au dépôt Git.
- Base de données PostgreSQL (locale ou distante).
- Variables d'environnement configurées (voir `backend/.env.template`).
- Script de création d'admin : `python create_admin.py`.

### B. Déploiement Heroku (Docker)
1. `heroku container:push web -a dokira-app`
2. `heroku container:release web -a dokira-app`
3. Configurer `DATABASE_URL` et `SECRET_KEY`.

### C. Déploiement Azure
Utilisation combinée de **Azure App Service**, **Azure Container Registry** et **Azure Database for PostgreSQL**.
- Script automatique disponible : `.\deploy_test.ps1`.

### D. Séparation Test vs Prod
- Environnements hermétiques (Bases de données distinctes).
- Mode `prod` activé via les variables d'environnement pour une sécurité accrue.

---
*© 2026 Dokira Platform - Votre santé, notre priorité.*
