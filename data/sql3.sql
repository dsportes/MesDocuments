SELECT pk, data FROM PUB p
JOIN json_each('["soc;", "eco;"]') j ON p.sujets LIKE '%' || j.value || '%'
UNION
SELECT pk, data FROM PUB p
JOIN json_each('["soc;", "eco;"]') j ON p.hsujets LIKE '%' || j.value || '%'

