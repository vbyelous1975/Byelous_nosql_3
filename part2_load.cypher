// Завантаження користувачів
LOAD CSV WITH HEADERS FROM 'file:///users.csv' AS row
MERGE (u:User {userId: toInteger(row.userId)})
SET u.gender = row.gender,
    u.age = toInteger(row.age),
    u.occupation = toInteger(row.occupation);

// Завантаження фільмів
LOAD CSV WITH HEADERS FROM 'file:///movies.csv' AS row
MERGE (m:Movie {movieId: toInteger(row.movieId)})
SET m.title = row.title,
    m.genres = split(row.genres, '|');

// Створення індексів
CREATE INDEX user_id IF NOT EXISTS
FOR (u:User) ON (u.userId);

CREATE INDEX movie_id IF NOT EXISTS
FOR (m:Movie) ON (m.movieId);

// Завантаження оцінок
CALL apoc.periodic.iterate(
    "LOAD CSV WITH HEADERS FROM 'file:///ratings.csv' AS row RETURN row",
    "MATCH (u:User {userId: toInteger(row.userId)})
     MATCH (m:Movie {movieId: toInteger(row.movieId)})
     MERGE (u)-[r:RATED]->(m)
     SET r.rating = toInteger(row.rating),
         r.timestamp = toInteger(row.timestamp)",
    {batchSize: 10000, parallel: false}
);

// Перевірка результатів
MATCH (u:User)
RETURN count(u) AS users;

MATCH (m:Movie)
RETURN count(m) AS movies;

MATCH ()-[r:RATED]->()
RETURN count(r) AS ratings;