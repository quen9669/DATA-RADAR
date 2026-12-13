# Cas de validation manuelle (Phase 3)

Pour chaque source : ouvrir l'offre sur le site, comparer avec la colonne « Attendu ». Candidats tirés de `check_cases` (build du 21 nov. 2026). Les textes allemands sont traduits en français ; l'original est entre guillemets.

Cas : 1 salaire en champ dédié · 2 salaire dans le texte · 3 mensuel avec 13e mois ou temps partiel · 4 mission freelance (TJM) · 5 sans salaire puis retirée.

Limites connues : aucune des trois sources n'a de champ salaire structuré (cas 1 sans objet) ; le retrait d'une offre est détecté depuis le 8 déc. 2026 (colonne `closed_on` de `postings` : l'offre absente des listes puis en 404/410) ; pour contrôler le cas 5, rouvrir l'offre sur le site et comparer avec `closed_on`.

## eures (Luxembourg)

| Cas | Offre | Attendu | Observé |
|---|---|---|---|
| 1 | — | sans objet : pas de champ salaire | — |
| 2 | `eures:MTA0NjM4IDEx` Comptable immobilier (h/f) | « EUR 60K - 80K per year » → 60 000 à 80 000 € annuel | 60 000 € (OK) |
| 2 bis | `eures:MTA1NTE1IDEx` Market Head for Central and Northern Europe | « pay range €200,000 – €350,000 » | 200 000 € (OK) |
| 3 | `eures:MTA1NTc1IDEx` Postdoctoral researcher (carbon fibre) | « salaire mensuel brut entre 6 094 € et 6 678 €, versé sur 13 mois » → annuel 79 222 à 86 814 € | `annual_min_eur` = 6 094 : **à contrôler** (le 13e mois et l'annualisation semblent ignorés dans ce modèle) |
| 4 | `eures:MTA3NDA0IDEx` Office & Administration Officer | aucune mission freelance : le texte parle de « chèque-repas 13,5 € / jour » | classée « freelance » à tort (faux positif sur « / jour ») |
| 5 | `eures:MTA0MDA1IDEx` (Head of Group Financial Crime Compliance & Group MLRO) | aucun salaire dans l'annonce ; retrait à vérifier plus tard | salaire vide (OK), retrait non détecté |

## job_room (Suisse, secondaire)

| Cas | Offre | Attendu | Observé |
|---|---|---|---|
| 1 | — | sans objet | — |
| 2 | `job_room:05510041-7356-4ff4-9671-5d49bda8c3f2` Chef d'équipe planification de production (« Teamleiter:in Produktionsplanung ») | « Fourchette de salaire CHF 92'000 – 100'000 » | 98 440 € min, soit 92 000 CHF × 1,07 (OK) |
| 3 | `job_room:37ba4500-285c-40b2-ae51-2cffb491d4dc` Collaborateur de vente 100 % (« Mitarbeiter:in Verkauf 100% (Frühschicht) ») | « salaire d'entrée CHF 4'200 plus 13e mois » → 54 600 CHF annuel | 4 494 € : **à contrôler** (13e mois non appliqué) |
| 3 bis | `job_room:6202e6ef-522d-43dc-8cfd-8a9db23ee588` Cleaning Agent | « CHF 1108 brut par mois pour 12 à 13 heures » → temps partiel, à annualiser et ramener au temps plein | 1 186 € : **à contrôler** (temps partiel ignoré) |
| 4 | `job_room:1a76ea02-e3ae-4180-8fb9-72e660e6a156` Recruiter | pas une mission : « salaire entre CHF 85'000 et 95'000 », hybride « 2 jours par semaine » | classée « freelance » à tort (faux positif sur « jours par semaine ») |
| 5 | `job_room:0019ad59-8eff-4ab8-b24c-9f22c6956b6c` Spécialiste en excellence opérationnelle | aucun salaire | vide (OK), retrait non détecté |
| anomalie | `job_room:133db9bf-6b5d-4d12-b750-7ae0adf128b2` Sales Consultant Swisscom Shop Zurich | « salaire horaire fixe de 33,44 CHF brut, 40 h/semaine » → ≈ 74 000 CHF annuel | `annual_min_eur` = 36 : **bug** (taux horaire non annualisé) |

## adem (Luxembourg)

| Cas | Offre | Attendu | Observé |
|---|---|---|---|
| 1 | — | sans objet | — |
| 2 | aucune offre avec salaire dans les 21 offres collectées (0 salaire sur 2 780 offres historiques) | — | à chercher dans les prochains jours |
| 3 | idem | — | — |
| 4 | idem | — | — |
| 5 | `adem:…/assistant-administratif-m-f-803754.html` et `…/agent-de-restauration-plonge-m-f-x-cdi-40h-semaine-803738.html` | aucun salaire ; retrait à vérifier plus tard | vide (OK), retrait non détecté |

## Correctifs appliqués après ce tableau
Les colonnes « Observé » ci-dessus datent du build avant correctif. Corrigés ensuite (avec 4 cas ajoutés aux tests) : montants en € (le modèle convertissait le montant de la période, pas l'annuel : 6 094 devient 79 222, 33,44 CHF/h devient 69 555 CHF, 1 108 CHF/mois à 13 h devient 40 911 CHF) ; « chèque-repas / jour » n'est plus lu comme salaire ; « 2 jours par semaine » ne force plus la période « jour » quand le montant est annuel. Le prochain build donnera les valeurs à comparer.

## À décider par FRANKS
- Les cas 2, 3, 4 d'ADEM faute de données : accepter « 0 salaire sur ADEM » comme cas validé, ou attendre une offre avec salaire ?

## Phase 4a (govjobs, jobs_lu, moovijob, luxsearch, jobfinder, indeed_lu, linkedin_lu) : cas à remplir après le premier run
Mêmes 5 cas par source. Les candidats viendront de `check_cases` une fois les données collectées ; tant que les URL de liste et les motifs de liens de `sources.csv` ne sont pas confirmés par `python radar.py check`, aucune offre n'est validée. Cas 1 (salaire structuré) : `baseSalary` JSON-LD pour les 4 sites `page`, champs `min_amount`/`max_amount` pour indeed_lu.

## luxsearch (Luxembourg, cabinet de recrutement)
Collecte du 24 nov. 2026 : 65 pages brutes (sitemap, 29 offres, 35 pages « métier » sans JobPosting). Les 29 offres ont `baseSalary` (EUR, par an, min et max), date, ville ; entreprise toujours « luxsearch® » (employeur anonyme). Page de contrôle validée par FRANKS : à venir.

| Cas | Offre | Attendu | Observé |
|---|---|---|---|
| 1 | `/fr/jobs/comptable-general` Comptable général | champ structuré 60 000 à 90 000 € / an | 60 000 à 90 000 € (OK, concorde avec le texte) |
| 2 | `/fr/jobs/ai-manager-interner-ki-leiter` Responsable IA & automatisation | texte « Salaire entre 80.000 et 120.000 EUR » = champ structuré | 80 000 à 120 000 € (OK) |
| 3 | sans objet | pas de mensuel, de 13e mois ni de temps partiel dans les montants | — (le 13e mois est cité à part, à vérifier avec le recruteur) |
| 4 | sans objet | toutes les offres sont des CDI temps plein, aucune mission freelance | — |
| 5 | `/fr/jobs/projektingenieur-energie` Ingénieur énergie (publiée le 5 mai 2026) | aucune offre sans salaire ; retrait non détectable (pas de `validThrough`) | retrait non détecté |

## jobs_lu et jobfinder (état mesuré le 8 déc. 2026)
Bronze : jobs_lu 1 268 fiches détail, jobfinder 357, sur ~1 186 et ~350 offres en ligne (les « 94 » et « 18 » du tableau de bord sont les nouveautés d'un seul run, la collecte est incrémentale). Cause des trous de jobs_lu : 403 du site quand 8 fiches sont demandées en même temps ; corrigé par 3 requêtes en parallèle et un réessai après 5 s puis 20 s (403, 429, 503). Les fiches refusées sont de toute façon redemandées au run suivant. Cas 1 à 5 : à prendre dans `check_cases` et valider sur la page « Contrôle des données ».

## GovJobs (État luxembourgeois) : sources `govjobs` (Salariés) et `govjobs_fp` (Fonctionnaires, employés, changement d'administration)
Collecte du 8 déc. 2026. Pas de montant : l'État publie un **groupe de salaire** (A, B, C…), jamais une fourchette, donc aucun salaire n'est inventé (cas 1 = « aucun salaire » attendu). Les 7 offres de contrôle sont à choisir avec `check_cases`.

| Cas | Offre | Attendu | Observé |
|---|---|---|---|
| 1 | `salaries/2026/C/Novembre/20261126-cuisinierresponsabledelacuisin-541536.html` | titre, lieu Mersch, date 26/11/2026, pas de salaire (groupe C) | à valider |
| 2 | une offre `fonctionnaires` | titre, administration, date de l'URL | à valider |
| 3 | une offre `employes` | idem | à valider |
| 4 | une offre `changement-administration` | idem | à valider |
| 5 | offre retirée de la liste | retrait non détecté pour l'instant | à valider |

**Pagination** : la liste Fonctionnaires est paginée (`?b=20`…, 220 offres le 8 déc. 2026). Le site met un captcha sur les adresses avec paramètre ; la collecte utilise l'adresse de pagination publiée par le site lui-même (`/content/govjobs/...`), sans résoudre de captcha (accord de FRANKS sur la carte de décision). Les offres sans numéro dans l'URL sont identifiées par leur chemin.

## linkedin_lu (LinkedIn Luxembourg, sans compte connecté)
Méthode principale JobSpy (`linkedin`, descriptions complètes), secours `page` sur l'API publique « guest » (listes par 10, puis pages détail avec JobPosting JSON-LD). Mêmes 5 cas que les autres sources, à remplir après le premier run : candidats via `check_cases`. Cas 1 : `min_amount`/`max_amount` (JobSpy) ou `baseSalary` (page), souvent absent sur LinkedIn : salary.py lit alors la description.
