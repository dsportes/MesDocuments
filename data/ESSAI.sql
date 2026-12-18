BEGIN TRANSACTION;
CREATE TABLE IF NOT EXISTS "ESSAI" (
	"pk"	TEXT,
	"v"	INTEGER,
	"sujets"	TEXT,
	"section"	TEXT,
	"data"	TEXT,
	PRIMARY KEY("pk")
);
INSERT INTO "ESSAI" VALUES ('12',1,'264:soc;eco;','romancier','ESSAI #1');
INSERT INTO "ESSAI" VALUES ('13',1,'264:pol;eco;','vips','ESSAI #2');
INSERT INTO "ESSAI" VALUES ('14',1,'264:soc;pol;263:truc;bidule;','romancier','ESSAI #3');
COMMIT;

# L'historique des valeurs:
# - La première celle actuelle et a TOUTES les valeurs actuelles
# - Les suivantes (historiques) n'ont QUE les valeurs de l'époque et disparues de l'actuelle

select pk, data from ESSAI where sujets LIKE '%soc;%';

select pk, data from ESSAI where instr(sujets, 'soc;') > 0;

SELECT pk, data FROM ESSAI p
JOIN json_each('["soc;", "eco;"]') j ON p.sujets LIKE '%' || j.value || '%';

SELECT pk, data FROM ESSAI p
JOIN json_each('["pol;", "truc;"]') j 
WHERE instr(p.sujets, j.value) > 0;

# A priori instr est plus rapide que LIKE qui de plus par défaut n'est pas case sensitive
SELECT pk, data FROM ESSAI p
JOIN json_each('["pol;", "machin;"]') j WHERE instr(p.sujets, j.value) > 0;

# Si section est mono-valué immutable le test égal est possible
SELECT distinct pk, data FROM ESSAI p
JOIN json_each('["soc;", "pol;"]') j WHERE instr(p.sujets, j.value) > 0
AND p.section = 'romancier';

# Si section est mono-valué immutable le test égal avec OR ou IN est possible
# quand la valeur du filtre est multiple
SELECT distinct pk, data FROM ESSAI p
JOIN json_each('["soc;", "machin;", "pol;"]') j WHERE instr(p.sujets, j.value) > 0
AND (p.section = 'romancier' OR p.section = 'vips')

SELECT distinct pk, data FROM ESSAI p
JOIN json_each('["soc;", "machin;", "pol;"]') j 
WHERE instr(p.sujets, j.value) > 0
AND p.section IN ('romancier;', 'vips;')

# Si section est mutable instr est requis
# que la valeur du filtre soit multiple ou non
SELECT distinct pk, data FROM ESSAI p
JOIN json_each('["soc;", "machin;", "pol;"]') j 
JOIN json_each('["romancier;", "vips;"]') s 
WHERE instr(p.sujets, j.value) > 0
AND instr(p.section, s.value) > 0