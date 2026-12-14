BEGIN TRANSACTION;
CREATE TABLE IF NOT EXISTS "PUB" (
	"pk"	TEXT,
	"v"	INTEGER,
	"sujets"	TEXT,
	"hsujets"	TEXT,
	"data"	TEXT,
	PRIMARY KEY("pk")
);
INSERT INTO "PUB" VALUES ('12',1,'soc;eco;','','pub #1');
INSERT INTO "PUB" VALUES ('13',1,'pol;eco;',' ','pub #2');
INSERT INTO "PUB" VALUES ('14',1,'soc;pol;','eco;truc;','pub #3');
COMMIT;
