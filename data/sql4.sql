SELECT pk, data FROM PUB p
JOIN json_each('["pol;", "truc;"]') j WHERE instr(p.sujets, j.value) > 0
UNION
SELECT pk, data FROM PUB p
JOIN json_each('["pol;", "truc;"]') j WHERE instr(p.hsujets, j.value) > 0