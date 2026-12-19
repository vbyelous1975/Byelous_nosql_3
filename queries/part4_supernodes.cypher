// Виявлення супервузлів у графі

MATCH (n)
WITH n, COUNT { (n)--() } AS degree
RETURN labels(n) AS nodeType,
       n.userId AS userId,
       n.title AS movie,
       degree AS connections
ORDER BY connections DESC
LIMIT 20;