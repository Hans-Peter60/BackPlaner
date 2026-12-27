# BakePlanner – Manuel de l’utilisateur

Révision : 15 novembre 2026 · version 2.4 de l’app

> Traduit de l’original allemand, `Benutzerhandbuch.md`. En cas de divergence,
> la version allemande fait foi.

---

## Sommaire

1. [Ce que fait BakePlanner](#1-ce-que-fait-bakeplanner)
2. [Configuration requise](#2-configuration-requise)
3. [Notions de base](#3-notions-de-base)
4. [La barre d’onglets](#4-la-barre-donglets)
5. [Base de recettes](#5-base-de-recettes)
6. [Mes recettes](#6-mes-recettes)
7. [Instructions de cuisson et rappels](#7-instructions-de-cuisson-et-rappels)
8. [Créer une nouvelle recette](#8-créer-une-nouvelle-recette)
9. [Modifier une recette](#9-modifier-une-recette)
10. [Étapes planifiées (liste et timeline)](#10-étapes-planifiées-liste-et-timeline)
11. [Rappels sur l’écran verrouillé](#11-rappels-sur-lécran-verrouillé)
12. [Historique de cuisson](#12-historique-de-cuisson)
13. [Liste de courses](#13-liste-de-courses)
14. [Réglages](#14-réglages)
15. [Unités, quantités et tailles de portion](#15-unités-quantités-et-tailles-de-portion)
16. [Confidentialité, modération et conditions d’utilisation](#16-confidentialité-modération-et-conditions-dutilisation)
17. [Questions fréquentes et dépannage](#17-questions-fréquentes-et-dépannage)
18. [Limitations connues](#18-limitations-connues)
19. [BakePlanner sur Android](#19-bakeplanner-sur-android)

---

## 1. Ce que fait BakePlanner

BakePlanner est une app de planification pour le pain, les petits pains et la pâtisserie. Ce qui la distingue d’un simple recueil de recettes, c’est qu’elle **prend en charge le calcul des horaires** :

- Une recette ne se compose pas seulement d’ingrédients, mais d’**étapes de préparation avec des durées**.
- À partir de ces durées, l’app calcule l’**heure de début de chaque étape**.
- Vous pouvez planifier à rebours : « le pain doit être prêt à 18 h » — et l’app vous dit quand lancer le levain.
- Chaque étape reçoit un **rappel local**, y compris les étapes insérées automatiquement « allumer le four » et « la cuisson est terminée ».

S’y ajoutent : une base de recettes publique commune, vos propres recettes sur l’appareil, l’import d’ingrédients depuis des photos et des pages web, des listes de courses triées par rayon, un historique de cuisson avec photos et mesures, un journal du levain chef pour les levains rafraîchis à intervalle régulier avec estimation de la maturation, des variantes de recette avec comparaison et résultats de cuisson, cinq calculateurs de boulanger (température de la pâte, remplacer la farine, TA du levain chef, poids de pâte, pousse au froid), le mode cuisson sur l’Apple Watch, des widgets avec « Terminé » et « Décaler », la traduction des recettes publiques sur l’appareil avec un glossaire des termes de boulangerie, ainsi que des commandes Siri pour la prochaine étape et le nourrissage du levain (voir [chapitre 11](#11-rappels-sur-lécran-verrouillé)).

### Démarrage rapide : votre premier plan de cuisson en cinq étapes

1. Ouvrez **Base de recettes** et choisissez une recette — ou créez la vôtre sous **Créer une nouvelle recette**.
2. Dans la recette, touchez **Planifier**.
3. Choisissez **Commencer à** ou **Terminé pour** et réglez la date et l’heure.
4. Vérifiez les heures de début calculées, puis touchez **Définir les rappels**.
5. Ouvrez l’onglet **Timeline** pour contrôler tous les horaires sous forme de timeline ou de liste.

Les rappels supposent que BakePlanner soit autorisé à envoyer des notifications. Les explications détaillées se trouvent au [chapitre 7](#7-instructions-de-cuisson-et-rappels), au [chapitre 10](#10-étapes-planifiées-liste-et-timeline) et au [chapitre 17](#17-questions-fréquentes-et-dépannage).

---

## 2. Configuration requise

| Élément | Valeur |
|---------|--------|
| Appareils | iPhone (y compris iPhone Duo, plié et déplié), iPad et Apple Watch (mode cuisson, voir chapitre 10). Sur un Mac à puce Apple, la version iPad s’installe depuis le Mac App Store (« Conçu pour iPad »). Téléphones et tablettes Android : voir [chapitre 19](#19-bakeplanner-sur-android) |
| Système d’exploitation | iOS/iPadOS 26.0 ou ultérieur ; watchOS 26 pour l’app montre ; macOS 26 pour la version Mac ; Android 9.0 ou ultérieur |
| Orientation | iPhone : portrait et paysage · iPad : toutes les orientations |
| Langues | allemand, anglais, français (commutables dans les Réglages) |
| Apparence | mode clair et sombre, tailles de texte dynamiques |
| Internet | Nécessaire pour la base de recettes publique et la synchronisation iCloud. Vos propres recettes, la planification et les rappels fonctionnent entièrement hors ligne ; les modifications se synchronisent plus tard. |
| iCloud | Vos recettes, étapes planifiées, listes de courses, historiques de cuisson, journal du levain et réserve se synchronisent via iCloud entre tous les appareils utilisant le même compte Apple, si iCloud est activé ; de même les réglages, les collections enregistrées et les unités personnalisées (par le stockage clé-valeur d’iCloud, la dernière modification l’emporte). La langue, le consentement à l’analyse en ligne, les derniers filtres de liste choisis et les rappels eux-mêmes restent propres à chaque appareil. |
| Autorisations | notifications (pour les rappels), photothèque et appareil photo (pour les images de recettes) |
| Connexion | **Pas** nécessaire pour cuisiner, pour vos propres recettes ni pour la base publique. La connexion avec Apple est facultative : avec elle, vous êtes l’auteur de vos recettes publiées sur tous vos appareils (voir [chapitre 14](#14-réglages)). |

L’app demande l’autorisation d’envoyer des notifications au premier lancement. Sans elle, les étapes de cuisson sont tout de même calculées et affichées dans « Étapes planifiées », mais **aucun rappel n’apparaît**.

---

## 3. Notions de base

Ces six notions reviennent partout dans l’app :

**Recette**
L’unité de plus haut niveau : nom, description, image, note, tags, lien facultatif vers la source, poids total et durée de travail.

**Composant**
Une préparation partielle au sein d’une recette — « levain », « poolish », « pâte principale », « ébouillantage », par exemple. Chaque composant possède un numéro (son ordre de tri) et sa propre liste d’ingrédients. C’est le cœur du modèle de données : BakePlanner est conçu pour les pâtes à plusieurs étapes.

**Ingrédient**
Appartient toujours à un composant. Il comprend un numéro, une quantité, une unité, un nom et éventuellement une fraction (numérateur/dénominateur, notés **Z / N** dans l’app).

**Étape de préparation**
Une instruction de travail avec un numéro d’étape et une durée. La durée est enregistrée en minutes ; vous pouvez aussi la saisir en heures et minutes (« 1:30 », « 1h 30 », « 1,5 h »), voir [chapitre 8](#8-créer-une-nouvelle-recette). Le numéro d’étape est un nombre décimal et a une signification particulière :

- **Les nombres entiers (1, 2, 3…) sont les étapes principales.** Elles se succèdent dans le temps.
- **Les décimales (2.1, 2.2, 2.3) sont des étapes parallèles au sein d’une étape principale.** Elles se déroulent en même temps ; seule la durée *la plus longue* du groupe compte pour la durée totale. Les étapes qui préparent un composant (levain, pré-pâte, trempage …) démarrent à 5 minutes d’intervalle, dans l’ordre de leurs numéros : personne ne pèse quatre pré-pâtes à la même minute, et les rappels arrivent décalés d’autant. Toutes les autres étapes parallèles se terminent en même temps que leur groupe.

Exemple : si vous lancez en même temps un levain (12 h) et un ébouillantage (2 h), attribuez-leur les étapes 1.1 et 1.2. L’étape principale suivante, 2, commence après un peu plus de 12 heures et non après 14.

**Taille de portion**
Un facteur d’échelle pour toutes les quantités : 0,5 / 1,0 / 1,5 / 2,0. **1,0 correspond à la recette telle qu’elle est enregistrée.** 2,0 double toutes les quantités et le poids total affiché. Au lieu d’un facteur, vous pouvez saisir un **poids de pâte** en grammes ou le faire calculer d’après votre moule avec le symbole de balance à côté du champ (voir [chapitre 15](#15-unités-quantités-et-tailles-de-portion)). Le choix vaut pour toute la recette ouverte : la page de la recette, les instructions de cuisson et la liste de courses calculent avec le même facteur (voir [chapitre 15](#15-unités-quantités-et-tailles-de-portion)).

**Emplacement**
L’endroit où se trouve une recette. Il existe deux possibilités, et le commutateur **Publier** au moment d’enregistrer détermine qui peut la voir :

| Emplacement | Qui la voit ? | Où se trouve-t-elle ? | Modifiable ? |
|-------------|---------------|-----------------------|--------------|
| **Uniquement sur l’appareil** (commutateur désactivé) | vous seul | sur l’appareil, sauvegardée via votre iCloud | oui, à tout moment |
| **Public pour tous** (commutateur activé) | tous les utilisateurs de l’app | dans la base de recettes | oui, par vous en tant qu’auteur |

Une recette que vous **n’avez pas le droit de publier** — tirée d’un livre, par exemple — reste sur l’appareil. Grâce à iCloud, elle est tout de même présente sur tous vos appareils, et **Plus (⋯) → Exporter des recettes** (voir [chapitre 14](#14-réglages)) l’exporte sous forme de fichier.

---

## 4. La barre d’onglets

Au lancement, l’app s’ouvre sur l’onglet **Recettes**. Au bord inférieur se trouve la barre d’onglets avec les cinq espaces dont vous avez besoin tous les jours ; chaque onglet retient où vous étiez quand vous passez à un autre :

![Liste des recettes de BakePlanner avec la barre d’onglets en bas](images/fr/hauptmenue.png)

*L’onglet « Recettes » est le point de départ : toutes les recettes, le menu « Plus » avec les calculateurs et les réglages, le « + » pour une nouvelle recette.*

| Onglet | Rôle |
|--------|------|
| **Recettes** | Toutes les recettes dans une seule liste : les vôtres sur l’appareil, celles que vous avez publiées et les recettes publiques de tous — avec les puces de filtre **Local / Publiées par moi / Public** (voir [chapitre 5](#5-base-de-recettes)) |
| **Listes de courses** | Toutes les listes de courses créées |
| **Historique de cuisson** | Les cuissons passées avec commentaires et photos — en liste, galerie, palmarès, nuage de photos ou statistiques |
| **Timeline** | Toutes les étapes de cuisson programmées, en timeline ou en liste |
| **Réserve** | Ce que vous avez chez vous : farines, graines, levure avec quantité et conservation (voir [chapitre 13](#13-liste-de-courses) ; Pro) |

En haut à droite de l’onglet **Recettes** se trouvent trois boutons :

| Bouton | Rôle |
|--------|------|
| **Filtre** | La note minimale, les variantes et les facettes (durée, déroulement de la journée, agent levant, farine, taux d’hydratation, matériel, historique de cuisson) pour la liste |
| **Plus (⋯)** | **Planifier une journée de cuisson**, **Calculatrices** – une page avec les cinq calculateurs du boulanger **Température de la pâte** (la température de l’eau de coulage pour une température de pâte souhaitée), **Remplacer la farine** (changer de farine, ajuster l’eau), **TA du levain chef** (utiliser un levain chef d’un autre rendement de pâte, ajuster l’eau) **Poids de pâte** (la pâte qu’un moule à cake ou un banneton accepte) et **Pousse au froid** (convertir une pousse au réfrigérateur pour une autre température), la sauvegarde — **Importer des recettes** (lire un fichier de sauvegarde ou une recette exportée seule) et **Exporter des recettes** (vos propres recettes dans un fichier, toutes ou une sélection), voir [chapitre 14](#14-réglages) — ainsi que les **Réglages** (langue, valeurs par défaut, planification, compte) |
| **+** | **Créer une nouvelle recette** — de zéro ou importée depuis des photos, une page web ou un texte copié |

**La barre « À suivre ».** Dès qu’un plan de cuisson est en cours, une barre flotte dans l’onglet Recettes au-dessus de la barre d’onglets avec l’étape qui vient : le texte de l’étape, le nom de la recette, l’heure et un compte à rebours en minutes (« dans 42 min »). Les lignes de recettes défilent en dessous, la barre reste toujours visible. Quand l’heure d’une étape est arrivée, elle passe pendant une heure à **« À faire maintenant »** avec le temps écoulé (« depuis 5 min ») — jusqu’à ce que vous marquiez l’étape comme terminée dans la notification ou que l’étape suivante soit due. Toucher la barre passe à l’onglet « Timeline ». Sans étape à venir, elle reste masquée.

La flèche de retour en haut à gauche vous ramène de tout écran ouvert à sa liste. Ce qui se pose en feuille sur une recette — les instructions de cuisson, la liste de courses, la modification — se ferme par **Fermer** en haut à gauche ou par un balayage vers le bas.

### Sur l’iPad

Sur l’iPad, la barre d’onglets se trouve en haut dans la barre de titre et le champ de recherche en dessous sur toute la largeur ; le filtre par note, **Plus** et **+** sont à droite comme sur l’iPhone (seulement sur un iPad jusqu’à 11 pouces tenu en portrait, le filtre par note passe dans le menu **Plus**, car les trois boutons n’y tiennent pas à côté de la barre d’onglets). L’app peut s’ouvrir dans **plusieurs fenêtres** côte à côte (depuis le sélecteur d’apps ou avec ⌥⌘N), par exemple la recette à gauche et la timeline à droite.

Avec un clavier, ces raccourcis s’appliquent (maintenir ⌘ les affiche) :

| Raccourci | Effet |
|---|---|
| ⌘1, ⌘2, ⌘3, ⌘4 | Onglet Recettes, Courses, Historique, Timeline |
| ⌘N | Créer une nouvelle recette |
| ⇧⌘F | Rechercher une recette |
| ⌘, | Réglages |
| ⌥⌘N | Nouvelle fenêtre |

---

## 5. Base de recettes

Depuis la version 2.0, la base de recettes est **une seule liste pour toutes les recettes** : les recettes publiques que vous ou d’autres avez partagées, et vos propres recettes sur l’appareil (voir [chapitre 6](#6-mes-recettes)). Triée par ordre alphabétique, avec trois puces de filtre sous le champ de recherche — **Local**, **Publiées par moi**, **Public** — qui s’activent et se désactivent séparément et conservent leur état.

Un symbole devant chaque nom indique la source : un iPhone pour les recettes sur l’appareil, un personnage pour celles que vous avez publiées et un globe pour les recettes publiques des autres utilisateurs. Désactivez **Public** et il reste, à côté de vos recettes locales, la liste de ce que vous avez publié vous-même.

![Liste des recettes publiques avec recherche et filtre](images/fr/oeffentliche-rezepte.png)

*Dans la base de recettes, vous pouvez rechercher et ouvrir des recettes publiques.*

### Rechercher et filtrer

- **Champ de recherche** en haut : recherche dans les noms de recettes.
- **Changer le périmètre de recherche** : sous le champ, vous pouvez choisir entre **Nom** et **Tags**. Avec « Tags », la recherche porte sur les mots-clés (« seigle », « complet », « levain », par exemple).
- **Puces de filtre** sous le champ de recherche : **Local** (recettes sur l’appareil), **Publiées par moi** (vos propres recettes dans la base) et **Public** (les recettes des autres utilisateurs). Chaque puce active ou désactive sa source séparément ; une recette publique relève toujours d’exactement une des deux puces cloud.
- **Collections** dans la deuxième rangée de puces : **Pour demain matin**, **Pain rapide**, **Pur levain**, **Pas cuit depuis longtemps** et **Favoris** – chacune règle une combinaison prête des facettes (voir plus bas). Un second appui l’annule.
- **Icône de filtre** en haut à droite : note minimale (toutes les notes, 1 à 5 étoiles et plus), variantes et facettes. Lorsqu’un filtre est actif, l’icône est affichée pleine. Dans une fenêtre iPad étroite (Split View, iPhone Duo déplié), le filtre se trouve dans le menu **Plus (⋯)** comme sous-menu **Filtrer les recettes**.
- **Tirer vers le bas** actualise la liste depuis le cloud.

Si « Aucune recette chargée » s’affiche, c’est qu’il n’y avait pas de connexion internet au lancement — tirez la liste vers le bas une fois. Si vous lisez « Aucune recette correspondante », c’est qu’un filtre est actif.

### Ouvrir une recette publique

Une recette s’ouvre comme **une seule page continue** : en haut l’image, le nom et la description, puis la taille de portion et le poids de pâte, le poids, **Partager la recette** et la ligne de TA, en dessous trois boutons, puis le total des ingrédients, les composants et les étapes de préparation avec leur durée — la même structure que pour vos propres recettes (voir [chapitre 6](#6-mes-recettes)), mais sans note, historique de cuisson ni export.

- **Planifier** — ouvre les instructions de cuisson avec la planification en feuille sur la recette (voir [chapitre 7](#7-instructions-de-cuisson-et-rappels)). La planification n’est calculée que lorsque vous ouvrez la feuille.
- **Liste de courses** — ajouter les ingrédients à une liste de courses (voir [chapitre 13](#13-liste-de-courses))
- **Enregistrer comme ma recette** — garder une copie sur votre appareil (voir ci-dessous)

### Traduire une recette

Par défaut, BakePlanner traduit automatiquement les recettes publiques dans la langue de votre app — **entièrement sur l’appareil** (Traduction Apple) — et cela porte sur le nom de la recette, la description, les tags, les noms de composants et d’ingrédients ainsi que les textes des étapes. Vous pouvez désactiver cela sous *Réglages → Traduction → Traduire automatiquement les recettes publiques* (voir [chapitre 14](#14-réglages)).

- **Activé (par défaut) :** la base de recettes traduit déjà en arrière-plan les noms, descriptions et tags des recettes écrites dans une autre langue, et à l’ouverture d’une recette l’app traduit automatiquement le reste — composants, ingrédients et étapes — s’il n’existe pas encore de traduction. S’il en existe une, elle apparaît aussitôt. Si l’app est en allemand, une recette allemande reste naturellement telle quelle. La langue étant déjà déterminée ainsi, l’icône de globe n’apparaît pas dans ce mode.
- **Désactivé :** une recette s’affiche d’abord toujours dans la langue dans laquelle elle a été écrite. L’**icône de globe** apparaît alors en haut à droite, vous permettant de choisir vous-même entre Deutsch, English et Français. Une coche dans le menu indique quelle langue est affichée ; sélectionnez-la de nouveau pour revenir directement à l’original.

Remarques :

- **Les unités** ne sont pas concernées par la traduction de la recette. L’app les affiche de toute façon dans sa propre langue (voir [chapitre 15](#15-unités-quantités-et-tailles-de-portion)).
- La première traduction dans une langue prend un instant (un léger délai pour une traduction automatique, ou un indicateur de progression remplaçant le globe pour une traduction manuelle). Elle est ensuite mise en cache et disponible immédiatement.
- La première fois, iOS peut demander l’autorisation de télécharger les paquets de langue nécessaires. Si vous refusez, les recettes restent dans leur langue d’origine ; avec la traduction automatique désactivée, elle pourra être rattrapée plus tard via l’icône de globe.
- **Les termes de boulangerie sont traduits par un glossaire.** Des mots comme Brühstück, Quellstück, Kochstück, Anstellgut, Stockgare, Stückgare, Backstein ou Backstahl — y compris dans des composés comme Weizenanstellgut ou Roggensauerteig — ne passent pas par la traduction automatique mais sont remplacés par le terme propre à la langue cible (échaudage, trempage, levain chef, pointage, pierre de cuisson …). Une traduction plus ancienne où un tel mot était encore faux est refaite à l’ouverture de la recette.
- **L’original n’est jamais écrasé.** L’original est la langue dans laquelle la recette est écrite — et non la langue sur laquelle votre app était réglée. L’app le déduit du texte de la recette : une recette française reste donc un original français même si quelqu’un l’a saisie dans une app en allemand.

### Reprendre une recette

La page de la recette propose le bouton **Enregistrer comme ma recette**. Une copie complète — image, composants, ingrédients et étapes comprises — arrive alors dans « Mes recettes ». Seule cette copie est modifiable. Si une copie existe déjà, elle reste telle quelle — avec vos modifications et son historique de cuisson. La recette publique ne l’écrase jamais, même si vous l’enregistrez ou la planifiez à nouveau.

L’app le confirme par **« La recette a été enregistrée »** et précise que vous pouvez modifier la copie sans toucher à la recette publique. Si l’enregistrement échoue, un message d’erreur apparaît à la place — rien ne disparaît en silence.

### Modifier une de vos recettes

Les recettes provenant de *votre* compte se modifient directement dans la base de recettes : **menu « … »** en haut à droite → **Modifier la recette**. Le formulaire est celui de la saisie d’une recette : image, nom, description, lien, tags, composants avec leurs ingrédients et étapes. Composants, ingrédients, tags et étapes peuvent être ajoutés et supprimés. **Enregistrer** écrit les modifications dans la base, **Annuler** les abandonne ; jusque-là, la recette affichée reste inchangée.

À noter :

- Vous modifiez toujours l’**original**, dans la langue dans laquelle la recette a été écrite — même si vous la consultez traduite. Les traductions existantes sont abandonnées et recréées au prochain changement de langue.
- Heures de début, durée totale et poids total sont recalculés à l’enregistrement.
- Une nouvelle image remplace l’ancienne dans la base.
- La version sous « Mes recettes » sur l’appareil n’est pas concernée ; elle reste une recette à part.

Pour les recettes d’autres auteurs, l’entrée n’apparaît pas — sauf pour les administrateurs (voir ci-dessous).

### Signaler, bloquer, supprimer

Via le **menu « … »** en haut à droite :

- **Signaler la recette** — vous choisissez un motif (offensant/insultant, spam, atteinte au droit d’auteur, autre). Le signalement part pour examen chez l’exploitant, et la recette est masquée **immédiatement pour tous les utilisateurs**, et non seulement après l’examen. Elle ne redevient visible que si un administrateur la réaffiche.
- **Bloquer l’auteur** — toutes les recettes de cet auteur disparaissent de votre liste. Cela n’agit **que sur votre appareil** ; les autres utilisateurs continuent de les voir.
- **Modifier la recette** — n’apparaît que pour les recettes provenant de *votre* compte (voir ci-dessus).
- **Supprimer ma recette** — de même, uniquement pour vos propres recettes. La recette est retirée définitivement de la base.


Les deux diffèrent donc par leur portée : **bloquer agit localement, signaler agit pour tous.** Les deux peuvent être annulés dans *Réglages → Modération* (voir [chapitre 14](#14-réglages)).

### Fonction d’administrateur

Si vous êtes connecté en tant qu’administrateur (voir [chapitre 14](#14-réglages)), vous pouvez retirer n’importe quelle recette publique — prévu pour la modération des contenus signalés. Il existe trois façons de le faire : l’entrée **Supprimer la recette (admin)** dans le menu ⋯ de la recette, le bouton du même nom en bas de la page de la recette, et dans la base de recettes un balayage vers la gauche sur la ligne. Chacune demande d’abord confirmation ; dans la liste, la question nomme la recette. L’image de la recette est supprimée du stockage avec elle. Via **Modifier la recette** dans le même menu, vous pouvez aussi corriger une recette publique — une faute de frappe ou une quantité erronée, par exemple — sans la supprimer. Un administrateur n’a aucun accès aux recettes que les autres utilisateurs conservent sur leurs appareils ; elles ne sont pas partagées et ne relèvent donc pas de la modération.

**Les recettes signalées** restent visibles dans la liste pour les administrateurs, alors qu’elles sont masquées pour tous les autres. En bas de la page de la recette apparaît alors « Cette recette a été signalée et est masquée pour tous les autres utilisateurs. » Si le signalement est fondé, supprimez la recette. S’il ne l’est pas, **Réafficher la recette** la rend aussitôt de nouveau visible pour tous.

---

## 6. Mes recettes

Mes recettes sont les recettes de votre appareil : celles que vous avez créées, importées ou reprises de la base. Vous les trouvez dans l’onglet **Recettes** avec la puce de filtre **Local** (voir [chapitre 5](#5-base-de-recettes)) ; désactivez les puces **Publiées par moi** et **Public** et il ne reste que la liste de vos propres recettes.

![Liste de mes recettes avec image, nom et tags](images/fr/eigene-rezepte.png)

Là où seules vos propres recettes entrent en ligne de compte — les écrans vides de la liste de courses et de l’historique de cuisson —, **Ouvrir mes recettes** ouvre une liste limitée à celles-ci. Tant qu’elle est vide, elle propose directement les deux chemins vers une première recette : **Ouvrir la base de recettes** et **Créer une nouvelle recette**.

### Rechercher et filtrer

- **Champ de recherche** avec commutation **Nom / Tags**.
- **Icône de filtre** en haut à droite : choisir une note minimale (toutes les notes, 1 à 5 étoiles et plus), afficher ou masquer les variantes et régler les **facettes**. Lorsqu’un filtre est actif, l’icône est affichée pleine ; **Réinitialiser les filtres** annule toutes les facettes d’un coup. Dans une fenêtre iPad étroite (Split View, iPhone Duo déplié), le filtre se trouve dans le menu **Plus (⋯)** comme sous-menu **Filtrer les recettes**.

La recherche ignore les majuscules et trouve aussi des fragments de mots : « seigle » trouve « Pain de seigle », et pour les tags une partie du mot-clé suffit. Recherche, note et facettes se combinent ; reste ce qui correspond à tout.

#### Facettes

L’app lit chaque recette dans ses ingrédients et ses étapes – rien à saisir. Chaque facette a un sous-menu :

| Facette | Choix | Comment l’app le sait |
|---------|-------|-----------------------|
| **Durée** | Moins de 4 heures, 4 à 12 heures, Sur la nuit, Plusieurs jours | Durée totale des étapes de la première à la dernière |
| **Déroulement** | Lancer le soir, cuire le matin ; Lancer le matin, cuire le soir ; Prêt en 2 heures | Si le dernier long repos (6 heures ou plus, comme l’apprêt au réfrigérateur) ne laisse ensuite que 3 heures au plus, « Lancer le soir, cuire le matin » convient – le matin, il ne reste qu’à façonner et cuire. « Lancer le matin, cuire le soir » : recettes jusqu’à 10 heures sans un tel repos ; « Prêt en 2 heures » : jusqu’à 2 heures. |
| **Agent levant** | Pur levain, Levure, Levain et levure | Ingrédients et noms des composants : levain, levain chef, lievito madre, levure, poolish, biga… |
| **Farine** | Surtout blé, seigle, épeautre ou complet | La farine la plus présente ; complet à partir de la moitié de la farine |
| **Taux d’hydratation** | Ferme (TH sous 165), Moyen (TH 165 à 180), Souple (TH à partir de 180) | Le TH de toute la recette, voir [chapitre 15](#15-unités-quantités-et-tailles-de-portion) |
| **Matériel** | Pierre de cuisson, Moule à cake, Banneton, Cocotte | Le texte des étapes (« cuire en cocotte », « dans le moule », « au banneton », préchauffage avec pierre) |
| **Historique** | Jamais cuit, Pas cuit depuis longtemps (plus de 90 jours), Favoris (cuit au moins deux fois et 4 étoiles) | Votre historique de cuisson – recettes personnelles seulement |
| **Peu de travail** | Interrupteur | Au plus 30 minutes de travail manuel, le reste est repos et four |

Les cinq **collections** ne sont que des facettes déjà réglées : « Pour demain matin » est le déroulement « Lancer le soir, cuire le matin », « Pain rapide » est « Prêt en 2 heures », « Pur levain » l’agent levant, « Pas cuit depuis longtemps » et « Favoris » l’historique. Si vous ouvrez le menu de filtre après une puce, vous y voyez la facette réglée et pouvez en ajouter – la puce n’est alors plus marquée, car la sélection dépasse la collection.

**Vos propres collections.** Une combinaison dont vous avez souvent besoin – par exemple « Pur levain » avec « Cocotte » et « Peu de travail » – s’enregistre depuis le menu de filtre avec **Enregistrer la collection** sous un nom. Elle apparaît comme puce avec un marque-page après les cinq collections prédéfinies et fonctionne comme elles. Un appui long sur la puce propose **Renommer** et **Supprimer**. Les collections restent sur l’appareil ; elles ne contiennent que les facettes, ni le texte de recherche ni la note minimale. Vos propres collections et **Prêt pour…** font partie de BakePlanner Pro ; les facettes et les cinq puces prédéfinies sont gratuites.

**Prêt pour.** Dans le menu de filtre, **Prêt pour…** prend la date et l’heure auxquelles le pain doit être prêt. La liste ne montre alors que les recettes encore réalisables à partir de maintenant, dans l’ordre du début nécessaire, et l’écrit sous chaque recette : « Début aujourd’hui 17:45 », « Début demain 06:10 ». Le calcul est celui de la feuille de planification en mode « Prêt pour » : avec le temps de préchauffage et, pour une pierre, le temps de préchauffage avec pierre des réglages. Une lune après le début signifie qu’une étape tombe hors du début et de la fin de journée. L’objectif choisi est la première puce au-dessus de la liste ; un appui le modifie, **Annuler le choix** dans la boîte de dialogue ou **Réinitialiser les filtres** le retire. Un appui long sur une de vos recettes propose **Début aujourd’hui 17:45** – cela ouvre la feuille de planification avec exactement ce début. La collection **Pour demain matin** règle aussi l’objectif : demain à 7 h 30, ou une demi-heure après le début de journée s’il est plus tard.

**Spotlight.** Vos propres recettes figurent aussi dans la recherche de l’iPhone : balayez l’écran d’accueil vers le bas, tapez « Landbrot », et BakePlanner ouvre directement la recette. Elles sont trouvées par nom, tags et description ; l’index est rafraîchi au lancement et à chaque modification d’une recette.

### Supprimer une recette

Balayez la ligne vers la gauche → **Supprimer**. Une demande de confirmation suit, avec le nom de la recette, afin qu’un balayage involontaire ne détruise rien. Supprimer une recette supprime aussi ses composants, ses ingrédients, ses étapes de préparation et ses entrées d’historique.

Les étapes déjà planifiées pour cette recette restent toutefois dans « Étapes planifiées » — supprimez-les séparément si vous n’en avez plus besoin.

### La page d’une de vos recettes

Une recette s’ouvre comme **une seule page continue**, de haut en bas :

1. **Image et nom** — toucher l’image l’affiche en grand ; là, deux doigts l’agrandissent jusqu’à trois fois, un doigt la déplace, et un double toucher passe de l’image entière au double de sa taille. Les photos de l’historique s’agrandissent de la même façon. En dessous, la **note** (voir [chapitre 9](#9-modifier-une-recette)) et la description.
2. **Taille de portion** (0,5 / 1,0 / 1,5 / 2,0) ou **poids de pâte**, le **poids en grammes** qui en découle, — s’il est renseigné — le **lien vers la recette**, **Partager la recette** et **Exporter la recette** : le partage produit un PDF avec l’image, les composants et leurs ingrédients, le total des ingrédients et les étapes de préparation, à la taille de portion choisie, et le propose dans la feuille de partage — Messages, Mail, impression ou « Enregistrer dans Fichiers » ; l’export écrit la recette dans un fichier (voir [chapitre 14](#14-réglages)). En dessous figure **« TA 172 · hydratation 72 % »**, le rendement de la pâte et l’hydratation sur tous les composants ; un appui ouvre le détail (voir [chapitre 15](#15-unités-quantités-et-tailles-de-portion)). Pour les recettes planifiées à rythme régulier suit « Prochaine cuisson » ou « Prochain nourrissage ».
3. **Les boutons** — voir le tableau ci-dessous.
4. **Total des ingrédients** — tous les ingrédients de tous les composants, additionnés et regroupés par rayon comme la liste de courses (farine et céréales, produits laitiers et œufs, ingrédients de pâtisserie …). Cette liste sert aux courses et à la pesée. L’eau est volontairement omise, de même que les ingrédients qui sont eux-mêmes un produit intermédiaire d’un composant (« levain » comme ingrédient de la pâte principale, par exemple) — sinon les quantités seraient comptées deux fois. Avec *Réglages → Recettes → Total des ingrédients complet*, l’eau et le sel figurent aussi dans la liste et chaque ingrédient pesé affiche sa part de toute la farine de la recette ; les produits intermédiaires restent exclus.
5. **Composants** — triés par numéro, chacun avec ses ingrédients à la taille de portion choisie. Les lignes de farine et de levain chef se touchent (voir [chapitre 15](#15-unités-quantités-et-tailles-de-portion)).
6. **La dernière fois** (dès que la recette a été cuite une fois) — comment s’est passée la dernière cuisson de cette recette : température ambiante et de la pâte, pointage et apprêt réels, farine, mie/développement au four et commentaire de l’historique, avec la date. **Compléter** ouvre l’entrée ; si rien n’est encore noté, la carte le demande et propose **Noter maintenant**. Seule une cuisson déjà passée compte — l’entrée créée en définissant les rappels reste dans le futur jusqu’à la fin de la cuisson.
7. **Étapes de préparation** — un tableau avec le numéro (N°), la description et la durée ; les heures de début ne sont calculées que par les instructions de cuisson.
8. **Cuissons précédentes** — toutes les entrées d’historique, la plus récente en premier, chacune avec sa date, les mesures sur une ligne et le commentaire ; une entrée encore à venir est marquée « planifiée ».

| Bouton | Rôle |
|--------|------|
| **Planifier** | Instructions de cuisson avec planification et « Définir les rappels », en feuille sur la recette (voir [chapitre 7](#7-instructions-de-cuisson-et-rappels)) ; pour les recettes de levain chef, elle planifie le nourrissage |
| **Liste de courses** | Ajouter les ingrédients de cette recette — dans la taille de portion choisie — à une liste de courses (voir [chapitre 13](#13-liste-de-courses)) |
| **Consigner une cuisson** | Consigner une cuisson avec date, commentaire, photos et mesures (température ambiante et de la pâte, pousse, farine, mie) ; pas pour les recettes de levain chef |
| **Journal du levain** | Uniquement pour les recettes de levain chef, à la place de « Consigner une cuisson » (voir [chapitre 9](#9-modifier-une-recette)) |
| **Modifier** (en haut à droite) | Modifier la recette, en feuille sur la recette (voir [chapitre 9](#9-modifier-une-recette)) |

Taille de portion et poids de pâte valent pour toute la recette : ce que vous réglez sur la page vaut aussi dans les instructions de cuisson et pour la liste de courses.

La planification n’est calculée que lorsque vous touchez **Planifier** ; **Replanifier** dans « Étapes planifiées » l’ouvre directement.

---

## 7. Instructions de cuisson et rappels

C’est le cœur de l’app. **Planifier** sur la page de la recette ouvre les instructions de cuisson en feuille sur la recette ; la structure est la même pour vos recettes et pour les recettes publiques. La feuille calcule avec la taille de portion ou le poids de pâte réglés sur la page de la recette. **Fermer** en haut à gauche la range ; après « Définir les rappels », elle se ferme d’elle-même avec le OK de la confirmation.

![Instructions de cuisson d’une recette avec les étapes, la durée et le début calculé](images/fr/rezept-backansicht-zeitplanung.png)

*Les instructions de cuisson mettent en regard la durée et le début calculé de chaque étape.*

### De haut en bas

1. **Poids** — le poids total à la taille de portion choisie. L’image, les ingrédients, les composants et la carte « La dernière fois » se trouvent sur la page de la recette, derrière la feuille (voir [chapitre 6](#6-mes-recettes)).
2. **Barre de commande** — voir ci-dessous.
3. **Remarques** sur le plan — voir « Ce que l’app reproche à un plan ».
4. **Étapes de préparation** — un tableau avec le numéro (N°), la description, la durée et le **début** calculé. La dernière ligne indique « Terminé » avec l’heure de fin.
5. **Définir les rappels**.

### La barre de commande

| Élément | Fonction |
|---------|----------|
| **Modifier la durée** | Un commutateur. Actif, il fait apparaître un champ « Durée » pour chaque étape. |
| **Commencer à / Terminé pour** | Détermine comment la date ci-dessous est interprétée. Abrégé sur iPhone en portrait. |
| **Date et heure** | Le point de référence de la planification, au choix entre aujourd’hui et un an plus tard. |
| **Four** | Seulement avec deux profils de four ou plus (voir [chapitre 14](#14-réglages)) : le four dans lequel ce pain cuit. Prérempli avec le four que la recette avait la dernière fois, sinon avec celui des réglages. Le plan prend ses temps de préchauffage, les étapes du four indiquent son réglage de thermostat, et le mode cuisson l’affiche pour ce plan. À côté, l’interrupteur **Chaleur tournante** : activé, le thermostat baisse en plus de la réduction du four. La recette s’en souvient aussi. |

**Commencer à** signifie : je commence à ce moment — quand aurai-je terminé ?
**Terminé pour** signifie : je veux avoir terminé à ce moment — quand dois-je commencer ? La colonne « Début » calcule alors à rebours.

Modifiez l’heure et observez la colonne « Début » s’ajuster immédiatement. Rien n’est encore enregistré.

### Ajuster les durées

1. Activez **Modifier la durée**.
2. Saisissez de nouvelles durées dans les champs de la colonne de droite — en minutes (« 90 ») ou en heures et minutes (« 1:30 », « 1h 30 », « 1,5 h », « 14 heures »). Les champs vides et les valeurs inférieures ou égales à 0 sont ignorés, et la valeur précédente est conservée.
3. Touchez **Appliquer la durée**.

L’app recalcule alors toutes les heures de début et la durée de travail totale. Pour vos recettes, les nouvelles durées sont enregistrées durablement ; pour les recettes publiques, elles ne valent que pour la planification en cours.

**Maturation aujourd’hui pour les recettes de levain chef.** Si vous planifiez un levain chef dont le journal contient des nourrissages avec temps jusqu’au pic et température ambiante (voir le journal du levain au [chapitre 9](#9-modifier-une-recette)), la fiche de planification affiche la carte **Maturation aujourd’hui** : le temps estimé jusqu’à maturité à la température ambiante réglée, à côté de la durée planifiée de l’étape de maturation, c’est-à-dire la plus longue. **Reprendre la maturation comme durée** règle cette étape dessus ; les heures de début et la fin suivent, et avec « Prêt pour » le début du nourrissage se décale d’autant. Comme toute modification de durée, elle reste dans la recette jusqu’au prochain ajustement.

**Pousse aujourd’hui pour les pains.** Pour un pain, la fiche de planification reconnaît les étapes de fermentation à leur formulation – la maturation d’un préferment (« laisser fermenter le levain »), le pointage avant le façonnage et l’apprêt après – et affiche la carte **Pousse aujourd’hui** : pour chaque phase, la durée prévue et la durée à la **Température ambiante aujourd’hui** que vous réglez, préréglée sur celle notée lors de la dernière cuisson. Le calcul est celui de l’estimation de maturation du levain chef : la fermentation va environ deux fois et demie plus vite par 10 °C. Les durées de la recette sont lues comme prévues pour 22 °C. Si une étape dit où se trouve la pâte – une température (« 2 heures à 28 °C ») ou un endroit chaud (« dans un endroit chaud », « dans le four avec la lumière », « dans une étuve ») –, cette pousse ne suit pas la température ambiante mais reste telle que la recette la prévoit : « à 28 °C comme dans la recette ». Pour un endroit chaud sans chiffre, l’app suppose 26 °C (« 26 °C supposés – à ajuster »). Chaque pousse a sa propre **Température** avec − et + : sans endroit chaud, réglez l’apprêt sur la température ambiante et la carte calcule la durée plus longue. Une température de pâte ou d’eau dans une étape (« température de pâte souhaitée : env. 28 °C ») ne compte pas comme un endroit. Dès que vos cuissons ont noté le pointage ou l’apprêt avec la température ambiante (voir [chapitre 12](#12-historique-de-cuisson)), l’app utilise ces mesures à la place (« d’après 3 cuissons »). Les étapes au réfrigérateur, les trempages et l’autolyse restent tels quels. **Utiliser ces temps de pousse** donne à ce plan les durées adaptées ; la recette reste inchangée, et **Utiliser les durées de la recette** annule l’adaptation. Si les pousses mesurées diffèrent de la recette, la carte propose aussi **Reporter les durées des cuissons dans la recette** : cela inscrit durablement les mesures, ramenées à 22 °C, dans la recette, comme une durée saisie. Les recettes publiques ont la carte sans mesures ; l’adaptation n’y vaut de toute façon que pour la planification en cours.

**Pousse au froid aujourd’hui.** Si une étape au réfrigérateur indique sa température (« 48 heures à 2 °C au réfrigérateur », aussi « 4–6 °C » ou « 38 °F »), la fiche de planification affiche la carte **Pousse au froid aujourd’hui** : en haut **Votre réfrigérateur** avec − et + (5 °C par défaut, le même réglage que dans la calculatrice **Pousse au froid**), en dessous pour chaque étape la recette (« Recette : 48 h à 2 °C ») et ce que cela donne chez vous : « À 6 °C : environ 21 h 15 min · ou 48 h avec 44 % de la levure ». Près de 0 °C, le froid freine la levure davantage que ne le suppose la règle de la température ambiante ; l’app utilise donc ici un modèle du froid à part. **Reprendre ces durées au froid** donne à ce plan la durée avec la levure de la recette ; la recette reste inchangée. Pour garder plutôt la durée, prenez la part de levure indiquée – la calculatrice en donne les grammes. Les étapes au réfrigérateur sans température restent telles quelles.

### Ce que l’app reproche à un plan

Des remarques apparaissent au-dessus du tableau des étapes dès que l’heure choisie aboutit à un plan peu pratique. Elles se mettent à jour à chaque modification de la date, de l’heure ou des durées — avant même que vous ne touchiez « Définir les rappels ».

| Signe | Signification |
|-------|---------------|
| ⚠️ orange | **Remarque.** Le plan fonctionne, mais vous devriez le savoir. |
| ⛔️ rouge | **Erreur.** Plus de cuissons se dérouleraient en même temps que vous n’avez de fours. En définissant les rappels, l’app vous le demande alors ; **Planifier malgré tout** définit tout de même le plan — par exemple quand plusieurs pâtes passent ensemble au four à la même température. |

Trois points sont vérifiés :

- **Étapes en dehors de votre journée.** Si une étape tombe avant le **début de journée** ou après la **fin de journée** définis dans les Réglages, elle est nommée : « “Rabattre la pâte” commence le 11/09/26 à 03:07, soit avant le début de journée (06:00). » Avec de longues fermentations, c’est normal et il n’y a pas lieu de s’inquiéter — cela vous montre simplement pourquoi il faudrait vous lever la nuit.
- **Temps de cuisson qui se chevauchent.** Chaque four accueille une cuisson à la fois. Avec un seul four (par défaut), tout chevauchement avec une autre recette planifiée est une erreur : deux pains ne tiennent pas en même temps à deux températures différentes. Si vous avez indiqué plusieurs **Fours** dans les Réglages, autant de cuissons peuvent se dérouler en parallèle. Un chevauchement qui tient encore dans un four libre n’est alors signalé que comme remarque (« … et nécessite donc un four supplémentaire ») ; seule la cuisson pour laquelle aucun four n’est plus libre est une erreur.
- **Pause de cuisson trop courte.** S’il s’écoule entre deux cuissons dans le même four moins de temps que la **pause de cuisson** réglée, une remarque apparaît. Le four a besoin de ce temps pour changer de température. Avec plusieurs fours, la remarque disparaît tant qu’un autre four est libre pendant ce temps — le pain va simplement dans le four froid.

Les remarques n’empêchent rien — vous pouvez définir le plan quand même. Elles vous épargnent seulement la surprise à trois heures du matin.

**Suggestions pour éviter la nuit.** Si une étape commence avant le début ou après la fin de journée, l’app cherche l’horaire le plus proche, plus tôt et plus tard, auquel toutes les étapes tombent dans votre journée, et les affiche sous les remarques, par exemple :

> **Terminé pour sam. 10 oct., 13:45**
> 1 h et 45 min plus tard · Début ven. 9 oct., 18:05 · fin sam. 10 oct., 13:45

**Appliquer** règle la date et l’heure ci-dessus en conséquence ; la recette reste inchangée. La recherche avance par quarts d’heure jusqu’à un jour plus tôt ou plus tard, jamais avant maintenant, et jamais de sorte que la cuisson demande plus de fours que vous n’en avez. S’il n’existe aucun horaire de ce type — par exemple parce que la pâte demande plus de temps que votre journée —, l’app vous le signale.

**Suggestions pour une journée de cuisson.** Si la cuisson chevauche une autre recette planifiée ou si la pause entre deux cuissons est trop courte, l’app cherche de même le moment le plus proche, avant et après, où un four est libre : pas plus de cuissons en même temps que vous n’avez de fours, et la pause réglée entre elles. Les moments où aucune étape ne tombe la nuit passent en premier ; ce n’est que s’il n’y en a pas que l’app propose aussi un moment avec des étapes nocturnes. C’est ainsi que l’on planifie un deuxième et un troisième pain le jour de cuisson sans calculer soi-même.

**Étapes avec plage de durée.** Certaines étapes tolèrent une marge : une pousse au froid de 12 à 18 heures, un pointage de 3 à 4 heures. Si vous saisissez une **Plage de durée** pour une étape (Au moins et Au plus, voir [chapitre 9](#9-modifier-une-recette)) ou si le texte en donne une (« 12–18 heures au réfrigérateur », « laisser pousser 30 à 60 minutes »), les instructions de cuisson peuvent allonger ou raccourcir cette étape dans la plage. Si une étape tombe dans la nuit ou si le four est occupé, elles cherchent d’abord le plus petit changement sur ces étapes – en minutes au total, puis en nombre d’étapes – avec lequel tout tient dans votre journée et dans les fours, et l’affichent avant les propositions de date : « Voici comment cela tient dans les plages de durée des étapes : Pousse au froid : 16h 00m au lieu de 12h 00m », avec début et fin. **Appliquer** donne à ce plan les nouvelles durées ; la date et l’heure restent, et la recette reste inchangée – comme pour « Pousse aujourd’hui », **Utiliser les durées de la recette** annule l’adaptation. Une plage lue dans le texte ne compte que si la durée de l’étape s’y trouve ; la cuisson et le préchauffage n’en ont jamais, leur temps appartient au four. La plage en vigueur figure sur la page de recette en petit sous la durée.

### Définir les rappels

Toucher **Définir les rappels** déclenche plusieurs choses à la fois :

1. Un rappel local est défini pour **chaque étape de préparation**, à l’heure de début calculée.
2. L’étape **« allumer le four »** est insérée automatiquement — le **temps de préchauffage** réglé avant l’**étape de cuisson** (15 minutes par défaut, modifiable dans les Réglages). L’étape de cuisson est celle qui décrit la cuisson, pas forcément la dernière : si « laisser refroidir » suit, le four est quand même préchauffé avant la cuisson.
   - Si la recette indique une **température de four**, elle est ajoutée, par exemple « Allumer le four (250 °C) ». Avec « cuire à 250 °C puis 220 °C », c’est la première. La température peut aussi figurer dans l’étape précédente (« enfourner, four à 250 °C »). Si l’étape a une température en tant que champ sous **Four** (voir [chapitre 9](#9-modifier-une-recette)), elle prime sur le texte ; de même, un champ **Descendant à** crée l’étape pour baisser le four, et **Buée** décide s’il dit « évacuer la buée ». Deux pains qui cuisent en même temps à la même température peuvent partager un four dans le contrôle du plan – une remarque au lieu d’une erreur.
   - Si la recette comporte déjà **sa propre étape de préchauffage**, aucune seconde n’est ajoutée. L’étape de la recette sert alors de rappel de préchauffage et reçoit la température si elle ne l’indique pas encore.
   - Si la cuisson commence dans un **four froid** (« enfourner dans le four froid »), le temps de préchauffage est supprimé.
   - Si une étape mentionne une **pierre de cuisson** ou une plaque en acier (« enfourner sur la pierre chaude », « chauffer la pierre à pizza avec le four »), c’est le **temps de préchauffage avec pierre** (45 minutes par défaut) qui s’applique à la place – la pierre met bien plus longtemps que l’air du four.
   - Si vous avez créé des **profils de four** dans les réglages (voir [chapitre 14](#14-réglages)), ce sont les temps de préchauffage du four choisi qui s’appliquent. S’il chauffe plus ou moins que n’affiche le thermostat, ou s’il cuit en chaleur tournante, l’étape indique le réglage du thermostat : « Allumer le four (250 °C, thermostat sur 240 °C) ».
   - Si l’étape de cuisson indique une **température descendante** (« enfourner à 250 °C, après 10 minutes baisser à 220 °C »), l’app insère en plus **« Baisser le four à 220 °C »** — à la minute indiquée dans la phrase qui donne la température la plus basse ; « immédiatement » signifie au début de la cuisson, et sans indication ce sont dix minutes après le début. Si l’étape mentionne la buée ou la vapeur, le texte devient « …, évacuer la buée » ; pas avec « sans buée ». Si la recette a une **étape à elle pour évacuer la buée** (« Évacuer la buée » 20 minutes après l’enfournement), le four est baissé à l’enfournement et l’étape insérée ne parle pas de buée — c’est la recette qui dit quand la buée s’évacue. Si l’étape de cuisson n’indique pas de minute pour baisser le four, mais une pour évacuer la buée (« évacuer la buée après 15 minutes », « les 15 premières minutes avec buée »), le four est baissé et la buée évacuée à cette minute. Une température de chaleur tournante indiquée à côté (« 230 °C sole/voûte, chaleur tournante 210 °C ») ne compte pas comme une baisse.
   - Si l’étape de cuisson dit quand évacuer la buée mais que la température reste la même (« cuire 22 minutes à 250 °C avec buée, évacuer la buée après 10 minutes »), l’app insère **« Évacuer la buée »** à cette minute. Si l’étape de cuisson est suivie d’une étape à elle comme « Évacuer la buée après 10 minutes », l’app la planifie dix minutes après le début de la cuisson et non après ; la recette reste telle quelle.
3. **« La cuisson est terminée »** est également planifié pour l’heure de fin.
4. Toutes les étapes arrivent dans **Étapes planifiées**.
5. Pour vos recettes, une **entrée d’historique** est créée avec la date de fin et le commentaire provisoire « aucun commentaire saisi », que vous pourrez compléter plus tard.

Une confirmation apparaît ensuite, par exemple :

> **Les rappels ont été définis**
> 12 rappels définis.
> Allumer le four à 16:45 (250 °C).
> Terminé à 18:10.

Les textes « allumer le four », « baisser le four », « évacuer la buée » et « la cuisson est terminée » apparaissent dans la langue active (pour les recettes publiques, dans la langue dans laquelle vous consultez la recette).

> **Une recette, un plan — ou plusieurs.** Si vous touchez « Définir les rappels » alors qu’un plan est déjà en cours pour cette recette, l’app vous demande : **Remplacer le plan existant** écarte les anciennes étapes et leurs rappels et met le nouveau plan à leur place — la voie à suivre pour décaler le pain à un autre jour. **Planifier en plus** conserve le plan existant et place le nouveau à côté, pour samedi et dimanche par exemple. Dans « Étapes planifiées », chaque plan reçoit alors sa propre puce de filtre avec son heure de début, et « Décaler » comme « Supprimer » n’agissent que sur le plan sélectionné.

> **Pour l’Apple Watch : définissez les rappels sur l’iPhone.** Les rappels sont créés sur l’appareil où vous touchez « Définir les rappels » et y restent. Seul un iPhone transmet ses notifications à une Apple Watch jumelée — un iPad n’est pas jumelé à la montre et ne peut pas le faire. Si vous planifiez sur l’iPad, les rappels de cuisson n’apparaissent donc que sur l’iPad, même si vous portez une Apple Watch.
>
> Un plan déjà défini ne peut pas être transféré vers un autre appareil — dans ce cas, définissez simplement les rappels une nouvelle fois sur l’iPhone. La recette elle-même se trouve de toute façon sur les deux appareils grâce à iCloud.

---

## 8. Créer une nouvelle recette

Via **+** en haut à droite de l’onglet **Recettes**. Le formulaire se parcourt de haut en bas.

![Formulaire de création d’une nouvelle recette : import depuis des images, une page web ou un texte, commutateur Publier, image de la recette](images/fr/neues-rezept.png)

*Dans le formulaire de recette, vous pouvez importer une recette depuis des images ou une page web, ou tout saisir manuellement.*

### Importer une recette depuis des images

Tout en haut : **Importer une recette à partir d’images**. Cela permet de lire une recette imprimée ou photographiée.

1. **Sélectionner des images** (jusqu’à 10 pages ; l’ordre de sélection est conservé) ou **Prendre une photo** pour un nouveau cliché.
2. Les pages choisies apparaissent dans la liste « Pages sélectionnées » ; on peut en retirer individuellement avec l’icône de corbeille.
3. **« Analyser … image(s) »** lance la reconnaissance de texte. Elle s’exécute sur l’appareil, affiche « Lecture de l’image x sur y… » et peut être interrompue à tout moment.
4. L’app affiche ensuite un **récapitulatif** : nom reconnu, nombre de composants, d’ingrédients et d’étapes, ainsi que les composants reconnus avec leurs ingrédients et la planification détectée.
5. **Vérifier les données dans le formulaire de recette** reprend le tout dans le formulaire habituel. **Sélectionner d’autres images** recommence.

L’app lit les images avec chacun des types de source qu’elle connaît et retient le résultat qui correspond aux indications de la page. Des photos droites et bien lisibles donnent les meilleurs résultats.

#### Choisir le nom vous-même

Quelle ligne constitue le titre ne se devine pas toujours : un logo, un en-tête d’impression et un intertitre ressemblent tous à un titre. Si le nom reconnu est incorrect, **touchez la ligne « Nom » dans le récapitulatif**. La page apparaît alors telle que vous l’avez photographiée, avec un cadre autour de chaque ligne reconnue :

- **Toucher** choisit une ligne comme nom de la recette.
- **Écarter deux doigts** agrandit la page jusqu’à six fois, si les lignes sont serrées.
- Pour les recettes de plusieurs pages, une barre en haut permet de passer d’une **page** à l’autre.
- Si le nom ne figure pas du tout sur la page, saisissez-le en bas dans le champ **Nom de la recette**.

**Soignez le cadrage.** Coupez tout ce qui ne fait pas partie de la recette : logos, en-têtes et pieds de page, numéros de page, adresses web et fragments de texte d’articles voisins. Cela vous évite la correction d’emblée. Les **recettes manuscrites** ne peuvent pas être lues de façon fiable par la reconnaissance de texte.

Vérifiez ensuite impérativement **les quantités, les unités, les températures et les durées** — rien n’est enregistré avant que vous ne choisissiez « Enregistrer la recette » dans le formulaire.

#### Mode d’analyse : IA cloud protégée ou sur cet appareil uniquement

Au-dessus de la sélection d’images, vous choisissez comment les pages sont analysées :

- **IA cloud protégée** — les images sont envoyées de manière chiffrée via le serveur BackPlaner à Google Vertex AI (Gemini), qui les structure. Cela donne en général les résultats les plus complets, y compris pour des composants comme la pré-pâte et le levain. Avant la première utilisation, l’app explique le transfert de données et vous demande votre consentement ; vous pouvez le retirer sous Réglages › Confidentialité et IA.
- **Sur cet appareil uniquement** — rien ne quitte l’appareil. Selon la disponibilité, l’app utilise Apple Intelligence ou la reconnaissance de texte locale ; la reconnaissance peut être moins précise.

L’app retient ce choix pour les deux voies d’importation.

### Importer une recette depuis une page web

Juste en dessous : **Importer une recette depuis une page web**. BakePlanner lit ainsi une recette directement sur une page de recette en ligne, par exemple un blog de boulangerie.

1. **Coller l’adresse** : copiez l’adresse de la page de recette dans Safari et collez-la avec le bouton Coller à côté du champ, ou saisissez-la. « https:// » peut être omis ; l’app le complète.

   **Plus rapide, directement depuis Safari :** sur la page de recette, touchez **Partager** et choisissez **BakePlanner**. Une petite feuille affiche la page ; **Importer** bascule vers BakePlanner, où l’adresse est déjà renseignée et l’analyse démarre d’elle-même. Cela fonctionne depuis n’importe quel navigateur et depuis toute app qui partage une adresse Internet. Si BakePlanner n’apparaît pas dans la rangée d’apps, touchez **Plus** et activez-y BakePlanner.
2. Choisissez le **mode d’analyse** comme pour l’import d’images. Avec « Sur cet appareil uniquement », le texte de la page n’est pas transmis ; sans Apple Intelligence, l’app ne reprend alors que les données de recette structurées fournies par la page elle-même.
3. **Charger et analyser la page** charge la page sur l’appareil, en extrait les données de recette et le texte visible, et les transmet à l’analyse choisie. La photo de la recette est reprise elle aussi.
4. Le même **récapitulatif** que pour l’import d’images apparaît ensuite ; à la place du type de source reconnu, il indique la source (l’adresse web). **Charger une autre page** recommence.
5. **Vérifier les données dans le formulaire de recette** reprend le tout dans le formulaire. L’adresse de la page est automatiquement placée dans le champ « Lien URL » de la recette.

**Ce qui fonctionne bien :** la plupart des pages de recettes et des blogs de boulangerie fournissent des données de recette structurées ; les ingrédients et les étapes sont alors presque toujours justes. L’IA cloud sépare aussi pré-pâte, levain et pâte principale en composants distincts.

**Numéros d’étape :** les composants qui entrent dans la pâte principale (levain, pré-pâtes, trempages et ébouillantages) sont regroupés par l’import chacun en une étape parallèle 1.1, 1.2, 1.3 … couvrant la préparation et la maturation. Les étapes de la pâte principale suivent en 2, 3, 4 …. Une recette avec quatre pré-pâtes pour la nuit dure ainsi douze heures et non deux jours. Les pré-pâtes sont lancées à cinq minutes d’intervalle dans le plan ; les premières reçoivent une durée allongée d’autant, afin que toutes soient prêtes ensemble pour la pâte principale. Les étapes sans durée reconnue reçoivent une minute.

**Ce qui ne fonctionne pas :** les pages derrière une connexion, un mur payant ou un simple bandeau de cookies ne livrent pas de texte lisible, et certains sites bloquent la récupération par les apps. BakePlanner affiche alors « Importation impossible » avec le motif. Dans ce cas, l’import de texte aide (sélectionner la recette sur la page, copier, coller — voir ci-dessous), ou l’import d’images à partir d’une capture d’écran de la page.

> **Droit d’auteur :** pour votre usage personnel, vous pouvez importer n’importe quelle recette. C’est pourquoi le commutateur « Publier » est d’abord désactivé. Ne publiez les recettes d’autrui qu’avec l’autorisation de leurs auteurs.

### Importer une recette depuis un texte

En troisième : **Importer une recette depuis un texte**. Pour les recettes qui existent sous forme de texte — dans un message, une note ou sur une page web que l’import web ne peut pas lire parce qu’elle ne charge sa recette qu’après coup (il signale alors « aucune recette trouvée » alors que vous la voyez dans le navigateur).

1. **Copier le texte :** sur la page, sélectionnez la recette du titre à la dernière étape et copiez-la. Moins il y a d’éléments parasites (navigation, commentaires, publicité), mieux c’est.
2. **Coller :** touchez **Coller** à côté de « Texte de la recette » ou collez le texte dans le champ. Sous **Adresse Internet (facultative)**, vous pouvez indiquer l’adresse de la page ; elle est placée dans le champ « Lien URL » de la recette.
3. Choisissez le **mode d’analyse** comme pour l’import d’images. Avec « Sur cet appareil uniquement », le texte ne quitte pas l’appareil ; sans Apple Intelligence, l’app lit les ingrédients et les étapes selon des règles fixes.
4. **Analyser le texte** — le même **récapitulatif** que pour les autres voies d’import apparaît ensuite. **Coller un autre texte** recommence.
5. **Vérifier les données dans le formulaire de recette** reprend le tout dans le formulaire. Le texte n’apporte pas d’image de recette ; ajoutez-en une à cet endroit.

**Ce dont les règles fixes ont besoin :** des titres comme « Ingrédients » et « Préparation » (aussi « Zutaten »/« Zubereitung », « Ingredients »/« Method »), en dessous un ingrédient avec sa quantité par ligne (« 140 g de farine de seigle ») et une étape par paragraphe. L’app reconnaît les composants à leurs propres titres comme « Levain » ou « Pour la pâte fermentée : ». Sans titres, elle distingue les lignes d’ingrédients et les phrases à leur forme. Avec l’IA cloud ou Apple Intelligence, cela compte moins. Si le texte n’est qu’une adresse Internet, l’app vous renvoie à l’import depuis une page web.

### Créer une recette en pourcentages boulanger

En quatrième : **Créer une recette en pourcentages boulanger** — pour tous ceux qui pensent une recette comme une formule. Vous saisissez chaque ingrédient en part de la farine, l’app calcule les grammes. Fait partie de BakePlanner Pro.

1. Saisissez le **nom de la recette**.
2. **Quantité :** choisissez ce que vous donnez — **Farine totale** (p. ex. 500 g) ou **Poids de pâte** (p. ex. 850 g pour un pain). L’app affiche l’autre valeur en dessous.
3. **Composants et ingrédients :** une pâte principale avec farine de blé T55 (100 %), eau (68 %), sel (2 %) et levure fraîche (1 %) est préremplie. Modifiez noms et parts, ajoutez des ingrédients avec **Ajouter un ingrédient** ou supprimez-les en balayant. D’autres composants — préferment, levain, échaudage — se créent en bas avec **Ajouter**, et vous y répartissez les ingrédients. Tous les pourcentages se rapportent à la **farine totale de la recette** ; les ingrédients qui comptent comme farine portent l’étiquette **Farine** et doivent faire ensemble 100 pour cent. À côté de chaque ligne figurent les grammes calculés, au dixième près sous 10 g.
4. **Suivant** ouvre le formulaire de recette avec les composants en grammes et une étape « Préparer … » par composant. Vous y ajoutez repos, façonnage et cuisson comme pour toute autre recette, puis enregistrez.

Tant que les farines ne font pas 100 pour cent, qu’aucun ingrédient n’est reconnu comme farine ou qu’un ingrédient n’a pas de part, **Suivant** reste désactivé et une note en donne la raison. Un levain chef se saisit comme tout autre ingrédient, en part ; sa farine et son eau sont comptées plus tard dans le rendement de pâte via la TA du levain chef des réglages (voir [chapitre 15](#15-unités-quantités-et-tailles-de-portion)).

### Emplacement : sur l’appareil ou publiée

La section **Enregistrer** comporte le commutateur **Publier** (voir aussi le tableau du [chapitre 3](#3-notions-de-base)). Une phrase en dessous explique ce que sa position implique. La valeur par défaut vient des Réglages (*Publier les nouvelles recettes*).

- **Commutateur désactivé** — la recette reste sur l’appareil, est sauvegardée via votre iCloud et reste modifiable à tout moment.
- **Commutateur activé** — la recette devient visible par tous. Auparavant apparaît la question **« Publier la recette ? »**, avec la précision qu’en tant qu’auteur vous pourrez ensuite la modifier ou la supprimer dans la base de recettes. La première fois, vous devez en outre accepter les conditions d’utilisation (voir [chapitre 16](#16-confidentialité-modération-et-conditions-dutilisation)).

Lors d’un import depuis des images ou une page web, le commutateur est toujours désactivé au départ. L’icône du bouton « Enregistrer la recette » change avec sa position.

### Image de la recette

**Photothèque** ou **appareil photo** (le bouton d’appareil photo uniquement sur les appareils qui en ont un).

> **Une image est obligatoire.** Sans image de recette, l’enregistrement affiche le message « Image requise ».

### Données de base et tags

- **Nom** — champ obligatoire. Tant qu’il est vide, « Enregistrer la recette » reste désactivé.
- **Description** — champ de texte multiligne.
- **Lien URL** — lien facultatif vers la source ; apparaît ensuite sous « Lien vers la recette ».
- **Tags** — saisir un mot-clé, toucher **+**. Les tags sont ensuite consultables par la recherche.

### Composants et ingrédients

D’abord le composant, puis ses ingrédients :

1. Saisissez le numéro et le nom du composant (`1` / `Levain`, par exemple) et touchez **+**. Le numéro s’incrémente automatiquement.
2. Sous chaque composant apparaît la ligne de saisie des ingrédients, avec ces colonnes :

| Colonne | Signification |
|---------|---------------|
| **N°** | Ordre de tri au sein du composant |
| **Quantité / Poids** | La valeur numérique de la quantité ; un champ vide signifie 0 |
| **Unité** | Un menu ; voir [chapitre 15](#15-unités-quantités-et-tailles-de-portion) |
| **Ingrédient** | Le nom de l’ingrédient |
| **Z / N** | La fraction — numérateur et dénominateur, 1 / 2 pour « ½ » |

3. **+** ajoute l’ingrédient, l’icône de corbeille le retire. Les lignes déjà saisies sont directement modifiables.

Sur un iPhone en portrait, chaque ingrédient tient sur deux lignes : le numéro et le nom sur toute la largeur, pour que les noms longs restent lisibles, puis la quantité, l’unité et la fraction en dessous. Il n’y a alors pas de ligne d’en-tête – chaque champ indique en gris ce qu’il attend.

Seul le **nom** est obligatoire — un ingrédient sans quantité ni unité est permis (« sel selon le goût »). Utilisez soit la quantité/le poids, **soit** les champs de fraction, pas les deux pour la même indication.

### Étapes de préparation

Colonnes **Étape**, **Description**, **Durée**. Saisissez la durée en minutes (« 90 ») ou en heures et minutes : « 1:30 », « 1h 30 », « 1 h 30 min », « 1,5 h », « 14 heures » — un nombre sans unité vaut des minutes, un nombre décimal sans unité des heures. Ce sont toujours des minutes qui sont enregistrées ; en quittant le champ, on y lit « 1 h 30 min ». Après un ajout, le numéro d’étape se poursuit automatiquement : d’un nombre entier au suivant, d’une décimale par pas de 0,1. Vous saisissez ainsi commodément des sous-étapes parallèles en 2.1, 2.2, 2.3.

Souvenez-vous de la règle du [chapitre 3](#3-notions-de-base) : les étapes décimales se déroulent en parallèle, les nombres entiers se succèdent.

**Rabats pendant un repos.** Si une étape décrit plusieurs rabats pendant un repos de la pâte — « laisser reposer 3 heures, rabattre après 30 et 60 minutes », « conserver 8 à 12 heures à 9 °C et rabattre dans les 30 et 60 premières minutes » ou « rabattre toutes les 30 minutes, 4x » —, l’app crée à l’enregistrement une étape par rabat : 3.1 « Étirer et rabattre la pâte (après 30 minutes) », 3.2 « … (après 60 minutes) » et ainsi de suite, chacune avec son propre rappel. L’étape de repos garde sa durée complète ; les étapes de rabat portent ce qui reste du repos à partir de leur moment. Il en va de même à l’import depuis des photos et des pages web et lors de la modification d’une étape (voir [chapitre 9](#9-modifier-une-recette)). Si la consigne de rabat figure dans une étape à part après le repos, elle est rattachée au dernier repos cité et développée là.

### Enregistrer

- **Enregistrer la recette** — enregistre localement ou téléverse dans la base. Lors d’un téléversement, « La recette est en cours de téléversement... » apparaît ; ensuite soit « La recette a été enregistrée », soit un message d’erreur précis.
- **Supprimer le contenu** — vide entièrement le formulaire (sans demander confirmation).

---

## 9. Modifier une recette

Accessible via **Modifier** en haut à droite de la page d’une de vos recettes. Le formulaire s’ouvre en feuille sur la recette ; le **X** en haut à gauche le range.

### Enregistrement automatique

Les modifications du **nom, de la description, du lien URL, des tags et de la note** sont enregistrées automatiquement — peu après la saisie et au plus tard en quittant l’écran. Aucun message de confirmation n’apparaît pour cela.

Une nouvelle **image de recette** est enregistrée dès que vous la choisissez.

La corbeille en haut (**Supprimer le contenu de la recette**) vide le nom, la description, le lien, les tags et l’image. Comme c’est enregistré aussitôt et ne peut pas être annulé, l’app demande d’abord : **Effacer le contenu de la recette ?** – seul **Supprimer le contenu** vide la recette.

### Note

Touchez les étoiles en haut à droite : de 1 à 5 étoiles. Toucher de nouveau la première étoile remet la note à 0. La note est ce sur quoi s’appuie le filtre de note dans les listes.

### Rafraîchir régulièrement

Pour les recettes que vous cuisez ou lancez à intervalles fixes — le levain chef avant tout —, il y a le commutateur **Rafraîchir régulièrement** (**Planifier régulièrement** pour les pains) avec un intervalle en jours (1 à 60). Activé, l’app **planifie automatiquement la prochaine date après la dernière cuisson** : dès que la dernière cuisson est terminée, le prochain rafraîchi apparaît avec ses rappels dans « Étapes planifiées ». Le rythme est calé sur le **début de la première étape** : nourrissez votre levain chef aujourd’hui à 8 h et, avec « tous les 1 jour », vous le nourrissez de nouveau demain à 8 h — quelle que soit la durée de la recette, et même au changement d’heure. L’intervalle compte toujours à partir de la dernière cuisson réelle ; un nourrissage plus tôt ou plus tard décale d’autant la prochaine date.

Pour qu’une date dans deux semaines n’encombre pas les listes, « Étapes planifiées », la timeline, la carte « À suivre », le widget, l’activité en direct et le mode cuisson retiennent les étapes planifiées automatiquement **jusqu’à deux jours avant l’échéance**. Les rappels, eux, arrivent quand même à l’heure. Les étapes planifiées à la main ne sont pas concernées.

La date du prochain rafraîchi s’affiche en haut de la page de la recette et du formulaire de modification sur la ligne **« Prochain nourrissage : Demain 08:00 »** (« Prochaine cuisson : … » pour les pains) — il s’agit du début de la première étape. Tant qu’un plan est encore en cours, la ligne indique déjà la date d’après ; avant le premier nourrissage, on y lit « après le premier nourrissage » (pour les pains, avant la première cuisson, « après la première cuisson »). Pour un levain chef, le rythme compte à partir du début du dernier nourrissage.

**Ce qui fait d’une recette un levain chef** se décide d’après ses ingrédients, pas d’après le commutateur : ils donnent un ratio de nourrissage de levain chef (ou levain, starter — les noms se valent), de farine et d’eau, et rien n’est cuit. Une recette composée uniquement de ces trois-là est toujours un levain chef, même si une étape mentionne le four (« laisser mûrir dans le four éteint, lumière allumée », « garder au frais jusqu’à la prochaine cuisson »). Seules une température de four ou une étape de préchauffage — ou d’autres ingrédients comme le sel — en font un pain. Un tag comme « Levain chef », « Starter » ou « Rafraîchi » tranche à la main en cas de doute ; un tag « Levain » ne suffit pas, les pains le portent aussi.

À la place de « Consigner une cuisson », les recettes de levain chef ont le bouton **Journal du levain** — un levain chef se nourrit, il ne se cuit pas. En haut figure le ratio de nourrissage « levain chef : farine : eau », calculé à partir des ingrédients de la recette et donc non modifiable à la main. En dessous, vous notez pour chaque nourrissage le **temps de maturation jusqu’au pic** en minutes, la **température ambiante** en °C, au besoin le **test de flottaison** et une note sur l’odeur et la consistance. Les nourrissages précédents sont listés dessous, les plus récents en premier — vous voyez ainsi si votre levain chef accélère ou ralentit.

**Estimation de la maturation.** Dès que des nourrissages portent à la fois le temps jusqu’au pic et la température ambiante, la section au-dessus indique quand le levain chef est mûr à la température ambiante du jour : « À 22 °C, mûr après environ 6h 30m, d’après 4 rafraîchis ». Vous réglez la température avec le pas-à-pas ; elle est préréglée sur la dernière notée. Le calcul suit la règle des boulangers selon laquelle la fermentation va environ deux fois et demie plus vite par 10 °C de chaleur : chaque nourrissage passé est ramené à une température de référence, la valeur médiane retenue, puis reconvertie à la température du jour. À partir de trois nourrissages espacés d’au moins 4 °C, l’app apprend le facteur propre à votre levain chef ; les huit derniers nourrissages comptent, et une journée aberrante ne fausse rien.

**Diagramme du levain.** La section **Diagramme → Courbe de maturation et évolution** dessine ce que sait le journal : la **courbe de maturation** selon la température ambiante (une ligne d’après le modèle, des points pour les nourrissages mesurés, une ligne pointillée à la température du jour avec le temps de maturation estimé ; le stepper la déplace), le **nourrissage en cours** – le plus récent sans résultat, pas plus vieux que deux jours – avec barre de progression, « mûr vers 15:40 » et **Me rappeler à maturité**, qui règle une notification au pic prévu, l’**évolution** des nourrissages dans le temps (ligne : temps de maturation ramené à 22 °C, s’il monte le levain ralentit ; points : tels que mesurés, une croix marque un test de flottaison raté) et le **rythme** (nourrissages en 30 jours, écart moyen, dernier et prochain nourrissage). Le symbole de partage transmet le journal en **CSV** pour un tableur. Fait partie de BakePlanner Pro.

Si vous planifiez un levain chef via **Planifier** (ou si son rythme revient), BakePlanner crée une entrée dans le journal du levain chef au début du nourrissage — « planifiée » tant qu’elle est à venir — et aucune dans l’historique de cuisson. La dernière étape vous le rappelle : « Nourrissage terminé – noter le résultat dans le journal du levain ». Touchez l’entrée et renseignez le temps jusqu’au pic, le test de flottaison et la note sous **Noter le résultat**. Le rythme compte à partir du début du dernier nourrissage.

### Modifier les composants

- **Ajouter** : saisir un numéro et un nom, **+**.
- **Modifier** : toucher la ligne du composant. « Modifier le composant » s’ouvre avec le numéro, le nom et la liste complète des ingrédients. Vous pouvez y ajouter des ingrédients (**+**), les supprimer (corbeille) et en modifier un en le touchant, dans la boîte de dialogue « Modifier l’ingrédient ». **Terminé** applique, **Annuler** abandonne.
- **Supprimer** : la corbeille à côté du composant. Le poids total de la recette est ensuite recalculé.

### Modifier les étapes de préparation

- **Ajouter** : saisir l’étape, la description, la durée, **+**. La durée comme à la création, en minutes ou en heures (« 1:30 », « 1,5 h »). Les heures de début sont recalculées automatiquement.
- **Modifier** : toucher la ligne de l’étape → « Modifier l’étape de préparation ». Sous **Plage de durée**, **Au moins** et **Au plus** indiquent combien de temps l’étape peut durer au minimum et au maximum (« 12 h » et « 18 h ») ; laissés vides, la durée est fixe, et une plage demande les deux valeurs dans le bon ordre. Les sections dépendent de l’étape : **Plage de durée** apparaît pour les étapes que le planificateur peut étirer, **Four** pour celles qui cuisent, préchauffent ou indiquent une température de four – l’affichage change pendant la saisie. Sous **Four**, vous saisissez **Température** et **Descendant à** en °C et choisissez « Avec buée » ou « Sans buée » pour **Buée** ; laissés vides, l’app lit le four dans le texte comme avant. Pour une étape de four sans réglages enregistrés, les champs sont préremplis d’après le texte à l’ouverture (« cuire à 250 °C puis 220 °C avec buée » donne 250, 220 et « Avec buée ») ; **Terminé** les conserve, ce qui permet de mettre à jour les anciennes recettes étape par étape. Les réglages figurent sur la page de recette en petit sous l’étape. Ce que les instructions de cuisson en font est décrit au [chapitre 7](#7-instructions-de-cuisson-et-rappels). Après **Terminé**, l’app recalcule toutes les heures de début et la durée de travail. Si l’étape décrit des rabats pendant un repos (« rabattre après 30 et 60 minutes »), les étapes de rabat du [chapitre 8](#8-créer-une-nouvelle-recette) sont créées à ce moment — pour une recette ancienne aussi, dès que vous ouvrez l’étape et la confirmez par **Terminé**.
- **Supprimer** : la corbeille à côté de la ligne.

### Enregistrer manuellement

La section **Enregistrer** comporte deux boutons. Vous les retrouvez également en haut à droite de la barre de navigation, dans le menu derrière l’icône d’enregistrement.

- **Local** — enregistre tout, image comprise, recalcule le poids total et confirme par « La recette a été enregistrée ».
- **Public** — téléverse une copie de la recette pour la rendre visible par tous. La question « Publier la recette ? » apparaît ici aussi.
- **Supprimer** (en haut à gauche) — vide le contenu de la recette.

Après un téléversement réussi, **« Public » est désactivé**, car la recette possède désormais une copie dans la base — une recette n’est publiée qu’une seule fois ; les modifications se font ensuite dans la base de recettes (voir [chapitre 5](#5-base-de-recettes)).

Si cette copie est supprimée plus tard (par vous ou par la modération), l’app le détecte à la prochaine ouverture et réactive le bouton.

---

### Variantes de recette

Qui modifie une recette veut savoir plus tard ce qui était différent et ce que cela a donné. C’est à cela que servent les variantes : des recettes à vous qui restent liées à la recette dont elles viennent.

- **D’où viennent les variantes :** **Remplacer la farine** et **Adapter la TA du levain chef** (voir [chapitre 15](#15-unités-quantités-et-tailles-de-portion)) créent leur copie comme variante et notent ce qu’elles ont changé (« Dinkelmehl 630 au lieu de Weizenmehl 1050 », « TA 170 au lieu de TA 172 »). Pour tout le reste, la page de recette propose en haut à droite **⋯ → Créer une variante** : vous écrivez en une phrase ce que vous voulez changer (facultatif), **Créer** copie la recette sous « Landbrot V1 », « Landbrot V2 » … (le prochain numéro libre de la famille de recettes ; un numéro supprimé n’est pas réattribué) et l’ouvre ; la modification elle-même se fait ensuite avec **Modifier**. Les copies des versions précédentes sont reliées par l’app, au premier démarrage, à la recette dont elles portent le nom.
- **Changer d’agent levant** (en haut à droite sous **⋯**) remplace le levain par de la levure ou l’inverse – directement dans la recette (**Appliquer à la recette**, après confirmation ; le nom reste) ou en nouvelle variante (**Créer une variante**). La feuille montre ce que contient la recette (« Levain : 420 g (82 % de la farine) », « Pointage et apprêt : 2 h ») et propose une quantité et une durée pour le nouvel agent levant, d’abord avec la durée de la recette. La quantité et la durée vont ensemble : réglez la quantité avec − et + et l’app calcule la durée, et inversement – deux fois plus, une pousse environ 40 % plus courte ; valeurs indicatives pour environ 22 °C. La levure existe fraîche ou sèche (un tiers de la quantité). En passant à la levure, la farine et l’eau du levain vont dans la pâte principale ; un composant levain disparaît, et avec lui l’étape où il mûrit. En passant au levain, du levain chef à la TA des réglages s’ajoute, et sa farine et son eau sont retirées de la pâte. La pâte garde ainsi sa farine et son eau, et les étapes de pointage et d’apprêt reçoivent la nouvelle durée. **À surveiller** indique ce que l’app ne fait pas pour vous : au-delà de 20 % de seigle, il faut de l’acidité sans levain, le levain chef doit être nourri à temps, et les textes des étapes mentionnent encore l’ancien agent levant. La variante porte la note « Levure au lieu de Levain » ou « Levain au lieu de Levure ».
- **Sur la variante**, sous la description, figure **« Variante de … »** avec votre note ; la toucher ouvre la recette d’origine. **Comparer** montre les différences que l’app trouve : ingrédients remplacés, ajoutés, supprimés ou pesés autrement par composant, TA, hydratation et poids de pâte avant → après, étapes avec une autre durée ou un autre texte. **Toutes les variantes** ouvre le tableau de toute la famille (voir plus bas).
- **En faire la version principale** (sur la variante) : la variante prend la place de sa recette d’origine, celle-ci devient sa variante avec la note « Ancienne version principale », et les autres variantes se rattachent ensuite à la nouvelle version principale. Si les deux noms appartiennent à la même famille (« Landbrot » et « Landbrot V2 »), ils échangent leurs noms pour que la version principale s’appelle de nouveau « Landbrot » ; les fournées et les plans restent avec leur recette.
- **Variantes comparées :** **Comparer** sur la carte **Variantes** (ou **Toutes les variantes** sur une variante) place toute la famille côte à côte — une colonne par recette, des lignes pour le poids de pâte, le TA, l’hydratation, la part de préferment, de sel et de levure, la durée totale, le temps de travail et les temps de fermentation, le nombre de fournées, la note des fournées, la dernière fournée et chaque ingrédient par composant (quantités de la recette, sans facteur de portion). D’abord seules les lignes où les recettes diffèrent sont affichées ; **Différences seulement** dans la barre de titre affiche toutes les lignes. Les valeurs qui diffèrent de la première colonne sont mises en évidence ; les noms des lignes restent en place quand vous faites défiler latéralement.
- **Sur la recette d’origine** apparaît en bas la carte **Variantes** : pour chaque variante son nom, la note (ou la différence trouvée) et le résultat tiré de son historique de cuisson — combien de fois cuite, la dernière fois quand, avec quelle note et quels mots-clés. Vous voyez ainsi d’un coup d’œil quelle modification était la meilleure.
- **Dans la liste des recettes**, les variantes apparaissent en retrait avec une flèche juste sous leur recette d’origine, les variantes d’une variante encore un cran plus loin. Si la recette d’origine n’est pas dans la liste (filtrée ou supprimée), la variante apparaît seule avec « Variante de … » sous son nom. Avec « Prêt pour » et « Écouler la réserve », leur ordre s’applique, sans retrait. Dans le menu de filtre (symbole étoile), **Afficher les variantes** peut être désactivé ; la liste ne montre alors que les recettes elles-mêmes, leurs variantes sont accessibles depuis la page de recette.
- Si vous supprimez la recette d’origine, les variantes restent comme recettes à part entière. Une variante se supprime comme toute recette.
- Le fichier de sauvegarde (version de format 3) emporte le lien et la note ; une recette partagée seule reste indépendante.

## 10. Étapes planifiées (liste et timeline)

**Onglet Timeline.** On trouve ici toutes les étapes de cuisson de toutes les recettes pour lesquelles vous avez défini des rappels — dans l’ordre chronologique, toutes recettes confondues. En haut, vous passez d’une vue à l’autre avec **Timeline / Liste** ; la timeline s’ouvre en premier. Les rafraîchis planifiés automatiquement (voir [chapitre 9](#9-modifier-une-recette)) n’apparaissent que deux jours avant leur date.

![Étapes planifiées en liste : chaque carte montre l’image de la recette, l’heure de début, la durée et le texte de l’étape ; la carte « Weizensauerteig » porte un symbole i pour les ingrédients à côté de l’icône d’horloge](images/fr/geplante-schritte-liste.png)

*Dans son état vide, la vue en liste indique aussi où se créent les nouvelles planifications.*

### La vue « Étapes planifiées » (liste)

Chaque étape est une carte avec l’image de la recette, son nom, l’heure de début, la date, la durée et l’instruction. La toucher ouvre la vue détaillée avec la recette, le début, le numéro d’étape, la durée et la description complète.

**Consulter les ingrédients d’un composant** — via le **symbole i** sur la carte. Il n’apparaît que sur les étapes qui mélangent un composant de la recette, par exemple « Préparer le pré-ferment A » ou « Préparer la pâte finale ». Le toucher ouvre les ingrédients de ce composant précis avec leurs quantités, pour peser directement depuis le plan sans ouvrir la recette. Les quantités sont celles de la taille de portion ou du poids de pâte avec lesquels vous avez défini le plan — à ×2, le double, exactement comme dans les rappels.

L’app reconnaît une telle étape de mélange au fait que le nom d’un composant de la recette figure dans le texte de l’étape. Les étapes issues de l’import d’image savent de toute façon à quel composant elles appartiennent. Une étape comme « Rabattre la pâte », sans nom de composant, n’a pas de symbole i.

**Décaler une étape dans le temps** — via l’icône d’horloge sur la carte. La fiche affiche en haut la recette, l’étape et son heure actuelle (« Actuellement ») et, dès que vous avez saisi des minutes, la nouvelle (« Nouveau ») :

1. Saisissez des minutes (1440 au maximum, soit 24 heures).
2. Choisissez le sens : **Plus tôt** ou **Plus tard**.
3. Choisissez les **étapes concernées** : **Uniquement cette étape** ou **Toutes les suivantes** (toutes les étapes ultérieures du même plan se décalent d’autant, y compris « La cuisson est terminée » et les étapes qui commencent à la même minute mais viennent après dans l’ordre). Une note sous le choix explique son effet.
   Si des étapes antérieures du même plan sont déjà passées sans être terminées, l’app demande avant de décaler : **Marquer comme terminées et décaler** les retire du plan puis décale ; **Annuler** laisse tout en l’état.
4. **Appliquer**.

Les rappels correspondants se décalent automatiquement. Si le nouveau moment est dans le passé, l’app refuse avec « Décalage impossible ».

**Cocher une étape comme terminée** — via le **symbole de coche** sur la carte, ou en balayant la ligne vers la **droite** et en touchant « Terminé ». L’étape quitte le plan, son rappel est supprimé avec elle, et la barre « À suivre » de l’onglet Recettes ainsi que le widget passent à l’étape suivante. C’est la même action que « Terminé » dans la notification, mais directement dans la liste.

**Supprimer :**

- **Une seule étape** : balayez la ligne vers la gauche. Le rappel associé est supprimé avec elle.
- **Toutes les étapes** : le bouton corbeille en bas à droite, puis « Tout supprimer ». Cela retire toutes les étapes planifiées **et** tous les rappels en attente — y compris ceux de recettes que vous ne voulez plus cuire.

**Ajouter au calendrier.** « Ajouter au calendrier » dans le bouton de partage de la barre du bas inscrit les étapes planifiées dans votre calendrier par défaut, un événement « Recette : étape » par étape pour sa durée, au moins un quart d’heure – ainsi la maisonnée voit quand le four est occupé. Avec un filtre de recette actif, vous pouvez n’ajouter que cette recette, sinon tous les plans. iOS demande l’autorisation la première fois ; BakePlanner n’a besoin que d’un accès en écriture et ne voit pas vos événements. C’est pourquoi ajouter à nouveau crée de nouveaux événements au lieu de modifier les anciens ; après avoir décalé des étapes, ajoutez-les à nouveau si vous le souhaitez et supprimez les anciens événements dans le calendrier.

**Feuille de la journée de cuisson.** Le bouton de partage dans la barre du bas (il contient aussi « Ajouter au calendrier ») propose **Partager la feuille de la journée** : un PDF avec toutes les étapes planifiées, jour par jour – heure, recette, étape, durée et, sous une étape de mélange, les ingrédients à la quantité planifiée. À afficher dans la cuisine quand plusieurs pains se font le même jour. Avec un filtre de recette actif, la feuille ne contient que cette recette. Comme le PDF de recette, elle fait partie de BakePlanner Pro.

### La vue « Timeline »

Les mêmes étapes sous forme de **planning de projet** : chaque plan a sa propre voie avec l’image et le nom de la recette, chaque étape une barre aussi longue que dure l’étape. La couleur dit ce qu’il y a à faire — pétrissage en vert, repos et apprêt en gris, façonnage en violet, four en bleu, cuisson en jaune ; une légende figure en haut. La barre porte l’heure et l’instruction. Les sous-étapes qui tombent dans une autre étape — les rabats pendant le pointage, « Allumer le four » pendant l’apprêt, la baisse du four à l’enfournement — apparaissent comme un repère avec leur heure sur la barre de leur étape. Un drapeau à damier marque « La cuisson est terminée », une ligne rouge l’instant présent.

L’axe du temps montre les heures pleines, avec le jour de la semaine et la date au changement de jour. Les étapes courtes reçoivent assez de place pour que leur heure reste lisible ; une longue plage sans aucune étape — la nuit où le levain mûrit — se replie en une bande hachurée qui indique ce qu’elle saute (« 22:45 – 08:35 · 10h »). **S / M / L** en haut à droite règle l’échelle.

En portrait, le temps s’écoule de haut en bas : l’axe est à gauche, les plans sont des colonnes et vous faites défiler comme dans la liste. En paysage, le temps s’écoule de gauche à droite avec une ligne par plan, sur iPad comme sur iPhone. Les étapes qui se déroulent en même temps — l’échaudage pendant que le levain mûrit — se partagent la voie côte à côte. Toucher une barre ou un repère ouvre le détail de l’étape — si l’étape mélange un composant, ses ingrédients à la quantité planifiée y figurent aussi. Un appui long affiche le texte complet de l’étape avec ses ingrédients et propose **Marquer comme terminé**, **Décaler** et **Afficher les ingrédients**, comme la carte de la liste. Un appui long sur l’en-tête d’une voie (image et nom) propose pour ce seul plan **Partager la feuille de la journée**, **Ajouter au calendrier** et **Supprimer** — ce pour quoi la liste a le filtre par recette. Avec une souris ou un trackpad, il suffit de survoler une barre pour lire tout le texte.

![Étapes planifiées en planning de projet : axe du temps à gauche, un plan par colonne, barres à la longueur des étapes](images/fr/geplante-schritte-timeline.png)

*Le sélecteur du haut permet de passer de la timeline à la liste.*

Si aucune étape n’est planifiée, les deux vues indiquent : « Aucune étape planifiée — Définissez un rappel dans les instructions de cuisson d’une recette. »

### Mode cuisson

Pour le travail en cuisine, il y a le bouton **Démarrer le mode cuisson** : dans la liste comme dans la timeline, la même barre flotte au bord inférieur, à côté de la corbeille « Supprimer les étapes planifiées » et de l’icône de partage avec **Partager la feuille de la journée** et **Ajouter au calendrier**. Il ouvre l’étape en cours en plein écran et en grands caractères : en haut le nom de la recette et « Étape 3 sur 12 », en dessous l’heure avec un compte à rebours (« dans 42 min ») ou « depuis 5 min » dès que l’étape est due, puis le texte de l’étape. Si l’étape mélange un composant, ses ingrédients et quantités suivent juste en dessous — les mêmes que derrière le symbole i. Si la recette n’a qu’un composant, chaque étape affiche les ingrédients qu’elle nomme — pour des gougères, « incorporer les œufs, le fromage et la crème » affiche exactement ces trois ; ce qu’aucune étape ne nomme reste avec la première. Les quantités dans d’autres unités que g, kg et ml portent leur poids approximatif en grammes, par exemple « 2 c. à c. (≈ 10 g) sel » — aussi sur la page de la recette, dans les ingrédients totaux, la liste de courses, les rappels et le PDF.

En bas se trouvent de grands boutons que l’on atteint même avec de la farine sur les mains :

- **Retour** et **Suivant** parcourent toutes les étapes du plan.
- **Lire à voix haute** énonce l’étape et, le cas échéant, les ingrédients par le haut-parleur, dans la langue de l’app choisie. Une seconde pression (**Stop**) interrompt. La lecture fonctionne aussi appareil en mode silencieux.
- **Terminé** retire l’étape et son rappel du plan et passe à la suivante.
- **Mains libres** (symbole micro en haut à gauche) fait écouter le mode cuisson : dites **« suivant »**, **« retour »**, **« terminé »**, **« lire »**, **« ingrédients »**, **« combien de temps »** ou **« stop »** – en allemand, anglais ou français selon la langue de l’app. L’app répond à voix haute, lit d’elle-même chaque nouvelle étape et confirme « terminé » avec l’étape suivante. iOS demande le micro la première fois ; la reconnaissance vocale s’effectue sur l’appareil (iOS 26, le modèle de langue est téléchargé une fois). Pendant que l’app parle, elle n’écoute pas. Un appel ou le passage à une autre app met fin à l’écoute. Fait partie de BakePlanner Pro.

Le mode cuisson s’ouvre sur l’étape du moment et respecte le filtre de recette de la liste. Tant qu’il est ouvert, l’écran reste allumé. **Fermer** en haut à droite ramène à la liste.

Tant que le mode cuisson est ouvert, un court **signal sonore** retentit au début de chaque étape, même lorsque l’iPhone est en mode silencieux ; en mode mains libres, l’app lit ensuite l’étape à voix haute. La notification de l’étape arrive alors sans son propre son. Les étapes déjà dues à l’ouverture du mode cuisson et les étapes avec [alarme](#alarmes) n’ont pas de signal. Vous le désactivez dans *Réglages → Planification → Signal sonore en mode cuisson*.

### Mode cuisson sur l’Apple Watch

Sur une Apple Watch jumelée, BakePlanner existe comme app à part entière : le mode cuisson au poignet. Elle affiche les étapes planifiées telles que l’iPhone les a transmises en dernier – une étape par page, à faire défiler avec la couronne : nom de la recette, « Étape 3 sur 12 », le texte de l’étape, l’heure avec « dans 42 min » ou « depuis 5 min » et, si l’étape mélange un composant, ses ingrédients avec les quantités (pour vos propres recettes). L’app s’ouvre sur l’étape du moment.

**Terminé** retire aussitôt l’étape du plan sur la montre et la signale à l’iPhone, qui la supprime du plan avec son rappel – si l’iPhone n’est pas à portée, il rattrape dès que la connexion revient. Décaler et lire à voix haute restent réservés à l’iPhone. Le plan vient de l’iPhone ; les étapes planifiées sur l’iPad n’atteignent pas la montre (voir chapitre 11).

### Le widget « Prochaine étape de cuisson »

Vous voyez la prochaine étape sans ouvrir l’app : BakePlanner fournit un widget pour l’écran d’accueil et l’écran verrouillé. Il affiche la même information que la barre « À suivre » de l’onglet Recettes — l’étape à venir avec son heure et un compte à rebours en cours (« dans 1:42:10 »), ou, une fois l’heure arrivée, **« À faire maintenant »** avec le temps écoulé. Le toucher ouvre directement « Étapes planifiées ».

- **Petit** : texte de l’étape, jour et heure, compte à rebours.
- **Moyen** : en plus, le nom de la recette et deux boutons : **Terminé** coche l’étape sans ouvrir l’app – le widget passe aussitôt à l’étape suivante, et l’app retire l’étape du plan et supprime son rappel à la prochaine ouverture. **Décaler** ouvre l’app avec la feuille « Décaler l’étape » pour cette étape, car les rappels doivent suivre.
- **Écran verrouillé** : en widget rectangulaire avec le texte de l’étape et le compte à rebours, ou en affichage sur une ligne à côté de l’horloge.

Pour l’ajouter : maintenez l’écran d’accueil → **Modifier** → **Ajouter un widget** → choisissez **BakePlanner** → choisissez la taille → **Ajouter le widget**. Le widget se met à jour de lui-même dès qu’une étape commence ou devient due, et à chaque modification du plan dans l’app. Sans étape planifiée, il indique « Aucune étape planifiée ».

Le widget utilise la **langue du système** de l’appareil, et non la langue de l’app choisie dans les réglages.

---

### Commandes dans le centre de contrôle et sur le bouton Action

BakePlanner apporte deux **commandes** que vous pouvez placer dans le centre de contrôle, sur l’écran verrouillé ou sur le bouton Action (modifier le centre de contrôle → ajouter une commande → BakePlanner) : **Étape terminée** coche l’étape due à l’instant, exactement comme le bouton du widget, et **Étapes planifiées** ouvre l’app sur les étapes planifiées. Sans étape due ou à portée, « Étape terminée » ne fait rien.

### Planifier une journée de cuisson

**Plus → Planifier une journée de cuisson** dans la liste des recettes planifie plusieurs pains d’un coup. Vous choisissez les recettes, l’heure à laquelle le dernier doit être prêt et le nombre de fours (prérempli depuis les réglages). **Calculer la journée de cuisson** place les débuts : le pain à la cuisson la plus longue est prêt à l’heure voulue, chaque autre prend le dernier quart d’heure avant lui où sa cuisson tient encore dans un four – pas plus de pains en même temps que de fours, la **pause entre cuissons** des réglages respectée entre deux cuissons dans le même four. Deux pains ne partagent un four que si celui-ci reste à la même température pendant tout leur temps commun – un pain qui redescend de 250 à 220 °C ne le partage pas avec un pain qui veut encore 250 °C. Et deux pâtes ne sont jamais pétries, pliées ou façonnées en même temps : si le travail manuel coïncidait, le second pain avance par quarts d’heure. Les cuissons et étapes déjà planifiées pour d’autres recettes comptent aussi. Avec des profils de four, chaque ligne indique dans quel four va le pain – l’app les répartit dans l’ordre des cuissons, un appui sur le four le change ; **Tout planifier** planifie chaque pain avec son four.

Pour chaque pain figurent le début, l’heure où il est prêt et le temps de four. Une lune signale des étapes la nuit, deux mains que le travail manuel n’a pas pu être séparé, un triangle rouge qu’aucun four ne se libère dans la journée, une horloge rouge que le pain aurait déjà dû commencer – choisissez alors une heure plus tard. **Tout planifier** crée pour chaque pain les étapes, les rappels et l’entrée de l’historique, comme « Planifier maintenant » sur la page de recette ; un pain qui a déjà un plan reçoit le nouveau à sa place. Les recettes de levain chef ne sont pas proposées : on les nourrit, on ne les cuit pas. Fait partie de BakePlanner Pro.


---

## 11. Rappels sur l’écran verrouillé

> **Android :** les rappels arrivent comme notifications Android avec les mêmes actions. Heure de remise, alarmes et écran verrouillé diffèrent, voir [chapitre 19](#19-bakeplanner-sur-android).

Chaque rappel apparaît comme une notification intitulée **« Rappel de cuisson »**, avec le sous-titre « Maintenez pour Terminé ou Décaler » et le texte de l’étape comme contenu.

**Les ingrédients dans le rappel.** Si l’étape mélange un composant, les ingrédients de ce composant avec leurs quantités suivent sous le texte de l’étape — les mêmes que derrière le symbole i dans « Étapes planifiées » :

> **Rappel de cuisson**
> Préparer le pré-ferment A
>
> Ingrédients pour « Pré-ferment A » :
> • 200 g de farine de blé T55
> • 200 g d’eau
> • 2 g de levure

La bannière ne montre que les premières lignes. Maintenez la notification ou dépliez-la dans le centre de notifications pour voir toute la liste. Les quantités correspondent au nombre de portions choisi dans les instructions de cuisson au moment où les rappels ont été définis.

**Maintenez la notification appuyée** pour obtenir deux actions :

- **Marquer comme terminé** — l’étape est retirée de « Étapes planifiées ».
- **Décaler de…** — saisissez les minutes directement dans la notification. Une question suit alors : **« Toutes les étapes suivantes de cette recette doivent-elles également être décalées ? »**, avec les options **Uniquement cette étape** et **Toutes les suivantes**.

Le décalage est toujours compté à partir de **maintenant** : « 30 minutes » signifie « dans 30 minutes ». Avec « Toutes les suivantes », toutes les étapes ultérieures de la même recette se décalent du même écart — une fermentation reste ainsi cohérente, même si vous êtes en retard.

Les notifications s’affichent aussi lorsque l’app est au premier plan.

### Alarmes

Une notification reste silencieuse lorsque l’iPhone est en mode silencieux ou dans un mode de concentration – à trois heures du matin, le pain reste alors au four. Sous *Réglages → Planification → Alarmes*, vous faites sonner certaines étapes aussi comme **alarmes**, qui passent outre le mode silencieux et la concentration : **Étapes du four** sont « allumer le four », l’étape qui enfourne la pâte et la fin de la cuisson (un nourrissage de levain chef ne sonne pas) ; **Toutes les étapes** vous réveille à chaque étape de chaque plan. À l’activation, iOS demande une fois l’autorisation ; si vous refusez, le réglage revient sur Désactivé et indique où le changer.

L’alarme affiche la recette et l’étape, **Arrêter** et **Terminé**. Terminé arrête l’alarme et retire l’étape du plan, rappel compris, comme sur le widget. Les alarmes suivent le plan : décalez une étape et son alarme suit ; supprimez le plan ou cochez une étape et l’alarme disparaît. Une alarme dont l’heure est passée n’est pas reprogrammée. Les alarmes n’existent que sur l’appareil qui a établi le plan, comme les rappels.

### Activité en direct

Pendant qu’un plan est en cours, BakePlanner affiche aussi l’étape à venir comme **activité en direct** : en vignette sur l’écran verrouillé, et en haut de l’écran sur les iPhone à Dynamic Island. On y voit le texte de l’étape, le nom de la recette, l’heure, l’étape suivante (« Ensuite 00:36 · Weizensauerteig … ») et un compte à rebours en cours. Quand l’heure est arrivée, la vignette passe à **« À faire maintenant »** et compte le temps écoulé. Un toucher ouvre « Étapes planifiées » ; sur la Dynamic Island, un appui long déplie la vue.

L’activité en direct apparaît dès qu’une étape est à moins de huit heures — iOS met fin aux activités en direct au plus tard après huit heures, d’où cette limite. Elle est mise à jour quand vous ouvrez l’app, marquez une étape comme terminée ou la décalez, et se termine quand plus aucune étape n’est à portée. La première fois, iOS demande si BakePlanner peut afficher des activités en direct. Sous *Réglages → Planification → Activité en direct sur l’écran verrouillé*, elle peut être désactivée complètement.

**Apple Watch.** Les rappels de cuisson apparaissent sur la montre si vous les avez définis sur l’**iPhone** — les notifications de l’iPhone sont transmises à la montre jumelée. Les rappels définis sur l’iPad restent sur l’iPad. Plus de détails au [chapitre 7](#7-instructions-de-cuisson-et-rappels).

### Siri

Les mains dans la pâte, vous n’avez pas à toucher l’appareil : BakePlanner comprend quelques phrases via **Siri**, sans rien configurer. Chaque phrase nomme l’app, c’est ainsi que Siri sait qu’il s’agit de BakePlanner. Vous pouvez prononcer le nom à la française ou à l’anglaise (« Béïk Planeur »). Les phrases existent en allemand, en anglais et en français ; Siri comprend celles de sa propre langue.

| Ce que vous dites | Ce qui se passe |
|---|---|
| « Prochaine étape dans BakePlanner » · « Qu’est-ce qui vient ensuite dans BakePlanner » | Siri nomme l’étape à venir avec la recette et l’heure, ou « à faire maintenant » si c’est le moment. |
| « Étape terminée dans BakePlanner » | Marque l’étape due comme terminée et nomme la suivante. Si l’étape n’est pas encore due, Siri demande confirmation. |
| « Retarder la prochaine étape dans BakePlanner » · « Devancer la prochaine étape dans BakePlanner » | Décale l’étape à venir de quelques minutes vers l’arrière ou vers l’avant. Siri demande « De combien de minutes ? » ; les étapes suivantes suivent. |
| « Quand enfourner dans BakePlanner » | Donne le début de cuisson prévu avec l’heure. |
| « J’ai nourri Levain de seigle dans BakePlanner » · « J’ai nourri mon levain dans BakePlanner » | Consigne un nourrissage dans le journal du levain chef. Sans nom, Siri demande quel levain ; comptent les recettes de levain chef (voir [chapitre 9](#9-modifier-une-recette)). |
| « J’ai nourri tous les levains dans BakePlanner » | Consigne un nourrissage pour chaque levain. Un levain déjà consigné dans l’heure écoulée est ignoré. |
| « Quand ai-je nourri Levain de seigle dans BakePlanner » · « Dernier nourrissage dans BakePlanner » | Donne la date et l’heure du dernier nourrissage. |

Les mêmes commandes figurent dans l’app **Raccourcis** sous BakePlanner et peuvent y entrer dans vos propres raccourcis. Tout s’exécute en arrière-plan, l’app n’a pas besoin d’être ouverte. Ce que Siri modifie apparaît aussitôt dans « Étapes planifiées », le widget et l’activité en direct.

---

## 12. Historique de cuisson

### Historique de cuisson

**Onglet Historique de cuisson.** Toutes les cuissons en cinq affichages, à choisir par les symboles sous le titre ; le choix est mémorisé. **Liste** : la plus récente en premier, avec date, nom de la recette, commentaire et photos. **Galerie** : des vignettes avec la première photo de la cuisson (à défaut l’image de la recette), le nom de la recette, la date, la note et le commentaire, deux par rangée sur iPhone et davantage sur iPad. **Palmarès** et **nuage de photos** résument l’historique par recette (voir ci-dessous). La recherche, les tags et le filtre de note s’appliquent aux quatre. Tant qu’aucune cuisson n’existe, l’écran vide explique d’où viennent les entrées et mène à vos recettes.

- **Toucher une entrée** (ligne ou vignette) → les notes de cuisson : modifier le commentaire, renseigner **Mesures et résultat** (voir ci-dessous) et ajouter des photos via la **photothèque**. Les photos se touchent et se parcourent en grand. **Enregistrer** confirme par « L’historique a été enregistré ».
- **Supprimer une entrée** : balayez la ligne vers la gauche.
- **Rechercher et filtrer** : le champ de recherche (Nom/Tags) et le filtre de note en haut à droite.

Dans la liste et la galerie, les mesures d’une entrée figurent sur une ligne sous le commentaire, par exemple « Ambiante 22 °C · Pâte 25 °C · Pointage 3h 30m · Apprêt 1h 00m · Blé T55 · ouverte, bon développement ».

### Mesures et résultat

Le texte libre et les étoiles ne suffisent pas pour faire mieux la fois suivante. Chaque entrée comporte donc une section **Mesures et résultat** :

| Champ | Contenu |
|-------|---------|
| **Note** | 1 à 5 étoiles pour cette cuisson, indépendamment des étoiles de la recette. Toucher à nouveau l’étoile choisie retire la note. Les étoiles figurent en tête de la ligne des mesures dans l’historique et auprès des **Variantes** d’une recette, afin de comparer leurs résultats. |
| **Température ambiante**, **Température de la pâte** | En °C, avec virgule ou point (« 22,5 »). Vide signifie « non mesurée ». |
| **Pointage**, **Apprêt** | La durée réelle en minutes ; à partir de 60 minutes, la conversion s’affiche dessous (« = 3h 30m »). |
| **Farine** | La farine utilisée, en texte libre (« Blé T55, épeautre T80 »). |
| **Mie / développement** | Deux ou trois mots-clés, séparés par des virgules. Sous le champ, des pastilles de mots pour la **mie** (ouverte, serrée, moelleuse, sèche, régulière, à grandes alvéoles, collante) et le **développement au four** (bon développement, peu de développement, déchiré, resté plat) ; toucher une pastille met le mot dans le champ ou le retire, un mot choisi porte une coche. Vous pouvez ajouter vos propres mots. |

Les champs numériques n’ont pas de touche Retour ; **Terminé** apparaît à côté du champ en cours de saisie pour fermer le clavier.

La page de la recette affiche ces informations dans la carte **La dernière fois** (voir [chapitre 7](#7-instructions-de-cuisson-et-rappels)). Le pointage et l’apprêt avec la température ambiante alimentent la carte **Pousse aujourd’hui** à la prochaine planification, qui en estime les temps de pousse pour la température du jour et les inscrit dans la recette si vous le souhaitez.

### Consigner une cuisson après coup

**Recette → Consigner une cuisson.** Choisissez la date de cuisson (jusqu’à 10 ans en arrière), écrivez un commentaire, renseignez les mesures et le résultat, ajoutez des photos depuis la photothèque, **Enregistrer**.

Une entrée est en outre créée automatiquement lorsque vous définissez des rappels dans les instructions de cuisson — d’abord avec le texte provisoire « aucun commentaire saisi » et sans mesures. Après la cuisson, la carte « La dernière fois » de la page de la recette vous rappelle de la compléter. Si vous remplacez ou supprimez le plan avant la cuisson, cette entrée disparaît de nouveau — sauf si vous y avez déjà ajouté un commentaire, une photo ou une mesure. Il en va de même pour le nourrissage que la planification d’un levain chef inscrit dans son journal.

### Palmarès et nuage de photos

**Historique de cuisson → Palmarès.** Toutes les recettes déjà cuites au moins une fois, classées par nombre de cuissons — vos classiques en tête ; à nombre égal, la dernière cuite en premier. Pour chaque recette figurent le rang, l’image, le nom, « cuit 3× · dernière le 12/10/2026 », la note, les photos les plus récentes des historiques et, en grand à droite, le nombre. Un toucher ouvre la recette. Le palmarès était auparavant une entrée du menu ; c’est le même historique, regroupé par recette.

**Historique de cuisson → Nuage de photos.** Les mêmes recettes en nuage rond : chaque recette est un cercle avec la photo de sa dernière cuisson (à défaut l’image de la recette) et le nombre dans le coin. La surface du cercle suit le nombre — une recette cuite quatre fois plus souvent obtient un cercle deux fois plus large. La plus cuite est au centre, les autres se lovent autour en spirale. Dans les grands cercles, le nom figure sur une bande sombre ; le nuage entier est ajusté à l’écran. Un toucher ouvre la recette.

![Historique de cuisson en nuage de photos : un cercle par recette avec la photo de sa dernière cuisson, le pain le plus souvent cuit en grand au centre, les plus rares en petit autour](images/fr/backhistorie-fotowolke.png)

*Le nuage de photos : plus une recette est cuite souvent, plus son cercle est grand.*

---

### Statistiques

**Historique de cuisson → Statistiques.** Ce que votre historique de cuisson donne une fois additionné — toujours pour les entrées que la recherche et le filtre par note affichent, et seulement pour les cuissons déjà passées (une cuisson planifiée dans le futur ne compte pas encore) : Les statistiques font partie de BakePlanner Pro.

- Quatre chiffres en haut : **Pains au total**, **Cette année**, **Par mois** (depuis la première cuisson) et, dès que vous avez noté des cuissons, la **Note moyenne** en étoiles.
- **Pains par mois :** les douze derniers mois en barres, les mois calmes restent vides.
- **Les plus cuits :** les sept recettes les plus cuites avec leur nombre.
- **Notes :** combien de cuissons ont reçu une à cinq étoiles — apparaît dès qu’une entrée porte des étoiles.
- **Apprêt et température ambiante :** chaque cuisson avec température ambiante et apprêt mesuré comme un point, cuisines chaudes à droite, longs apprêts en haut — apparaît à partir de deux entrées de ce type et montre avec le temps comment votre pâte réagit à la température.
- **Mie et développement au four :** combien de fois vous avez donné « ouverte », « dense », « bon développement » et les autres mots-clés.

Les statistiques vivent des mesures du [chapitre 12](#12-historique-de-cuisson) : plus vous notez température ambiante, temps de pousse, étoiles et mots-clés, plus elles montrent.

### Livre de l’année de cuisson

**Historique de cuisson → menu de filtre (⋯) → Livre de l’année de cuisson …** transforme une année de votre historique en livre PDF au format A4 – à imprimer, relier ou offrir. Vous choisissez l’année (toutes les années avec une cuisson terminée sont proposées) et pouvez inscrire un nom sur la couverture ; la feuille montre d’avance ce que contiendra le livre. **Partager le livre de l’année** génère le PDF et ouvre la feuille de partage. Le livre fait partie de BakePlanner Pro.

### Historique de cuisson à partir de photos

**Historique de cuisson → menu de filtre (⋯) → Historique à partir de photos…** fait entrer des années de photos de pain dans l’historique. Vous choisissez les photos dans la photothèque, jusqu’à 200 à la fois. De chacune, l’app lit la **date de prise de vue** (dans les données de l’image, sinon dans la photothèque si vous autorisez l’accès) et, si la photo en porte un, le **titre** ou la légende. Elle propose la **recette** d’après le titre (« Bergkruste 2021 » trouve « Bergkruste (Sauerteigbrot …) »), sinon elle compare la photo sur l’appareil avec vos images de recette et prend la plus ressemblante – en indiquant à quel point la proposition est sûre. Dans la liste, vous vérifiez chaque ligne : modifier ou compléter la date, changer la recette dans le menu, désactiver la ligne ou la balayer. Une recette qui a déjà une entrée ce jour-là est ignorée. **Créer N cuissons** enregistre les entrées avec la photo et le titre en commentaire ; note et mesures se complètent ensuite comme d’habitude. Si une photo a atterri sur la mauvaise recette, ouvrez l’entrée et changez le menu **Recette** en haut – cela vaut pour chaque entrée de l’historique. Fait partie de BakePlanner Pro.

Ce qu’il contient :

- **Couverture :** « Mon année de cuisson 2026 », la photo de la cuisson la mieux notée, pains et jours de cuisson, votre nom, la recette la plus cuite.
- **L’année en chiffres :** pains, jours de cuisson, farine utilisée et pâte pétrie en kilogrammes (d’après les recettes), note moyenne, farine préférée (d’après le champ *Farine* des cuissons), le pain le plus long, et les douze mois en barres.
- **Mois par mois :** chaque mois avec des cuissons sur sa propre page – les photos en grille avec date, recette, étoiles, mots-clés et la première ligne du commentaire ; les cuissons sans photo en lignes dessous.
- **Recettes préférées :** jusqu’à cinq recettes les plus cuites en pages de recette complètes comme le PDF de recette, avec la meilleure photo de l’année, le nombre, la note moyenne et les mesures moyennes.
- **Enseignements :** l’apprêt selon la température ambiante par bandes de trois degrés (« À 21 – 23 °C : apprêt de 1h 05m en moyenne ») dès deux cuissons mesurées, et la fréquence des mots-clés de mie et de poussée au four.
- **Levain-chef :** rafraîchis dans l’année, la plus longue pause, le temps de maturation en hiver et en été – d’après le journal du levain.
- **Bonnes résolutions :** une page lignée pour l’année suivante.

Plus l’historique compte de photos, d’étoiles et de mesures, plus le livre est épais. L’année en cours peut être produite à tout moment, et de nouveau à la fin de l’année.

## 13. Liste de courses

### Mettre des ingrédients sur une liste

S’il n’existe encore aucune liste, l’écran vide sous « Liste de courses » explique la marche à suivre et mène directement aux recettes avec **Ouvrir mes recettes**.

**Recette → Liste de courses** — pour vos recettes comme pour les recettes publiques ; la feuille s’ouvre sur la recette.

1. **Taille de portion.** En haut se trouve la même commande de taille de portion que sous Détails et Cuire, avec le poids total. Les ingrédients arrivent sur la liste **avec ce facteur ou ce poids de pâte** ; à ×2, les quantités doublées. Le texte en pied nomme le facteur.
2. **Nouvelle liste** : choisissez une date, **Créer**. S’il existe déjà une liste pour cette date, les ingrédients y sont ajoutés.
3. **Liste existante** : basculez sur « Liste existante » et touchez **+** en face de la liste voulue. Pour en supprimer une, balayez la ligne vers la gauche.

La confirmation indique « Les ingrédients ont été ajoutés à la liste de courses » et, pour un facteur différent de 1,0, ajoute « Les quantités correspondent au facteur … ». Le renvoi **Afficher les listes de courses** apparaît ensuite.

### La liste parle votre langue

Les noms des ingrédients figurent sur la liste **toujours dans la langue de l’app**, même si la recette est en allemand ou en anglais. Pour les recettes publiques, l’app utilise la traduction qu’elle a déjà ; sinon elle traduit les noms sur l’appareil à la création de la liste — « Traduction des noms des ingrédients … » s’affiche brièvement. Le glossaire des termes de boulangerie s’applique (voir [chapitre 5](#5-base-de-recettes)). Si la traduction échoue, par exemple sans pack linguistique et sans réseau, les noms arrivent sur la liste dans la langue de la recette, et la confirmation le dit. Ainsi, les ingrédients d’une recette allemande et d’une recette anglaise peuvent aussi se regrouper sur une même liste.

### Ce qui arrive sur la liste — et ce qui n’y arrive pas

L’app filtre volontairement, et ce dans toutes les langues :

- **Ne sont pas repris** l’**eau** (y compris eau de coulage, Wasser, water), le **sel** (y compris sel de mer, Salz, salt) et tout ce que l’on prépare soi-même : **levain chef, levain, Anstellgut, lievito madre, poolish, biga**. Ce qui n’en a que le nom s’achète — l’eau de rose, le lait de coco, le beurre salé, le levain déshydraté ou l’extrait de levain restent sur la liste.
- **Ne sont pas repris** les ingrédients sans unité ou sans quantité exploitable.
- **Les œufs sont comptés à la pièce**, dans toutes les langues : « 120 g d’œufs » deviennent « 2 pcs œufs », arrondis au supérieur, à ×2 quatre pièces.
- **Les ingrédients identiques sont regroupés.** Les indications de température sont alors retirées du nom : « lait 30 °C » et « lait » comptent pour le même ingrédient, tout comme « levure fraîche » et « levure », « œufs » et « œuf », « Weizenmehl Type 550 » et « Weizenmehl 550 » ou « noix hachées » et « noix ». Les majuscules et les trémas n’ont aucune importance.
- **Les unités sont converties** lorsqu’elles partagent la même unité de base : 0,5 kg + 200 g s’additionnent, les cuillerées à soupe et les millilitres également. Les grammes et les millilitres restent séparés.

### Consulter les listes de courses

**Onglet Listes de courses.** Chaque liste indique sa date, les recettes qu’elle contient et, en dessous, les ingrédients avec quantité et unité — **regroupés par rayon**, dans l’ordre d’un tour de magasin : farines & céréales, produits laitiers & œufs, ingrédients de pâtisserie, noix, graines & fruits secs, fruits & légumes, épices & herbes, huiles, matières grasses & liquides, divers. L’app lit le rayon dans le nom de l’ingrédient, de sorte que les listes plus anciennes sont elles aussi regroupées.

Toucher un ingrédient ouvre **Modifier la quantité** : quantité, unité et fraction valent alors pour cette liste, la recette reste inchangée ; l’ingrédient peut aussi y être retiré. L’icône de corbeille à côté de la ligne le retire directement. **Supprimer** retire toute la liste après confirmation.

**Tailles d’emballage.** La liste nomme ce que vous achetez vraiment au magasin : devant l’ingrédient figure l’emballage courant qui couvre le besoin, le besoin lui-même entre parenthèses – « 1 kg Weizenmehl 550 (200 g) », « 42 g levure fraîche (6 g) », « 6 pièces œufs (2 pc) ». La farine existe en 1 kg, 2 kg et 2,5 kg (plusieurs paquets au-delà), flocons, semoule et farine grossière à partir de 500 g, la levure fraîche en cube de 42 g, la levure sèche en sachet de 7 g, la levure chimique en sachet de 15 g, le beurre en 250 g, le sel et le sucre en 500 g et 1 kg, le miel, le sirop et le malt en 250 g et 500 g, le fromage blanc et le yaourt en 250 g et 500 g, les noix, graines et fruits secs à partir de 100 g, les œufs par 6 ou 10. Liquides, épices, fruits et légumes gardent le besoin ; quand le besoin est un emballage, les parenthèses disparaissent. « Envoyer aux Rappels » reprend les lignes telles qu’elles s’affichent.

### Réserve

L’onglet **Réserve** tient ce que vous avez chez vous : farines, graines, levure – sur les mêmes rayons que la liste de courses. Chaque article a un nom, une quantité en g, kg ou pièces, au choix une **date limite** et une note. **+** ajoute un article ; pour le nom, l’app propose les ingrédients de vos recettes, afin que réserve et recettes parlent de la même chose (« Weizenmehl 550 »). Un appui sur un article le modifie, un balayage vers la gauche le retire.

Les articles qui expirent dans les 14 prochains jours ou sont déjà expirés figurent en haut sous **À consommer bientôt**, en orange ou en rouge.

**De la liste de courses à la réserve.** Chaque ligne d’une liste de courses a un symbole de colis à côté de la corbeille, **Mettre dans la réserve**, et l’en-tête de la liste un pour **Acheté**. Les deux ouvrent la feuille **Acheté** : chaque ligne montre le besoin (« Nécessaire : 200 g ») et la quantité achetée en g, kg ou pièces, préremplie avec l’emballage de la liste – saisissez ce que vous avez vraiment acheté ; passer de g à kg convertit le nombre. **Enregistrer** ajoute chaque ligne avec une quantité à l’article du même nom – ou le crée ; grammes et kilogrammes s’additionnent – et la retire de la liste. Une ligne à quantité vide reste sur la liste ; s’il ne reste rien, la liste est supprimée.

**Comparée aux recettes.** Dès que la réserve contient quelque chose, la page d’une recette affiche une carte **Réserve** : « Les 5 ingrédients sont dans la réserve » ou « 3 ingrédients sur 5 dans la réserve » avec ce qui manque – « Il manque 200 g Roggenmehl 1150 » –, calculé pour la taille de portion choisie. L’eau, le sel et le levain chef ne comptent pas ; ils ne sont pas non plus sur la liste de courses. Les ingrédients se retrouvent par leur nom – « levure fraîche » et « levure », « œufs » et « œuf », « cerneaux de noix » et « noix », « sel de mer » et « sel » comptent pour la même chose, « levure sèche » ou « jaune d’œuf » non ; les types de farine comptent pareil (« Weizenmehl 550 », « Type 550 », « T550 » ; en italien « Farina 00 » et « Farina tipo 00 »), « Weizenmehl Vollkorn » est « Weizenvollkornmehl », et des mots comme « frais », « haché », « grillé » ou « fondu » ne changent rien ; utilisez les suggestions tirées des recettes en ajoutant des articles, et ils concordent. Les quantités à partir de 1000 g s’affichent en kilogrammes. La sauvegarde complète (voir [chapitre 14](#14-réglages)) emporte la réserve ; les réservations appartiennent aux plans de l’appareil et restent à l’écart.

- **Liste de courses :** le formulaire a l’interrupteur **Déduire la réserve** (activé par défaut). Ce qui est dans la réserve ne va pas sur la liste, les quantités partielles sont réduites – 500 g nécessaires, 300 g en stock, 200 g sur la liste. Si tout est là, l’app le dit au lieu de créer une liste vide.
- **Filtre et collection :** le menu de filtre a l’interrupteur **Avec la réserve**, la rangée de puces la collection du même nom : seules les recettes dont les ingrédients, à la quantité enregistrée, sont entièrement là.
- **À la planification – réservations :** dès que vous planifiez un pain (« Planifier maintenant », journée de cuisson, plans récurrents), l’app réserve ce qu’il utilisera à la taille de portion planifiée. Le stock reste, mais **disponible = stock − réservations** : la carte de recette, la liste de courses et la collection « Avec la réserve » comptent avec le disponible, et pour la journée de cuisson vous voyez avant « Tout planifier » ce qui manque pour tous les pains choisis ensemble. Dans la réserve, un article indique « dont 250 g réservé ». Si un plan est supprimé ou remplacé, ses quantités sont aussitôt libres. Quand un plan atteint sa fin (« Cuisson terminée »), la réservation devient une déduction : le stock baisse. Cela se fait à la prochaine ouverture de l’app ou quand vous validez une étape en mode cuisson – aussi pour les plans créés ou supprimés par un autre appareil.
- **Dernières déductions :** la réserve liste les déductions des plans terminés. **Annuler** remet la quantité si un pain n’a finalement pas été cuit.
- **Après la cuisson sans plan :** quand vous consignez une cuisson pour une recette sans plan, l’app demande **Déduire de la réserve ?** et montre ce qui part de quel article – avec deux paquets de la même farine, d’abord de celui qui expire le premier. Un pain planifié n’est pas redemandé : il est comptabilisé par son plan.
- **Rafraîchis :** rafraîchir le levain consomme aussi de la farine. Quand vous notez un rafraîchi dans le journal du levain ou planifiez la recette du levain, l’app réserve la farine de la recette (le levain et l’eau ne comptent pas) et la déduit à l’heure du rafraîchi – tout de suite pour un rafraîchi déjà fait. Un rafraîchi planifié que vous supprimez avant libère sa farine ; un rafraîchi déjà déduit s’annule sous **Dernières déductions**.

**Conservation.** Sous *Réglages → Réserve → Rappel avant la date limite*, BakePlanner envoie une notification 14 jours avant la date limite d’un article, à 9 h du matin. La collection **Écouler la réserve** dans la rangée de puces – aussi un interrupteur du menu de filtre – montre les recettes qui utilisent quelque chose de ce qui expire bientôt ou a déjà expiré, la recette qui en utilise le plus en premier. Sous chacune figure ce qu’elle écoule : « Utilise 450 g Roggenmehl 1150, à consommer avant le 20.11.2026 ».

Comme les recettes et les listes de courses, la réserve est dans votre iCloud et fait partie de BakePlanner Pro.


---

## 14. Réglages

> **Android :** certains réglages n’y existent pas, la langue se choisit dans les réglages Android et il n’y a pas de Pro — voir [chapitre 19](#19-bakeplanner-sur-android).

**Onglet Recettes → Plus (⋯) → Réglages.** Les réglages valent sur tous vos appareils : ils suivent via iCloud, avec les collections enregistrées et les unités personnalisées. Seuls la langue, le consentement à l’analyse en ligne et les filtres de liste restent propres à chaque appareil.

![Réglages de BakePlanner : en haut BakePlanner Pro avec « Débloquer Pro » et « Restaurer les achats », puis Général avec langue et le commutateur « Publier les nouvelles recettes » et Recettes avec taille de portion par défaut, vue détaillée, pourcentages boulanger, « Afficher d’abord le total des ingrédients » et levain chef TA 200](images/fr/einstellungen.png)

*En haut figure BakePlanner Pro, en dessous – si CookPlanner ou CremePlanner manque – « Autres apps », puis la langue, les valeurs par défaut et les paramètres de la planification. Les sections Confidentialité et IA, Modération, Compte et Aide suivent plus bas.*

**Envoyer dans Rappels.** Le bouton en forme de liste à cocher à côté de « Supprimer » (**Envoyer la liste de courses dans Rappels**) envoie tous les éléments de la liste dans l’app Rappels. La première fois, vous choisissez la liste – idéalement votre liste de courses : une liste de type « Courses » range les lignes par rayon et se partage avec la famille – ou une liste propre « BakePlanner », alors créée. Un nouvel envoi ajoute les nouvelles lignes et modifie les quantités changées ; ce qui s’y trouve déjà ou est coché reste, rien n’est dédoublé. Le message indique ensuite combien étaient nouveaux, modifiés ou déjà présents ; **Choisir une autre liste** change de liste. iOS demande une fois l’autorisation pour Rappels.

### Général

| Réglage | Description |
|---------|-------------|
| **Langue** | Langue du système, allemand, anglais ou français. Agit sur l’interface ainsi que sur les formats de date et d’heure. |
| **Publier les nouvelles recettes** | La position par défaut du commutateur **Publier** à la création d’une recette. Par défaut : désactivé — les nouvelles recettes restent sur l’appareil. |

### Recettes

| Réglage | Description |
|---------|-------------|
| **Taille de portion par défaut** | La valeur avec laquelle les recettes s’ouvrent : 0,5 / 1,0 / 1,5 / 2,0. Par défaut : 1,0. |
| **Utiliser la vue détaillée** | Activé : les composants et les étapes de toutes les recettes publiques sont chargés avec la liste — les recettes s’ouvrent plus vite, mais le premier chargement est plus long et consomme plus de données. Désactivé : les détails ne sont chargés qu’à l’ouverture d’une recette. Par défaut : activé. |
| **Afficher les pourcentages boulanger** | Ajoute dans la vue des composants, derrière chaque ingrédient pesé, sa part de la farine du composant (voir [chapitre 15](#15-unités-quantités-et-tailles-de-portion)). Par défaut : désactivé. |
| **Afficher d'abord le total des ingrédients** | Place le total des ingrédients en tête de la vue de la recette, avant la photo, la note et la description — pratique pour peser. Vaut pour vos recettes et les recettes publiques. Par défaut : désactivé. |
| **Total des ingrédients complet** | Ajoute l’eau et le sel au total des ingrédients, place les farines en tête et ajoute derrière chaque ingrédient pesé sa part de toute la farine de la recette — la formule boulangère de la recette entière, par exemple « 350 g Wasser · 70 % ». Vaut aussi pour le PDF. Par défaut : désactivé. |
| **Levain chef** | Rendement de pâte (TA) de votre levain chef, utilisé pour répartir une quantité de levain en farine et en eau quand la recette n’indique pas son TA. De 120 à 300 par pas de cinq. Par défaut : TA 200. |
| **Lievito madre** | Idem pour le lievito madre. Par défaut : TA 150. |
| **Mes TA de levain chef** | Les rendements de pâte auxquels vous entretenez vos levains chefs, séparés par des virgules (« 190, 210, 220 »). Ils sont proposés comme raccourcis lors de l’ajustement de la TA du levain chef (voir [chapitre 15](#15-unités-quantités-et-tailles-de-portion)). Par défaut : 150, 180, 200, 220. |
| **Unités personnalisées** | Indique combien vous en avez créées et mène à leur gestion. Voir [chapitre 15](#15-unités-quantités-et-tailles-de-portion). |

### Sauvegarde

La **sauvegarde complète** se trouve dans les réglages, section **Sauvegarde** : **Créer une sauvegarde complète** écrit toutes vos recettes avec leurs images, l’historique de cuisson avec photos, le journal du levain et la réserve dans un fichier et le propose dans la feuille de partage – pour « Enregistrer dans Fichiers », iCloud Drive ou e-mail. **Restaurer une sauvegarde** relit un tel fichier : les recettes et articles de réserve qui manquent encore sont ajoutés, rien d’existant n’est écrasé. L’app reconnaît chaque recette à son identifiant, même si vous l’avez renommée entre-temps ; une autre recette du même nom reste intacte, et celle de la sauvegarde s’ajoute à côté. Les cuissons et rafraîchis manquants sont complétés. Si la restauration ne réussit pas entièrement, tout reste en l’état. Les réglages et les étapes planifiées ne font pas partie du fichier. Le choix de recettes individuelles reste dans le menu **Plus (⋯)** de la liste, comme sur Android. L’export de vos propres recettes est gratuit — vos données restent toujours transférables.

| Entrée | Effet |
|--------|-------|
| **Exporter des recettes** | Liste vos propres recettes à cocher, avec **Tout sélectionner** en haut à droite. **Exporter** écrit la sélection avec ses images dans un seul fichier et le propose dans la feuille de partage — pour « Enregistrer dans Fichiers », Mail ou AirDrop, par exemple. L’interrupteur **Avec l’historique de cuisson, le journal du levain et la réserve** emporte vos entrées (photos réduites à la taille de l’écran) ainsi que la réserve avec quantités, dates limites et notes. Tout sélectionner avec l’interrupteur activé donne la sauvegarde complète — avant de changer d’appareil, par exemple ; quelques recettes sans l’interrupteur sont une transmission. |
| **Importer des recettes** | Lit un tel fichier ou une recette exportée seule. Les recettes importées arrivent comme **nouvelles** recettes à vous, avec l’historique de cuisson et le journal du levain chef du fichier ; les recettes existantes ne sont jamais écrasées. Si le fichier contient une réserve, les articles que votre réserve n’a pas encore par leur nom sont ajoutés – les articles existants restent tels quels, même en relisant le même fichier ; le message donne les deux nombres. Une sauvegarde avec historique de cuisson, journal du levain chef ou réserve demande cette version de l’app ; les plus anciennes signalent que le fichier provient d’une version plus récente. |

Une recette seule s’exporte depuis sa page via **Exporter la recette** (à côté de « Partager la recette ») — sans son historique de cuisson ni son journal du levain chef, qui vous appartiennent. Le fichier peut être transmis à quelqu’un d’autre, qui le lit via **Plus (⋯) → Importer des recettes** — une voie en dehors de la base de recettes, par exemple pour des recettes tirées de livres.


Le fichier de sauvegarde reste sous **5 Mo** pour passer sans peine par Mail, AirDrop et le menu Partager : s’il devait grossir avec les images en pleine résolution de l’appareil photo, l’app réduit les images des recettes et les photos de l’historique de cuisson par paliers en écrivant le fichier — seulement autant que nécessaire, une petite sauvegarde garde ses images nettes. Si cela ne suffit pas avec un très grand nombre de photos, les photos de l’historique de cuisson sont laissées de côté ; les images des recettes restent toujours. Les recettes et les entrées elles-mêmes ne changent pas.

### Traduction

| Réglage | Description |
|---------|-------------|
| **Traduire automatiquement les recettes publiques** | Concerne uniquement la base de recettes. Activé : les recettes sont traduites automatiquement dans la langue de votre app, et l’icône de globe n’apparaît pas. Désactivé : une recette affiche d’abord la langue dans laquelle elle a été écrite, et vous choisissez vous-même la langue via l’icône de globe (voir [chapitre 5](#5-base-de-recettes)). Par défaut : activé. |

### Planification de cuisson

| Réglage | Description |
|---------|-------------|
| **Temps de préchauffage** | 0 à 120 minutes par pas de 5. Utilisé lors de la définition des rappels, pour placer l’étape automatique « allumer le four » avant la dernière étape. Par défaut : 15 minutes. |
| **Temps de préchauffage avec pierre** | 0 à 180 minutes par pas de 5. Remplace le temps de préchauffage lorsqu’une étape de la recette mentionne une pierre de cuisson ou une plaque en acier. Par défaut : 45 minutes. |
| **Fours** (section à part au-dessus de la planification) | Vos fours sous forme de profils : nom, temps de préchauffage, temps de préchauffage avec pierre, si le four chauffe plus ou moins que n’affiche le thermostat (jusqu’à ±30 °C par pas de 5), et la **réduction chaleur tournante** (5 à 40 °C, 20 °C par défaut) – de combien le thermostat baisse encore avec la chaleur tournante. Si elle est active, vous le choisissez à chaque cuisson dans la feuille de planification, pas ici. **Planification avec** est le four que propose la feuille de planification ; là et pour la journée de cuisson, vous en choisissez un autre par pain. Le plan prend ses temps de préchauffage, et les étapes du four indiquent le réglage du thermostat – « Allumer le four (250 °C, thermostat sur 240 °C) », « Baisser le four à 220 °C (thermostat sur 210 °C) ». Le mode cuisson affiche aussi le réglage pour les étapes qui indiquent elles-mêmes une température. Avec des profils de four, les lignes Temps de préchauffage, Temps de préchauffage avec pierre et Fours disparaissent ; le nombre de fours est le nombre de profils. **Ajouter un four** fait partie de BakePlanner Pro ; un balayage vers la gauche supprime un four. |
| **Pause de cuisson** | 0 à 120 minutes. Écart minimal entre deux cuissons dans le même four. Par défaut : 10 minutes. |
| **Fours** | 1 à 6. Nombre de cuissons pouvant se dérouler en même temps. Le contrôle du plan ne signale une erreur que si plus de recettes cuisent en même temps qu’il n’y a de fours ; la pause de cuisson s’applique par four. Par défaut : 1. |
| **Début de journée** | 0 à 23 h. À partir de quand vous êtes disponible le matin. Par défaut : 6 h. |
| **Fin de journée** | Entre le début de journée et 23 h. Par défaut : 23 h. |
| **Activité en direct sur l’écran verrouillé** | Affiche l’étape à venir comme activité en direct sur l’écran verrouillé et dans la Dynamic Island. Désactiver met fin immédiatement à une activité en cours. Par défaut : activé. |
| **Vérifier l’agenda en planifiant** | Lit vos rendez-vous pendant la planification et signale, dans la feuille de planification et pour la journée de cuisson, quand l’un tombe sur un moment où l’on a besoin de vous : pétrissage, pliage, façonnage, allumage du four, enfournement et défournement. Les repos ne comptent pas, ni les événements sur la journée entière ou marqués « libre ». iOS demande l’accès complet à l’agenda la première fois ; l’app ne fait que lire, elle ne modifie rien. Fait partie de BakePlanner Pro. Par défaut : désactivé. |
| **Alarmes** | Désactivé, Étapes du four ou Toutes les étapes : quelles étapes sonnent comme alarme en plus de leur rappel, même en mode silencieux et dans un mode de concentration (voir [chapitre 11](#11-rappels-sur-lécran-verrouillé)). À l’activation, iOS demande une fois l’autorisation. Par défaut : désactivé. |
| **Signal sonore en mode cuisson** | Tant que le mode cuisson est ouvert, un signal sonore retentit au début de chaque étape, même en mode silencieux (voir [Mode cuisson](#mode-cuisson)). Les étapes avec alarme sonnent avec l’alarme. Par défaut : activé. |
| **Réserve → Rappel avant la date limite** | Une notification 14 jours avant la date limite d’un article, à 9 h du matin (voir [chapitre 13](#13-liste-de-courses)). À l’activation, iOS demande une fois l’autorisation. Pro. Par défaut : désactivé. |

> **Remarque :** seuls les deux **temps de préchauffage** décalent réellement des étapes. La **pause de cuisson, les fours, le début et la fin de journée** ne modifient pas le plan — l’app le contrôle toutefois par rapport à eux et vous avertit dans les instructions de cuisson si une étape tombe pendant votre nuit ou si plus de cuissons coïncident que vous n’avez de fours (voir [chapitre 7](#7-instructions-de-cuisson-et-rappels)).

### Confidentialité et IA

Ici figure si l’**IA cloud protégée** peut être utilisée lors de l’importation de recettes (voir [chapitre 8](#8-créer-une-nouvelle-recette)).

| Entrée | Effet |
|--------|-------|
| **Analyse IA à l’importation de recettes** | **Autorisée** si vous avez consenti à l’IA cloud, sinon **Local uniquement**. Un toucher ouvre la page **Confidentialité de l’IA**. |
| **Retirer le consentement à l’IA cloud** | N’apparaît qu’après un consentement. Le retire et règle le mode d’analyse sur « Sur cet appareil uniquement ». |

La page **Confidentialité de l’IA** explique quelles données une analyse cloud transmet, à qui, dans quel but et ce qui en reste enregistré (résumé au [chapitre 16](#16-confidentialité-modération-et-conditions-dutilisation)). Vous pouvez aussi y retirer votre consentement. Celui-ci n’est donné que lors d’une importation, après que l’app a expliqué le transfert. Le retrait vaut pour toutes les analyses futures ; les analyses déjà effectuées ne sont pas concernées.

### Compte

C’est ici que vous vous connectez avec Apple. La connexion est **facultative** et sert à deux choses :

- **L’identité d’auteur.** Sans connexion, vos recettes publiées appartiennent à l’identifiant anonyme de cette installation — il disparaît avec l’app et diffère sur un deuxième appareil. Connecté, elles appartiennent à votre compte Apple : vous pouvez les modifier et les supprimer sur chaque appareil où vous êtes connecté, même après une réinstallation.
- **Les droits de modération.** Si votre identifiant y a été autorisé, la mention **Administrateur** apparaît en plus, et les recettes publiques peuvent être supprimées — via le menu ⋯, la page de la recette ou un balayage dans la base de recettes.

**Ni votre nom ni votre adresse e-mail ne sont demandés** — l’app n’a besoin que de l’identifiant lui-même. Si votre utilisation était anonyme jusque-là, elle est conservée à la connexion : les recettes déjà publiées depuis cet appareil vous appartiennent toujours ensuite.

| Bouton | Effet |
|--------|-------|
| **Se connecter avec Apple** | Crée ou associe votre compte. |
| **Se déconnecter** | Retour à l’utilisation anonyme. Les recettes publiées sous le compte restent dans la base ; vous pourrez de nouveau les modifier dès que vous serez reconnecté. L’app confirme par **« Déconnexion effectuée »** ; elle ne demande **pas** de vous reconnecter pour confirmer — cela ne concerne que la suppression du compte. |
| **Supprimer le compte** | Supprime le compte définitivement (voir ci-dessous). |

**Supprimer le compte** demande d’abord confirmation. Ensuite, voici ce qui se passe :

- La connexion est dissociée et le compte supprimé ; l’app continue de fonctionner de façon anonyme.
- **Les recettes publiées restent** visibles par tous. Elles n’appartiennent plus à aucun compte, vous ne pouvez donc plus les supprimer vous-même — faites-le avant si vous ne voulez pas les laisser dans la base.
- **Les recettes présentes sur l’appareil sont conservées.** Elles appartiennent à l’appareil et à votre iCloud, pas au compte.

Cette action est irréversible. Si votre dernière connexion est ancienne, Apple exige par sécurité une nouvelle connexion — la feuille « Se reconnecter » apparaît, puis la suppression se poursuit d’elle-même.

Pour cuisiner normalement, pour vos propres recettes et pour parcourir la base publique, **aucune connexion n’est nécessaire**.

### Modération

C’est ici que vous annulez ce que vous avez masqué dans la base de recettes.

| Entrée | Effet |
|--------|-------|
| **Auteurs bloqués** | Le nombre d’auteurs que vous avez bloqués. |
| **Débloquer tous les auteurs** | Lève tous les blocages. Les recettes de ces auteurs réapparaissent **immédiatement** dans la liste. |
| **Recettes que vous avez signalées** | Le nombre de recettes que vous avez signalées. |
| **Effacer les signalements sur cet appareil** | Retire le masquage que votre appareil a mémorisé. |

**La différence est importante :** bloquer est un simple réglage de l’appareil, c’est pourquoi la levée prend effet aussitôt. Un signalement masque en revanche la recette pour tous les utilisateurs — et seul un administrateur peut l’annuler. Votre effacement ici ne prend donc effet qu’*après* que la recette a été réaffichée ; jusque-là elle reste invisible, pour vous aussi.

Les deux listes ne valent que pour cet appareil et ne sont pas synchronisées via iCloud.

### Aide

D’ici, vous ouvrez dans le navigateur le **Manuel de l’utilisateur** (ce document), la page **Aide et contact** avec l’adresse e-mail pour vos questions et signalements, la **politique de confidentialité** et les **mentions légales**. Toutes ces pages s’affichent dans la langue réglée dans l’app. En dessous figurent **Partager l’identifiant** – il envoie l’identifiant anonyme de cette installation par le menu de partage, par exemple si l’assistance le demande – et la **Version** de l’app avec son numéro de build, à indiquer dans vos signalements.

### BakePlanner Pro

Dès que l’achat est activé, les réglages affichent la section **BakePlanner Pro** avec le prix, **Débloquer Pro**, **Restaurer les achats** et **Utiliser un code**. Avec **Utiliser un code**, vous saisissez un code d’offre reçu du développeur ; il débloque Pro gratuitement, comme un achat. Pro est un **achat unique**, pas un abonnement ; il vaut sur tous les appareils de votre compte Apple et se partage via le partage familial. Il comprend : partager des recettes en PDF, transmettre des recettes, plans de cuisson récurrents, listes de courses, widgets, activité en direct, réserve, planifier une journée de cuisson, vos propres collections avec « Prêt pour », statistiques de cuisson, recette en pourcentages du boulanger, le livre de l’année de cuisson, les profils de four, le mode cuisson mains libres, le diagramme du levain, la vérification des conflits d’agenda et l’historique à partir de photos, ainsi que les imports en ligne sans limite mensuelle. Le cœur de l’app reste gratuit : recettes, planning avec rappels, mode cuisson, historique, base de recettes, calculateurs et sauvegarde.

**Si vous aviez l’app avant Pro,** vous gardez ce qu’elle savait faire le jour de votre installation – pour toujours et sans achat. Les fonctions ajoutées ensuite viennent avec l’achat, comme pour tout le monde ; la section des réglages l’indique. Cela se reconnaît à la date d’installation chez Apple et survit donc à un changement d’appareil.

### Autres apps

Sous la section Pro, **Autres apps** présente les deux apps sœurs : **CookPlanner** (cuisiner contre la montre) et **CremePlanner** (fabriquer ses cosmétiques). Un toucher ouvre la page de l’app dans le navigateur, qui mène à l’App Store. Une app déjà présente sur l’iPhone n’apparaît pas ; si les deux y sont, la section disparaît.

---

## 15. Unités, quantités et tailles de portion

### Taille de portion ou poids de pâte

Chaque vue de recette met les quantités à l’échelle de deux façons :

- **Taille de portion** — le facteur 0,5 / 1,0 / 1,5 / 2,0 comme avant ; 1,0 est la recette telle qu’enregistrée.
- **Poids de pâte** — à côté se trouve un champ qui affiche le poids total actuel en valeur par défaut. Saisissez un poids cible en grammes, par exemple 2000, et l’app recalcule tous les ingrédients pour ce poids de pâte ; le sélecteur de portion n’affiche alors plus de sélection. Toucher un facteur efface le champ.

Les quantités recalculées sont arrondies comme on les pèse : en grammes entiers à partir de 10 g, à une décimale en dessous (« 2,7 g de levure »). Les fractions comme « 1/2 cube » restent des fractions aux facteurs 0,5 à 2,0 (« 3/4 cube ») et deviennent des décimales avec un poids de pâte libre (« 0,7 cube »). Taille de portion et poids de pâte s’appliquent à **toute la recette** — page de la recette, instructions de cuisson et liste de courses —, aux ingrédients des rappels que vous définissez ensuite, et aux fiches « Remplacer la farine » et « Ajuster la TA du levain chef » lorsque vous les ouvrez depuis la recette.

### Pourcentages boulanger

Sous *Réglages → Recettes → Afficher les pourcentages boulanger*, la vue des composants ajoute derrière chaque ingrédient pesé sa part de la farine du composant, par exemple « 319 g Wasser · 62 % ». Compte comme farine tout ce qui porte « Mehl », « Schrot », « Grieß », « Dunst », « flour » ou « farine » dans son nom, ainsi que le pain rassis et la chapelure (farine déjà cuite une fois, comme dans un Brühstück) — mais pas les graines de lin moulues, les flocons, le son ni les farines de noix ou d’amande. Un composant sans farine n’affiche pas de pourcentages ; les pièces et les composants entiers utilisés comme ingrédient (« 1 gesamtes Brühstück ») non plus. Les pourcentages ne changent pas avec la taille de portion. Les mêmes pourcentages sur toute la recette — rapportés à toute la farine de tous les composants — apparaissent dans le total des ingrédients avec *Total des ingrédients complet*.

### Rendement de la pâte et hydratation

Sur la page de la recette, sous le poids, figure la ligne **« TA 172 · hydratation 72 % »** : le rendement de la pâte (TA, de l’allemand Teigausbeute : farine plus eau pour 100 g de farine) et l’hydratation (eau par rapport à la farine) sur **tous les composants** de la recette. Un appui ouvre le détail avec la farine et l’eau en grammes, la valeur propre de chaque composant, les parts de levain chef et les ingrédients non comptés.

La convention des boulangers s’applique :

- **La farine** est ce que les pourcentages boulanger comptent comme farine (voir ci-dessus).
- **Les liquides versés comptent intégralement** : eau, lait, babeurre, bière, vin, petit-lait, jus et eau de levure — même si le lait n’est physiquement composé que d’environ 90 % d’eau. Les chiffres correspondent ainsi à ceux des livres et des blogs. Le lait en poudre et la crème de tartre ne comptent pas.
- **Le levain chef est réparti** : 20 g de levain à TA 200 font 10 g de farine et 10 g d’eau ; à TA 150, 13 g de farine et 7 g d’eau. L’app lit le TA dans le nom de l’ingrédient s’il indique « TA 200 » ou « 100 % hydratation » ; sinon elle prend *Réglages → Recettes → Levain chef* ou *Lievito madre*. Biga (TA 150), poolish (TA 200) et pâte fermentée (TA 165) ont leur TA par définition. Le détail indique pour chaque levain d’où vient son TA.
- **Graines, flocons, matières grasses, œufs, sucre et sel** ne comptent ni comme farine ni comme eau. Les plus lourds figurent dans le détail sous « Non comptés », pour que vous voyiez ce que le chiffre ne contient pas.
- **Chaque composant compte exactement une fois.** Si la pâte finale indique « gesamter Sauerteig » (tout le levain), le levain entre par cette ligne, pas deux fois. Si elle indique « 200 g Sauerteig » alors que le composant en donne 300 g, les deux tiers comptent. Si la pâte finale ne nomme pas du tout le levain, les composants sont simplement additionnés.

La ligne est absente pour les recettes sans farine reconnue. L’import d’images compare le même calcul au rendement imprimé dans le livre et avertit en cas d’écart.

**Farine préfermentée et remarques.** Le détail indique aussi combien de farine fermente avant la pâte finale – dans le levain, le poolish, la biga ou le préferment et dans le levain chef lui-même – en grammes et en part de toute la farine ; les trempages ne comptent pas. En dessous, des **Remarques** apparaissent si le sel ou la levure s’écartent nettement des pourcentages boulangers habituels : sel sous 1,5 ou au-dessus de 2,5 pour cent de la farine (l’usage est 1,8 à 2,2), levure fraîche au-dessus de 2 pour cent, levure sèche au-dessus de 1 pour cent. Après un import, cela rattrape une quantité mal lue ; dans votre propre recette, ce n’est qu’un signe. Une recette sans sel ne reçoit aucune remarque.

### Remplacer la farine

Pas de farine de blé 1050 à la maison, mais de la farine d’épeautre 630 ? Les farines s’échangent **1:1 au poids** ; ce qui change, c’est l’eau, car chaque farine absorbe différemment. Deux voies :

- **Dans la recette :** sur la page de la recette, les lignes de farine se touchent (icône de flèche derrière). La fiche **Remplacer la farine** montre la farine reconnue, laisse choisir la farine de remplacement par céréale et par type, et calcule : la variation d’eau du composant (« +20 g » ou « −20 g »), rendement de pâte et hydratation avant et après. Si le composant n’a pas d’eau, l’app prend son liquide versé (lait, bière) ; s’il n’en a pas, elle le dit. **Créer une copie avec la substitution** inscrit l’échange dans une nouvelle variante de la recette (« Landbrot V1 », voir [chapitre 9](#9-modifier-une-recette)) et l’ouvre ; l’original reste inchangé. Seule la copie d’une recette publique, sans recette d’origine à vous, garde la date dans son nom. Dans cette copie, le bouton s’appelle **Appliquer la modification** : une deuxième farine ou un ajustement du levain chef modifie la copie elle-même, le nom reste le même, et aucune autre copie n’est créée.
- **Comme calculateur :** **Recettes → Plus (⋯) → Calculatrices → Remplacer la farine** pour une quantité libre — quantité, farine de la recette, farine de remplacement.

S’y ajoutent des conseils de conduite : pétrir l’épeautre moins longtemps et envisager un trempage ou un empois, acidifier le seigle, cuire l’amidonnier et l’engrain en moule, laisser gonfler la farine complète, faire tremper le concassé gros une nuit ou l’ébouillanter, incorporer l’eau supplémentaire petit à petit. Les valeurs d’eau sont indicatives, relatives au blé 550 (épeautre 630 −4 %, blé complet +10 %, seigle 1150 +12 % …) — les farines varient selon le moulin et la récolte, la pâte a le dernier mot. En plus des farines par type et de la farine complète, le blé, l’épeautre, le seigle, l’amidonnier et l’engrain existent aussi en **concassé, moyen** et **concassé, gros** ; le concassé absorbe autant d’eau que la farine complète de la même céréale, le concassé gros se fait tremper une nuit ou s’ébouillante.

### Ajuster la TA du levain chef

Si une recette demande « 100 g de levain chef TA 150 » mais que vous entretenez le vôtre à TA 210, le compte n’y est plus : votre levain chef plus souple apporte moins de farine et plus d’eau. L’app compense pour que **la farine apportée par le levain chef reste la même** : quantité de levain chef = quantité de la recette × TA disponible ÷ TA de la recette, ici 140 g au lieu de 100 g, et les 40 g d’eau en plus sont retirés de l’eau du même composant. Le rendement de pâte et le poids total de la pâte restent ceux de la recette ; avec un levain chef plus ferme, c’est l’inverse.

- **Dans la recette :** sur la page de la recette, les lignes avec levain chef, levain ou lievito madre se touchent (icône de goutte). La fiche **Ajuster la TA du levain chef** montre la TA reconnue — lue dans le nom de l’ingrédient ou, à défaut, dans les réglages, ce que la fiche précise. En dessous, vous choisissez la TA disponible : vos **TA de levain chef** des réglages comme raccourcis, à côté un pas-à-pas pour toute autre valeur. Le résultat indique le levain chef avant → après, la variation d’eau, le rendement de pâte et l’hydratation. **Créer une copie avec l’ajustement** inscrit le tout dans une nouvelle variante de la recette (« … V2 ») et l’ouvre — dans une copie déjà ajustée, le bouton s’appelle **Appliquer la modification** et modifie la copie elle-même ; la nouvelle TA figure alors dans le nom de l’ingrédient (« Anstellgut TA 210 ») pour que le rendement de pâte continue de la lire correctement.
- **Comme calculateur :** **Recettes → Plus (⋯) → Calculatrices → TA du levain chef** pour une quantité libre — quantité, TA de la recette, TA disponible.

L’ajustement n’est pas proposé pour les lignes qui renvoient à un composant de la recette (« 200 g de levain » avec un composant « Levain ») : sa TA découle du composant lui-même. Poolish et biga ont leur TA par définition. Si l’eau du composant ne suffit pas, l’app ne descend pas sous zéro et indique les grammes manquants. S’y ajoutent des conseils : un levain chef plus souple fermente plus vite et plus doux, un plus ferme plus lentement et plus fort ; en cas de grand écart de TA, convertir d’abord le levain chef en un ou deux rafraîchis.

### Température de la pâte

**Recettes → Plus (⋯) → Calculatrices → Température de la pâte** calcule, selon la formule des boulangers, la température que doit avoir l’**eau de coulage** pour que la pâte atteigne la température voulue après le pétrissage. Vous saisissez la **température cible** de la pâte, la **température ambiante**, la température de la farine (en général celle de la pièce) et, pour les recettes avec levain ou pré-ferment, sa température. La **chaleur de friction** est la chaleur que la pâte gagne en plus au pétrissage : comparez la température de pâte mesurée après le pétrissage à la cible et ajustez la valeur — calibrée une fois, elle vaut pour toutes les recettes et reste mémorisée. Si le calcul donne une eau trop froide ou trop chaude, le calculateur le signale.

### Poids de pâte d’après le moule

**Recettes → Plus (⋯) → Calculatrices → Poids de pâte** calcule la quantité de pâte qu’un moule accepte et, si vous le souhaitez, ouvre aussitôt une recette adaptée à ce poids.

- **Moule à cake et moule rond :** dimensions intérieures en centimètres (longueur, largeur, hauteur, ou diamètre et hauteur) ; si les parois sont inclinées, prenez la largeur à mi-hauteur. L’app en déduit le volume et, avec le **facteur de remplissage**, le poids de pâte : blé clair et pain de mie environ 0,35–0,40 g par ml, pain mixte 0,45, seigle, complet et graines 0,50–0,55. Le **type de pâte** règle le facteur, un pas-à-pas permet de l’affiner – après la première cuisson, vous savez si votre moule en prend plus ou moins. Exemple : 30 × 11 × 8 cm font 2,6 l, soit environ 1 190 g de pâte pour un pain mixte.
- **Bannetons ronds et ovales :** pas de formule ici, mais les valeurs nominales des fabricants, selon le diamètre (rond) ou la longueur (ovale) au bord supérieur : 500 g pour Ø 18 cm, 750 g pour Ø 20 cm, 1 000 g pour Ø 22 cm, 1 500 g pour Ø 25 cm, 2 000 g pour Ø 28 cm ; ovales 22, 25, 28, 32 et 35 cm. Entre les tailles, l’app interpole. Le type de pâte corrige la valeur nominale : pâte de seigle et complète +20 %, pâte de blé aérée −10 %.
- **Adapter une recette à ce poids** ouvre l’une de vos recettes avec ce poids de pâte comme poids cible ; ingrédients, plan et liste de courses en tiennent compte, la recette elle-même reste inchangée.
- **Depuis la recette :** Le symbole de balance à côté du champ **Poids de pâte** sur la page de recette ouvre le même calculateur dans une feuille, aussi pour les recettes publiques. **Reprendre comme poids de pâte** inscrit le résultat dans le champ et ferme la feuille. Le **type de pâte** y est prérempli d’après les farines et les graines de la recette : jusqu’à 10 % de seigle, de complet et de farines bises dans la farine, c’est du blé clair ; à partir de 50 % de seigle, de complet et de mouture grossière ou de 15 % de graines, flocons et noix, c’est seigle/complet ; entre les deux, pain mixte. La farine des pré-ferments et des levains compte, le levain chef non.

L’app retient les dimensions et le type de pâte : on possède quelques moules, pas un nouveau à chaque fois.

### Pousse au froid

**Recettes → Plus (⋯) → Calculatrices → Pousse au froid** convertit une pousse au froid pour votre réfrigérateur. Une recette laisse la pâte par exemple 48 heures à 2 °C, mais votre réfrigérateur est à 6 °C : la pâte fermente alors nettement plus vite.

- **Recette :** la température et la durée de la recette, et si vous voulez la levure en grammes.
- **Votre réfrigérateur :** sa température (l’app la retient, elle vaut aussi pour la carte **Pousse au froid aujourd’hui**) et le mode de conversion : **Garder la durée** donne la levure pour la même durée (48 h à 6 °C : 44 % de la levure), **Garder la levure** la durée avec la même levure (environ 21 h), **Autre durée** la levure pour une durée que vous choisissez.
- **Tenir compte du refroidissement :** une pâte mise au froid tiède met des heures à refroidir et continue de fermenter fortement pendant ce temps – environ 1 h 30 pour des pâtons, 3 à 4 heures pour un bac. Avec la **Température de la pâte à l’entrée** et la taille (**Pâtons** ou **Bac à pâte**), l’app compte cette phase ; l’écart entre deux réfrigérateurs diminue.

Sous 0,5 g de levure, la calculatrice propose de dissoudre la levure dans de l’eau et d’en prélever une partie, car de si petites quantités se pèsent mal. Ce sont des valeurs indicatives : placez la pâte à l’endroit le plus froid, vérifiez la température avec un thermomètre et observez la pâte.

### Unités disponibles

L’unité se choisit dans un **menu** (abréviation – forme longue). Vous ne pouvez pas la saisir au clavier : une unité porte une conversion et pas seulement un nom, et l’app doit la connaître. S’il vous en manque une, vous la créez comme **unité personnalisée** (voir ci-dessous).

Si une recette importée ou reprise de la base contient une unité que l’app ne connaît pas, le champ affiche un **triangle d’avertissement** et un cadre rouge. La conversion manque alors, et cet ingrédient n’entre pas dans le poids total.

**À l’écran et dans la recette.** Une recette enregistre toujours l’abréviation allemande (colonne « Enregistrée comme ») ; l’app l’affiche dans sa propre langue, au pluriel le cas échéant (« 2 pincées »). Les recettes ne changent pas lorsque vous changez de langue : le changement s’applique aussitôt à toutes les recettes, y compris aux recettes publiques d’autres auteurs.

**À l’importation** depuis des images ou une page web, l’app convertit les unités anglaises et françaises en les siennes : « tsp », « teaspoon » et « c. à c. » deviennent c. à c., « tbsp » et « c. à s. » deviennent c. à s., « cup » devient tasse, « pinch » et « pincée » deviennent pincée, et ainsi de suite. Les livres et onces anglaises (lb, oz) sont converties directement en grammes, car la livre anglaise (454 g) n’est pas la livre de 500 g du tableau. Les unités qu’elle ne connaît pas sont reprises telles quelles ; elles portent alors le triangle d’avertissement.

**Au poids (base : grammes)**

| Abrév. | Unité | Enregistrée comme | Équivaut à |
|---|---|---|---|
| g | gramme | g | 1 g |
| kg | kilogramme | kg | 1000 g |
| mg | milligramme | mg | 0,001 g |
| livre | livre (500 g) | pfd | 500 g |
| pincée | pincée | Pr | 1 g |
| pointe | pointe de couteau | Msp | 0,05 g |
| botte | botte | Bd | 10 g |
| tranche | tranche | Sc | 25 g |
| rouleau | rouleau | Rolle | 275 g |
| sachet | sachet | Pck | 11 g |
| poignée | poignée | Handvoll | 25 g |
| œuf | œuf | ei | 60 g |
| œuf (S) | œuf, calibre S | ei(s) | 50 g |
| œuf (M) | œuf, calibre M | ei(m) | 60 g |
| œuf (L) | œuf, calibre L | ei(l) | 70 g |
| œuf (XL) | œuf, calibre XL | ei(xl) | 80 g |

**Au volume (base : millilitres)**

| Abrév. | Unité | Enregistrée comme | Équivaut à |
|---|---|---|---|
| ml | millilitre | ml | 1 ml |
| cl | centilitre | cl | 10 ml |
| dl | décilitre | dl | 100 ml |
| l | litre | l | 1000 ml |
| Mass | Mass (1 l) | mass | 1000 ml |
| c. à c. | cuillère à café | TL | 5 ml |
| c. à s. | cuillère à soupe | EL | 15 ml |
| tasse | tasse | Tas | 200 ml |
| giclée | giclée | Ss | 10 ml |
| trait | trait | Sp | 0,27 ml |
| goutte | goutte | Tr | 0,067 ml |

**Comptées**

| Abrév. | Unité | Enregistrée comme | Équivaut à |
|---|---|---|---|
| pce | pièce | St | compté |

### Unités personnalisées

S’il vous manque une unité — un « bol », par exemple, ou un cube de levure —, vous la créez vous-même : **Réglages → Recettes → Unités personnalisées**.

| Champ | Signification |
|-------|---------------|
| **Nom** | La forme longue, « bol » par exemple. |
| **Abréviation** | Ce qui figure dans le menu et dans les listes d’ingrédients, « bol » par exemple. Elle doit être encore libre. |
| **Mesurée en** | **grammes**, **millilitres** ou **comptée**. |
| **Conversion** | Ce que contient une unité — environ 250 millilitres pour un bol. Avec « comptée », le champ disparaît. |

Pourquoi la conversion est obligatoire : le total des ingrédients, les pourcentages boulangers et la liste de courses en dépendent. Sans elle, « 2 bols de farine » compterait pour 2 grammes.

Vos unités personnalisées figurent ensuite dans le menu à côté de celles fournies. Pour en retirer une, balayez l’entrée vers la gauche ou touchez **Modifier** en haut à droite. Elles ne valent que sur cet appareil et ne sont pas synchronisées via iCloud.

> **Prudence à la suppression :** les recettes qui utilisent une unité supprimée la conservent sous forme de texte — mais l’app ne la connaît plus et affiche le triangle d’avertissement. Il suffit alors de la recréer.

### Conversion en poids

Pour le **poids total** de la recette, l’app convertit les volumes en grammes en tenant compte de la densité des ingrédients de boulangerie courants — par exemple farine 0,66, eau 1,0, huile 0,8, miel 1,3, sucre 1,0, sucre glace 0,6, beurre 1,0, cacao 0,6, amidon 0,6, noix et amandes 0,5, semoule 0,5, lait 1,0, jus 1,0, confiture 1,33. Le facteur est reconnu d’après le nom de l’ingrédient : « Weizenmehl 550 » est traité comme de la farine.

Une tasse de farine compte donc pour 200 ml × 0,66 = 132 g, une tasse d’eau pour 200 g.

### Fractions (Z / N)

Pour des indications comme « ½ œuf » ou « ¾ de cube de levure », utilisez les champs **Z** (numérateur) et **N** (dénominateur). L’app met les fractions à l’échelle avec la taille de portion et les simplifie automatiquement ; 2/2 devient 1, et le reste s’affiche sous forme de fraction (« 1 1/2 »).

### Mise à l’échelle

La taille de portion agit sur le total des ingrédients, sur les listes d’ingrédients des composants et sur le poids total affiché. Elle n’agit **pas** sur les durées — une pâte ne lève pas plus vite parce qu’on en fait moins.

**1,0 correspond toujours à la recette enregistrée.** La taille de portion est une pure option d’affichage : elle ne modifie pas la recette.

---

## 16. Confidentialité, modération et conditions d’utilisation

### Où se trouvent vos données

- **Vos recettes, étapes planifiées, listes de courses et historiques de cuisson** se trouvent sur l’appareil et dans votre base iCloud privée. Ils ne sont visibles que par vous et vos propres appareils, pas par les autres utilisateurs de l’app.
- **Les recettes publiques** se trouvent dans la base cloud commune et sont visibles par tous les utilisateurs de l’app. Aucune autre recette n’est conservée dans le cloud.
- **Les traductions** sont produites sur l’appareil.
- **Importation de recettes :** avec « Sur cet appareil uniquement », les images, le texte des pages et le texte collé restent sur l’appareil. Ce n’est que si vous avez consenti à l’**IA cloud protégée** que les images choisies, ou le texte de recette (d’une page web ou collé par vous) et l’adresse de la page, sont envoyés de manière chiffrée via une fonction Firebase de BackPlaner (région europe-west1) à Google Vertex AI (Gemini, site UE). Ils y sont traités uniquement pour créer le brouillon de recette et ne sont pas enregistrés. Seul un compteur servant à la limitation d’utilisation horaire reste enregistré avec votre identifiant pseudonyme. Vous pouvez retirer votre consentement sous *Réglages → Confidentialité et IA*.
- L’app utilise un identifiant anonyme afin que vous puissiez supprimer vos propres recettes publiques et que d’autres utilisateurs puissent bloquer des auteurs. Un compte utilisateur n’est pas nécessaire pour cuisiner. La connexion avec Apple est facultative — elle fait de votre compte Apple l’auteur de vos recettes publiées et débloque les droits de modération ; ni votre nom ni votre adresse e-mail ne sont demandés à cette occasion.
- **Vous pouvez supprimer votre compte vous-même à tout moment** — Réglages → Compte → « Supprimer le compte ». Détails au [chapitre 14](#14-réglages).

### Conditions d’utilisation des recettes publiques

Avant d’enregistrer une recette publiquement pour la première fois, vous devez accepter les conditions. L’essentiel :

- Une recette partagée publiquement est visible par tous les utilisateurs de la base de recettes.
- Une politique de **tolérance zéro** s’applique aux contenus offensants, insultants, illégaux ou portant atteinte au droit d’auteur.
- Vous êtes seul responsable des contenus que vous partagez.
- Les contenus signalés sont examinés et supprimés **dans un délai de 24 heures**.
- Les auteurs qui enfreignent ces règles de manière répétée peuvent être exclus.

Avec **Refuser**, rien n’est téléversé ; la recette reste dans le formulaire et peut être enregistrée sur l’appareil.

### Ce que vous pouvez faire contre les contenus indésirables

Via le menu « … » d’une recette publique : **Signaler la recette** (avec un motif) ou **Bloquer l’auteur**. Les deux prennent effet aussitôt — le signalement masque la recette **pour tous les utilisateurs**, le blocage uniquement sur votre appareil. Vous pouvez annuler les deux dans *Réglages → Modération*. Détails aux [chapitre 5](#5-base-de-recettes) et [chapitre 14](#14-réglages).

---

## 17. Questions fréquentes et dépannage

**Aucun rappel n’arrive.**
Vérifiez dans *Réglages → Notifications → BakePlanner* que les notifications sont autorisées. Vérifiez également s’il y a bien des étapes dans « Étapes planifiées » — seul un appui sur « Définir les rappels » crée des rappels. Et notez que les rappels dont l’heure est passée ne se déclenchent pas.

**Rien n’arrive sur l’Apple Watch.**
Les rappels restent sur l’appareil où vous les avez définis. Seules les notifications de l’**iPhone** jumelé sont transmises à la montre — si vous avez planifié sur l’iPad, les rappels de cuisson n’apparaissent que là. Dans ce cas, définissez de nouveau les rappels sur l’iPhone.

**L’app Watch affiche un ancien plan ou « Aucune étape planifiée » alors que des étapes sont planifiées sur l’iPhone.**
Ouvrez l’app Watch pendant que l’iPhone est à portée : elle récupère alors le plan tel qu’il est actuellement sur l’iPhone. Ramener BakePlanner au premier plan sur l’iPhone renvoie aussi le plan à la montre. Vérifiez également dans l’app Watch de l’iPhone que BakePlanner est installé sur la montre et dans la même version que sur l’iPhone.

**La base de recettes est vide (« Aucune recette chargée »).**
Il n’y avait pas de connexion internet au lancement. Tirez la liste vers le bas pour recharger.

**J’ai téléversé ma recette dans la base et je veux la corriger.**
Ouvrez la recette dans la base de recettes et choisissez « … » → **Modifier la recette** (voir [chapitre 5](#5-base-de-recettes)). Cela fonctionne pour toutes les recettes provenant de votre compte. La version sur l’appareil ne change pas ; pour l’aligner, modifiez-la séparément sous « Mes recettes ».

**« Modifier la recette » manque sur une recette que j’ai publiée moi-même.**
La recette appartient à un autre identifiant — par exemple l’identifiant anonyme d’un autre appareil ou d’une installation précédente. Si vous l’avez publiée en étant connecté, connectez-vous avec le même compte Apple : *Réglages → Compte → Se connecter avec Apple*, puis tirez la liste vers le bas une fois.

**J’ai touché « Définir les rappels » deux fois par erreur.**
Au second toucher, l’app demande si le nouveau plan doit remplacer l’existant ou s’ajouter à lui. Si vous avez choisi « Planifier en plus » alors que vous ne vouliez qu’un seul plan, sélectionnez le plan en trop dans « Étapes planifiées » via sa puce et supprimez-le avec la corbeille via « Supprimer seulement “…” ».

**Je veux planifier la même recette pour deux dates différentes.**
Définissez les rappels pour la première date, réglez ensuite la seconde et touchez de nouveau « Définir les rappels » : l’app demande si le nouveau plan doit remplacer l’existant ou s’y **ajouter** (voir [chapitre 7](#7-instructions-de-cuisson-et-rappels)).

**Le poids total ne correspond pas.**
En général, c’est une unité que l’app ne connaît pas — le champ d’unité affiche alors un **triangle d’avertissement** — ou un ingrédient sans unité. Vérifiez les ingrédients sous « Modifier » et choisissez l’unité dans le menu. Si elle n’y figure pas, créez-la dans *Réglages → Recettes → Unités personnalisées* (voir [chapitre 15](#15-unités-quantités-et-tailles-de-portion)).

**Un ingrédient manque sur la liste de courses.**
L’eau, le sel et tout ce que l’on prépare soi-même (levain chef, levain, poolish, biga) sont volontairement omis — dans toutes les langues —, de même que les ingrédients sans unité ou sans quantité. Voir [chapitre 13](#13-liste-de-courses).

**Les quantités de la liste de courses ne correspondent pas à la recette.**
La liste reprend la taille de portion ou le poids de pâte réglés dans la recette — la feuille « Liste de courses » affiche le facteur en haut. Changez-le là avant de mettre les ingrédients sur la liste.

**Un terme technique est mal traduit.**
Les termes de boulangerie comme Brühstück ou Anstellgut sont traduits par un glossaire dans l’app (voir [chapitre 5](#5-base-de-recettes)). Si vous rencontrez malgré tout une traduction fausse, rouvrez la recette une fois : une traduction plus ancienne sans le mot du glossaire est refaite. Si l’erreur persiste, signalez le mot — il entrera dans le glossaire.

**Un ingrédient manque dans « Total des ingrédients ».**
L’eau n’y figure pas, ni les ingrédients qui sont eux-mêmes le produit d’un composant (« levain » comme ingrédient de la pâte principale, par exemple), afin que les quantités ne soient pas comptées deux fois. Ils figurent au complet dans la liste des composants en dessous.

**Une étape commence à un moment invraisemblable.**
Vérifiez les numéros d’étape : les étapes décimales (2.1, 2.2) se déroulent en parallèle, les nombres entiers se succèdent. Un « 3 » saisi par erreur au lieu de « 2.2 » allonge considérablement la durée totale.

**L’import depuis des images ne reconnaît presque rien.**
Photographiez droit, avec un bon éclairage, une page par image et sans ombres marquées. La reconnaissance est optimisée pour une mise en page à deux colonnes avec exemple de planification. Avec une source inadaptée, la saisie manuelle est plus rapide.

**La traduction échoue.**
La traduction utilise la traduction sur appareil d’Apple. La première fois, iOS doit fournir le pack linguistique — une connexion internet peut être nécessaire. Réessayez plus tard ou revenez à la langue d’origine.

---

## 18. Limitations connues

- **Les recettes de la base ne sont modifiables que par leur auteur** (ou un administrateur). Une fois téléversées, la version sur l’appareil et celle de la base sont deux recettes distinctes ; les modifications de l’une ne sont pas reportées sur l’autre.
- **Une recette n’est publiée qu’une seule fois.** Ensuite, vous modifiez la version publiée dans la base de recettes, pas sous « Mes recettes ».
- **Sans connexion, la qualité d’auteur est liée à l’appareil.** Une recette publiée depuis l’iPhone ne peut être modifiée sur l’iPad que si les deux appareils sont connectés au même compte Apple.
- **La suppression du compte laisse les recettes publiées dans la base.** Elles n’appartiennent plus à aucun compte et ne peuvent être retirées que par un administrateur.
- **La pause de cuisson, le début et la fin de journée** ne décalent aucune étape. L’app contrôle le plan par rapport à eux et vous avertit. Si une étape tombe la nuit, elle propose un autre horaire pour l’ensemble du plan (voir [chapitre 7](#7-instructions-de-cuisson-et-rappels)) ; elle n’allonge ni ne raccourcit les étapes une à une.
- **Les plans définis avant cette mise à jour** ne portent pas encore d’identifiant de plan et comptent ensemble comme un seul plan par recette. Le prochain « Définir les rappels » avec « Remplacer le plan existant » remet de l’ordre.
- **Si vous modifiez une recette après l’avoir planifiée** (étapes, durées), le plan déjà défini reste inchangé — les étapes planifiées sont un instantané. « Étapes planifiées » affiche alors en haut un avis « … a été modifiée depuis la planification » avec le bouton **Replanifier**, qui ouvre la recette. Seules les étapes ajoutées à la recette après coup ne sont pas détectées.
- **Les ingrédients d’un rappel** sont figés au moment où les rappels sont définis. Si vous modifiez ensuite les ingrédients ou le nombre de portions, le rappel continue d’afficher les anciennes quantités ; le symbole i dans « Étapes planifiées », lui, lit toujours l’état actuel de la recette, mais le convertit à la taille de portion du plan. Les rappels définis avant cette mise à jour ne contiennent pas encore d’ingrédients — il suffit de planifier une nouvelle fois.
- Les étapes planifiées sont rattachées aux recettes par le **nom de la recette**. Deux de vos recettes portant un nom identique ou très proche peuvent se mélanger pour l’image et le décalage — donnez-leur des noms distincts.
- **Les rappels n’atteignent l’Apple Watch que depuis un iPhone.** Ils sont créés sur l’appareil où vous touchez « Définir les rappels », et un iPad n’est pas jumelé à la montre. Un plan existant ne peut pas être déplacé vers un autre appareil — il faut le redéfinir sur place.
- **L’import depuis des images** lit des pages de livres de cuisine, des fiches recettes, des impressions web et des pages de blogs de boulangerie à deux colonnes avec exemple de planification. Ce qui en ressort dépend toutefois de la reconnaissance de texte de l’appareil : le même fichier peut donner moins de lignes sur un iPhone que sur un Mac, et avec les recettes web utilisant des puces numérotées gris clair, des paragraphes entiers manquent parfois. Vérifiez donc toujours les étapes dans le formulaire avant d’enregistrer.
- **L’import depuis une page web** ne lit que ce qu’une page livre à une app sans connexion. Les pages derrière un mur payant, une connexion ou un consentement obligatoire aux cookies, ainsi que les sites qui bloquent la récupération par les apps, ne peuvent pas être lus. Sans l’IA cloud et sans Apple Intelligence, seules les données de recette structurées de la page sont reprises ; pré-pâte et pâte principale se retrouvent alors souvent dans un même composant. Si une page ne charge sa recette qu’après coup (« aucune recette trouvée » alors que vous la voyez), sélectionnez la recette sur la page, copiez-la et utilisez **Importer une recette depuis un texte**.
- **Les unités personnalisées apparaissent dans toutes les langues telles que vous les avez créées.** Seules les unités fournies sont traduites.
- **Une liste de courses garde la langue dans laquelle elle a été créée.** Si vous changez ensuite la langue de l’app, les listes existantes restent dans l’ancienne ; les nouvelles sont créées dans la nouvelle.
- **Les auteurs bloqués** ne sont masqués que sur l’appareil concerné ; sur un deuxième appareil, ils réapparaissent. Une recette **signalée** est en revanche invisible pour tous jusqu’à ce qu’un administrateur la réaffiche — pour vous aussi, et même si vous effacez le signalement dans *Réglages → Modération*.
- **Les unités personnalisées ne valent que sur l’appareil où vous les avez créées.** Elles ne sont pas synchronisées via iCloud. Une recette utilisant une telle unité affiche le triangle d’avertissement sur un autre appareil jusqu’à ce que vous l’y créiez également.

---

## 19. BakePlanner sur Android

BakePlanner existe aussi pour les téléphones et tablettes Android. Recettes, planification, calculateurs, historique de cuisson, listes de courses et base de recettes publique sont les mêmes, et ce manuel vaut pour les deux versions : notions, déroulements et boutons portent les mêmes noms sur Android. L’interface suit les habitudes d’Android — en haut à droite se trouve **Plus (⋯)**, et les pages de recette ont **Plus d’actions**, là où l’iPhone montre des boutons séparés. Ce chapitre indique ce qui diffère ou manque sur Android. État : version Android 2.4. Un manuel propre à la version Android se trouve sur le site : [BakePlanner pour Android – Manuel de l’utilisateur](android-manual-fr.html).

### Données, sauvegarde et changement d’appareil

- **Tout reste sur l’appareil.** Vos recettes, étapes planifiées, listes de courses, historique de cuisson et journal du levain chef sont enregistrés sur l’appareil Android. Il n’y a **aucune synchronisation** avec d’autres appareils — ni avec un second appareil Android, ni avec un iPhone. La sauvegarde automatique d’Android dans Google Drive est elle aussi désactivée pour BakePlanner, car elle est limitée à 25 Mo et échouerait en silence avec les photos.
- **Sauvegardez donc vous-même :** **Recettes → Plus (⋯) → Exporter des recettes**, **Tout sélectionner**, interrupteur **Avec l’historique de cuisson, le journal du levain et la réserve** activé, **Exporter** — puis placez le fichier dans Google Drive, dans un e-mail ou sur votre ordinateur (voir [chapitre 14](#14-réglages)). Sur le nouvel appareil : **Plus (⋯) → Importer des recettes**.
- **Le passage entre iPhone et Android** se fait par le même fichier dans les deux sens. Ce qui ne suit pas : les plans et rappels en cours (replanifiez sur le nouvel appareil), les unités personnalisées (à recréer) et les réglages ; la réserve suit – les articles que la réserve du nouvel appareil n’a pas encore par leur nom sont ajoutés.
- **Les photos** de la recette et de l’historique de cuisson sont réduites à la taille de l’écran sur Android dès leur sélection, pas seulement dans le fichier de sauvegarde.
- **Base de recettes et compte** sont les mêmes que sur l’iPhone. **Se connecter avec Apple** ouvre la connexion Apple dans le navigateur puis revient dans l’app ; une recette publiée depuis l’iPhone peut ainsi être modifiée aussi depuis l’appareil Android.
- **BakePlanner Pro sur Android** est un achat distinct via Google Play. Il comprend les fonctions Pro qu’Android propose ; un achat sur l’iPhone n’y vaut pas, et inversement. Détails dans le [manuel Android](android-manual-fr.html).

### Interface

- Les cinq onglets **Recettes**, **Listes de courses**, **Historique de cuisson**, **Timeline** et **Réserve** sont les mêmes qu’au [chapitre 4](#4-la-barre-donglets), de même que **Plus (⋯) → Calculatrices** dans la liste des recettes ; sur Android, l’onglet Listes de courses s’appelle simplement **Courses**. Dans l’onglet Timeline, vous basculez en haut entre **Timeline** et **Liste** ; le **mode cuisson** se lance de là.
- Sur la page d’une de vos recettes, l’export en fichier s’appelle **Sauvegarder la recette** (sur l’iPhone « Exporter la recette ») ; **Partager la recette** produit le PDF, **Publier** la met dans la base. Les autres commandes — modifier, signaler, bloquer l’auteur, supprimer — se trouvent sous **Plus d’actions**.
- **Langue :** *Réglages → Général → Langue* ouvre le réglage Android « Langue de l’application » (à partir d’Android 13). Choisissez-y l’allemand, l’anglais ou le français ; sans choix, l’app suit la langue du système. Il n’y a pas de sélecteur de langue dans l’app elle-même.
- **Le mode sombre** suit le réglage du système ; **la taille de police** suit le réglage Android « Taille de la police ».

### Rappels, alarmes et mode cuisson

- **Les rappels** arrivent comme notifications Android intitulées « Rappel de cuisson », avec le texte de l’étape et les ingrédients du composant, et avec les actions **Terminé** et **Reporter de …** y compris la question sur les étapes suivantes — comme au [chapitre 11](#11-rappels-sur-lécran-verrouillé). L’app demande l’autorisation des notifications à la première planification ; sans elle, le plan est posé mais aucun rappel n’apparaît, et une indication mène aux réglages Android.
- **Heure de remise :** Android remet les rappels par son planificateur de tâches, pas sous forme d’alarmes. Si le téléphone reste longtemps inutilisé en économie d’énergie, un rappel peut arriver quelques minutes plus tard que prévu. Pour les étapes à la minute près, laissez le **mode cuisson** ouvert ou réglez en plus une alarme dans l’app Horloge.
- **Pas sur Android :** les vraies **alarmes** pour les étapes de four ([chapitre 7](#7-instructions-de-cuisson-et-rappels), réglage « Alarmes »), l’**activité en direct** sur l’écran verrouillé, les **widgets**, le bouton du **centre de contrôle**, **Siri**, l’**Apple Watch** et la recherche via **Spotlight**.
- Le **mode cuisson** est présent, avec **Lire à voix haute** par la synthèse vocale d’Android. S’il manque une voix dans votre langue, installez-la dans les réglages Android sous « Synthèse vocale » (Services de reconnaissance vocale Google).

### Importer des recettes

- **Depuis des photos**, Android ne lit que par l’**IA en nuage** ([chapitre 16](#16-confidentialité-modération-et-conditions-dutilisation)) ; l’app Android n’a pas de reconnaissance de texte sur l’appareil. Si vous choisissez « Uniquement sur cet appareil », l’app l’explique et l’import ne se fait pas. Avec **Prendre une photo**, vous photographiez page par page, jusqu’à dix.
- **Depuis une page web :** partagez une page depuis Chrome via **Partager → BakePlanner**, et l’import s’ouvre avec l’adresse remplie. Sans l’IA en nuage, l’app ne reprend que les données structurées de la page, et **Depuis un texte** lit alors selon des règles fixes.
- **L’image de la recette et les photos de cuisson** viennent des fichiers de l’appareil ou directement de l’appareil photo.

### Ce qui manque sur Android

| Fonction | Manuel | Sur Android |
|----------|--------|-------------|
| Synchronisation iCloud entre appareils | [chapitre 2](#2-configuration-requise) | Pas de synchronisation ; fichier de sauvegarde (ci-dessus) |
| Traduction automatique des recettes publiques, menu « Traduire la recette » | [chapitre 5](#5-base-de-recettes) | Manque. La liste montre une traduction enregistrée dans la langue de l’app, sinon la langue d’origine |
| Alarmes pour les étapes de four | [chapitre 7](#7-instructions-de-cuisson-et-rappels) | Manque ; rappels comme ci-dessus |
| Feuille de la journée de cuisson en PDF | [chapitre 10](#10-étapes-planifiées-liste-et-timeline) | Manque |
| Étapes dans le calendrier, liste de courses vers Rappels | [chapitre 10](#10-étapes-planifiées-liste-et-timeline), [13](#13-liste-de-courses) | Manque |
| Activité en direct, widgets, centre de contrôle, Siri, Spotlight, Apple Watch | [chapitre 10](#10-étapes-planifiées-liste-et-timeline), [11](#11-rappels-sur-lécran-verrouillé) | Non prévu |
| Réglages « Publier les nouvelles recettes », « Utiliser la vue détaillée », « Traduire automatiquement les recettes publiques », « Activité en direct », « Alarmes » | [chapitre 14](#14-réglages) | Manquent. Les nouvelles recettes sont d’abord privées et vont dans la base via **Publier** sur la page de la recette |
| Profils de four (Réglages → Fours) | [chapitre 14](#14-réglages) | Disponibles : section **Fours** avec « Planification avec », l’éditeur de four et « Ajouter un four » ; dans la feuille de planification et pour la journée de cuisson le choix « Four » et l’interrupteur « Chaleur tournante », en mode cuisson la ligne « Thermostat sur … ». La recette ne mémorise pas le four ; celui des réglages est toujours prérempli |
| Mode cuisson mains libres (micro dans le mode cuisson) | [chapitre 7](#7-instructions-de-cuisson-et-rappels) | Manque ; la lecture à voix haute est disponible |
| Signal sonore en mode cuisson au début d’une étape | [chapitre 7](#7-instructions-de-cuisson-et-rappels) | Manque ; le rappel arrive |
| Diagramme du levain (journal → Diagramme) | [chapitre 9](#9-modifier-une-recette) | Manque ; l’estimation de maturation du journal est disponible |
| Vérifier l’agenda en planifiant | [chapitre 14](#14-réglages) | Manque |
| Historique à partir de photos | [chapitre 12](#12-historique-de-cuisson) | Disponible via le symbole photo de l’historique, avec une différence : Android ne propose la recette que d’après le **titre ou la description de la photo**, pas d’après la ressemblance avec l’image de la recette. Le nom de la recette doit donc figurer dans la photo (Google Photos → Infos → Description) ; Android lit date et titre dans les fichiers JPEG |
| BakePlanner Pro | [chapitre 14](#14-réglages) | Achat distinct via Google Play, sans widgets, Live Activity, livre de l’année, mode cuisson mains libres, diagramme du levain et contrôle du calendrier, qu’Android n’a pas |
| Créer une recette en pourcentages boulanger | [chapitre 8](#8-créer-une-nouvelle-recette) | Disponible : **+ → En pourcentages boulanger** avec nom de recette, farine totale ou poids de pâte, composants et ingrédients en pourcentage ; **Suivant** ouvre l’éditeur de recette avec les grammes |
| Statistiques de l’historique de cuisson | [chapitre 12](#12-historique-de-cuisson) | Disponible : **Historique de cuisson → Affichage → Statistiques** avec les mêmes chiffres et sections que sur l’iPhone ; les graphiques sont de simples barres et points sans légende d’axe. Le **livre de l’année de cuisson** manque encore |
| Planifier une journée de cuisson (Plus → Planifier une journée de cuisson) | [chapitre 10](#10-étapes-planifiées-liste-et-timeline) | Disponible : **Plus (⋯) → Planifier une journée de cuisson** avec sélection des recettes, heure souhaitée, fours, « Calculer la journée de cuisson », remarques par pain (nuit, travail manuel, four, réserve) et « Tout planifier » ; les lignes affichent les remarques en texte, sans symboles |
| Réserve (onglet Réserve, tailles d’emballage sur la liste de courses, reprise depuis la liste de courses avec la feuille « Acheté », comparaison avec les recettes, déduction sur la liste de courses, réservations par les plans avec déduction à la fin du plan, rappel avant la date limite, collection « Écouler la réserve ») | [chapitre 13](#13-liste-de-courses) | Disponible : l’onglet **Réserve** avec articles, dates limites et suggestions tirées des recettes, tailles d’emballage sur la liste de courses, **Acheté** pour toute la liste (bouton en haut) ou une ligne (dans **Modifier la quantité** → **Mettre dans la réserve**), carte Réserve sur la page de recette, **Déduire la réserve**, réservations par les plans avec déduction à la fin du plan et **Dernières déductions** avec annulation ; la sauvegarde emporte la réserve. Manquent : rappel avant la date limite et « Déduire de la réserve ? » après une cuisson sans plan |
| Facettes, collections prédéfinies et personnelles, « Prêt pour » dans la liste des recettes | [chapitre 6](#6-mes-recettes) | Disponible : les puces de collections au-dessus de la liste (« Pour demain matin », « Pain rapide », « Levain pur », « Pas cuit depuis longtemps », « Favoris », avec une réserve aussi « Depuis la réserve » et « Écouler la réserve »), les facettes, « Peu de travail », « Prêt pour » avec l’heure de départ par recette et les collections personnelles dans la feuille **Filtre …** du menu de notation (★) au lieu du menu de filtre ; les collections personnelles s’y enregistrent, se renomment et se suppriment (ou par un appui long sur la puce) |
| Traduction des ingrédients des listes de courses | [chapitre 13](#13-liste-de-courses) | Non prévu |

### Prérequis

| Point | Valeur |
|-------|--------|
| Android | 9.0 ou ultérieur ; langue de l’app séparée de celle du système à partir d’Android 13 |
| Source | Google Play (actuellement en test fermé) |
| Taille | Environ 55–60 Mo à télécharger, environ 190 Mo installés — l’app embarque son propre environnement d’exécution |
| Autorisations | Notifications (rappels), appareil photo (images de recette, photos de cuisson, import depuis des photos), Internet (base de recettes, IA en nuage, import depuis des pages web) |
