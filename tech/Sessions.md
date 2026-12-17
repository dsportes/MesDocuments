---
layout: page
title: Sessions de travail, modes
---

Les **modes** selon lesquels peut se dérouler une session de travail d'un utilisateur pour une _application_ donnée dépendent de deux facteurs:
- Internet accessible ou non,
- Droit à stocker des informations localement sur un terminal déclaré _de confiance_.

### Mode normal _synchronisé_
Internet est accessible et le terminal est de confiance.

Une base locale _cache_ de nom `app-userId` existe pour chaque utilisateur `userId` ayant ouvert l'application `app`:
- elle mémorise des documents, des collections, et quelques autres données.
- elle maintient à jour certains documents / collections, afin qu'ils reflètent au plus tôt leurs évolutions _notifiées par les services cloud_.
- les données sont cryptées par la clé K de l'utilisateur, indéchiffrables pour tout autre.

### Mode _avion_
Le terminal est de confiance mais Internet n'est pas accessible (du moins déclaré comme tel).

La session après avoir authentifié l'utilisateur dispose de sa clé K et peut utiliser la base locale _cache_ pour y **lire** les documents et collections qui y sont présents:
- leur mise à jour n'est pas possible.
- des _notes textuelles_ et des _fichiers_ peuvent toutefois y être stockés et retrouvés plus tard au cours d'une session _synchronisée_ (mais ne sont pas accessibles depuis d'autres terminaux).

Documents et collections n'y sont trouvés que pour autant qu'une session en mode _synchronisé_ ayant été ouverte antérieurement sur ce terminal les y ai stockés: ils sont disponible en mode _avion_ dans l'état laissé à la fin de celle-ci.

### Mode _incognito_
Internet est accessible mais le terminal n'est pas de _confiance_: la base locale _cache_ n'existe pas (du moins non recherchée).

Les documents et collections sont obtenus à la demande depuis les _services cloud_.

### Mode _calculette_ accessible sans authentification
Sans Internet ni accès aux documents et collections, l'application est très limitée, au plus pouvant afficher quelques informations d'aide inscrite dans le logiciel de l'application et effectuer quelques calculs depuis uniquement des données saisies interactivement (ce qui dépend de ce que l'application a implémenté).

### Avant authentification
**Une _session_ débute après authentification de l'utilisateur.**

Avant, hors session, un utilisateur anonyme peut accéder à quelques informations:
- s'il a accès à Internet aux statuts d'accessibilité de services cloud pour une organisation donnée.
- sinon en mode _calculette_ il dispose des informations:
  - sur la page d'à propos: que fait l'application, comment y obtenir un compte...
  - sur les pages d'aides, des informations distribuées localement avec le logiciel de l'application ayant des liens sur une information / aide en ligne accessible seulement si l'accès Internet est disponible.

# Base locale _cache_
Elle héberge les données suivantes.

### Options
Une _option_ est identifiée par un couple `org, role` et peut être mise _on/off_: si `doda, compta` est _off_, l'utilisateur n'a pas accès aux fonctionnalités _comptabilité_ pour l'organisation _doda_.

Un enregistrement conserve les _options_ et pour chacune le choix _on/off_ fait par l'utilisateur afin de les proposer par défaut ultérieurement. Les choix des options étant conservé sur le terminal en _cache_ sont proposés par défaut lors de l'ouverture de la prochaine session.

La liste des _options_ est calculée en session _synchronisée_ par scan des _credentials_:
- pour chaque _nom_ de credential, la configuration de l'application donne, s'il y en a, le ou les _rôles_ qui lui sont attachés.
- pour chaque credential d'une organisation _org_, les couples _org, role_ de tous ces rôles sont ajoutés au _set_ global qui peut être lu indifféremment, 
  - soit comme la liste des rôles (chacun _coché_ ou non) par organisation,
  - soit comme la liste des organisations (chacune _cochée_ ou non) pour chaque role.

### Préférences
Des enregistrements (identifiés par un nom / code donné par l'utilisateur) mémorisent les préférences d'affichage / comportement de l'application que l'utilisateur a saisies / cochées.

### _Périmètres_ de documents et collections _accessibles en mode avion_
Un _périmètre_ est une liste nommée de documents et de collections de documents synchronisés d'une organisation et un _rôle_ lui est attaché (voir ci-dessous).
- **certains périmètres sont déclarés _auto_**: en mode _synchronisé_ leurs documents et collections sont systématiquement synchronisés en début de session et conservés en _cache_, sans avoir besoin d'être explicitement demandés par l'utilisateur. Un _abonnement_ étant déclaré pour eux, toute notification de changement reçue depuis les services donne lieu à la synchronisation de leur état, en mémoire de la session et en _cache_, et ce jusqu'à la fin de la session.
- **les autres périmètres sont _à la demande_**, synchronisés depuis les services _cloud_ quand l'utilisateur le souhaite.
  - si l'utilisateur coche un périmètre en que _bookmark_, le périmètre est sauvegardé en _cache_ et sera donc disponible en mode _avion_.
  - sinon, le périmètre (et ses documents / collections) n'est plus disponible après la fin de la session.

### Fichiers
Les documents peuvent avoir des fichiers attachés qui par défaut ne sont pas synchronisés en _cache_.

L'utilisateur peut marquer certains d'entre eux pour être gardés en _cache_. Pour chaque fichier:
- en début de session il est obtenu du service cloud s'il n'est pas à jour et stocké en _cache_: il sera maintenu à jour jusqu'à la fin de la session.
- en cours de session d'autres fichiers peuvent être marqués par l'utilisateur pour être accessibles en mode _avion_ (la _marque_ pouvant être effacée).
- ce choix ne vaut **QUE** pour ce terminal, pas pour les autres, chacun pouvant avoir des capacités de stockage très différentes (un _giga_ pour un mobile, un _tera_ pour un PC ...).

### Notes textuelles et fichiers autonomes
L'utilisateur peut stocker en _cache_ des notes textuelles et des fichiers à qui il a donné un nomn. Ces notes et fichiers,
- NE SONT PAS communiqués aux _services cloud_ et ne sont disponibles que sur CE terminal.
- sont perdus si la _cache_ est réinitialisée.

# Classes de périmètres et périmètres
Un _périmètre_ définit un ensemble de documents, isolés ou collections de documents, reliés logiquement entre eux. L'objectif d'un périmètre est de conserver dans une session ces documents **synchronisés** avec leur état dans la base de données ses service afin que les documents d'un périmètre soient dans un état le moins retardé possible par rapport à celui détenu en base centrale.

#### Rappel
Pour une application donnée, un _credential_ définit un droit d'accès:
- `svc`: pour un des _services cloud_ que l'application a fixé,
- `org`: pour une organisation donnée,
- `docCl` : pour un document (réel ou virtuel) de classe donnée,
- `docPk`: ayant une clé primaire donnée.

Par exemple: 
- `AS2/demo/Auteur/pk(Zola)` : droit d'accès à Zola
- `AS2/demo/Auteur/1` : droit d'accès à tous les auteurs.

### Classe de périmètre
Une classe de périmètres est un _template / prototype_ qui permet de définir des instances de périmètres par simple déclaration de quelques paramètres. Une classe peut être vue comme un fonction génératrice d'instances ayant un même prototype. 

Les propriétés d'une classe sont:
- `svc`: son service,
- `id`: son code identifiant (relatif à `svc`),
- `role`: un code de regroupement permettant de désigner une liste de périmètres.
- `creds`: une liste des credentials requis pour accéder à une instance donnée de  périmètre. Cette liste a la forme `(a1 | a2 | a3) , (b1, b2)`:
  - dans cet exemple **deux** credentials doivent être disponibles:
    - un credential `a1` OU `a2` ou `a3`.
    - ET un credential `b1` OU `b2`.
    - chaque `ai / bi` est de la forme `docCl/$0`:
      - `docCl`:  est le nom de la classe de documents contrôlée par le credential,
      - `$0`: est la valeur de la `docPk` correspondante d'un document de cette classe: 
        - une valeur explicite est possible pour cibler un document précis.
        - la valeur `1` correspond au credential protégeant toutes les instances de documents.
- `defs`: une **liste** de définitions dont chaque terme identifie un document ou une collection de documents, chaque définition étant de la forme:
  - soit `docCl`: tous les documents de cette classe.
  - soit `docCl/$0` : LE document de classe `docCl` et de pk `$0`.
  - soit `docCl/colName/$1` : tous les documents de classe `docCl` dont la propriété `colName` vaut `$1`.

`defs` est un _template_ de définitions où `$0 $1 ...` ont vocation à être substitués par des valeurs effectives lors de l'instantiation d'un périmètre de cette classe.
- pour chaque définition seul le dernier terme _peut_ être de la forme `$i` (mais peut être une constante explicite aussi)

### Périmètre: instance d'une classe de périmètre
La création d'un périmètre se fait en invoquant la fonction d'instantiation avec les arguments:
- `svc id`: l'identifiant de sa classe.
- `org`: l'organisation pour laquelle le périmètre est créé.
- `[s0 s1 ...]`: les valeurs qui viennent se substituer aux `$0 $1 ...` dans `defs` (et dans `creds`).

Les credentials effectifs pour l'organisation citée sont recherchés et mémorisés dans l'instance du périmètre quand ils ont tous été trouvés (c'est à dire un au moins pour chaque credential requis) sinon le périmètre n'est pas instancié.

### Rôles des périmètres
Un _rôle_ est une _grande fonctionnalité_ d'un service de l'application. Un _service_ `Boutique` peut par exemple avoir des rôles `vente, comptabilité, stock, RH`.

> Un couple `org role`, par exemple `B2, vente`, désigne la fonctionnalité de `vente` dans le cadre de la boutique `B2`.

#### Une session se déroule sous restriction d'une liste de couples `org role` 
Par exemple un utilisateur peut avoir une session avec des rôles _stock_ et _ventes_ pour une boutique `B1`, mais seulement un rôle _comptabilité_ pour `B2`. En pratique:
- la session a les credentials qui lui donnent accès,
  - aux périmètres ayant pour rôle `stock` pour l'organisation `B1`,
  - aux périmètres ayant pour rôle `ventes` pour l'organisation `B1`,
  - aux périmètres ayant pour rôle `comptabilité` pour l'organisation `B2`,
- la session peut donc accéder à toutes les données délimitées par ces périmètres mais PAS aux autres, d'où une économie de volume et d'accès au réseau en n'allant pas chercher des données hors de l'intérêt actuel de la session.

#### En session en mode synchronisé ou incognito
L'interface graphique permet à l'utilisateur d'augmenter ou réduire la liste des `org role` de sa session en les _cochant / décochant_:
- en réduction ça restreint la liste des périmètres accédés,
- en extension cette liste va augmenter, pour autant que la session ait les credentials d'accès aux périmètres ajoutés.

#### En mode _avion_
La mémoire _cache_ locale contient les données des périmètres qui étaient actifs lors de la fin de la précédente session synchronisée.
- elle contient aussi cette liste de périmètres.
- la session peut ainsi obtenir la liste des couples `org role` auxquels elle a accès. Cette liste n'est pas modifiable en session:
  - sa restriction n'a pas d'intérêt réel (les données sont déjà là),
  - son augmentation est impossible faute de pouvoir accéder au réseau pour obtenir des données supplémentaires absentes de la mémoire _cache_.

> La connaissance des _roles_ que peut tenir un utilisateur a une influence directe sur les possibilités proposées par l'interface graphique qui exemple ne proposera pas de _liens / boutons / pages_ associés aux fonctionnalités _comptables_ pour une boutique pour laquelle l'utilisateur n'a pas les credentials requis. 

### Périmètres d'une session _par défaut_ ou _sur demande_ (bookmarks)
Un classe de périmètre peut être marquée _par défaut_: dans une session (synchronisée ou incognito), tous les périmètres de cette classe qu'il est possible d'instancier avec les credentials de la session sont activés pour autant que leur couple `org role` n'ait pas été décoché explicitement par l'utilisateur souhaitant restreindre (au moins temporairement) la portée de sa session.
- pour être _par défaut_, il faut que les paramètres `$0 $1 ...` figurants dans les définitions soient tous définis comme _pk_ des credential de la classe.

Les périmètres des autres classes sont _à la demande_, c'est à dire qu'ils pourront être instanciés sur une action de l'utilisateur permettant d'identifier la classe du périmètre et les paramètres du périmètre à instancier.
- la création d'un tel périmètre `svc/id/org/$0/$1...` est un _bookmark_, un string qui permet de le construire en session à la demande.
- pour chaque application, la _Safe Box_ d'un utilisateur détient une liste de bookmarks que potentiellement l'utilisateur pourra rendre actif au cours d'une session.
- toutefois rendre actif un _bookmark_ requiert de vérifier que la session a bien à cet instant le ou les credentials requis: tous ne sont pas _activables_.

> En mode _avion_ les périmètres accessibles étant ceux connus à la fin de la précédente session synchronisée, la question de savoir s'ils avaient été acquis _par défaut_ ou _sur demande_ n'a pas d'intérêt: ils sont absents ou présents.

### Accès aux _process_ utilisables d'une session
L'essentiel des _process métiers_ auxquels une session a accès sont contrôlés par des _données_: l'accessibilité aux périmètres donne accès aux _process_ correspondants:
- certaines _opérations_ dans ces process peuvent requérir toutefois des credentials spécifiques ou des propriétés spécifiques d'un credential.
- la disponibilité d'un _process_ peut être testée par l'interface graphique par l'existence, a) soit d'un périmètre, b) soit plus largement par un couple `org role` qui définit une liste de périmètres.

Mais l'usage de certains process peut ne pas être lié à un périmètre, par exemple:
- lister les _sujets_: _sujet_ est une énumération dont il n'y a pas lieu _a priori_ de restreindre l'accès, le process est peu stimulant (liste de code / libellés).
- **accéder aux _notes_ d'un _sujet_** en revanche est plus intéressant, 
  - soit par accès au périmètre correspondant pour un accès synchronisé,
  - soit par un _report_: aucun périmètre n'est déclaré, mais un credential spécifique est nécessaire.
- si l'objectif était de lister les sujets pour lesquels la session peut accéder aux notes, la liste des _sujets_ n'est pas celle de l'énumération mais elle est obtenue depuis les credentials de l'utilisateur: il n'a pas forcément accès à tous les _sujets_.

En conséquence les _menus / boutons_ d'accès aux _process_ peuvent avoir un affichage contrôlé par,
- soit l'existence d'un périmètre OU la possibilité d'instancier un périmètre.
- soit l'existence d'un credential.

En mode avion:
- la liste des périmètres est close. On ne peut pas en instancier de nouveaux. Les process accessibles sont connus et figés pour la session.
- la liste des credentials semble **a priori** inutile puisque la session n'accède pas au réseau (donc pas aux services distants).

Toutefois elle est utile au dialogue UI pour savoir si l'utilisateur peut ou non accéder aux _process_ liés à des credentials et non à des périmètres.
- en mode avion les données des credentials disponibles sont réduites: `svc org docCl docPk name` (seul `name` n'est pas identifiant) mais pas les clés de cryptage / signature.
- la mémoire _cache_ dispose en conséquence de cette liste de _credential résumés_.

# Session: périmètres, bookmarks, rôles, préférences
Le comportement d'une session est réglé par quatre données:
- **périmètres _par défaut_**: tous les périmètres marqués _par défaut_ que l'existence des credentials rend activables.
- **bookmarks**: les périmètres explicitement créés par l'utilisateur au cours de la session et des sessions antérieurs. Chaque périmètre est coché actif ou inactif.
- **org / rôles**: la liste des couples `org role` des périmètres par défaut. Les périmètres par défaut ayant ce couple `org role` sont actifs si le rôle est coché, sinon ils sont inactifs.
- le code de la **_préférence_ d'affichage / comportement** de l'interface, le code _default_ pouvant être utilisé pour appliquer toutes les valeurs / choix par défaut.

### En modes synchronisé et incognito
- La liste des périmètres par défaut est calculée depuis les credentials de la session.
- la liste des bookmarks est obtenue de la _Safe Box_ où chacun est marqué actif / inactif. Pour chacun un indicateur _inhibé_ est calculé en session si le / les credentials associés sont ou non disponible en session.
  - en mode synchronisé, la mémoire _cache_ de l'application pour l'utilisateur spécifie si le bookmark y est cité, s'il est actif ou non, information qui prévaut sur celle de la _Safe Box_.
- la liste des `org role` est calculée depuis les périmètres par défaut, l'état actif est tiré de la liste stocké en _Safe Box_.
  - en mode synchronisé, la mémoire _cache_ de l'application pour l'utilisateur spécifie pour chaque couple `org role` cité, s'il est actif ou non, information qui prévaut sur celle de la _Safe Box_.
- la préférence d'affichage est obtenue de la _Safe Box_.
  - en mode synchronisé, si la mémoire _cache_ spécifie un code de préférence c'est celui-ci qui est retenu. 

**En cours de session:**
- l'ajout / retrait de credentials:
  - modifie éventuellement la liste des périmètres par défaut:
    - en mode synchronisé cette liste est enregistrée en _cache_ de l'application pour l'utilisateur.
  - modifie éventuellement la liste des `org role` de la session.
  - peut modifier le status des bookmarks (inhibé ou non) ce qui peut rendre accessible / inaccessible certains périmètres.
- cocher / décocher un couple org role modifie le status actif / inactif de périmètres.
  - en mode synchronisé, la liste des org role actif est enregistrée en cache de l'application.
- ajouter / supprimer ou modifier le status d'un bookmark,
  - met à jour la _Safe Box_,
  - met à jour la liste des périmètres actifs.
- le changement de _préférences_:
  - est ou non enregistré dans la Safe Box_ de l'utilisateur selon son choix.
  - en mode synchronisé, est ou non enregistré dans la Safe Box_ de l'utilisateur selon son choix.

En règle générale toute modification de la liste des périmètres actifs est répercutée en mode synchronisé dans la mémoire cache de l'application pour l'utilisateur.

### En mode avion
Sont obtenues de la _cache_ de l'utilisateur: 
- la liste des credentials (résumé, sans les clés),
- la liste des périmètres actifs,
- les _préférences_.

En cours de session, seules les préférences peuvent être mises à jour et enregistrées (sur décision de l'utilisateur) dans sa _cache_. 

# Synchronisation des _périmètres_ dans une session
Rappel:
- la liste des périmètres est calculée depuis les _credentials_ obtenus de la _Safe Box_ (en mode _avion_ elle est lue de _cache_).
- en session _synchronisée_ cette liste est sauvegardée en _cache_ afin d'être rendue disponible en mode _avion_ sur ce terminal.

### État d'une définition en _DocStore_
L'état de chaque _définition_ est enregistré en _DocStore_ dans un item unique par définition. Les propriétés sont les suivantes:
- `sat`: _service assertion time_. La plus récente synchronisation effectuée sur cette définition a eu lieu lors d'une opération de date-heure `dh` qui est inscrite en tant que `sat`. A cette date-heure `sat` le service **affirme** que le document / collection avait bien la version `sv` et que le contenu a été transmis en résultat (si la session n'en détenait qu'une version antérieure ou pas du tout).
- `sv`: version du document / collection détenue par le service à la date-heure `sat`.
- `lat`: date-heure `sat` du document / collection lors de la dernière sauvegarde locale en Cache.
- `lv`: version du document / collection sv lors de la dernière sauvegarde locale en Cache.
- `syncSt`: propriété fugitive au cours d'une synchronisation:
  - 0: ni en file d'attente, ni demandée au service
  - 1: en file d'attente,
  - 2: demandée au service mais pas revenue,
  - 3: demandée au service et revenue,
  - 4: une notification de changement a été reçu, à resynchroniser.


### `fetch` : état d'un périmètre en _DocStore_
Deux propriétés qualifie l'état de synchronisation d'un périmètre:
- `status`:
  - 0-inactif: le périmètre n'a jamais fait l'objet d'une demande `fetch`.
  - 1-inscrit (pas encore abonné): dès qu'un périmètre a fait l'objet d'une demande `fetch` il devient _actif_,
  - 2-abonné: le périmètre est abonné, des notifications peuvent parvenir concernant des mises à jour de ses _définitions_.
  - 3-synchronisation demandée au moins une fois.
- `[min, last]`
  - `min` : si non 0 toutes les définitions ont été synchronisées (`sat`) pour la dernière fois à la date-heure `min` ou au-delà.
  - `last`: date-heure de synchronisation (sat) la plus récente des définitions. 

En d'autres termes si `min` n'est pas 0, toutes les définitions ont été synchronisées entre `min` et `max`.

**Remarques sur le début de session et en cours de session:**
- _sauf en mode avion_, la session régénère la liste des abonnements aux documents / collections pour tenir compte de ceux qui n'étaient pas abonnés et nouvellement requis.
- _sauf en mode incognito_, en début de session ses définitions sont chargées depuis la mémoire _cache_ de l'application pour l'utilisateur: ainsi le _DocStore_ possède déjà chargé, tout ou partie de ses documents et collections, mais dans un état possiblement retardé et à vérifier.
- _sauf en mode avion_, tous les documents / collections font l'objet d'une demande de _synchronisation_.

Une _synchronisation_ prend du temps: pour un périmètre donné, elle peut faire l'objet de plus d'une requête, ce qui fait que **l'état** d'un périmètre ne peut être connu qu'à l'issue des requêtes successives, et non immédiatement après le `fetch`.

#### Option `waiting` d'un `fetch`
Quand la session effectue un fetch sur un ou des périmètres, les documents / collections de chaque périmètre sont certes _techniquement_ présents en mémoire mais,
- possiblement vide de données,
- quand données il y a, elles sont potentiellement retardées, et de ce fait plus ou moins incohérentes entre elles.

Pour qu'un périmètre soit raisonnablement _affichable / interprétable_, la session effectue un appel `fetch waiting` qui reste bloqué jusqu'à ce que tous les documents / collections du périmètre aient été a minima synchronisés une fois. 
- Au retour les propriétés `[min, last]` du périmètre donnent l'information plus fine des date-heures de synchronisation effectives des documents et collections.

### _Watch_ d'un périmètre: `setPerimeterWatcher` / `cancelPerimeterWatcher`
On peut poser un _watcher_ sur un périmètre `p` en spécifiant une fonction `action` à invoquer à chaque fois que le périmètre `p` changera de contenu: mise à jour de ses documents, ou de ses collections ou des documents de ses collections.

Ces changements peuvent avoir pour origine indifféremment, soit la session elle-même, soit une autre session, soit même un traitement asynchrone périodique du service.

Le retour de `setPerimeterWatcher` est un ID qui permet de détruire le _watcher_ (en particulier en sortant de la vue qui l'a posé).

La fonction `action` reçoit en argument:
- l'ID du _watcher_ qui a été déclenché,
- le périmètre dont la mise à jour a causé le déclenchement,
- `[min, last]`, le `[min, last]` de ce périmètre après le déclenchement.

## Cycle de vie des périmètres au cours d'une session
Les _classes de périmètres_ sont définies de manière déclarative (comme une _configuration_) statiquement pour chaque service de l'application.

En début de session, 
- les instances de périmètres _par défaut_ sont générées en fonction des credential de la session:
  - la mise à jour des credentials peut modifier la liste des périmètres générés.
  - ils sont actifs / inactifs selon que leur `org, role` (qui ouvre / ferme une fonctionnalité pour une organisation) a été coché ou décoché par l'utilisateur.
  - s'ils sont _actifs_ un _fetch_ est demandé pour eux afin que leur contenu soit disponible au plus tôt sans avoir besoin d'avoir fait une demande explicite.
- les _périmètres sur demande_ sont générés à la demande de l'utilisateur et sont conservés en tant que _bookmarks_.
  - ile peuvent être activés / désactivés individuellement par l'utilisateur.

En mode synchronisé, quand un périmètre est inactivé il n'est plus synchronisé. Les documents / collections devenus a priori _inutiles_ ne sont pas purgés de la _cache_:
- ils pourraient être ultérieurement être redemandés,
- au pire ils finiront par disparaître par _obsolescence_ en ayant une date d'assertion trop vieille.

La mémoire de la session et la mémoire _cache_ de l'application pour l'utilisateur sont en conséquence plus ou moins chargés selon l'historique des sessions exécutées sur le terminal:
- l'état de la mémoire de la session peut être affiché sur demande en cours de session.
- HORS session, le _volume utile_ de chaque _cache_ des utilisateurs ayant déclaré ce terminal de confiance est calculable. Ceux-ci sont censés se connaître et avoir confiance entre eux:
  - ils peuvent supprimer des bases quand ils jugent que le volume occupé sur le terminal est excessif, ce qui ne détruit aucun document, ceux-ci étant toujours disponibles dans le _services cloud_.
  - ils ne peuvent en aucune façon accéder aux contenus (cryptés).
- en cours de session, l'utilisateur peut afficher, outre le volume total, un état détaillé de la _cache_ par périmètre.

# Initialisation d'une session

## Authentification et choix d'options
Le choix du mode est fait AVANT authentification, en cochant / décochant les cases _accès à Internet_ et _accès à la mémoire locale du terminal_: dans un _browser_ cette mémoire persistante est cantonnée dans l'espace dédié au _domaine_ du site hébergeant l'application (et d'accès direct difficile, mais quoi qu'il en soit crypté).

**Après authentification**, un choix est proposé si le terminal est considéré de confiance et que l'accès à Internet n'a pas été décoché:
- **mode _sync_ sans reset** de la base _Cache_: coché par défaut.
- **mode _sync_ AVEC reset** de la base _Cache_: cocher ce choix produit une alerte et demande confirmation avant ré-initialisation du _Cache_.

Si le terminal n'est pas de confiance, le mode _incognito_ est le seul choix.

Remarque: en mode _synchronisé_ et _incognito_ la Safe Box est en mémoire, pas en mode _avion_.

### Étape (A) _ouverture / création_ de la base locale _cache_ de l'application pour l'utilisateur
En mode _synchronisé_ à tout moment le choix de la sélection _RESET Cache_, relance cette phase.

#### Mode _synchronisé_
- calcul des `périmètres` _par défaut_ depuis tous les credentials de la _Safe Box_ et mémorisation en _Cache_.
- récupération des `prefs` de la _Safe Box_ et inscription en _Cache_.
- récupération des `options` de la _Safe Box_ et inscription en _Cache_.
- récupération des `bookmarks` de la _Safe Box_ et inscription en _Cache_.

#### Mode _avion_
Si l'item _options_ n'existe pas en base _Cache_, c'est qu'elle vient d'être créée vide: alerte, mode impraticable faute de données et retour au _login_.
- récupération des `périmètres`, des `prefs` et des `options` depuis _Cache_.

#### Mode _incognito_
- calcul des `périmètres` depuis tous les credentials de la _Safe Box_.

#### En fin de cette étape
La mémoire de la session dispose:
- des options:
  - `[org roles]`:, 
  - `pref`: dernière préférence choisie.
- des **préférences**,
- des **credentials**,
- des **bookmarks**,
- des **périmètres** calculés depuis ces credentials,
- sauf en mode _incognito_ d'une base locale _Cache_.

### Étape (B) : sélection des options
Il est proposé à l'utilisateur d'éditer s'il le souhaite,
- la sélection effective des `[org role]` proposée (en mode avion c'est une information pas une sélection),
- le choix de la préférence d'affichage / comportement proposée,
- puis de valider ses choix.

> Dans le cas le plus simple, après authentification de l'utilisateur, un seul appui sur un bouton suffit pour lancer sa session.

Depuis cette page en mode _synchronisé_ et _incognito_ l'utilisateur peut ouvrir sa _Safe Box_ et y mener plusieurs actions. Certaines d'entre elles provoquent le retour à l'étape (B) et le ré-affichage de la sélection des options:
- suppression de credentials,
- édition d'une ou plusieurs préférences.

### Étape (C) : initialisation de la session

#### En mode _synchronisé_
L'objectif est de charger le maximum de données requises en mode _avion_ dans _cache_ (et en _DocStore_).

De la liste des **périmètres** établie en phase (A) et des options choisies en phase (B), et de la liste des **bookmarks** une liste des _périmètres à activer_ est établie et un `fetch` lancé sur celle-ci.

#### En mode _avion_
Il n'est pas utile de lancer un fetch sur les périmètres actifs, la première demande par l'application chargera en _DocStore_ le périmètre depuis la base _cache_.

### Étape (D) : au cours de vie de la session
Des `fetch waiting` sont demandés par l'application et / ou des _watchers_ sont posés par les vues.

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

# Discussion

Un _credential_ peut être un droit nommé, absolu, pour un service et une organisation:
- svc/org/Codir : définit que son détenteur _fait partie_ des utilisateurs du Comité de Direction, c'est à dire en a les prérogatives.

Un _credential_ définit pour un utilisateur U, un droit d'accès à un document ou une collection de documents, 
- d'un service `svc` par exemple _AS2_,
- pour une organisation `org` par exemple _demo_,
- de classe `docCl` par exemple _Auteur_.
- _cible_:
  - soit `` : tous les auteurs
  - soit `pk(p1, p2 ...)` - l'auteur ayant une _clé primaire_ citée.
  - soit `section(p1, p2 ...)` - les auteurs dont la _section_ a l'identification citée.

Un _credential_ est exprimé en deux parties:
- _sa classe_ : `svc/docCl/conName
  - par exemple: `AS2/Auteur/pk` ou `AS2/Auteur/section`
- _sa cible_ : [org, a1, a2 ...]
  - par exemple: ['demo', 'Zola'], ['demo', 'roman'].

Deux visions du credential:
- attaché à UN document (par _pk_): ses clés publiques _peuvent_ être être embarquées dans LE document.
- couvrant une collection de documents: ses clés publiques DOIVENT figurer dans un document Credential distinct.

Credential:
- identifiant: classe + cible
- côté _utilisateur_:
  - clés privées de signature et décryptage.
  - name: nom / code lisible par le détenteur de la _cible_ du credential.
- côté _service_:
  - clés publiques de vérification et cryptage.
  - props: propriétés définissant l'application:
    - limit: dh limite d'existence du credential.
    - susp: { start, end } suspension de la validité du credential.
    - pseudo: pseudo / trigramme de l'utilisateur vis à vis des autres utilisateurs ayant un credential sur le même document. 
    - etc.

Exemples

### Déclaration des énumérations
Une énumération est une liste de couples [code, libellé]:
- le code est _immuable_, garder la même sémantique au cours de la vie de l'énumération. C'est lui qui est référencé dans les documents.
- le libellé ne sert qu'à l'affichage / impression humaine et peut être changé sans perturber la logique applicative.

La liste peut être mise à jour dynamiquement au cours de la vie des services.

Une énumération peut être déclarée:
- in extenso dans l'application, applicable à toutes les organisations (compilée dans le code des applications).
- extérieurement par un service qui peux fournir une liste,
  - soit applicable à toutes les organisations la mise à jour de la liste ne peut être faite que par un administrateur technique.
  - soit spécifique d'une seule organisation. Le _credential_ de _manager de l'organisation_ requis pour mise à jour de la liste est cité. Plusieurs énumérations peuvent référencer le même credential.

`Descr.enum(svc: string, enumName: string, enumCred: string, enum?:[[string, string]])`
- le nom d'une énumération est constitué de lettres minuscules et de chiffres.([a-z][a-z0-9]*).

_Exemples:_

  Descr.enum('AS2', 'section', '',
    enum: [["01","Académiques"],
      ["02","F/H politiques"],
      ["10","Romanciers"],
      ["20","VIPs"],
      ["30","Presse"]])

  Descr.enum('AS2', 'Sujet', 'CoDir')

## Déclaration des classes de documents
Le nom d'une classe de documents est constitué d'une majuscule, suivie de lettres majuscules ou minuscules et de chiffres.([A-Z][A-Za-z0-9]*).

Le nom d'une propriété d'une classe de documents est constitué d'une minuscule, suivie de lettres majuscules ou minuscules et de chiffres.([a-z][A-Za-z0-9]*).

Les **valeurs** des propriétés dites _key_ sont des _string_ du jeu de caractères base64-URL `a-z A-Z 0-9 - _`.
- `p1` : valeur de la propriété _key_ `p1` (c'est un base64-URL).
- `p1_`  hash court de la valeur de la propriété _key_ `p1`. La valeur est n'importe quoi, le hash court est un base64-URL.

Tuple de propriétés `p1_p2` 
- la valeur est le hash court de l'encodage de l'array des valeurs des propriétés `p1 p2 ...`.

`Descr.doc(svc: string, docCl: string, indexes: any)`
- `svc`: code du service
- `docCl`: nom de la classe du document.
- `indexes: { p1_p2: TYPE, p3: TYPE ... }`
  - une entrée par _index_ donne, le nom de la propriété `p1` (ou `p1_`) ou le tuple `p2_p3`.
  - le premier index cité est la _clé primaire_, type `PKEY` (c'est la seule de ce type).

Les types sont: `KEY PKEY HKEY SET HSET INT FLOAT STRING`
- `PKEY KEY SET` : Index de propriété / tuple **IMMUABLE** de _key_ élémentaire ou _set_
  - `p1_: KEY` : valeur de l'index hash(v1)
  - `p1: KEY` : valeur de l'index v1 (sans hash) v1 ayant une syntaxe base64-URL.
  - `p1_p2: KEY` : valeur de l'index hash(v1 / v2)
  - `PKEY KEY`: valeur élémentaire
    - la comparaison est par égalité stricte: `p1 = x1`.
  - `SET`: set de valeurs: h1;h2;h3 ....
    - la comparaison `p1 contains_any(x1, x2, ...)` retourne _true_ si une des valeurs du set `p1` est égale à l'une des valeurs x1 ou x2 ou ... 

- `HKEY HSET` : Index **historisé** de propriété / tuple MUTABLE de _key_ élémentaire ou _set_.
  - la valeur de l'index est le set de l'historique daté des valeurs : `m1@h1;m2@h2;....`
    - `m1` : 3 chiffres AAT l'année / trimestre le plus récent où cette valeur a été affectée. A chaque mise à jour cet historique est réduit aux seules valeurs rencontrées au cours des 2 dernières années ce qui évite des historiques à rallonge.
    - l'index permet de savoir si une valeur x1 **a été un jour (récent)** une valeur de cette propriété / tuple: pour savoir si elle l'est encore ou non il faut lire la vraie valeur de la propriété / tuple dans le document.
  - `HKEY`: p1 a une valeur élémentaire
    - la comparaison `p1 contains_any(x1, x2, ...)` retourne _true_ si LA valeur de `p1` a, un jour, été égale à x1 ou à x2 ou ...
  - `HSET`: set de valeurs: `h1;h2;h3`
    - TOUTES les valeurs `h1 h2 ...` sont ajoutées à l'historique.
    - la comparaison `p1 contains_any(x1, x2, ...)` retourne _true_ si une des valeurs du set des valeurs de `p1` a, un jour (récent), été x1 ou x2 ou ... 
   
- `INT FLOAT STRING` : Index de propriété ayant une valeur supportant les comparaisons d'égalité ou d'ordre (LT LE EQ GE GT).

- quand le nom de la propriété / tuple est suivi de `@DocCl` ou `@enum`,
  - elle est _clé primaire_ de la classe de documents _DocCl_,
  - elle a pour valeur un terme de l'énumération _enum_.

_Exemples:_

    Descr.doc( svc: 'AS2', docCl: 'Auteur',
      { autid_: PKEY, section@Section: KEY, nomAuteur: KEY })

    Descr.doc( svc: 'AS2', docCl: 'Publication',
      { pubid_:PKEY, autid@Auteur: KEY, sujets@sujet: HSET, volume: INT})

    Descr.doc( svc: 'AS2', docCl: 'Note',
      { pubid_noteid: PKEY, pubid@Publication: KEY, autid@Auteur: KEY} )

## Définition d'un document ou d'une collection _synchronisable_
**Une définition est toujours interprétée relativement à un couple `svc/org`**, l'espace global des documents étant partitionné par service et pour chaque service par organisation.

### Définition d'un document
Une telle définition référence exactement UN document (existant ou non) **synchronisable**.

Forme `docCl@pk1`
- Le document est de classe `docCl` et a pour clé primaire `pk1`.
- `pk1`: si la clé primaire a la forme d'un tuple 'p1_p2' ou d'une propriété 'p1_', _pk_ le hash court des valeurs de p1 et p2 ... séparées par `/` (sinon c'est la valeur de 'p1').

**Une session peut _s'abonner_ à une définition d'un document en la citant:**
- elle recevra une **notification** à chaque fois que le document change de valeur ou est supprimé, où à sa création si l'abonnement a été posé _avant_ création du document.

** Une session peut demander la synchronisation d'un document en citant**,
- sa définition, par exemple `Auteur/@zola`
- `v`, le numéro de version qu'elle détient déjà ou 0 si elle n'en détient pas.
- Retour:
  - si v = 0: contenu du document ou _null_ s'il n'existe pas / plus.
  - si v != 0: mode INCRÉMENTAL
    - si le document existe et que sa version actuelle est supérieure à v, retour du contenu du document mis à jour depuis v.
    - si le document existe et n'a pas changé depuis v, retour _null_.
    - si le document a été supprimé depuis v, retour d'un document vide de statut DELETED dont la version v est la date-heure de sa suppression.

### Définition d'une _collection_ **synchronisable** de documents 
Une telle définition référence exactement une collection de documents synchronisable (vide ou non).

La forme générale d'une définition de collection est `DocCl/sélection 1/sélection 2/sélection 3`
- l'existence de plus d'une sélection doit être rare et celle de 3 sélections très rare.
- la définition DocCl correspond à la liste de tous les documents existants de cette classe sans sélection sur les valeurs de leurs propriétés.

** Une session peut demander la synchronisation d'une collection en citant**,
- sa définition, par exemple `Publication/autid@zola`
- `v`, le numéro de version qu'elle détient déjà ou 0 si elle n'en détient pas.
- Retour:
  - si v = 0: la liste de tous les documents correspondant à la définition est retourné, la liste pouvant être vide.
  - si v != 0: mode INCRÉMENTAL. Une liste de documents (possiblement vide) est retournée et contient:
    - tous les documents répondant à cette définition dont le contenu a changé depuis v, ce qui inclut des documents dont les propriétés font qu'ils apparaissent comme _ajoutés_ à la collection depuis v.
    - certains documents ont un statut DELETED et porte une version qui est la date-heure de sa suppression: ce sont des documents qui ont fait partie de la collection un jour (_récemment_), mais ont été supprimés depuis.
    - certains documents ont un statut QUIT: ils ont fait partie de la collection un jour (_récemment_), mais n'en font plus partie maintenant. 
      - La session peut mettre à jour l'état courant de sa collection en y enlevant leur référence,
      - elle peut garder ce dernier état du document, qui peut parfaitement être référencé par ailleurs, dans d'autres collections ou isolément en tant que tels.


### Sélection
Uné sélection cite une propriété / tuple ayant un index de type:
- KEY: si la propriété / tuple est élémentaire et immuable:
  - `Publication/autid@zola,hugo` - les publications de 'zola' OU de 'hugo': l'index `Publication/autid` est de type KEY, puisqu'une publication ne change pas d'auteur.
- HKEY: si la propriété / tuple est élémentaire et mutable:
  - `Auteur/section@romanciers` - les auteurs de la section 'romanciers': l'index `Auteur/section` est de type HKEY, 'H' parce qu'un auteur _peut_ changer de section.
    - `Auteur/section@romanciers,vips` définit les auteurs qui sont classés 'romanciers' OU 'vips'.
- HSET: si la propriété / tuple est un set de valeurs et mutable:
  - `Publication/sujets@social,politique` - les publications ayant pour UN DE LEURS sujets 'social' ou 'politique': l'index est de type HKEY, 'H' parce qu'une publication _peut_ avoir des sujets ajoutés ou retranchés au cours de sa vie.

**Remarque**: la sélection par _clé primaire_ est plus simple. Auteur@zola MAIS étant une _pk_ retourne UN seul document (pas une liste) ou _null_.

> Pour que le texte d'une définition soit bien _identifiant_, les valeurs après @ et séparées par des virgules (quand il y en a plusieurs), sont triées. Sémantiquement `Publication/sujets@social,politique` et `Publication/sujets@politique,social` sont identiques mais pour que leurs _strings_ soient identifiants les éléments listés dans l'ordre alphabétique (de leur hash en général).

Quand une définition a plusieurs sélections, pour des raisons de performance, il faut les déclarer dans l'ordre le plus discriminent: par KEY en tête, puis par HKEY, SET, HSET.

## Périmètres de documents et collections de documents
Un _périmètre_ est déclaré par son triplet `svc, org, nom` et une liste _d'arguments_ positionnels.

C'est un ensemble de _définitions_ du même couple `svc`, `org` dont les _clés_ sont formées depuis les _arguments_ du périmètre. Ceux-ci peuvent correspondre:
- `v` : soit a des valeurs élémentaires: `'zola'`
- `s` : soit à des sets de valeurs: `['social','politique']`, les valeurs étant triées.

La _classe_ d'un périmètre est un _template_ de cette liste. 

### Exemples
#### PubAuteur
- La classe a un seul argument `$0`: l'ID d'un auteur.
- elle comporte les définitions suivantes:
  - `Auteur@$0` : LE document dont la _pk_ est la valeur du premier argument. 
  - `Publication/autid@$0` - la collection des publications dont la propriété `autid` a pour valeur le premier argument.

Depuis ce _template_ on peut définir par exemple deux périmètres:
  - `PubAuteur('zola')`
  - `PubAuteur('hugo')`

#### AuteursSection
- la classe a un argument `$0` qui est le code d'une section.
- elle a une collection: Auteur/section@$0 les auteurs ayant la section indiquée.

Le périmètre `AuteurSection('romancier')` est une seule collection, tous les documents Auteur ayant pour section _romancier_.

#### PubAuteurSujets
La classe a 2 arguments:
  - `$0`: l'ID d'un auteur,
  - `$1`: une liste de codes de sujet.
et 2 _définitions_: `Auteur@$0` et `Pub@auitd@$0/sujets@$1`

Le périmètre `PubAuteurSujets('zola',['social','politique'])` contient:
  - LE document `Auteur/@zola`: de _pk_ 'zola',
  - La collection `Pub/auitd@zola/sujets@social,politique`: la liste des publications dont l'auteur est `zola` et les sujets contiennent soit `social`, soit `politique`.

#### PubNote
La classe a un argument `$0` (une liste de codes de sujet) et contient 2 collections:
- `Publication/sujets@$0` : collection des documents Publication dont la propriété _sujets_ contient une des valeurs de l'argument.
- `Note/sujet@$0` : collection des documents Note dont la propriété _sujet_ a pour valeur l'un de ceux cités dans l'argument.

### Déclaration d'une classe de périmètre: 

`Decl.perim(svc: string, name: string, role: string, args: string, ...def: string)`
- `svc`: par exemple AS2.
- `name` : code identifiant du périmètre.
- `role` : (cf. ci-après).
- `args` : une lettre `v` ou `s` pour chaque argument indiquant si l'argument est une _valeur_ ou un _set de valeurs_. 
  - par exemple `ass` signifie: 3 arguments, `$0` étant une valeur et `$1` et `$2` étant des sets de valeurs.
- `...def`: liste des _définitions_ du périmètre.

_Exemple:_ `Decl.perim('AS2', 'PubNote', 'relecteur', 's', 'Publication/sujets@$0', 'Note/sujet@$0')`

#### Rôles
A l'ouverture de sa session, l'utilisateur peut souhaiter n'utiliser sa session que pour certaines _fonctionnalités_ et certaines organisations. Il dispose de _switch_ permettant de mettre _on/off_ des couples org / role: si un _org / rôle_ est _off_, les périmètres pour cette organisation et ce rôle sont inactivés.
- en créant un rôle _rh_ par exemple, tous les périmètres dédiés à cette fonctionnalité peuvent globalement être mis _off_ si l'utilisateur n'entend pas traiter les questions RH au cours de sa session.

### Credentials requis pour s'abonner / se synchroniser à une _définition_

Un _credential_ détenu par un utilisateur pour un couple _svc / org_ est identifié par `nom, id`
- son **nom**,
- son **id**, un string clé identifiant, le string vide étant autorisé.

Pour accéder à une _définition_ d'un document ou d'une collection, la session doit fournir un ou plusieurs _credentials_:
- la liste des credentials est constitué de 1 à N _groupes_ de credentials.
- la session doit fournir au moins un credential de chaque groupe pour accéder à la définition.

#### Exemples
Pour accéder à la collection `Auteur`,
- 1 groupe d'un credential est déclaré: `[[redac@]]`

Pour accéder au document `Auteur@$0`, où $0 est un identifiant d'auteur.
- 1 groupe de 3 credentials est déclaré: 
  [[`credaut@$0`, `redac@1`, `redac@{Auteur@$0.section}`]]
  - soit un credential `credaut@$0` dont l'id est celle de l'auteur passé en argument 0.
  - soit le credential `redac@1` (celui du _comité de rédaction_)
  - soit le credential `redac@{Auteur@$0.section}` dont l'id est la propriété _section_ du document _Auteur_ dont la pk est donnée par l'argument $0: 
    - `Auteur@$0` ... désigne un _Auteur_ `a` (ou aucun),
    - ... `.section` désigne la valeur de la propriété _section_ de cet auteur `a`.

**Remarques:**
- dans le dernier cas, le service devra accéder au document _Auteur@zola_ `a`, récupérer sa _section_ `romancier`, pour savoir ... s'il a le droit de le faire, en l'occurrence si la requête a un credential `redac@romancier`.
- pour chaque _groupe_ de credential, le service tente de les trouver dans l'ordre cité, en supposant que le premier est plus souvent présent que les autres.
- il y a plusieurs _groupes_ parce qu'une définition peut être à la croisée de plusieurs usages / droits d'accès: un pour un _auteur_, un pour les _sujets_ ...

### Déclaration des _templates_ de _définitions_
Cette déclaration a deux buts:
- s'assurer à la déclaration d'un périmètre de ne référencer que des _définitions_ valides, connues / bien formées (et vérifiées au chargement de l'application).
- déclarer les groupes de credential s'appliquant à chacun.

Exemple de déclaration d'une _définition_: 

`Descr.def(svc: string, def: string, args: string, ...creds: string[])`
- `svc` : par exemple AS2
- `def` : par exemple 'Auteur@$0'
- `args` : une lettre `v` ou `s` pour chaque argument indiquant si l'argument est une _valeur_ ou un _set de valeurs_. 
  - par exemple `ass` signifie: 3 arguments, `$0` étant une valeur et `$1` et `$2` étant des sets de valeurs.
- `creds` : pour chaque groupe une liste credentials: `['credaut@$0', 'redac@1'', 'redac@{Auteur@$0.section}']`
  - Un terme de la liste référence le nom d'un credential et donne son ID selon trois formats possibles:
    - `@1` : credential d'ID explicite 1.
    - `@$i` : credential dont l'ID est le ième argument de la définition.
    - `@{docCl@$i.prop}` : 
      - `docCl` : classe du document.
      - `$i` : argument donnant sa _pk_.
      - `prop` : propriété du document donnant l'ID du credential.
