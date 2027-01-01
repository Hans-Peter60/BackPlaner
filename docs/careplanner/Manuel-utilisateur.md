# CremePlanner – Manuel de l’utilisateur

Version du 17 décembre 2026 · version de l’app 2.0

---

## Sommaire

1. [Ce que fait CremePlanner](#1-ce-que-fait-cremeplanner)
2. [Configuration requise](#2-configuration-requise)
3. [Notions de base](#3-notions-de-base)
4. [La liste des recettes](#4-la-liste-des-recettes)
5. [La page d’une recette](#5-la-page-dune-recette)
6. [Créer et modifier une recette](#6-créer-et-modifier-une-recette)
7. [Importer une recette](#7-importer-une-recette)
8. [Mode préparation](#8-mode-préparation)
9. [Lots et étiquette](#9-lots-et-étiquette)
10. [Matières premières, réserve et liste de courses](#10-matières-premières-réserve-et-liste-de-courses)
11. [Comment CremePlanner calcule](#11-comment-cremeplanner-calcule)
12. [Rappels et widget](#12-rappels-et-widget)
13. [Siri, Raccourcis et Spotlight](#13-siri-raccourcis-et-spotlight)
14. [Réglages](#14-réglages)
15. [Sauvegarde, iCloud et partage de recettes](#15-sauvegarde-icloud-et-partage-de-recettes)
16. [Confidentialité](#16-confidentialité)
17. [Questions fréquentes](#17-questions-fréquentes)
18. [CremePlanner Pro](#18-cremeplanner-pro)

---

## 1. Ce que fait CremePlanner

CremePlanner est fait pour les cosmétiques naturels que tu prépares **toi-même et pour toi** : gel douche, crème, lotion, gel nettoyant, déodorant, baume à lèvres. Les recettes figurent dans l’app telles que tu les connais des livres et des sites web – en phases, avec des cuillères doseuses et des gouttes –, et CremePlanner calcule le reste :

- Les **grammes** de chaque ingrédient, y compris pour les cuillères et les gouttes, et le **poids total** de la préparation, agrandie ou réduite à volonté.
- La **liste INCI** pour l’étiquette, classée par poids.
- La **durée de conservation** selon la conservation choisie, avec la date.
- Des **remarques** quand une proportion sort de l’habituel ou qu’un ingrédient rend le produit plus fragile.

En plus : des **produits intermédiaires** comme une phase grasse en réserve, des **choix** (parfum, conservation, variantes), un **mode préparation** pas à pas avec températures et minuteries, des **lots** avec date de péremption et **étiquette**, une **réserve de matières premières** avec liste de courses, l’**import** depuis un texte, des photos et des pages web (aussi directement depuis Safari), des rappels, un **widget**, Siri et la synchronisation **iCloud** entre iPhone et iPad.

> CremePlanner est destiné à un **usage personnel**. Les remarques de l’app ne remplacent pas une évaluation de la sécurité ; quiconque donne ou vend des cosmétiques a besoin d’une évaluation de la sécurité selon le règlement européen sur les cosmétiques.

### Démarrage rapide : ton premier lot en cinq étapes

1. Crée une recette avec **+ → Nouvelle recette** ou récupères-en une avec **+ → Importer une recette** depuis un texte, une photo ou une page web.
2. Ouvre la recette et choisis le parfum et la conservation sous **Choix** ; sous **Taille de la préparation**, tu règles la quantité que tu prépares.
3. Touche **Mélanger** : le mode préparation montre d’abord tout ce que tu dois sortir, puis chaque étape avec température et minuterie.
4. À la fin, touche **Préparer un lot**. Le lot reçoit sa date de péremption, les matières premières sont déduites de la réserve.
5. Dans l’onglet **Lots**, tu imprimes ou partages l’étiquette du pot avec **Imprimer ou partager l’étiquette**.

![La liste des recettes avec la recherche, les filtres et les sections Produits et Produits intermédiaires](images/iphone/rezepte.png)

*La liste des recettes : en haut « Plus » et « + », en dessous les filtres, puis les produits et les produits intermédiaires.*

---

## 2. Configuration requise

| Point | Valeur |
|-------|------|
| Appareils | iPhone et iPad |
| Système | iOS 26 ou iPadOS 26 ou ultérieur |
| Langues | allemand, anglais, français – l’app suit la langue de l’appareil |
| Affichage | mode clair et mode sombre |
| Internet | Seulement pour l’import (l’analyse se fait dans le cloud) et pour la synchronisation iCloud. Recettes, calculs, préparation, lots et réserve fonctionnent hors ligne |
| Connexion | Aucun compte. Ce n’est qu’à la première analyse que l’app se connecte anonymement en arrière-plan |
| iCloud | Facultatif : avec le même identifiant Apple, iPhone et iPad se synchronisent ([chapitre 15](#15-sauvegarde-icloud-et-partage-de-recettes)) |

L’app ne demande les autorisations qu’au moment où elle en a besoin :

| Autorisation | Pour quoi | Sans elle |
|---|---|---|
| Notifications | Rappels avant l’expiration des lots et des matières premières, minuteries et temps de repos en mode préparation | Tout le reste fonctionne, mais l’app ne se manifeste pas d’elle-même |
| Appareil photo | **Numériser des pages** lors de l’import, **Prendre une photo** pour une recette ou un lot | Tu peux toujours choisir des photos dans la photothèque |

Pour **Choisir une photo**, l’app n’a besoin d’aucune autorisation : le sélecteur de photos d’iOS ne transmet que les images que tu touches.

---

## 3. Notions de base

| Terme | Signification |
|---|---|
| **Recette** | Un produit (p. ex. une crème pour les mains) ou un produit intermédiaire. Elle se compose de **parties** (phases), d’options de conservation et d’étapes |
| **Type de produit** | Produit tensioactif, émulsion, gel ou anhydre. Il détermine la conservation habituelle sans conservateur et le pH cible |
| **Produit intermédiaire** | Quelque chose que tu prépares en réserve et utilises dans d’autres recettes, typiquement une **phase grasse**. Il a sa propre durée de conservation et une réserve en grammes |
| **Partie** | Une phase ou un groupe d’ingrédients, p. ex. « Phase grasse », « Actifs », « Parfum ». Une partie est **toujours** présente, **facultative** (avec une condition) ou **au choix** (une parmi un groupe comme « Parfum ») |
| **Ingrédient** | Une matière première ou un produit intermédiaire avec quantité et unité, si tu veux avec des **variantes** |
| **Conservation** | Une option avec sa propre durée de conservation et son stockage, p. ex. « Euxyl, 90 jours » ou « sans, réfrigérateur, 7 jours » |
| **Matière première** | Ce que tu achètes : huiles, beurres, émulsifiants, tensioactifs, actifs, conservateurs, parfums. Avec noms INCI, densité et taille des gouttes |
| **Lot** | Une préparation réalisée, avec date, conservation, étiquette et notes |
| **Réserve** | La quantité que tu as d’une matière première, avec date de péremption. Les produits intermédiaires ont leur réserve dans les lots |

### Unités

| Unité | Signification |
|---|---|
| g | gramme |
| ml | millilitre |
| CM | cuillère doseuse = 2,5 ml |
| c. à c. | cuillère à café = 5 ml |
| c. à s. | cuillère à soupe = 15 ml |
| gtt | gouttes |
| pce | pièce, p. ex. une capsule |

Une quantité peut être une plage (« 1–2 CM ») et porter la mention **env.**

---

## 4. La liste des recettes

Le premier onglet **Recettes** (« Rezepte » sur les captures) montre en haut les **Produits** et en dessous les **Produits intermédiaires**. Chaque ligne affiche la photo de la recette (ou le symbole de son type de produit), le nom, en dessous le type de produit et les mots-clés, et une étoile si c’est un favori.

### Recherche

Le champ de recherche (« Nom, mot-clé ou matière première ») trouve les recettes par nom, mots-clés, notes et source – et par les **matières premières** qu’elles contiennent, y compris sous leurs autres noms et leurs noms INCI, et par les produits intermédiaires utilisés. Qui cherche « Shea » trouve donc aussi la crème pour les mains avec la phase grasse au beurre de karité (Sheabutter). Si tu tapes plusieurs mots, tous doivent correspondre.

### Filtres

Au-dessus de la liste se trouvent des filtres : **Favoris**, un filtre par **type de produit** utilisé et un par **mot-clé**. Un toucher filtre, un deuxième toucher retire le filtre.

### Balayer

- Vers la droite : **Favori** ou **Retirer des favoris**.
- Vers la gauche : **Supprimer**. La recette et sa photo sont supprimées immédiatement.

### Les boutons en haut

| Bouton | Contenu |
|---|---|
| **Plus** (à gauche, « … ») | **Enregistrer**, **Restaurer**, **Réglages** |
| **+** (à droite) | **Nouvelle recette**, **Importer une recette** |

---

## 5. La page d’une recette

Un toucher sur une recette ouvre sa page. En haut à droite : l’**étoile** (favori), **Partager la recette** et **Modifier**.

![La page de la crème pour les mains avec photo, choix et taille de la préparation](images/iphone/rezept.png)

*En haut de la page de la recette : photo, choix du parfum et de la conservation, et taille de la préparation.*

### Choix

N’apparaît que si la recette propose quelque chose au choix :

- Pour chaque **groupe** (p. ex. « Parfum »), un choix entre les parties du groupe, p. ex. lavande ou orange.
- Pour chaque partie ou ingrédient **facultatif**, un interrupteur, avec la condition en dessous (« pour peau sèche »).
- Pour chaque ingrédient avec des **variantes**, un choix : l’ingrédient lui-même ou l’une des variantes, y compris composées comme « beurre de cacao et cire d’abeille ».
- **Conservation** : « aucune » ou l’une des options de la recette.

### Taille de la préparation

- **N × recette** : de 0,25 à 10 fois, par quarts. Pour les recettes avec un nombre de pièces, **N pièces** à la place.
- Si la recette utilise des produits intermédiaires, tu vois en dessous pour combien de préparations ta réserve suffit : « Les produits intermédiaires suffisent pour 6 préparations ». À 0, dans la couleur d’avertissement.
- **Remplir un pot (ml)** : indique la contenance de ton pot et CremePlanner règle la taille de la préparation pour le remplir – d’après la densité du mélange, arrondie au quart supérieur. En dessous, la quantité en millilitres que donne la préparation.
- **Mélanger** ouvre le mode préparation ([chapitre 8](#8-mode-préparation)), **Préparer un lot** crée tout de suite un lot ([chapitre 9](#9-lots-et-étiquette)).

En agrandissant, CremePlanner arrondit à des quantités mesurables : gouttes entières, demi-pièces, quarts de cuillère, grammes et millilitres à une décimale.

### Manque dans la réserve

Si tu tiens une réserve pour une matière première ([chapitre 10](#10-matières-premières-réserve-et-liste-de-courses)) et qu’elle ne suffit pas pour cette préparation, **Manque dans la réserve** apparaît avec la quantité manquante. **Ajouter à la liste de courses** met tout ce qui manque sur la liste de courses.

![La section Manque dans la réserve avec la glycérine et le bouton Ajouter à la liste de courses](images/iphone/rezept-fehlt.png)

*La glycérine ne suffit pas – un toucher la met sur la liste de courses.*

### Ingrédients

Une section par partie avec ses ingrédients : à gauche le nom (en dessous une indication de mise en œuvre de la matière première, p. ex. « incorporer dans la phase grasse chaude »), à droite la quantité dans l’unité de la recette et en dessous les grammes. Un **≈** signifie : estimé, parce que la densité ou la taille des gouttes de la matière première ne sont pas renseignées. En dessous, les ingrédients de la **conservation** choisie.

![Les ingrédients de la crème pour les mains par partie, avec quantités et grammes](images/iphone/rezept-zutaten.png)

*Cuillères doseuses et gouttes avec leurs grammes ; « ≈ » marque les valeurs estimées.*

### Résultat

- **Total** : le poids de la préparation.
- **Durée de conservation** : jours et date, selon la conservation choisie.
- **pH cible** : 5,5–6,0 pour les produits tensioactifs, 5,0–6,0 pour les émulsions.
- **Coût** : ce que coûte la préparation, avec le prix pour 100 g – d’après le prix et le contenu du paquet des matières premières ([chapitre 10](#10-matières-premières-réserve-et-liste-de-courses)). S’il manque le prix d’une matière première, « ≈ » précède la somme et la matière est nommée.
- **HLB** (seulement les émulsions avec huile et émulsifiant) : **La phase huileuse demande** – la moyenne pondérée des HLB requis des huiles, beurres et cires – et **Les émulsifiants apportent**. Un écart de plus de 1 s’affiche en rouge ; avec deux émulsifiants de HLB différents, CremePlanner propose une répartition qui convient (« Réparti ainsi, cela convient : 2,4 g … et 1,6 g … »). S’y ajoutent la part d’émulsifiant par rapport à la phase huileuse (habituellement 20–25 %) et les matières premières encore sans valeur HLB. Un repère pour ses propres formules, pas une garantie que l’émulsion tienne. Le contrôle HLB fait partie de CremePlanner Pro ; sans Pro, **Contrôle HLB** avec la marque **Pro** apparaît à sa place.
- **Conservation** : ce qui conserve la préparation et à quel pH le conservateur agit (« Euxyl (agit à pH 3–5,5) ») ; pour les recettes sans eau « Sans eau – pas besoin de conservateur tant qu’aucune eau n’y entre », sinon « Aucune – le produit contient de l’eau ».
- **INCI** : la liste pour l’étiquette, à sélectionner et copier. S’il manque le nom INCI d’une matière première, son nom commercial apparaît – à compléter dans **Matières premières**.
- **Allergènes de parfum à déclarer** : les allergènes des huiles essentielles et des conservateurs (Linalool, Limonene, Citral, Geraniol, Benzyl Alcohol…) qui dépassent le seuil de l’UE dans la préparation – 0,001 % pour les produits qui restent sur la peau, 0,01 % pour ceux qui sont rincés – avec leur part et leur origine. Ils vont à la fin de la liste INCI sur l’étiquette. Les parts viennent de la matière première ([chapitre 10](#10-matières-premières-réserve-et-liste-de-courses)).
- **Remarques**, p. ex. « Euxyl : 1,4 %, l’usage courant est de 0,4 % à 1,2 %. », « Se conserve environ 7 jours sans conservateur. » ou « Euxyl agit à pH 3–5,5, la recette vise 7–8. »

![Résultat avec total, conservation, pH cible, coût, conservation, liste INCI et allergènes de parfum à déclarer](images/iphone/rezept-inci.png)

*Le résultat de la préparation – des remarques, pas une évaluation de la sécurité.*

En dessous, **Évolution du pH**, dès qu’un lot de la recette a un pH mesuré ([chapitre 9](#9-lots-et-étiquette)) : les valeurs des douze derniers lots en points, le plus ancien à gauche, le pH cible en bande verte. Tu vois ainsi si une recette dérive.

![Évolution du pH avec trois lots et le pH cible en bande](images/iphone/rezept-ph.png)

*L’évolution du pH de la lotion corporelle : trois lots, tous dans la plage cible.*

### Variantes

Dans le menu **⋯** en haut à droite, **Créer une variante** crée une branche de la recette – la même crème « pour l’hiver » avec plus de phase grasse, sans modifier l’original. La variante s’appelle « Handcreme V1 », « V2 »… (à renommer dans l’éditeur), figure en retrait sous l’original dans la liste des recettes et montre en haut de sa page **Variante de** avec l’original et les **différences de formule** : « Beurre de karité : 15 g → 20 g », « + Huile d’amande 10 g », « – Huile de jojoba 10 g ». L’original liste ses **Variantes**. Lots, étiquette et mode de préparation appartiennent à chaque variante.

### Fabrication et notes

Les étapes dans leur ordre, avec température (« chauffer à 70 °C »), temps d’attente (« Attendre 2 à 3 minutes »), temps de repos (« Laisser reposer 2 à 4 heures ») et des conseils au cas où quelque chose tourne mal. Tout en bas, les notes et la source.

---

## 6. Créer et modifier une recette

**+ → Nouvelle recette** ou **Modifier** sur la page de la recette ouvre l’éditeur. **Enregistrer** est possible dès que la recette a un nom.

![L’éditeur avec nom, type de produit, interrupteur Produit intermédiaire et la première partie](images/iphone/editor.png)

*L’éditeur : en haut les données de base, en dessous une section par partie.*

### Données de base

- **Nom** et **Type de produit**.
- **Produit intermédiaire (p. ex. phase grasse en réserve)** : apparaît alors **Se conserve N jours** (7 à 730, par défaut 365) et la recette figure dans la liste sous « Produits intermédiaires ».
- **Donne N pièces** pour les recettes qui donnent des pièces (p. ex. des sticks de baume à lèvres) ; sinon « Sans nombre de pièces ».

### Parties

Chaque partie a un **nom**, un **type** et ses ingrédients :

| Type | Signification |
|---|---|
| **toujours** | En fait toujours partie |
| **facultatif** | Avec une condition, p. ex. « pour peau sèche » ; un interrupteur sur la page de la recette |
| **au choix** | Une parmi un **groupe**, p. ex. « Parfum » : lavande ou orange |

**Ajouter un ingrédient** crée un ingrédient, **Ajouter une partie** une partie supplémentaire, la corbeille dans l’en-tête d’une partie la supprime.

### Un ingrédient

- **Ingrédient** : une matière première ou un produit intermédiaire.
- **Quantité** – **à** et unité ; interrupteur **env.**
- **seulement si choisi** avec une condition, pour un ingrédient facultatif.
- **selon la règle de dosage**, si la matière première en a une (Euxyl : 1 gtt pour 10 g de produit) : CremePlanner calcule alors les gouttes selon la taille de la préparation.
- **Variantes** : une variante remplace entièrement l’ingrédient et peut se composer de plusieurs ingrédients (« Ajouter un ingrédient »). Le choix se fait sur la page de la recette.

### Formule en pourcentage

Qui développe ses propres formules compte le plus souvent en pourcentage. L’interrupteur **Formule en pourcentage** sous les données de base y fait passer l’éditeur :

- Toutes les quantités sont converties en grammes (gouttes, cuillères et millilitres selon la densité de la matière première), la **Taille du lot en grammes** est leur somme. Chaque ingrédient affiche désormais sa **Part en %** et la prend aussi ainsi.
- **Compléter avec** : un ingrédient d’une partie toujours utilisée – souvent l’eau – reçoit ce qui manque jusqu’à 100 % et se recalcule à chaque modification. Dans la liste, il porte « complète jusqu’à 100 % ».
- **Total** : il compte la recette telle qu’on la prépare d’habitude – parties fixes, le premier de chaque choix et la première conservation. S’il s’écarte de 100 %, il s’affiche en rouge.
- Une autre **taille du lot** recalcule tous les grammes ; les pourcentages restent.
- Un conservateur **selon la règle de dosage** et l’ingrédient du reste n’affichent que leur part. Ce que l’eau de base remplace est retiré de l’ingrédient du reste.

L’enregistrement se fait en grammes : la page de la recette, les lots, la sauvegarde et les anciennes versions de CremePlanner lisent la recette comme toute autre. Interrupteur désactivé : les grammes restent, le complément s’arrête. La formule en pourcentage fait partie de CremePlanner Pro ([chapitre 18](#18-cremeplanner-pro)) ; sans Pro, l’éditeur affiche les grammes.

### Mélanges parfumés

Un mélange parfumé personnel (« Bonjour » : orange, litsea, lavande) se crée une fois comme recette, avec **Mélange parfumé à ajouter à d’autres recettes** activé sous les données de base. Les quantités valent pour **100 g de produit**, le plus souvent en gouttes. Le mélange figure dans la liste sous **Mélanges parfumés** ; sa page montre la composition, l’INCI et les allergènes, mais ni préparation ni lot.

Dans l’éditeur d’une autre recette, **Ajouter un mélange parfumé** (sous « Ajouter une partie ») l’insère comme partie parfum, converti à la taille de la recette : pour 200 g, 10 gouttes deviennent 20. Si la recette propose déjà des parfums au choix, le mélange rejoint leur groupe. La partie est une copie – modifier le mélange plus tard ne change pas la recette. Ses huiles essentielles comptent comme toute matière première : pour les allergènes sur l’étiquette, la réserve et la liste de courses. Créer et ajouter des mélanges parfumés fait partie de CremePlanner Pro ; les mélanges existants restent lisibles dans la liste.

### Conservation

**Ajouter une option** crée une option de conservation : **nom** (p. ex. Euxyl, alcool, sans), **Se conserve N jours**, **Stockage** (température ambiante, réfrigérateur, congélateur) et ses conservateurs. Un ingrédient d’une option peut en **remplacer** un autre : « la Basiswasser remplace 11 ml d’eau » – la quantité est retirée de l’ingrédient choisi, le total reste le même.

### Fabrication

**Ajouter une étape**, puis dans l’étape :

- **Que faut-il faire ?**
- **Température** : aucune, **chauffer à** ou **refroidir à**, 20–95 °C.
- **Attendre (minutes)** : devient une minuterie en mode préparation, p. ex. laisser gonfler.
- **Laisser reposer (heures)** : devient un rappel, p. ex. durcir au réfrigérateur.
- **Ajouté à cette étape** : quels ingrédients, y compris les conservateurs des conservations – ainsi « conserver à la fin » montre en mode préparation le conservateur choisi.
- **Seulement une fois terminé** : quelles étapes elle attend. Sans choix, elle suit la précédente. Si une étape en attend plusieurs, celles-ci se déroulent **en parallèle** – p. ex. chauffer la phase grasse et l’eau.
- **Que faire si …** : une ligne par conseil, p. ex. « trop épais : un peu d’eau ».

Tu peux déplacer les étapes et les supprimer d’un balayage.

### Photo, mots-clés, notes

- **Photo** : la choisir, la prendre ou la retirer. Elle apparaît dans la liste, sur la page de la recette et dans Spotlight.
- **Mots-clés**, séparés par des virgules, p. ex. « visage, hiver, cadeau » – la liste peut filtrer par mot-clé.
- **Source** et **Notes**.

---

## 7. Importer une recette

**+ → Importer une recette** lit une recette au lieu de la recopier. Choisis la **source** :

| Source | Comment faire |
|---|---|
| **Texte** | Colle les ingrédients et la préparation, p. ex. depuis une note ou un e-mail (au moins 40 caractères) |
| **Page web** | Saisis l’adresse de la page de la recette ; l’iPhone charge lui-même la page, seul son texte part à l’analyse |
| **Photo** | **Choisir des photos** (jusqu’à 6) ou **Numériser des pages**. Le texte est reconnu sur l’iPhone et apparaît sous « Texte » pour que tu le vérifies ; les images restent sur l’appareil |

Puis **Analyser** – cela prend jusqu’à une minute.

![L’import avec la source Texte et une recette collée](images/iphone/import.png)

*Une recette collée, prête à être analysée.*

L’analyse connaît les notations des recettes Hobbythek (Messl., Tr., « ½ », « 6 g (4 ML) ») et affiche ensuite :

- **Trouvé** : la recette et ses produits intermédiaires.
- **Déjà présent** : un produit intermédiaire de même formule que tu as déjà – il est utilisé, avec sa réserve.
- **Nouvelles matières premières** : elles sont créées ; si CremePlanner connaît le nom, les noms INCI, allergènes et densité viennent avec, sinon tu les complètes plus tard dans Matières premières. CremePlanner reconnaît aussi les matières premières que tu as déjà sous d’autres noms et d’autres graphies (« Jojobaöl », « Jojoba-Öl »).
- **À vérifier** : remarques de l’analyse et ingrédients sans quantité. Si la recette nomme un conservateur sans quantité (« conserver avec Euxyl »), il prend la règle de dosage de sa matière première, sinon il figure ici.

**Reprendre et modifier** crée le tout et ouvre la recette dans l’éditeur ; **Recommencer** repart de zéro.

### Depuis Safari

Sur une page de recette dans Safari, **Partager → CremePlanner → Importer** : CremePlanner s’ouvre directement dans l’import sur « Page web » et lance l’analyse. Si l’app ne peut pas s’ouvrir depuis le menu de partage, elle récupère l’adresse à sa prochaine ouverture.

---

## 8. Mode préparation

**Mélanger** sur la page de la recette ouvre le mode préparation avec les choix et la taille de préparation sélectionnés. L’écran reste allumé tant qu’il est ouvert ; **Terminer** en haut le ferme.

1. **Tout préparer** : tous les ingrédients avec quantité et grammes à cocher, avec le conseil de faire bouillir ou de nettoyer à l’alcool les récipients et cuillères au préalable. Si la recette propose des conservations, **Conservation** se trouve en dessous pour choisir – tant qu’elle est sur « aucune », une note indique jusqu’à quand la préparation se conserve sans conservation. **C’est parti** démarre.
2. **Étape N sur M** : les étapes qui se déroulent en parallèle figurent ensemble sur une page (« Ces étapes se déroulent en parallèle. »). Chaque étape montre ses ingrédients, ses conseils et un grand bouton : **70 °C atteints**, **Refroidi à 30 °C** ou **Fait**.
   - Avec un temps d’attente : **Minuterie 2–3 min** – le compte à rebours tourne, à la fin « Le temps est écoulé » et une notification, même quand l’iPhone est verrouillé.
   - Avec un temps de repos : **Rappeler dans 2–4 heures** – une notification quand c’est prêt.
   - À la dernière étape : de nouveau **Conservation** à choisir, au cas où elle aurait été oubliée sur la page de la recette, et **Encore à incorporer** avec les ingrédients qu’aucune étape n’a mentionnés – le conservateur choisi y figure alors.
3. **Terminé** : le pH cible à vérifier et **Préparer un lot** – le lot est créé, les matières premières et les produits intermédiaires sont déduits de la réserve.

**Retour** et **Suivant** permettent de passer d’une étape à l’autre.

![Préparer en mode préparation avec tous les ingrédients à cocher](images/iphone/ruehrmodus.png)

*D’abord tout sortir …*

![Deux étapes en parallèle avec les boutons 70 °C atteints et Refroidi à 70 °C](images/iphone/ruehrmodus-schritt.png)

*… puis étape par étape – ici la phase grasse et l’eau en parallèle.*

### Journée de préparation : plusieurs recettes ensemble

Si tu refais d’un coup les réserves épuisées, prévois une **Journée de préparation** : dans l’onglet **Lots**, touche **Journée de préparation** en haut à droite.

1. Sous **À refaire**, l’app propose les produits dont tous les lots sont épuisés et les produits intermédiaires dont il ne reste rien. Un toucher ajoute une recette ; **Ajouter une recette** en ajoute n’importe quelle autre.
2. Chaque recette reprend la taille et les choix de son dernier lot. Touche la recette pour modifier **Taille de la préparation** et **Choix**.
3. Si les produits ont besoin ensemble de plus d’un produit intermédiaire que la réserve n’en contient, CremePlanner le prévoit tout seul – en haut de la liste, avec **Nécessaire pour les produits**, et juste ce qui manque (par quarts de recette).
4. **Matières premières pour la journée** additionne toutes les matières premières ; ce qui manque dans la réserve s’affiche avec **il manque …**. **Ajouter ce qui manque à la liste de courses** l’y ajoute.
5. **Mélanger** ouvre le mode préparation pour toute la journée : d’abord **Tout préparer** pour toutes les recettes, puis **Chauffer** – tout ce qui est chaud ensemble, par exemple toutes les phases grasses et l’eau dans un même bain-marie –, ensuite recette par recette. Les produits qui utilisent un produit intermédiaire préparé le jour même viennent dans un second tour, quand il est prêt. Chaque carte indique à quelle recette elle appartient.
6. À la fin, **Préparer tous les lots** : tous les lots sont créés ensemble, les produits prennent dans les produits intermédiaires tout juste préparés, la réserve est déduite et la journée est terminée.

Le plan est conservé jusqu’à ce qu’il soit préparé ou supprimé avec **Abandonner le plan**, et il se synchronise via iCloud : planifier sur l’iPhone, préparer à l’iPad.

---

## 9. Lots et étiquette

Un **lot** naît avec **Préparer un lot** sur la page de la recette ou à la fin du mode préparation. Le message qui suit indique jusqu’à quand il se conserve et s’il manquait quelque chose dans la réserve.

L’onglet **Lots** (« Chargen ») affiche :

- **Expire bientôt** : lots et matières premières qui expirent dans les deux prochaines semaines ou sont déjà périmés, le plus proche en premier.
- **Réserve** : les produits intermédiaires avec les grammes qui restent – ce qui expire en premier est en haut.
- **Préparé** : les produits.
- **Épuisé** : les produits intermédiaires dont il ne reste plus rien, et les produits que tu as marqués comme épuisés.

La date de péremption figure sur chaque ligne : dans la couleur d’avertissement à partir de sept jours avant l’expiration (« se conserve encore 5 jours »), en rouge « expiré le … ».

![Les lots avec la réserve de phase grasse et une crème pour les mains](images/iphone/chargen.png)

*En haut la phase grasse en réserve, en dessous les produits préparés.*

### Un lot

- **Imprimer ou partager l’étiquette** ([ci-dessous](#létiquette)).
- **Préparer à nouveau** ouvre le mode préparation avec la même taille et les mêmes choix que ce lot – pour refaire le plein.
- **Photo** du lot.
- **Préparé**, **Préparation** et **Se conserve jusqu’au** – la date peut être modifiée.
- Pour les produits intermédiaires, **Reste (g)** : CremePlanner déduit ce que d’autres lots utilisent ; tu peux corriger ici.
- **Utilisé** : de quels lots et de quelle réserve de matières premières le lot a été tiré.
- **Observations** : **valeur du pH** mesurée, **note** en étoiles et **notes**.
- **Épuisé** (pour les produits) : quand le pot est vide, active-le – le lot ne fait plus de rappels et disparaît du widget et de la réponse de Siri. Dans la liste, tu peux aussi balayer vers la droite.
- **Supprimer le lot** : si le lot a pris des matières premières ou des produits intermédiaires dans la réserve, l’app demande : **Supprimer, remettre en stock** si le lot n’a jamais été préparé, ou **Supprimer seulement** s’il a été utilisé.

![Un lot avec le bouton d’étiquette, les données et la section Utilisé](images/iphone/charge.png)

*Un lot de crème pour les mains : 10 g de phase grasse et des matières premières de la réserve ont été utilisés.*

### Revoir

Sous **Revoir** sur la page du lot, on note comment un lot se conserve : après **1, 4 et 12 semaines** (s’il se conserve aussi longtemps), CremePlanner rappelle à 9 h de vérifier odeur, couleur et consistance. **Noter une observation** demande « Inchangé » ou « Qu’est-ce qui a changé ? » et enregistre aussitôt ; le rappel passe ensuite à la date suivante. La page montre toutes les observations et la prochaine date (« Revoir après 4 semaines – le … », en rouge en cas de retard). Un balayage supprime une observation. La durée de conservation estimée devient ainsi une durée constatée.

### Comparer les lots

Dès qu’une recette a au moins deux lots, sa page propose **Comparer les lots** : les six derniers côte à côte avec taille, choix (parfum, variantes, conservation), ingrédients mis autrement que prévu, pH, note, dernière observation et notes. Les lignes où les lots diffèrent sont colorées. Toucher une date ouvre le lot. La comparaison fait partie de CremePlanner Pro ; Revoir reste gratuit.

### L’étiquette

L’étiquette a le format 90 × 55 mm et affiche le nom, « Fabriqué le », « À utiliser avant le », le poids, le stockage, la liste INCI (« Ingredients », avec en fin de liste les allergènes de parfum à déclarer) et « Fait maison ». **Imprimer** ouvre la fenêtre d’impression, **Partager** la transmet en PDF. S’il manque des noms INCI, l’app te le signale et imprime le nom commercial.

![L’étiquette d’une crème pour les mains avec les données et la liste INCI](images/iphone/etikett.png)

*L’étiquette du pot, 90 × 55 mm.*

---

## 10. Matières premières, réserve et liste de courses

L’onglet **Matières premières** (« Rohstoffe ») affiche toutes les matières premières par catégorie : eau, tensioactif, huile, beurre, cire, émulsifiant, épaississant, conservateur, parfum, actif, régulateur de pH, autre. Chaque ligne montre les noms INCI (ou « INCI manquant ») et à droite les grammes en réserve ; un triangle d’avertissement signifie : vide ou expire dans les 14 prochains jours. La recherche trouve les matières premières par nom, autres noms et INCI.

Au premier lancement, CremePlanner apporte un **équipement de base** d’une bonne quarantaine de matières premières – de l’eau, des tensioactifs et des huiles à l’Emulsan, au beurre de karité et à la cire d’abeille, jusqu’au panthénol, à l’Euxyl, au Biogard, à la Basiswasser et aux huiles essentielles, avec noms INCI et densités.

![Les matières premières par catégorie avec les noms INCI](images/iphone/rohstoffe.png)

*Les matières premières – « INCI manquant » montre où l’étiquette a encore besoin d’un nom.*

### Modifier une matière première

Un toucher ouvre la matière première, **+** en haut à droite en crée une nouvelle :

- **Nom**, **Catégorie** et **autres noms** (séparés par des virgules) – l’import la reconnaît aussi sous ces noms.
- **INCI** : les noms INCI comme sur l’étiquette de la matière première, pour les mélanges dans l’ordre de l’étiquette. Si le champ est vide et que CremePlanner connaît le nom – environ 150 matières premières courantes, de l’huile de coco au tea tree en passant par le xanthane, plus celles de base – **Reprendre la suggestion** apparaît avec la ligne INCI ; un toucher la saisit, avec allergènes, densité et catégorie s’ils sont encore vides. Les noms commerciaux qui désignent des produits différents (Tensoderm, Lamecreme) ne sont volontairement pas proposés.
- **Allergènes de parfum** : les allergènes à déclarer avec leur part dans la matière première, d’après la fiche technique du fournisseur, p. ex. « Linalool 30 %, Limonene 0,5 % ». Les huiles parfumées et conservateurs de base ont des valeurs typiques ; la fiche de ton flacon prime. Un nom sans part compte comme toujours à déclarer.
- **Prix** : **Prix par paquet** et **Contenu du paquet** en g ou ml (CremePlanner convertit les ml en grammes via la densité). Il en résulte les coûts sur la page de la recette et celle du lot.
- **Efficace au pH** (conservateurs seulement) : de–à ; si une recette vise un pH en dehors, la page de la recette prévient.
- **HLB** (huiles, beurres, cires et émulsifiants) : pour les huiles, beurres et cires le **HLB requis** pour une émulsion huile dans eau (celles fournies ont des valeurs usuelles, p. ex. huile de jojoba 6,5), pour les émulsifiants leur **valeur HLB** d’après la fiche technique. La page de la recette en déduit si les émulsifiants conviennent aux huiles.
- **Conversion** : **Densité (g/ml)**, **Poids à la cuillère (g/ml)** pour les poudres, beurres et cires, **Gouttes par ml**. Si tu laisses vide, CremePlanner prend des estimations de la catégorie et met « ≈ » devant les grammes.
- **Proportion habituelle dans le produit (%)** : de–à ; en dehors, la page de la recette affiche une remarque.
- **Rend le produit plus fragile (p. ex. lécithine)** et **Mise en œuvre (p. ex. chauffer avant)**.

![Une matière première avec catégorie, noms INCI et conversion](images/iphone/rohstoff.png)

*L’huile d’amande avec ses noms INCI et sa densité.*

### Réserve

Dans la section **Réserve** d’une matière première, tu notes ce que tu as : **Quantité** en g ou ml, si tu veux **Avec date de péremption**, puis **Ajouter à la réserve**. Seules les matières premières en réserve sont déduites lors de la préparation et signalées comme manquantes – tu n’as donc pas besoin de tout saisir, seulement ce que tu veux surveiller. Ce qui expire en premier est déduit en premier ; ce qui est périmé est ignoré.

![La réserve d’une matière première avec quantité, date et le bouton Ajouter à la réserve](images/iphone/rohstoff-vorrat.png)

*250 g d’huile d’amande, à utiliser avant le 12 décembre.*

### Fusionner des matières premières en double

Si une matière première existe deux fois (p. ex. après un import), choisis l’autre sous **Fusionner** et touche **Fusionner** : les recettes et la réserve passent à l’autre, le nom reste comme synonyme. Une matière première utilisée par une recette ne peut pas simplement être supprimée d’un balayage – l’app propose alors de la fusionner.

### Liste de courses

Le chariot en haut à gauche ouvre la **Liste de courses**, avec le nombre d’entrées sur le symbole. On y trouve ce qui manque à un lot (« Ajouter à la liste de courses » sur la page de la recette). Un toucher sur le cercle ou un balayage coche une entrée ; **Partager** transmet la liste en texte, p. ex. à Rappels ou Messages.

![La liste de courses avec la glycérine](images/iphone/einkauf.png)

*Ce qui manquait figure sur la liste de courses.*

---

## 11. Comment CremePlanner calcule

**Grammes** : millilitres fois densité. Les cuillères de matières solides (poudre, beurre, cire) avec le poids à la cuillère. Les gouttes via les gouttes par ml (par défaut 20, 25 pour les parfums) et la densité. S’il manque une valeur, CremePlanner prend une estimation de la catégorie (p. ex. huile 0,92 g/ml) et marque le résultat d’un **≈**. Les produits intermédiaires sont décomposés en leurs matières premières – pour le poids, la liste INCI et la réserve.

**Règle de dosage** : un ingrédient « selon la règle de dosage » (Euxyl : 1 gtt pour 10 g) est calculé à partir du poids de tous les autres ingrédients.

**Liste INCI** : chaque nom une seule fois, par poids décroissant ; à poids égal, dans l’ordre de la recette. Les mélanges (p. ex. un tensioactif à base de bétaïne et d’eau) répartissent leur poids entre leurs composants.

**Conservation** : avec un conservateur, ses jours ; pour les produits intermédiaires, leur propre durée de conservation ; sinon la conservation habituelle du type de produit sans conservateur :

| Type de produit | sans conservateur | pH cible |
|---|---|---|
| Produit tensioactif | 56 jours | 5,5–6,0 |
| Émulsion | 7 jours | 5,0–6,0 |
| Gel | 14 jours | – |
| Anhydre | 180 jours | – |

Un lot ne se conserve jamais plus longtemps qu’un produit intermédiaire qu’il utilise.

**Remarques** : trop ou trop peu d’une matière première par rapport à la proportion habituelle, un ingrédient sans poids connu, un ingrédient fragile sans conservateur, et combien de temps un produit contenant de l’eau se conserve sans conservateur.

---

## 12. Rappels et widget

### Rappels

À 9 h, sous forme de notification :

- **Lots** une semaine avant l’expiration (« Se conserve jusqu’au … »). Les lots épuisés ne se signalent pas.
- **Matières premières** deux semaines avant l’expiration, si la réserve a une date.
- **Revoir** après 1, 4 et 12 semaines pour chaque lot non épuisé.

Tu actives et désactives les deux dans les réglages. S’y ajoutent les minuteries et les temps de repos du mode préparation.

### Widget « Expire bientôt »

Le widget montre les lots et les matières premières qui expirent dans les **14 prochains jours** ou ont déjà expiré – en petit, en moyen et sur l’écran verrouillé. Les lots identiques d’un même jour sont regroupés (« 2× Crème pour les mains »). Un toucher ouvre les lots ou les matières premières. Les jours se décomptent tout seuls, même si tu n’ouvres pas l’app.

Pour l’ajouter : appuie longuement sur l’écran d’accueil → **Modifier** → **Ajouter un widget** → **CremePlanner**.

![Le widget Expire bientôt en taille moyenne et petite](images/iphone/widget.png)

*« Expire bientôt » sur l’écran d’accueil.*

---

## 13. Siri, Raccourcis et Spotlight

### Siri et Raccourcis

Sans aucun réglage, Siri comprend :

| Dis | Ce qui se passe |
|---|---|
| « Qu’est-ce qui expire dans CremePlanner ? » | Siri cite les lots et les matières premières qui expirent dans les 14 jours |
| « Que manque-t-il pour Crème pour les mains dans CremePlanner ? » | Siri dit ce qui manque dans la réserve pour une préparation |
| « Préparer Crème pour les mains avec CremePlanner » | L’app ouvre la recette en mode préparation |

Les trois actions existent aussi dans l’app **Raccourcis**, par exemple pour une automatisation le matin.

### Spotlight

Toutes les recettes figurent dans la recherche Spotlight, avec photo, type de produit et mots-clés ; la recherche porte sur les noms, mots-clés et matières premières, p. ex. « Sheabutter ». Un toucher ouvre la recette. La recherche la plus complète reste celle de la liste des recettes dans l’app ([chapitre 4](#4-la-liste-des-recettes)).

---

## 14. Réglages

**Plus → Réglages** dans la liste des recettes :

| Section | Contenu |
|---|---|
| **CremePlanner Pro** | tout en haut, dès que l’achat est proposé ([chapitre 18](#18-cremeplanner-pro)) |
| **Autres apps** | **BakePlanner** (planifier pains et pâtisseries) et **CookPlanner** (cuisiner contre la montre) ; un toucher ouvre la page de l’app dans le navigateur, qui mène à l’App Store. Une app déjà présente sur l’iPhone n’apparaît pas ; si les deux y sont, la section disparaît |
| **Rappels** | **Lots une semaine avant expiration**, **Matières premières deux semaines avant expiration**, **Revoir les lots après 1, 4 et 12 semaines** |
| **Synchronisation** | état d’iCloud, **Dernière synchronisation**, **Synchroniser maintenant** |
| **Sauvegarde** | **Enregistrer**, **Restaurer** ([chapitre 15](#15-sauvegarde-icloud-et-partage-de-recettes)) |
| **Rétablir les matières premières fournies** | Rétablit les matières premières de l’équipement de base que tu as supprimées ; tes modifications des existantes restent |
| **À propos de CremePlanner** | Remarques sur l’usage personnel et l’import |
| **Aide** | **Manuel de l’utilisateur**, **Aide et contact**, **Politique de confidentialité**, **Mentions légales** – s’ouvrent dans le navigateur ; **Partager l’identifiant** envoie l’identifiant anonyme de cette installation par le menu de partage, par exemple si l’assistance le demande ; **Version** donne la version et le numéro de build pour tes signalements |

![Les réglages avec CremePlanner Pro, Rappels, Synchronisation et Sauvegarde](images/iphone/einstellungen.png)

*CremePlanner Pro, rappels, synchronisation et sauvegarde.*

![À propos de CremePlanner et Aide dans les réglages](images/iphone/einstellungen-hilfe.png)

*En bas : À propos de CremePlanner et Aide avec l’identifiant et la version.*

---

## 15. Sauvegarde, iCloud et partage de recettes

### Synchronisation via iCloud

Recettes, matières premières, lots, réserve et photos sont identiques sur tous les appareils du même **identifiant Apple** – dans ta base de données iCloud privée, à laquelle toi seul as accès. La synchronisation se fait au démarrage, quand tu reviens dans l’app et quand un autre appareil modifie quelque chose ; **Synchroniser maintenant** la lance immédiatement. Si deux appareils modifient la même chose, c’est la modification la plus récente qui compte. La **liste de courses** et les **réglages** restent propres à chaque appareil.

Si un autre compte iCloud se connecte sur l’appareil, l’app demande si les données d’ici doivent être **transférées vers le compte** ou **gardées seulement ici**.

### Enregistrer et restaurer

**Enregistrer** (sous **Plus** ou dans les réglages) crée un fichier « CremePlanner 2026-12-02.cremeplanner » – avec recettes, matières premières, lots, réserve, liste de courses et photos. Range-le dans Fichiers, dans iCloud Drive ou envoie-le-toi.

**Restaurer** relit une sauvegarde et **fusionne** : ce qui existe déjà reste inchangé, seul le nouveau s’ajoute. Le message indique combien d’éléments ont été ajoutés.

### Partager une recette

**Partager la recette** sur la page de la recette envoie un fichier « Crème pour les mains.cremeplanner » – par AirDrop, Messages ou Mail. Il contient la recette, ses produits intermédiaires, les matières premières et les photos. Qui l’ouvre dans CremePlanner (en le touchant ou via **Restaurer**) reçoit la recette – CremePlanner réutilise les matières premières existantes, même sous d’autres noms, et les produits intermédiaires de même formule, et ne crée que ce qui est nouveau. Une recette déjà présente reste inchangée.

---

## 16. Confidentialité

- **Pas de compte, pas de publicité, pas de pistage**, aucun module d’analyse.
- Recettes, matières premières, lots, réserve et photos se trouvent sur ton appareil et dans **ton propre iCloud**.
- Les **photos** de pages de recettes sont lues sur l’appareil ; elles ne quittent pas l’appareil.
- Ce n’est que si tu fais **analyser** une recette que son **texte** part, via une Firebase Cloud Function protégée, vers Google Gemini dans l’UE. Pour cela, l’app se connecte anonymement ; 20 analyses par heure au maximum.
- La politique complète : **Réglages → Aide → Politique de confidentialité**.

---

## 17. Questions fréquentes

**Pourquoi y a-t-il « ≈ » devant les grammes ?**
Aucune densité ni taille de goutte n’est renseignée pour la matière première ; CremePlanner calcule avec une estimation de la catégorie. Saisis la valeur dans la matière première sous **Conversion**, et le « ≈ » disparaît.

**Pourquoi l’étiquette affiche-t-elle un nom commercial au lieu d’un nom INCI ?**
Il manque le nom INCI de la matière première. Complète-le dans **Matières premières** – tel qu’il figure sur l’emballage de la matière première.

**L’import a créé une matière première en double.**
Ouvre la nouvelle matière première et fusionne-la avec l’existante sous **Fusionner**. Pour que cela ne se reproduise pas, ajoute l’autre nom dans la matière première sous **autres noms**.

**Pourquoi une matière première n’est-elle pas déduite ?**
Seul ce qui a une **réserve** est déduit. Saisis une réserve dans la matière première.

**Combien de temps ma crème se conserve-t-elle ?**
Cela dépend de la conservation que tu choisis sur la page de la recette – la page affiche les jours et la date, le lot et l’étiquette les reprennent. Sans conservateur, une émulsion se conserve environ une semaine au réfrigérateur.

**J’ai supprimé une matière première fournie.**
**Réglages → Rétablir les matières premières fournies**.

**Comment mes recettes arrivent-elles sur l’iPad ?**
Via iCloud avec le même identifiant Apple, sans rien faire de plus. Sans iCloud : **Enregistrer** sur l’iPhone, envoyer le fichier sur l’iPad et y faire **Restaurer**.

**Des questions, des bugs, des idées ?**
**Réglages → Aide → Aide et contact**, ou écris à BakePlanner@gmx.info.

---

## 18. CremePlanner Pro

CremePlanner Pro est un **achat unique** – tu achètes une fois et l’utilises pour de bon, sans abonnement. L’achat vaut sur tous les appareils de ton compte Apple.

| Fonction Pro | Ce qu’elle apporte |
|---|---|
| Formule en pourcentage | Chaque quantité comme part d’une taille de lot, un ingrédient complète jusqu’à 100 % ([chapitre 6](#6-créer-et-modifier-une-recette)) |
| Contrôle HLB | Si les émulsifiants d’une crème conviennent à ses huiles ([chapitre 5](#5-la-page-dune-recette)) |
| Mélanges parfumés | Créer tes propres mélanges et les ajouter à une recette, adaptés à sa taille ([chapitre 6](#6-créer-et-modifier-une-recette)) |
| Comparer les lots | Les lots d’une recette côte à côte ([chapitre 9](#9-lots-et-étiquette)) |

**Tout ce qu’il faut pour préparer reste gratuit :** les recettes à la main et par l’import, les choix et la taille de la préparation, le mode préparation et la journée de préparation, les lots avec étiquette, durée de conservation, pH et Revoir, les matières premières avec réserve et valeurs HLB, la liste de courses, les rappels, le widget, Siri, la synchronisation iCloud et la sauvegarde.

**Si tu avais CremePlanner avant Pro, tu gardes tout :** pour une installation antérieure au lancement de Pro, toutes les fonctions Pro restent gratuites, même sans achat. Les réglages affichent alors « Débloqué » à côté de **CremePlanner Pro**.

### Acheter, restaurer, utiliser un code

Dès que l’achat est proposé, **CremePlanner Pro** apparaît tout en haut des réglages avec « En savoir plus » (après l’achat « Débloqué ») ; le toucher ouvre la page d’achat avec toutes les fonctions Pro. Une fonction bloquée sans Pro porte la marque **Pro**, et la toucher ouvre la même page d’achat avec cette fonction en premier. Tu y trouves :

- **Débloquer Pro** avec le prix – l’achat passe par l’App Store.
- **Restaurer les achats** – par exemple sur un nouvel appareil ; si rien n’est trouvé, l’app indique « Aucun achat trouvé pour ce compte Apple. »
- **Utiliser un code** – pour un code d’offre qui t’offre Pro. Un code utilisé vaut comme un achat.

Ce que tu as créé avec Pro reste sans Pro : une recette en pourcentage garde ses grammes, un mélange parfumé reste dans la liste, les parties parfum ajoutées restent dans la recette.
