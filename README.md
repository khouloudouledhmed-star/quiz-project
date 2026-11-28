# Quiz App : Mini-projet Flutter + SOA

**Étudiante :** khouloud ouled hmed & fatteh hamdi
**Classe :** DSI-32
**Matières :** Atelier Framework Cross-Platform (M. Saafi) et Atelier SOA (Mme Jouini)

## Description
Application mobile de quiz : inscription, choix de la catégorie et de la difficulté,
10 questions avec timer de 15 s, score pondéré et mention, historique et classement.

## Architecture

    Flutter (Android)
        |-- REST (Spring Boot, port 8082, JWT) --> base H2
        |-- SOAP (JAX-WS, port 8081)
        |-- OpenTDB (questions)

| Dossier | Rôle | Technologie |
|---|---|---|
| `soap-service/` | Service SOAP CalculScore | JAX-WS, Maven, Java 17 |
| `rest-api/` | API REST + JWT + Swagger | Spring Boot 3.3.5, H2 |
| `flutter-app/` | Application mobile | Flutter / Dart |
| Racine du projet | Rapport de 2 pages | PDF |

## Service SOAP (port 8081)
- WSDL : `http://localhost:8081/ws/score?wsdl` (fichiers `soap-service/CalculScore.wsdl` et `CalculScore_schema.xsd`)
- Approche Bottom-Up
- `calculerScore(bonnesReponses, totalQuestions, difficulte)` : easy x1, medium x1.5, hard x2, plafonné à 100
- `mention(score)` : Excellent (>= 80), Bien (>= 50), À améliorer
- Test : SoapUI (`soap-service/tests/QuizSoap-soapui-project.xml`)

## API REST (port 8082)
- Swagger UI : `http://localhost:8082/swagger-ui/index.html`
- OpenAPI : `rest-api/openapi.json`
- Sécurité : JWT, en-tête `Authorization: Bearer <token>` sur `/scores`

| Méthode | URI | Description | Codes |
|---|---|---|---|
| POST | `/auth/register` | Inscription | 201, 400, 409 |
| POST | `/auth/login` | Connexion | 200, 400, 401 |
| GET | `/scores` | Historique | 200, 401 |
| POST | `/scores` | Enregistrer un score | 201, 400, 401 |
| DELETE | `/scores/{id}` | Supprimer un score | 204, 401, 404 |
| GET | `/classement` | Meilleurs scores (public) | 200 |

- Test : Postman (`rest-api/tests/QuizAPI.postman_collection.json`)

## Application Flutter
- Inscription (confirmation du mot de passe, validation), connexion, session au démarrage, déconnexion
- Questions OpenTDB (anglais), bouton de traduction en français (Google Translate, service non officiel)
- Score et mention via SOAP, sauvegarde via REST
- Historique avec statistiques et suppression, classement

## Lancer le projet
1. SOAP : ouvrir `soap-service` dans IntelliJ, lancer `Publisher`.
2. REST : ouvrir `rest-api`, lancer `RestApiApplication`.
3. Flutter : `ipconfig` pour l'IP du PC (Wi-Fi), PC et téléphone sur le même Wi-Fi, ports 8081 et 8082 ouverts dans le pare-feu, puis `cd flutter-app` et `flutter run`.
4. Dans l'application : renseigner l'IP du PC dans le fichier `flutter-app/lib/config.dart`.

## Livrables
- Code source (dépôt Git) et ce README
- `soap-service/CalculScore.wsdl`, `rest-api/openapi.json`
- Collections de tests SoapUI et Postman
- Rapport : `Rapport_Quiz.pdf`
- Démonstration de bout en bout : Flutter, REST, SOAP

