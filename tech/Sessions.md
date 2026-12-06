---
layout: page
title: Sessions de travail, modes
---

Les **modes** selon lesquels peut se dérouler une session de travail d'un utilisateur pour une _application_ donnée dépendent de deux facteurs:
- Internet accessible ou non,
- Droit à stocker des informations localement sur un terminal déclaré _de confiance_.

### Mode normal _synchronisé_
Internet est accessible et le terminal est de confiance.

Une base locale _Cache_ de nom `app-userId` existe pour chaque utilisateur `userId` ayant ouvert l'application `app`:
- elle mémorise des documents, des collections, et quelques autres données.
- elle maintient à jour certains documents / collections, afin qu'ils reflètent au plus tôt leurs évolutions _notifiées par les services cloud_.
- les données sont cryptées par la clé K de l'utilisateur, indéchiffrables pour tout autre.

### Mode _avion_
Le terminal est de confiance mais Internet n'est pas accessible (du moins déclaré comme tel).

La session après avoir authentifié l'utilisateur dispose de sa clé K et peut utiliser la base locale _Cache_ pour y **lire** les documents et collections qui y sont présents:
- leur mise à jour n'est pas possible.
- des _notes textuelles_ et des _fichiers_ peuvent toutefois y être stockés et retrouvés plus tard au cours d'une session _synchronisée_ (mais ne sont pas accessibles depuis d'autres terminaux).

Documents et collections n'y sont trouvés que pour autant qu'une session en mode _synchronisé_ ayant été ouverte antérieurement sur ce terminal les y ai stockés: ils sont disponible en mode _avion_ dans l'état laissé à la fin de celle-ci.

### Mode _incognito_
Internet est accessible mais le terminal n'est pas de _confiance_: la base locale _Cache_ n'existe pas (ou du moins non recherchée et ignorée).

Les documents et collections sont obtenus à la demande depuis les _services cloud_.

### Mode _calculette_ accessible sans authentification
Sans Internet ni accès aux documents et collections, l'application est très limitée, au plus pouvant afficher quelques informations d'aide inscrite dans le logiciel de l'application et effectuer quelques calculs depuis uniquement des données saisies interactivement (ce qui dépend de ce que l'application a implémenté).

### Avant authentification
**Une _session_ débute après authentification de l'utilisateur.**

Avant, hors session, un utilisateur anonyme peut accéder à quelques informations:
- S'il a accès à Internet sur l'accessibilité de services cloud pour une organisation donnée.
- sinon en mode _calculette_ il dispose des informations:
  - sur la page d'à propos: que fait l'application, comment y obtenir un compte...
  - sur les pages d'aides, des informations distribuées localement avec le logiciel de l'application ayant des liens sur une information / aide en ligne accessible seulement si l'accès Internet est disponible.

# Base locale _Cache_
Elle héberge les données suivantes.

### Options
Un enregistrement conservant les dernières options choisies en cours de session par l'utilisateur afin de les proposer par défaut ultérieurement.

### Préférences
Des enregistrements (identifiés par un nom donné par l'utilisateur) mémorisent les préférences d'affichage / comportement de l'application que l'utilisateur a saisi et décidé de conserver.

### Documents et collections _accessibles en mode avion_
Certaines classes de documents et de collections sont déclarées par l'application comme étant accessibles en mode _avion_:
- en début de session ils sont _synchronisés_ leur état connu en _Cache_ est mis à jour depuis les _services cloud_: un _abonnement_ étant déclaré pour eux, toute notification de changement reçue depuis les services donne lieu à la synchronisation de leur état, en mémoire de la session et en _Cache_, et ce jusqu'à la fin de la session.
- les autres _documents et collections_ non déclarés accessibles en mode avion, sont chargés depuis les _services cloud_ à première demande puis maintenus synchronisés à jour en mémoire de la session jusqu'à sa fin (mais ne sont pas stockés en _Cache_).

### Fichiers
Les documents peuvent avoir des fichiers attachés qui par défaut ne sont pas synchronisés en _Cache_.

L'utilisateur peut marquer certains d'entre eux pour être synchronisés, si la classe de leur document est marquée accessible en mode _avion_. Pour chaque fichier:
- en début de session il est obtenu du service cloud s'il n'est pas à jour et stocké en _Cache_: il sera maintenu à jour jusqu'à la fin de la session.
- en cours de session d'autres fichiers peuvent être marqués par l'utilisateur pour être accessibles en mode _avion_ (la _marque_ pouvant être effacée).
- ce choix ne vaut **QUE** pour ce terminal, pas pour les autres, chacun pouvant avoir des capacités de stockage très différentes (un _giga_ pour un mobile, un _tera_ pour un PC ...) .

### Notes textuelles et fichiers autonomes
L'utilisateur peut stocker en _Cache_ des notes textuelles et des fichiers à qui il a donné un nom.
- ces notes et fichiers NE SONT PAS communiqués aux _services cloud_ et ne sont disponibles que sur CE terminal.
- elles disparaissent si la _Cache_ est réinitialisée.

# Rôles et _périmètres_ de synchronisation
Pour une application donnée, un _credential_ définit un droit d'accès:
- `svc`: pour un des _services cloud_ que l'application a fixé,
- `org`: pour une organisation donnée,
- `docCl` : pour un document (réel ou virtuel) de classe donnée,
- `docPk`: ayant une clé primaire donnée.

Par exemple: `AS2/demo/Auteur/sh(Zola)`

## Périmètres de synchronisation
Un **périmètre** est toujours relatif à un couple `svc org` et est stocké dans le _DocStore_ correspondant.

Pour chaque couple `svc org` pour lesquels il existe un credential, la logique de l'application calcule depuis chaque credential de 0 à N **périmètres** de documents, chacun ayant:
- `id` : l'identifiant est fondé sur le credential source. 
  - Si depuis un credential depuis _Auteur_ (`docCl`) pour une primary key `sh(Zola)`, plus d'un périmètre sont générés, l'application les qualifie par des ID `Auteur@code1/sh(Zola)`, `Auteur@code2/sh(Zola)` ... pour les différencier.
  - s'il n'y en a qu'un `@...` est omis.
- `role`: un code qui correspond à sa _nature / fonctionnalité_ (et un libellé traduit).
- `plane`: un flag indiquant si les documents de ce périmètre sont consultables en mode _avion_.
- `defs`: une **liste** de définitions d'abonnements, chaque terme étant de la forme:
  - soit `classe`
  - soit `classe/pk`
  - soit `classe/collection/pk`

> Pour un credential `docCl docPk` sont des propriétés immuables, en conséquence ils produiront toujours la même liste de périmètres. Pour une session donnée, la liste des credentials peut changer en cours de session, ce qui changera la liste des `IDs` des périmètres gérés (pas le contenu de chacun).

L'application ne génère des périmètres que depuis certaines classes de credentials (pas de tous). C'est une méthode spécifique de chaque sous-classe applicative de _credential_ qui génère le ou les périmètres correspondants en retournant une liste de quadruplets `[id, role, plane, defs]`.

## Rôles
Un rôle peut être considéré comme une _grande fonctionnalité_ de l'application. Un _service_ `Boutique` peut par exemple avoir des rôles `vente, comptabilité, stock, RH`.

En scannant la liste des périmètres générés depuis les _credentials_ d'un utilisateur on obtient la liste des couples `[org role]` depuis lesquels des _groupes de documents synchronisés_ peuvent être obtenus.
- un utilisateur pourrait ainsi avoir des rôles _stock_ et _ventes_ pour une boutique B1, mais seulement un rôle _comptabilité_ pour B2.

> La connaissance des _roles_ que peut tenir un utilisateur a une influence directe sur les possibilités proposées par l'interface graphique: par exemple le UI ne proposera pas de _liens / boutons / pages_ associés aux fonctionnalités _comptables_ pour une boutique pour laquelle l'utilisateur n'a pas les credentials requis. 

### Liste _potentielle_ versus _effective_ de couples `[org, role]`
De l'ensemble des périmètres calculés on obtient un ensemble de couples `org role` (qu'il est possible de proposer à l'écran par exemple par organisation donnant la liste des rôles associés).

Pour une session donnée, possiblement en évolution au cours de la session, l'utilisateur peut déclarer une liste _effective_ de couples `org role`, sous liste de la liste _potentielle_.

Bien que pouvant potentiellement accéder à plusieurs boutiques B1, B2, B3 aux fonctionnalités _vente comptabilité_, l'utilisateur _peut_ par exemple restreindre sa session courante à _comptabilité de B2_ simplement parce qu'à cet instant c'est sa préoccupation. Se faisant,
- son interface ne lui montrera pas les pages / liens / options de menu des autres fonctionnalités (ni des autres organisations),
- seuls les documents des périmètres ayant un de ces couples seront accessibles et synchronisés ce qui va réduire à la fois les temps de chargement et de calcul _cloud_, rendre la session plus légère et plus fluide et moins consommatrice de ressources.

## _Options_
Au cours d'une session un enregistrement `options` détient:
- les listes _potentielle_ et _effective_ des couples `[org, role]` accessibles: seule la liste _effective_ peut être éditée.
- le code / nom de la _préférence_ d'affichage / comportement de l'interface, le code _default_ pouvant être utilisé pour appliquer toutes les valeurs / choix par défaut.

L'enregistrement `options`:
- est présent en mémoire d'une session,
- le dernier état utilisé est sauvegardé dans la _Safe Box_ de l'utilisateur, s'il le souhaite, en modes _synchronisé / incognito_,
- le dernier état utilisé sur un terminal est sauvegardé, s'il le souhaite, en _Cache_ de l'utilisateur en modes _synchronisé / avion_.

**Options selon les différents modes:**
- en mode _incognito_, `options` est obtenu de la _Safe Box_.
- en mode _avion_, `options` est obtenu de _Cache_.
- en mode _synchronisé_, `options` est obtenu par fusion des enregistrement obtenus de _Cache_ et de _Safe Box_, l'état fusionné est sauvegardé en _Cache_ à l'ouverture de la session.

**Règles de _fusion_:**
- la liste _potentielle_ étant calculée depuis les credentials depuis _Safe Box_ n'est pas éditable, celle de _Cache_ est ignorée.
- si la liste _effective_ en _Cache_ existe, elle est préférée à celles de _Safe Box_: elle est _normalisée_, les couples `[org, role]` absents de la liste potentielle sont supprimés de la liste _effective_.

# Synchronisation des _périmètres_ dans une session
La liste des périmètres est calculée depuis les _credentials_ obtenus de la _Safe Box_ : toutefois en mode _avion_ elle est lue de _Cache_.
- en session _synchronisée_ cette liste est sauvegardée en _Cache_ afin d'être rendue disponible en mode _avion_ sur ce terminal.

### État d'une définition en _DocStore_
L'état de chaque _définition_ est enregistré en _DocStore_ dans un item unique par définition. Les propriétés sont les suivantes:
- `sat`: _service assertion time_. La plus récente synchronisation effectuée sur cette définition a eu lieu lors d'une opération de date-heure `dh` qui est inscrite en tant que `sat`. A cette date-heure `sat` le service affirme que le document / collection avait bien la version `sv` et que le contenu a été transmis en résultat (si la session n'en détenait qu'une version antérieure ou pas du tout).
- `sv`: version du document / collection détenue par le service à la date-heure `sat`.
- `lat`: date-heure sat du document / collection lors de la dernière sauvegarde locale en Cache.
- `lv`: version du document / collection sv lors de la dernière sauvegarde locale en Cache.
- `syncSt`: propriété fugitive au cours d'une synchronisation:
  - 0: ne fait pas l'objet d'une requête de synchronisation,
  - 1: fait l'objet d'une requête de synchronisation en queue, 
  - 2: fait l'objet d'une requête de synchronisation qui a été postée mais n'est pas encore revenu.

### `fetch` : état d'un périmètre en _DocStore_
- **inactif**: le périmètre n'est PAS enregistré en _DocStore_, il n'a jamais fait l'objet d'une demande `fetch`.
- **actif**: dès qu'un périmètre fait l'objet d'une demande `fetch`,
  - il devient _actif_,
  - il est enregistré en _DocStore_ avec une propriété `lastSync` à 0.
  - _sauf en mode avion_, la session régénère la liste des abonnements aux documents / collections pour tenir compte de ceux qui n'étaient pas abonnés et nouvellement requis.
  - _sauf en mode incognito_, ses définitions sont chargées depuis Cache: ainsi le _DocStore_ possède déjà chargé, tout ou partie de ses documents et collections, mais dans un état possiblement retardé et à vérifier.
  - _sauf en mode avion_, tous les documents / collections font l'objet d'une demande de _synchronisation_.

Une _synchronisation_ prend du temps: pour un périmètre donné, elle peut faire l'objet de plus d'une requête, ce qui fait que **l'état** d'un périmètre ne peut être connu qu'à l'issue des requêtes successives, et non immédiatement après le `fetch`.

### `listen`: attente qu'un périmètre soit _synchronisé_
Quand la session effectue un fetch sur un (ou des) périmètres, les documents / collections de chaque périmètre sont certes _techniquement_ présents en mémoire mais,
- possiblement vide de données,
- quand données il y a, potentiellement retardées, et de ce fait plus ou moins incohérentes entre elles.

Pour qu'un périmètre soit raisonnablement _affichable / interprétable_, la session effectue un appel `listen` qui reste bloqué jusqu'à ce que tous les documents / collections du périmètre aient été a minima synchronisé une fois. Le retour d'un `listen` est la `lastSync` du périmètre: 
- c'est la plus petite des valeurs des sat des documents / collections du périmètre:
  - le périmètre a subi une synchronisation _complète_ de **toutes ses définitions** à cette date-heure (même si certains de ses documents / collections peuvent avoir été synchronisés après).

> Quand `lastSync` est non 0, le périmètre a été synchronisé en totalité au moins une fois.

#### _Watch_ d'un périmètre
Le `listen` sur un périmètre a un argument _optionnel_ `lastTime`:
- le `listen` ne rendra le `lastSync` du périmètre **que quand cette valeur sera postérieure à `lastTime`**.
- en rappelant indéfiniment `listen` en lui présentant en argument comme `lastTime` le `lastSync` retourné la fois précédente, on réalise un **Watcher** qui peut effectuer un traitement à chaque mise à jour d'un document / collection du périmètre.
- ces changements peuvent avoir pour origine indifféremment, soit la session elle-même, soit une autre session, soit même un traitement asynchrone périodique du service.

## Cycle de vie des périmètres au cours d'une session
Le contenu d'un périmètre est généré par une méthode de l'application à partir de chaque _credential_ de l'utilisateur.

Un périmètre peut être déclaré _avion_:
- en mode _synchronisé_ il fera l'objet en début de session d'un `fetch` (avant toute demande) pour autant que son couple `org role` fasse partie des options: l'objectif est de _pré-charger en Cache_ toutes les données utilisables en mode _avion_ et de lancer une synchronisation au plus tôt de celles-ci.
- dans les autres modes la session attend les demandes de `fetch` provenant de l'interface avec l'utilisateur sans préchargement en début de session.

Si la liste des périmètres est calculée avant d'ouvrir une session, elle peut aussi être recalculée en cours de session si la liste des _credentials_ change. 
- des périmètres peuvent être _ajoutés_ par rapport à la liste actuelle et donner lieu à modification d'abonnement et à des demandes de synchronisation.
- des périmètres peuvent être _supprimés_: toutefois les documents / collections devenus _inutiles_ ne sont pas purgés de _Cache_. 
  - ils pourraient être ultérieurement être redemandés,
  - au pire ils finiront par disparaître par _obsolescence_ en ayant une date d'assertion trop vieille.

La mémoire de la session et le _Cache_ sont en conséquence plus ou moins chargés selon l'historique des sessions exécutées sur le terminal:
- l'état de la mémoire de la session peut être affiché sur demande en cours de session.
- HORS session, le _volume utile_ de chaque _Cache_ des utilisateurs ayant déclaré ce terminal de confiance est calculable. Ceux-ci sont censés se connaître et avoir confiance entre eux:
  - ils peuvent supprimer des bases quand ils jugent que le volume occupé sur le terminal est excessif, ce qui ne détruit aucun document, ceux-ci étant toujours disponibles dans le _services cloud_
  - ils ne peuvent en aucune façon accéder aux contenus (cryptés).
- en cours de session, l'utilisateur peut afficher, outre le volume total, un état détaillé du la _Cache_ par périmètre.

## Classes de périmètres et périmètres
Une classe de périmètres est définie,
- `svc`: pour un service donné,
- `id`: par un code identifiant relatif à svc,
- `creds`: liste des credentials requis donné par une liste de couple docCl/$0
  - `docCl`:  est le nom de la classe de documents contrôlée par le credential,
  - `$0`: est la valeur de la pk correspondante (la cas échéant une valeur explicite comme `1`).
- `defs`: par une **liste** de définitions dont chaque terme est de la forme:
  - soit `docCl`: tous les documents de cette classe.
  - soit `docCl/$0` : LE document de classe `docCl` et de pk `$0`.
  - soit `docCl/colName/$1` : tous les documents de classe `docCl` dont la propriété `colName` vaut `$1`.

`defs` apparaît comme un _template_ de définitions où S1 S2 ... peuvent être substitués par des valeurs effectives lors de l'instantiation d'un périmètre de cette classe.
- à noter que pour chaque définition seul le dernier terme _peut_ être de la forme `$i` (mais peut être une constante explicite aussi)

### Périmètre: instance d'une classe de périmètre
La création d'un périmètre se fait en citant:
- `svc id`: l'identifiant de sa classe.
- `org`: l'organisation pour laquelle le périmètre est créé.
- `[s0 s1 ...]`: les valeurs qui viennent se substituer aux `$0 $1 ...` dans `defs` (et dans `creds`).

Les credentials effectifs pour l'organisation citée sont recherchés: leur `credId` est listé dans l'instance du périmètre quand ils ont tous été trouvés, sinon le périmètre n'est pas instancié par défaut de credential.

# Initialisation d'une session

## Authentification et choix d'options
Le choix du mode est fait AVANT authentification, en cochant / décochant les cases _accès à Internet_ et _accès à la mémoire locale du terminal_: dans un _browser_ cette mémoire persistante est cantonnée dans l'espace dédié au _domaine_ du site hébergeant l'application (et d'accès direct difficile, mais quoi qu'il en soit crypté).

**Après authentification**, un choix est proposé si le terminal est considéré de confiance et que l'accès à Internet n'a pas été décoché:
- **mode _sync_ sans reset** de la base _Cache_: coché par défaut.
- **mode _sync_ AVEC reset** de la base _Cache_: cocher ce choix produit une alerte et demande confirmation avant ré-initialisation du _Cache_.

Si le terminal n'est pas de confiance, le mode _incognito_ est le seul choix.

Remarque: en mode _sync_ et _incognito_ la Safe Box est en mémoire, pas en mode _avion_.

### Étape (A) _ouverture / création_ du _Cache_ de l'application
En mode _sync_ à tout moment le choix de la sélection _RESET Cache_, relance cette phase.

#### Mode _sync_
- calcul des `périmètres` depuis tous les credentials de la _Safe Box_ et mémorisation en _Cache_.
- récupération des `prefs` de la _Safe Box_ et inscription en _Cache_.
- récupération des `options` de la _Safe Box_ et inscription en _Cache_.

#### Mode _avion_
Si l'item _options_ n'existe pas en base _Cache_, c'est qu'elle vient d'être créée vide: alerte, mode impraticable faute de données et retour au _login_.
- récupération des `périmètres`, des `prefs` et des `options` depuis _Cache_.

#### Mode _incognito_
- calcul des `périmètres` depuis tous les credentials de la _Safe Box_.

#### En fin de cette étape
La mémoire de la session dispose:
- des options:
  - `[org roles]`: liste _potentielle / effective_, 
  - `pref`: dernière préférence choisie.
- des **préférences**,
- des **credentials**,
- des **périmètres** calculés depuis ces credentials,
- sauf en mode _incognito_ d'une base locale _Cache_.

### Étape (B) : sélection des options
Il est proposé à l'utilisateur d'éditer s'il le souhaite,
- la sélection effective des `[org role]` proposée,
- le choix de la préférence d'affichage / comportement proposée,
- puis de valider ses choix.

> Dans le cas le plus simple, après authentification l'utilisateur a un seul appui sur un bouton pour lancer sa session.

Depuis cette page en mode _sync_ et _incognito_ l'utilisateur peut ouvrir sa _Safe Box_ et y mener plusieurs actions. Certaines d'entre elles provoquent le retour à l'étape (B) et le ré-affichage de la sélection des options:
- suppression de credentials,
- édition d'une ou plusieurs préférences.

### Étape (C) : initialisation de la session 
Récupération depuis les credentials de la session de la liste des couples `svc org`, pour chaque couple, ouverture d'un _DocStore_.

#### En mode _sync_
L'objectif est de charger le maximum de données requises en mode _avion_ dans _Cache_ (et en _DocStore_).

De la liste des **périmètres** établie en phase (A) et des options choisies en phase (B), une liste des _périmètres à activer_ est établie et un `fetch` lancé sur celle-ci.

### Étape (D) : au cours de vie de la session
Des `fetch` / `listen` sont demandés par l'application.

Lors d'un fetch, la souscription est calculée par l'application. Pour chaque `def` les paramètres éventuels de la notification à produire (titre, texte ...) sont obtenus le cas échéant en interprétant les _options_ courantes de la session.

#### Interprétation de la liste des périmètres
De cette liste et des couples `[org role]` de `options`, le _générateur de périmètre de l'application_ obtient la liste des _defs_ des souscriptions _à abonner et synchroniser_ et pour chaque `def` définit le _message_ éventuel de la notification à produire: 
- la `docCl` détermine si oui ou non ce message est à générer,
- la personnalisation du message peut faire intervenir: a) le champ _name_ du credential associé par `docPk`, b) des flags / libellés inscrits par l'utilisateur dans ses préférences.

La _requête de souscription d'une session_ pour chaque couple `svc org` au site du service cloud qui le gère, est calculée depuis les **périmètres actif**s de la liste issue du _générateur de périmètre de l'application_.

#### Ré-interprétation en cours de session (sauf _mode avion_)
Deux catégories d'événements peuvent rendre obsolète la liste des périmètres et contraindre à la régénérer:
- l'apparition de nouveaux _credentials_, voire l'auto-révocation par l'utilisateur d'un de ses credentials, voire enfin la détection suite à une arrivée de notification qu'un credential a été supprimé par le service cloud.
- l'éditions des _options_ par l'utilisateur.
  - la liste des organisations peut être réduite / étendue ce qui a un impact sur les menus de choix des organisations.
  - le fait de cocher / décocher un couple `[org role]` dans _options_ influe sur la génération de la liste des périmètres à générer.

Sur détection de ces situations, la liste des credentials est régénérée et si elle a changé par rapport à celle en cours,
- une nouvelle souscription est émise,
- une synchronisation est lancée pour les périmètres ajoutés.
- les documents et collections des périmètres qui étaient actifs et ne sont plus requis sont conservés,
  - des vues peuvent continuer à les afficher,
  - leur synchronisation est toutefois suspendue.

### Étape (D) : clôture de la session
Pour le mode _avion_ il n'y a rien de particulier à faire.

Dans les autres modes il faut basculer les souscriptions vers celles qui sont à activer ou rester actives _hors ligne_.

L'utilisateur _peut_ fixer à cette occasion des **options de clôture**:
- ne plus émettre que certaines des notifications (ou aucune),
- fixer certains messages ...

Le _générateur de périmètre de l'application_ est invoqué à nouveau avec l'option _clôture_ pour définir les _messages_ des notifications qui restent à produire après la fermeture de la session et en particulier le texte des _messages_.

Pour chaque couple `svc org` la souscription régénérée (ou supprimée) est émise au service cloud en charge.
