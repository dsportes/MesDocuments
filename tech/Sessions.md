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

Documents et collections n'y sont trouvés que pour autant qu'une session en mode _synchronisé_ ayant été ouverte antérieurement sur ce terminal les y ait stockés: ils sont disponible en mode _avion_ dans l'état laissé à la fin de celle-ci.

### Mode _incognito_
Internet est accessible mais le terminal n'est pas de _confiance_, il n'y a pas de la base locale _cache_ pour l'utilisateur.

Les documents et collections sont obtenus à la demande depuis les _services cloud_.

### Mode _calculette_ accessible sans authentification
Sans Internet ni accès aux documents et collections, l'application est très limitée, peut afficher quelques informations d'aide inscrite dans le logiciel de l'application et effectuer quelques calculs depuis uniquement des données saisies interactivement (ce qui dépend de ce que l'application a implémenté).

### Avant authentification
**Une _session_ débute après authentification de l'utilisateur.**

Avant ouverture de session, un utilisateur est anonyme et peut accéder à quelques informations:
- s'il a accès à Internet: aux statuts d'accessibilité de services cloud pour une organisation donnée.
- sinon en mode _calculette_ il dispose des informations:
  - sur la page d'à propos: que fait l'application, comment y obtenir un compte...
  - sur les pages d'aides, des informations distribuées localement avec le logiciel de l'application ayant des liens sur une information / aide en ligne accessible seulement si l'accès Internet est disponible.

# Base locale _cache_
Elle héberge les données _Options, Préférences, Périmètres, Fichiers, Notes_.

### Options
Une _option_ est identifiée par un couple `org, role` et peut être mise _on/off_: si `doda, compta` est _off_, l'utilisateur n'a pas accès aux fonctionnalités _comptabilité_ pour l'organisation _doda_.

Un enregistrement conserve les _options_ et pour chacune le choix _on/off_ fait par l'utilisateur: Les options enregistrées en _cache_ sont proposés par défaut lors de l'ouverture de la prochaine session _synchronisée ou avion_.

La liste des _options_ est calculée en session _synchronisée_ par scan des _credentials_:
- pour chaque _nom_ de credential, la configuration de l'application donne, s'il y en a, le ou les _rôles_ qui lui sont attachés.
- pour chaque credential d'une organisation _org_, les couples _org, role_ de tous ces rôles sont ajoutés au _set_ global qui peut être lu indifféremment, 
  - soit comme la liste des rôles (chacun _coché_ ou non) par organisation,
  - soit comme la liste des organisations (chacune _cochée_ ou non) pour chaque role.

### Préférences
Des enregistrements (identifiés par un nom / code donné par l'utilisateur) mémorisent les préférences d'affichage / comportement de l'application que l'utilisateur a saisies / cochées.

### _Périmètres_ de documents et collections _accessibles en mode avion_
Un _périmètre_ est une liste nommée de documents et de collections de documents synchronisés d'une organisation et un _rôle_ lui est attaché (voir ci-dessous).
- **certains périmètres sont déclarés _automatiques_**: en mode _synchronisé_ leurs documents et collections sont systématiquement synchronisés en début de session et conservés en _cache_, sans avoir besoin d'être explicitement demandés par l'utilisateur. Un _abonnement_ étant déclaré pour eux, toute notification de changement reçue depuis les services donne lieu à la synchronisation de leur état, en mémoire de la session et en _cache_, et ce jusqu'à la fin de la session.
- **les autres périmètres sont _à la demande_**, synchronisés depuis les services _cloud_ quand l'utilisateur le souhaite. Si l'utilisateur inscrit un périmètre dans ses _bookmarks_, le périmètre est sauvegardé en _cache_ et sera donc disponible en mode _avion_.

### Fichiers
Les documents peuvent avoir des **fichiers attachés** qui par défaut ne sont pas synchronisés en _cache_.

L'utilisateur peut inscrire pour un document le nom de certains d'entre eux pour être gardés en _cache_ sur ce terminal. Pour chaque fichier ainsi désigné:
- en début de session son contenu est obtenu du service cloud s'il n'est pas à jour et stocké en _cache_: il sera maintenu à jour jusqu'à la fin de la session.
- en cours de session d'autres noms de fichiers peuvent être inscrits par l'utilisateur pour être accessibles en mode _avion_ (l'inscription pouvant être effacée).
- ce choix ne vaut **QUE** pour ce terminal, pas pour les autres, chacun pouvant avoir des capacités de stockage très différentes (un _giga_ pour un mobile, un _tera_ pour un PC ...).

### Notes textuelles et fichiers autonomes
L'utilisateur peut stocker en _cache_ des notes textuelles et des fichiers à qui il a donné un nom. Ces notes et fichiers,
- NE SONT PAS communiqués aux _services cloud_ et ne sont disponibles que sur CE terminal pour cet utilisateur et cette application.

> Fichiers et notes _en cache_ sont perdus quand la _cache_ est réinitialisée.

# Credentials
Un credential définit un _droit d'accès_, un _pouvoir_, de l'utilisateur.
- il est enregistré dans la _Safe Box_ de l'utilisateur qui le détient avec un identifiant universel `credId` aléatoire généré à sa création.
- il est également enregistré dans la base de données d'un service.

Pour un service `svc`, un credential est caractérisé par,
- `code` : un code immuable définissant sa _finalité_, quel _pouvoir_ il confère à l'utilisateur,
- `org` : à quelle organisation ce pouvoir est restreint,
- `id` : un code précisant la _portée_ de ce pouvoir.
  - `id` peut être vide. Le credential `svc/org/Codir` déclare que son détenteur _fait partie_ des utilisateurs du Comité de Direction de l'organisation `org`, c'est à dire en a les prérogatives.
  - `id` peut par exemple qualifier un document. Si `id = 'zola'`, `svc/org/Auteur/id` déclare que son détenteur _fait partie_ dans l'organisation `org` des auteur / co-auteurs de l'auteur `zola`.

> _Pour un utilisateur donné_ il n'existe au plus qu'un credential ayant un `svc/org/code/id` (immuable) donné.

### Propriétés d'un credential:
Les propriétés d'un credential `credId` sont différentes dans la _Safe Box_ d'un utilisateur et dans la base de données de svc/org.
- côté _Safe Box de l'utilisateur_. Les données sont cryptées par la clé K de l'utilisateur.
  - clés privées de signature et décryptage.
  - `name`: _nom_ lisible par le détenteur correspondant à `id` du credential: `id` étant souvent un code abscons, l'utilisateur peut lui donner un _label / name_ parlant pour lui (et secret).
- côté _service_:
  - clés publiques de vérification et cryptage.
  - `props`: propriétés définies par l'application:
    - `limit`: _dh_ limite d'existence du credential.
    - `susp`: `{ start, end }` date-heures de suspension de la validité du credential.
    - `pseudo`: pseudo / trigramme de l'utilisateur vis à vis des autres utilisateurs ayant un credential sur le même document. 
    - etc.

> Les données détenues en _Safe Box_ ne sont pas accessibles aux services. La propriété `props` est gérée par le service mais son contenu est _lisible_ en session.

# Énumérations
Une énumération est une liste de couples `[code, libellé]`:
- le code est _immuable_, garde la même sémantique au cours de la vie de l'énumération. C'est lui qui est référencé dans les documents.
- le libellé ne sert qu'à l'affichage / impression humaine et peut être changé sans perturber la logique applicative.

La liste peut être mise à jour dynamiquement au cours de la vie des services.

Une énumération peut être déclarée:
- **in extenso dans l'application**: elle s'applique à toutes les organisations, elle est _compilée_ dans le code des applications.
- **extérieurement dans la base de données d'un service** qui peut fournir une liste,
  - _soit applicable à toutes les organisations_, la mise à jour de la liste ne pouvant être faite que par un administrateur technique.
  - _soit spécifique d'une seule organisation_. 
    - Le _credential_ de _manager de l'organisation_ requis pour mise à jour de la liste est cité. 
    - Plusieurs énumérations peuvent utiliser un même credential.

### Déclaration d'une énumération - `EnumClass`

    Classe: `EnumClass` - type CodeLabel = [string, string]
    constructor (svc: string, name: string, enumCred?: string,  enumValues?: CodeLabel[] )

- le nom d'une énumération `name` est constitué de lettres minuscules et de chiffres.([a-z][a-z0-9]*).

_Exemples:_

    new EnumClass('AS2', 'section', '',
      [['01','Académiques'],
      ['02','F/H politiques'],
      ['10','Romanciers'],
      ['20','VIPs'],
      ['30','Presse']])

    new EnumClass('AS2', 'Section', 'Redaction')
    // La liste des sections est déclarée par un utilisateur ayant un credential 'Redaction'
    new EnumClass('AS2', 'Sujet', 'CoDir')
    // La liste des sujets est déclarée par un utilisateur ayant un credential 'CoDir'

# Classes de documents - `DocClass`
Le nom d'une classe de documents est constitué d'une majuscule, suivie de lettres majuscules ou minuscules et de chiffres.([A-Z][A-Za-z0-9]*).

Le nom d'une propriété d'une classe de documents est constitué d'une minuscule, suivie de lettres majuscules ou minuscules et de chiffres.([a-z][A-Za-z0-9]*).

Les **valeurs** des propriétés dites _key_ sont des _string_ du jeu de caractères base64-URL `a-z A-Z 0-9 - _`.
- `p1` : valeur de la propriété _key_ `p1` (c'est un base64-URL).
- `p1_`  hash court de la valeur de la propriété _key_ `p1`. La valeur est n'importe quoi, le hash court est un base64-URL.

Tuple de propriétés `p1_p2` 
- la valeur est le hash court de l'encodage de l'array des valeurs des propriétés `p1 p2`.

### Déclaration d'une classe de documents
Elle nomme la classe et cite ses _index_, des propriétés ou tuple de propriétés indexées et en conséquence lisibles non cryptées dans la base de données d'un service.

    Classe: DocClass
    constructor (svc: string, docCl: string, subClBy: string, sync: boolean, indexes: any)

- `svc`: code du service
- `docCl`: nom de la classe du document.
- `subClassBy`: quand la classe d'implémentation est une sous-classe de la classe principale, nom de la propriété qui donne cette sous-classe.
- `sync`: _true_ quand la classe de documents est _synchronisable_.
- `indexes: { p1_p2: TYPE, p3: TYPE ... }`
  - une entrée par _index_ donne, le nom de la propriété `p1` (ou `p1_`) ou le tuple `p2_p3`.
  - le premier index cité est la _clé primaire_, type `PKEY` (c'est la seule de ce type).

Les `TYPE` sont: `KEY PKEY HKEY SET HSET INT FLOAT STRING`
- `PKEY KEY SET` : Index de propriété / tuple **IMMUABLE** de _key_ élémentaire ou _set_
  - `p1_: KEY` : valeur de l'index hash(v1)
  - `p1: KEY` : valeur de l'index v1 (sans hash) v1 ayant une syntaxe base64-URL.
  - `p1_p2: KEY` : valeur de l'index hash(v1 / v2)
  - `PKEY KEY`: valeur élémentaire
    - la comparaison est par égalité stricte: `p1 = x1`.
  - `SET`: set de valeurs: h1;h2;h3 ....
    - la comparaison `p1 contains_any(x1, x2, ...)` retourne _true_ si une des valeurs du set `p1` est égale à l'une des valeurs x1 ou x2 ou ... 

- `HKEY HSET` : Index **historisé** de propriété / tuple MUTABLE de _key_ élémentaire ou _set_.
  - la valeur de l'index est le set de l'historique daté des valeurs : `271@h1;272@h2;....`
    - `271` : l'instant le plus récent où cette valeur a été affectée. A chaque mise à jour cet historique est réduit aux seules valeurs rencontrées au cours des 2 dernières années ce qui évite des historiques à rallonge.
    - l'index permet de savoir si une valeur x1 **a été un jour (récent)** une valeur de cette propriété / tuple: pour savoir si elle l'est encore ou non il faut lire la vraie valeur de la propriété / tuple dans le document.
  - `HKEY`: p1 a une valeur élémentaire
    - la comparaison `p1 contains_any(x1, x2, ...)` retourne _true_ si LA valeur de `p1` a, un jour, été égale à x1 ou à x2 ou ...
  - `HSET`: set de valeurs: `h1;h2;h3`
    - TOUTES les valeurs `h1 h2 ...` sont ajoutées à l'historique.
    - la comparaison `p1 contains_any(x1, x2, ...)` retourne _true_ si une des valeurs du set des valeurs de `p1` a, un jour (récent), été x1 ou x2 ou ... 
   
- `INT FLOAT STRING` : Index de propriété ayant une valeur supportant les comparaisons d'égalité ou d'ordre (LT LE EQ GE GT). Utilisation dans les _report_.

_Exemples:_

    new DocClass(svc, 'Auteur', '', true,
      { autid_: PropType.PKEY, section: PropType.KEY, nomAuteur: PropType.KEY })

    new DocClass(svc, 'Publication', '', true,
      { pubid_: PropType.PKEY, autid: PropType.KEY, sujets: PropType.HSET, volume: PropType.INT})

    new DocClass(svc, 'Note', '', true,
      { pubid_noteid: PropType.PKEY, pubid: PropType.KEY, autid: PropType.KEY} )


## Définition d'un document ou d'une collection _synchronisable_
**Une définition est toujours interprétée relativement à un couple `svc/org`**, l'espace global des documents étant partitionné par service et pour chaque service par organisation.

## Définition d'UN document
Une telle définition référence exactement UN document (existant ou non) **synchronisable**.

Forme `docCl/pk ['zola']`
- Le document est de classe `docCl`.
- `pk` est la propriété ou le tuple de clé primaire.
- `[$0]`: où $0 est la valeur de la clé primaire. Si celle-ci a la forme d'un tuple 'p1_p2' ou d'une propriété 'p1_', _$0_ est le hash court des valeurs de p1 et p2 ... séparées par `,` (sinon c'est la valeur de 'p1').

**Une session peut _s'abonner_ à une définition d'un document en la citant:**
- elle recevra une **notification** à chaque fois que le document change de valeur ou est supprimé, où à sa création si l'abonnement a été posé _avant_ création du document.

**Une session peut demander la synchronisation d'un document en citant**,
- `defCl`: la classe de sa définition, par exemple `Auteur/autid`
- `args`: la liste des valeurs (ici une) `[$0]` applicable à la définition, par exemple `['zola']`.
- `v`, le numéro de version qu'elle détient déjà ou 0 si elle n'en détient pas.
- Retour:
  - si v = 0: contenu du document ou _null_ s'il n'existe pas / plus.
  - si v != 0: mode INCRÉMENTAL
    - si le document existe et que sa version actuelle est supérieure à v, retour du contenu du document mis à jour depuis v.
    - si le document existe et n'a pas changé depuis v, retour _null_.
    - si le document a été supprimé depuis v, retour d'un document vide de statut DELETED dont la version v est la date-heure de sa suppression.

## Définition d'une _collection_ **synchronisable** de documents 
Une telle définition référence exactement une collection de documents synchronisable (vide ou non).

La forme générale d'une définition de collection est `DocCl` ou `DocCl/t1` ou `DocCl/t1/t2`:
- la définition `DocCl` correspond à **la liste de tous les documents existants de cette classe** sans sélection sur les valeurs de leurs propriétés.
- `t1` propriété `p1` ou tuple `p1_p2` sur lequel s'effectue la sélection (idem pour `t2`).

**Une session peut demander la synchronisation d'une collection en citant**,
- `defCl`: la classe de sa définition, par exemple:

    Publication/autid
    Publication/autid/sujets

- `args`: les valeurs `[$0, $1]` des tuple filtre `t1 t2`:
  - Exemple `Publication/autid`
    - `autid` est de type KEY: la valeur de filtre `$0` peut être:
      - soit une valeur unique: `'zola'`. _Les publications de 'zola'_ 
      - soit une liste de valeurs: `'zola,hugo'`. _Les publications de 'zola' OU de 'hugo'_ 
  - Exemple `Publication/autid/sujets`
    - `autid` est de type KEY: la valeur de filtre `$0` peut être:
      - soit une valeur unique: `'zola'`. _Les publications de 'zola'_ 
      - soit une liste de valeurs: `'zola,hugo'`. _Les publications de 'zola' OU de 'hugo'_ 
    - `sujets` est de type HSET (multiple et historisée). La valeur de filtre `$1` une liste de valeurs: `'social,politique'`. _Les publications de 'zola' OU de 'hugo', dont les sujets contiennent soit 'social', soit 'politique'_ .
- `v`, le numéro de version qu'elle détient déjà ou 0 si elle n'en détient pas.
- Retour:
  - si v = 0: la liste de tous les documents correspondant à la définition est retourné, la liste pouvant être vide.
  - si v != 0: mode INCRÉMENTAL. Une liste de documents (possiblement vide) est retournée et contient:
    - tous les documents répondant à cette définition dont le contenu a changé depuis v, ce qui inclut des documents dont les propriétés font qu'ils apparaissent comme _ajoutés_ à la collection depuis v.
    - certains documents ont un statut DELETED et porte une version qui est la date-heure de sa suppression: ce sont des documents qui ont fait partie de la collection _récemment_ mais ont été supprimés depuis.
    - certains documents ont un statut QUIT: ils ont fait partie de la collection _récemment_ mais n'en font plus partie maintenant. 
      - la session peut mettre à jour l'état courant de sa collection en y enlevant leur référence,
      - elle peut garder ce dernier état du document, qui peut être référencé par ailleurs, dans d'autres collections ou isolément en tant que tels.

### Sélections
Uné sélection cite une propriété / tuple ayant un index de type:
- `KEY`: si la propriété / tuple est **élémentaire et immuable**:
  - `Publication/autid ['zola,hugo']` - les publications de 'zola' OU de 'hugo': l'index `Publication/autid` est de type _KEY_, puisqu'une publication ne change pas d'auteur.
- `HKEY`: si la propriété / tuple est **élémentaire et mutable**:
  - `Auteur/section ['romanciers']` - les auteurs de la section 'romanciers': l'index `Auteur/section` est de type _HKEY_, 'H' parce qu'un auteur _peut_ changer de section.
  - `Auteur/section ['romanciers,vips']` définit les auteurs qui sont classés 'romanciers' OU 'vips'.
- `HSET`: si la propriété / tuple est un **set de valeurs et mutable**:
  - `Publication/sujets ['social,politique']` - les publications ayant pour UN DE LEURS sujets 'social' ou 'politique': l'index est de type _HKEY_, 'H' parce qu'une publication _peut_ avoir des sujets ajoutés ou retranchés au cours de sa vie.

**Remarque**: la sélection par _clé primaire_ `Auteur/autid ['zola']` est une sélection par _primary key_, elle retourne UN seul document (pas une liste) ou _null_.

> Pour que le texte d'une définition soit bien _identifiant_, quand une valeur est une liste de termes séparées par des virgules (quand il y en a plusieurs), la liste est triée. Sémantiquement `Publication/sujets ['social,politique']` et `Publication/sujets ['politique,social']` sont identiques mais pour que leurs _strings_ soient identifiants les éléments listés dans l'ordre alphabétique (de leur hash en général).

Quand une définition a deux sélections, pour des raisons de performance, il faut les déclarer dans l'ordre le plus discriminent: par KEY en tête, puis par HKEY, SET, HSET.

    Publication/autid/sujets ['zola', 'social,politique']

### Credentials requis pour s'abonner / se synchroniser à une _définition_

Un _credential_ détenu par un utilisateur pour un couple _svc / org_ est identifié par `nom, id`
- son **nom**,
- son **id**, un string clé identifiant, le string vide étant autorisé.

Pour accéder à une _définition_ d'un document ou d'une collection, la session doit fournir un ou plusieurs _credentials_:
- une première liste de credentials correspondant à la sélection principale.
- une seconde liste de credentials correspondant à la sélection secondaire s'il y en a une.

#### Exemples
Pour accéder à la collection `Auteur`,
- 1 groupe d'un credential est déclaré: `[[redac@]]`

Pour accéder au document `Auteur/autid [$0]`, où `$0` est un identifiant d'auteur.
- une liste de 3 credentials est déclaré: 
  [`credaut@$0`, `redac@1`, `redac@{Auteur.$0.section}`]
  - soit un credential `credaut@$0` dont l'id est celle de l'auteur passé en argument 0.
  - soit le credential `redac@1` dont l'id est `1` (celui du _comité de rédaction_)
  - soit le credential `redac@(Auteur.$0.section)` dont l'id est la propriété _section_ du document _Auteur_ dont la pk est donnée par l'argument $0: 
    - `Auteur.$0` ... désigne un _Auteur_ `a` (ou aucun),
    - ... `.section` désigne la valeur de la propriété _section_ de cet auteur `a`.

**Remarques:**
- dans le dernier cas, le service devra accéder au document _Auteur/pk ['zola']_ `a`, récupérer sa _section_ `romancier`, pour savoir ... s'il a le droit de le faire, en l'occurrence si la requête a un credential `redac@romancier`.
- pour chaque _groupe_ de credentials, le service tente de les trouver dans l'ordre cité, en supposant que le premier est plus souvent présent que les autres.
- il y a plusieurs _groupes_ parce qu'une définition peut être à la croisée de plusieurs usages / droits d'accès: un pour un _auteur_, un pour les _sujets_ ...

### Déclaration des _templates_ de _définitions_
Cette déclaration a plusieurs buts:
- s'assurer à la déclaration d'un périmètre qu'il ne référence que des _définitions_ valides, connues / bien formées et vérifiées au chargement de l'application.
- pour une classe de documents donnée, savoir quelles définitions peuvent avoir été souscrites.
- déclarer les groupes de credential s'appliquant à chacun.

    constructor (svc: string, docCl: string, tupleP?: string, tupleS?: string)

    credA (igrp: number, credName: string, idc: string) : DefClass

    credB (igrp: number, credName: string, iarg: number) : DefClass

    credC (igrp: number, credName: string, docCl: string, iarg: number, tuple: string) : DefClass

    Exemple:
    new DefClass(svc, 'Publication', 'autid', 'sujets')
      .credA(0, 'redac', '1')
      .credB(0, 'credaut', 0)
      .credC(0, 'redac', 'Auteur', 0, 'section')

- `svc` : par exemple `AS2`
- `docCl` : classe du document, par exemple `Publication`.
- `tupleP`: propriété / tuple de sélection primaire (si elle existe), par exemple `autid`.
- `tupleS`: propriété / tuple de sélection secondaire (si elle existe), par exemple `sujets`.

- Déclaration des credentials pour chaque liste P (0) ou S (1): 
  - `credA(0, 'redac', '1')` --> `redac@1`
  - `credB(0, 'credaut', 0)` --> `credaut@$0`
  - `credC(0, 'redac', 'Auteur', 0, 'section')` --> `redac@{Auteur.$0.section}`

  - Un terme de la liste référence le nom d'un credential et donne son ID selon trois formats possibles:
    - (A) `@1` : credential d'ID explicite 1.
    - (B) `@$i` : credential dont l'ID est le ième argument de la définition.
    - (C) `@{docCl@$i.prop}` : 
      - `docCl` : classe du document.
      - `$i` : argument (0 ou 1) donnant sa _pk_.
      - `prop` : propriété du document donnant l'ID du credential.

# Périmètres de documents et collections de documents
Un _périmètre_ est déclaré par un triplet `svc, org, nom` et une liste _d'arguments_ positionnels.

C'est un ensemble de _définitions_ du même couple `svc`, `org` dont les _clés_ sont obtenues depuis les _arguments_ du périmètre. Ceux-ci peuvent correspondre:
- `v` : soit a des valeurs élémentaires: `'zola'`
- `s` : soit à des sets de valeurs: `['social','politique']`, les valeurs étant triées.

La _classe_ d'un périmètre est un _template_ de cette liste. 

### Exemples
#### PerimClass `PubAuteur`
- La classe a un seul argument `0`: l'ID d'un auteur.
- elle comporte les définitions suivantes:
  - `Auteur/autid [0]` : LE document _Auteur_ dont _autid_ (sa primary key) est la valeur du premier argument du périmètre. 
  - `Publication/autid [0]` - la collection des publications dont la propriété `autid` a pour valeur le premier argument.

Depuis ce _template_ on peut définir par exemple deux instances de périmètres:
  - `pz = PerimClass.of('PubAuteur').inst(['zola'])`
  - `ph = PerimClass.of('PubAuteur').inst(['hugo'])`

#### PerimClass `AuteursSection`
- la classe a un argument `0` qui est le code d'une section.
- elle a une collection: `Auteur/section [0]` les auteurs ayant la section indiquée.

Le périmètre `pas = PerimClass.of('AuteurSection').inst(['romanciers'])` est une seule collection, tous les documents _Auteur_ ayant pour section _romanciers_.

#### PerimClass `PubAuteurSujets`
La classe a 2 arguments:
  - `0`: l'ID d'un auteur,
  - `1`: une liste de codes de sujet.
et 2 _définitions_: `Auteur/autid [0]` et `Publication/auitd/sujets [0,1]`

Le périmètre `p = PerimClass.of('PubAuteurSujets'.inst(['zola', 'social,politique'])` contient:
  - LE document `Auteur/autid ['zola']`: LE document _Auteur_ dont _autid_ (primary key) est 'zola',
  - La collection `Publication/auitd/sujets ['zola', 'social,politique']`: la liste des publications dont l'auteur est `zola` ET dont les sujets contiennent soit `social`, soit `politique`.

#### PerimClass `PubNote`
La classe a un argument `0` (une liste de codes de sujet) et contient 2 collections:
- `Publication/sujets [0]` : collection des documents _Publication_ dont la propriété _sujets_ contient un des codes de l'argument.
- `Note/sujet [0]` : collection des documents _Note_ dont la propriété _sujet_ a pour valeur l'un de ceux cités dans l'argument.

### Déclaration d'une classe de périmètre: 

`PerimClass(svc: string, name: string, role: string, auto: boolean, args: string, 
  ...def: [DefClass, number[]])`
- `svc`: par exemple AS2.
- `name` : code identifiant du périmètre.
- `role` : (cf. ci-après).
- `auto` : si _true_ le périmètre est _automatique_ sinon _à la demande_.
- `args` : une lettre `v` ou `s` pour chaque argument indiquant si l'argument est une _valeur_ ou un _set de valeurs_. 
  - par exemple `ass` signifie: 3 arguments, `0` étant une valeur et `1` et `2` étant des sets de valeurs.
- `...def`: liste de couple citant, 
  - une _classe de définitions_ du périmètre,
  - 

_Exemple:_ `Decl.perim('AS2', 'PubNote', 'relecteur', true, 's', 'Publication/sujets@$0', 'Note/sujet@$0')`

#### Rôles
Une session se déroule sous restriction d'une liste de couples `org role` 
Par exemple un utilisateur peut avoir une session avec des rôles _stock_ et _ventes_ pour une boutique `B1`, mais seulement un rôle _comptabilité_ pour `B2`. En pratique:
- la session a les credentials qui lui donnent accès,
  - aux périmètres ayant pour rôle `stock` pour l'organisation `B1`,
  - aux périmètres ayant pour rôle `ventes` pour l'organisation `B1`,
  - aux périmètres ayant pour rôle `comptabilité` pour l'organisation `B2`,
- la session peut donc accéder à toutes les données délimitées par ces périmètres mais PAS aux autres, d'où une économie de volume et d'accès au réseau en n'allant pas chercher des données hors de l'intérêt actuel de la session.

L'interface graphique permet à l'utilisateur de mettre _on/off_ les couples `org role` de sa session:
- _off_: restriction de la liste des périmètres accédés,
- _on_ : extension de cette liste.

L'essentiel des _process métiers_ auxquels une session a accès sont contrôlés par des _données_: l'accessibilité aux périmètres selon leur `org role` donne accès aux _process_ correspondants.

##### _Process_ utilisables d'une session
L'essentiel des _process métiers_ auxquels une session a accès sont contrôlés par des _données_: l'accessibilité aux périmètres donne accès aux _process_ correspondants:
- certaines _opérations_ dans ces process peuvent requérir toutefois des credentials spécifiques ou des propriétés spécifiques d'un credential.
- la disponibilité d'un _process_ peut être testée par l'interface graphique par l'existence, a) soit d'un périmètre, b) soit plus largement par un couple `org role` qui définit une liste de périmètres.

Mais le droit d'usage de certains process peut ne pas être lié à un périmètre, par exemple:
- lister les _sujets_: _sujet_ est une énumération dont il n'y a pas lieu _a priori_ de restreindre l'accès, le process est peu stimulant (liste de code / libellés).
- **accéder aux _notes_ d'un _sujet_** en revanche est plus intéressant, 
  - soit par accès au périmètre correspondant pour un accès synchronisé,
  - soit par un _report_: aucun périmètre n'est déclaré, mais un credential spécifique est nécessaire.
- si l'objectif était de lister les sujets pour lesquels la session peut accéder aux notes, la liste des _sujets_ n'est pas celle de l'énumération mais elle est obtenue depuis les credentials de l'utilisateur: il n'a pas forcément accès à tous les _sujets_.

Pour permettre ça, l'application a la possibilité de déclarer des couples `org role` indépendamment de ceux basés sur les accès aux données mais directement par l'existence d'un credential. Cette liste explicite _additionnelle_ est mémorisée dans la base locale _cache_ de l'utilisateur afin d'être disponible en mode _avion_.

En conséquence les _menus / boutons_ d'accès aux _process_ peuvent avoir un affichage contrôlé par,
- soit l'existence d'un périmètre OU la possibilité d'instancier un périmètre.
- soit indirectement par l'existence d'un credential.

> La connaissance des _roles_ que peut tenir un utilisateur a une influence directe sur les possibilités proposées par l'interface graphique qui exemple ne proposera pas de _liens / boutons / pages_ associés aux fonctionnalités _comptables_ pour une boutique pour laquelle l'utilisateur n'a pas les credentials requis.

#### Périmètres _automatiques_ et _à la demande_
**Les périmètres _automatiques_** sont _synchronisés_ dans une session sans que l'utilisateur ait besoin de les désigner explicitement.

Ils sont listés ainsi depuis la liste des _credentials_ de la session. Pour chaque credential `c` de nom `cn` et d'ID `cid`, on scanne les classes de périmètres `CP` ayant le flag _auto_:
- `CP` ne doit avoir qu'un _argument_.
- pour chaque _définition_ `def` de `CP`:
  - `CP.def` ne doit avoir qu'un seul groupe `def.g` de credentials requis.
  - pour chaque _credential_ `x` de `def.g`, si le nom de `x` est égal à `cn`, c'est que `c` "autorise" la définition `CP.def`. 
- si toutes les définitions `def` de `CP` sont "autorisées" par `c`, la classe de périmètres `CP` est "autorisée" par le credential `c`: le périmètre `CP(cid)` est un périmètre automatique pour la session.

A l'issue de cette opération, la liste des périmètres automatiques **possibles** est connue.

**Les périmètres _à la demande_** sont explicitement désignés en mode synchronisé ou incognito suite à une action / demande de l'utilisateur:
- un périmètre demandé est synchronisé pour la session, jusqu'à ce que la session l'efface: il est _transient_.
- l'utilisateur peut _inscrire_ ce périmètre dans ses _bookmarks_ dont la liste est conservée dans la _Safe Box_ de l'utilisateur.

> Une session _synchronisé ou incognito_ dispose de la liste des périmètres automatiques _possibles_ et des périmètres de la liste des _bookmarks_. Cette liste est mise à jour a) à l'ajout / suppression d'un credential, b) à l'inscription / effacement d'un périmètre dans les _bookmarks_.

> Un périmètre de cette liste est _actif_ quand son couple `org, role` est listé dans les options de la session.

**En mode _synchronisé_**, les périmètres actifs sont _synchronisés_ dès le début de la session:
- un abonnement est posé sur leurs définitions et une synchronisation est lancée.
- ils sont maintenus à jour jusqu'à la fin de la session.
- la liste des périmètres, leurs documents et collections sont conservés dans la base _cache_: ils seront accessibles en mode _avion_.

**En mode _incognito_**, ils ne sont synchronisés qu'à la première demande _fetch_ indiquant que la session va accéder **effectivement** aux documents et collections du périmètre.

**En mode _avion_**, les documents et collections d'un périmètre ne sont lus de la base _cache_ et rendus accessibles à la session qu'après un premier _fetch_.

> Une session en mode _avion_ dispose des périmètres (leurs documents et collections) qui étaient soit _automatiques_, soit _cités en bookmark_ lors de la fin de la dernière session exécutée en mode _synchronisé_ sur le terminal. Si au cours de cette session des _options_ `org, role` étaient _off_, l'état des périmètres correspondant en _cache_ est plus ancien que ceux attachés à une option _on_.

# Synchronisation des _périmètres_ dans une session

Une session détient un _store_ de documents et collections pour chaque couple `svc org`: ceci représente l'état en session des périmètres, documents et collections.

### État d'une définition en _DocStore_
L'état de chaque _définition_ est enregistré en _DocStore_ dans un item unique par définition. Les propriétés sont les suivantes:
- `sat`: _service assertion time_. La plus récente synchronisation effectuée sur cette définition a eu lieu lors d'une opération de date-heure `dh` qui est inscrite en tant que `sat`. A cette date-heure `sat` le service **affirme** que le document / collection avait bien la version `sv` et que le contenu a été transmis en résultat (si la session n'en détenait qu'une version antérieure ou pas du tout).
- `sv`: _service version_, version du document / collection détenue par le service à la date-heure `sat`.
- `lat`:  _local assertion time_. date-heure `sat` du document / collection lors de la dernière sauvegarde locale en Cache.
- `lv`: _locale version_, version du document / collection `sv` lors de la dernière sauvegarde locale en Cache.
- `syncSt`: propriété fugitive au cours d'une synchronisation:
  - 0: ni en file d'attente, ni demandée au service
  - 1: en file d'attente,
  - 2: demandée au service mais pas revenue,
  - 3: demandée au service et revenue,
  - 4: une notification de changement a été reçu, à resynchroniser.

### `fetch` : état d'un périmètre en _DocStore_
Deux propriétés qualifie l'état de synchronisation d'un périmètre en _DocStore_:
- `status`:
  - 0-inactif: le périmètre n'a jamais fait l'objet d'une demande `fetch`.
  - 1-inscrit (pas encore abonné): dès qu'un périmètre a fait l'objet d'une demande `fetch` il devient _inscrit_,
  - 2-abonné: le périmètre a été abonné auprès de son service, des notifications peuvent parvenir concernant des mises à jour de ses _définitions_.
  - 3-synchronisation demandée au moins une fois.
- `[min, last]`
  - `min` : si non 0 toutes les définitions ont été synchronisées (`sat`) pour la dernière fois à la date-heure `min` ou au-delà.
  - `last`: date-heure de synchronisation (`sat`) la plus récente des définitions. 

En d'autres termes si `min` n'est pas 0, toutes les définitions du périmètreont été synchronisées entre `min` et `max`.

**Remarques sur le début de session et en cours de session:**
- _sauf en mode avion_, la session régénère la liste des abonnements aux documents / collections pour tenir compte de ceux qui n'étaient pas abonnés et nouvellement requis.
- _sauf en mode incognito_, en début de session ses définitions sont chargées depuis la mémoire _cache_ de l'application pour l'utilisateur: ainsi le _DocStore_ possède déjà chargé, tout ou partie de ses documents et collections, mais dans un état possiblement retardé et à vérifier.
- _sauf en mode avion_, tous les documents / collections font l'objet d'une demande de _synchronisation_.

Une _synchronisation_ prend du temps: pour un périmètre donné, elle peut faire l'objet de plus d'une requête, ce qui fait que **l'état** d'un périmètre ne peut être connu qu'à l'issue des requêtes successives, et non immédiatement après le `fetch`.

#### Option `waiting` d'un `fetch`
Quand la session effectue un `fetch` sur un ou des périmètres, les documents / collections de chaque périmètre sont certes _techniquement_ présents en mémoire mais,
- possiblement vide de données,
- quand il a des données, elles sont potentiellement retardées, et de ce fait plus ou moins incohérentes entre elles.

Pour qu'un périmètre soit raisonnablement _affichable / interprétable_, la session effectue un appel `fetch waiting` qui reste bloqué jusqu'à ce que tous les documents / collections du périmètre **aient été a minima synchronisés une fois**. 
- Au retour les propriétés `[min, last]` du périmètre donnent l'information plus fine des date-heures de synchronisation effectives des documents et collections.

### _Watch_ d'un périmètre: `setPerimeterWatcher` / `cancelPerimeterWatcher`
On peut poser un _watcher_ sur un périmètre `p` en spécifiant une fonction `action` à invoquer à chaque fois que le périmètre `p` changera de contenu: mise à jour de ses documents, ou de ses collections ou des documents de ses collections.

Ces changements peuvent avoir pour origine indifféremment, soit la session elle-même, soit une autre session, soit même un traitement asynchrone périodique du service.

Le retour de `setPerimeterWatcher` est un ID qui permet de détruire le _watcher_ (en particulier en sortant de la vue qui l'a posé).

La fonction `action` reçoit en argument:
- l'ID du _watcher_ qui a été déclenché,
- le périmètre dont la mise à jour a causé le déclenchement de l'action,
- le `[min, last]` de ce périmètre après le déclenchement de l'action.

## Cycle de vie des périmètres au cours d'une session
Les _classes de périmètres_ sont définies de manière déclarative (comme une _configuration_) statiquement pour chaque service de l'application.

En début de session, 
- les _périmètres automatiques_ sont générés en fonction des credential de la session:
  - la mise à jour des credentials peut modifier la liste des périmètres _possibles_.
  - ils sont actifs / inactifs selon que leur `org, role` (qui ouvre / ferme une fonctionnalité pour une organisation) a été coché ou décoché par l'utilisateur.
  - s'ils sont _actifs_ un _fetch_ est demandé pour eux afin que leur contenu soit disponible au plus tôt sans avoir besoin d'avoir fait une demande explicite.
- les _périmètres sur demande_ sont générés à la demande de l'utilisateur et sont conservés en tant que _bookmarks_.
  - ils peuvent être activés / désactivés individuellement par l'utilisateur.

En mode synchronisé, quand un périmètre est inactivé il n'est plus synchronisé. Les documents / collections devenus a priori _inutiles_ ne sont pas pour autant purgés de la _cache_:
- ils pourraient être ultérieurement être redemandés,
- au pire ils finiront par disparaître par _obsolescence_ en ayant une date d'assertion trop vieille.

La mémoire de la session (les DocStore_) et la mémoire _cache_ de l'application pour l'utilisateur sont en conséquence plus ou moins chargées selon l'historique des sessions exécutées sur le terminal:
- l'état de la mémoire de la session peut être affiché sur demande en cours de session.
- HORS session, le _volume utile_ de chaque _cache_ des utilisateurs ayant déclaré ce terminal de confiance est calculable. Ceux-ci sont censés se connaître et avoir confiance entre eux:
  - ils peuvent supprimer des bases quand ils jugent que le volume occupé sur le terminal est excessif, ce qui ne détruit aucun document, ceux-ci étant toujours disponibles dans le _services cloud_.
  - ils ne peuvent en aucune façon accéder aux contenus (cryptés).
- en cours de session, l'utilisateur peut afficher, outre le volume total, un état détaillé de la _cache_ par périmètre.

# Initialisation d'une session

## Authentification et choix d'options
Le choix du mode est fait AVANT authentification, en cochant / décochant les cases _accès à Internet_ et _accès à la mémoire locale du terminal_: dans un _browser_ cette mémoire persistante est cantonnée dans l'espace dédié au _domaine_ du site hébergeant l'application (d'accès direct difficile, mais quoi qu'il en soit son contenu est crypté par la clé K de l'utilisateur).

**Après authentification**, un choix est proposé si le terminal est considéré de confiance et que l'accès à Internet n'a pas été décoché:
- **mode _sync_ sans reset** de la base _Cache_: coché par défaut.
- **mode _sync_ AVEC reset** de la base _Cache_: cocher ce choix produit une alerte et demande confirmation avant ré-initialisation du _Cache_.

Si le terminal n'est pas de confiance, le mode _incognito_ est le seul choix.

> En mode _synchronisé_ et _incognito_ la _Safe Box_ est en mémoire, pas en mode _avion_.

### Étape (A) _ouverture / création_ de la base locale _cache_ de l'application pour l'utilisateur
En mode _synchronisé_ à tout moment le choix de la sélection _RESET Cache_, relance cette phase.

#### Mode _synchronisé_
- calcul des `périmètres` _automatiques_ depuis les credentials de la _Safe Box_ et mémorisation en _cache_.
- récupération des `prefs` de la _Safe Box_ et inscription en _Cache_.
- récupération des `options` de la _Safe Box_ et inscription en _Cache_.
- récupération des `bookmarks` de la _Safe Box_ et inscription en _Cache_.

#### Mode _avion_
Si l'item _options_ n'existe pas en base _cache_, c'est qu'elle vient d'être créée vide: alerte, mode impraticable faute de données et retour au _login_.
- récupération des `périmètres`, des `prefs` et des `options` depuis _Cache_.

#### Mode _incognito_
- calcul des `périmètres` depuis les credentials de la _Safe Box_.

#### En fin de cette étape
La mémoire de la session dispose:
- des options:
  - `[org roles]`:, 
  - `pref`: dernière préférence choisie.
- des **préférences**,
- des **bookmarks**,
- des **périmètres** calculés depuis ces credentials,
- sauf en mode _incognito_ d'une base locale _cache_.

### Étape (B) : sélection des options
Il est proposé à l'utilisateur d'éditer s'il le souhaite,
- la sélection effective des couples `org role` proposée,
- le choix de la préférence d'affichage / comportement proposée,
- puis de valider ses choix.

> Dans le cas le plus simple, après authentification de l'utilisateur, un seul appui sur un bouton suffit pour lancer sa session.

Depuis cette page en mode _synchronisé_ et _incognito_ l'utilisateur peut ouvrir sa _Safe Box_ et y mener plusieurs actions. Certaines d'entre elles provoquent le retour à l'étape (B) et le ré-affichage de la sélection des options:
- suppression de credentials,
- édition d'une ou plusieurs préférences.

### Étape (C) : initialisation de la session

#### En mode _synchronisé_
L'objectif est de charger le maximum de données dans _cache_ pour en disposer en mode avion.

De la liste des **périmètres** établie en phase (A) et des options choisies en phase (B), et de la liste des **bookmarks** une liste des _périmètres à activer_ est établie et un `fetch` lancé sur celle-ci.

#### En mode _avion_
Il n'est pas utile de lancer un fetch sur les périmètres actifs, la première demande par l'application chargera en _DocStore_ le périmètre depuis la base _cache_.

### Étape (D) : au cours de vie de la session
Des `fetch waiting` sont demandés par l'application et / ou des _watchers_ sont posés par les vues.

Lors d'un `fetch`, la souscription est calculée par l'application. Pour chaque `def` les paramètres éventuels de la notification à produire (titre, texte ...) sont obtenus le cas échéant en interprétant les _options_ courantes de la session.

#### Interprétation de la liste des périmètres
De cette liste et des couples `[org role]` de `options`, le _générateur de périmètre de l'application_ obtient la liste des _defs_ des souscriptions _à abonner et synchroniser_ et pour chaque `def` définit le _message_ éventuel de la notification à produire: 
- la `docCl` détermine si oui ou non ce message est à générer,
- la personnalisation du message peut faire intervenir: a) le champ _name_ du credential associé, b) des flags / libellés inscrits par l'utilisateur dans ses préférences.

La _requête de souscription d'une session_ pour chaque couple `svc org` au site du service cloud qui le gère, est calculée depuis les **périmètres actifs** de la liste issue du _générateur de périmètre de l'application_.

#### Ré-interprétation en cours de session (sauf _mode avion_)
Deux catégories d'événements peuvent rendre obsolète la liste des périmètres et contraindre à la régénérer:
- l'apparition de nouveaux _credentials_, voire l'auto-révocation par l'utilisateur d'un de ses credentials, voire enfin la détection suite à une arrivée de notification qu'un credential a été supprimé par le service cloud.
- l'éditions des _options_ par l'utilisateur.
  - la liste des organisations peut être réduite / étendue ce qui a un impact sur les menus de choix des organisations.
  - le fait de cocher / décocher un couple `org role` dans _options_ influe sur la génération de la liste des périmètres à générer.

Sur détection de ces situations, la liste des credentials est régénérée et si elle a changé par rapport à celle en cours,
- de nouvelles souscriptions sont émises,
- des synchronisations sont lancées pour les périmètres ajoutés.
- les documents et collections des périmètres qui étaient actifs et ne sont plus requis sont conservés,
  - des vues peuvent continuer à les afficher,
  - leur synchronisation est toutefois suspendue.

### Étape (D) : clôture de la session
Pour le mode _avion_ il n'y a rien de particulier à faire.

Dans les autres modes il faut changer la liste des souscriptions afin de ne plus avoir QUE celles qui restent _en veille hors ligne_ afin de remonter aux browsers les notifications textuelles des événements importants.

L'utilisateur _peut_ fixer à cette occasion des **options de clôture**:
- ne plus émettre que certaines des notifications (ou aucune),
- fixer certains messages ...

Le _générateur de périmètre de l'application_ est invoqué à nouveau avec l'option _clôture_ pour définir les _messages_ des notifications qui restent à produire après la fermeture de la session et en particulier le texte des _messages_.

Pour chaque couple `svc org` la souscription régénérée (ou supprimée) est émise au service cloud en charge.

# Abonnements aux _définitions_
Quelques questions :
- sous quelle forme les abonnements d'une session à une définition est-elle enregistrée ?
- quand un document d de classe docCl est modifié (créé / supprimé) comment le service obtient-il la liste des sessions abonnées afin de les notifier ?
- comment _purger_ les abonnements en déshérence posés il y a trop longtemps et que la session n'a pas supprimé (interrompue avant de pouvoir le faire) ?

### Enregistrement d'un abonnement d'une session à une définition
Le template d'une définition,
- porte sur une classe de documents `docCl`,
- comporte jusqu'à 3 _sélections_ portant sur 0 à 3 tuples: par exemple `p1_p2,p2`: soit `selId` ce string.

Un abonnement à UNE définition peut être décrit par:
- `docCl selId`,
- de 0 à 3 _valeurs_ `V0 V1 V2`

L'abonnement de la session `sa` à la définition `Publication/sujet@soc;pol;/autid@zola;hugo;` peut être enregistré dans une TABLE `SUBS` ayant les colonnes:
- _sessionId_: `sa`
- _docCl_: `Publication`
- _selId_: `sujet,autid`
- _V0_: `soc;pol;`
- _V1_: `zola;hugo`;

L'abonnement de la session `sa` à la définition `Publication/autid@zola;hugo;` peut être enregistré dans la TABLE `SUBS`:
- _sessionId_: `sa`
- _docCl_: `Publication`
- _selId_: `autid`
- _V0_: `zola;hugo;`

### Quand un document `d` de classe `docCl` est modifié (créé / supprimé) 
Il faut obtenir tous les abonnements de la table `SUBS s` _concernés_ par `d`:
- filtre majeur: s.docCl = 'Publication'.

La liste statique des _templates_ déclarés retourne que `Publication` supporte deux _définitions_ `sujet,autid` et `autid`
- le `SELECT DISTINCT sessionId FROM Publication x` est une UNION avec 2 clauses:
  - 1) `WHERE x.selId = 'sujet,autid' AND cval1`
  - 2) `WHERE x.selId = 'autid' AND cval2 `

Il y aura autant de clauses d'UNION qu'il y a de `selId` pour `Publication`.

Les conditions `cval cval2 ...` ont des expressions différentes selon que:
- la propriété filtrée `sujet autid` est a) mutable ou non, b) élémentaire ou liste.
  
    x.V0 = 'zola'
    x.V0 IN ('zola', 'hugo')
    INSTR(x.V0, `soc;pol;`) > 0

- la valeur la propriété dans le document `d` est une liste ou non.

... la valeur la propriété dans le document `d`:
- si c'est une valeur élémentaire IMMUTABLE, c'est la valeur de la propriété / tuple (hachée sauf exception).
- si c'est une valeur liste IMMUTABLE: c'est sa valeur sous forme liste.
- sinon elle est extraite de la _valeur historisée_ qui doit être conservée dans le document à côté de la valeur actuelle:
  - `264:soc;pol;263:truc;bidule;...`
  - de cette liste on obtient soc;pol;truc;bidule la liste de toutes les valeurs que le tuple a pu prendre _récemment_.

La sélection peut ramener _des faux positifs_ en raison du flou sur les valeurs historisées. Deux solutions sont possibles:
- obtenir du SELECT l'abonnement complet et affiner le filtre sur l'abonnement exact.
- historiser les valeurs avec précision: `t1:v1;v2; t2:v3 ...` où les `ti` sont des versions réelles du document. Il faut aussi considérer une date-heure limite de validité _universelle_ des abonnements, en supposant par exemple que les abonnements de plus de N jours sont obsolètes (et disposer de la date-heure dhs de souscription dans SUBS).

> Quoi qu'il en soit IL Y A TOUJOURS UN _RISQUE_ (plus ou moins faible) de notifier des sessions à tort ne serait-ce que parce que le service ignore la version exacte des documents détenue par les sessions.

La conséquence est seulement que:
- des _messages de notification_ peuvent s'afficher à tort dans les browsers des utilisateurs (avis de changement d'un document qui en fait n'a pas changé).
- des demandes de synchronisations inutiles seront effectuées (sans ramener de changement).

### TTL des sessions
TODO

# Réflexions: _messages_ des notifications.
En session disposer d'une liste: alertes sur évolutions des données
- l'utilisateur coche / décoche les messages de notifications pouvant parvenir, a) au cours de la session, b) après la fin de session. 
- groupés par org role,
- la b) est présentée pour ajustement / validation sur clôture de session.

Les messages _en cours de session_ sont gérés par l'application, pas par le _service worker_.

