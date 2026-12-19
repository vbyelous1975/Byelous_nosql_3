// Запит 1. Трилери із середнім рейтингом вище 4.0

MATCH (u:User)-[r:RATED]->(m:Movie)
WHERE 'Thriller' IN m.genres
WITH m, avg(r.rating) AS avgRating
WHERE avgRating > 4.0
RETURN m.title AS movie,
       round(avgRating, 2) AS averageRating
ORDER BY avgRating DESC;

// Запит 2. Користувачі, які поставили оцінку 5 більше ніж 50 фільмам

MATCH (u:User)-[r:RATED]->(m:Movie)
WHERE r.rating = 5
WITH u, count(DISTINCT m) AS movieCount
WHERE movieCount > 50
RETURN u.userId AS userId,
       movieCount
ORDER BY movieCount DESC;

// Запит 3. Фільми, які обидва користувачі оцінили високо

MATCH (u1:User {userId: 1})-[r1:RATED]->(m:Movie)
      <-[r2:RATED]-(u2:User {userId: 2})
WHERE r1.rating >= 4 AND r2.rating >= 4
RETURN m.title AS movie,
       r1.rating AS rating1,
       r2.rating AS rating2
ORDER BY movie;

// Запит 4. Жанри із високими середніми оцінками

MATCH (:User)-[r:RATED]->(m:Movie)
UNWIND m.genres AS genre
WITH genre, avg(r.rating) AS avgRating,
     count(r) AS ratingCount
RETURN genre,
       round(avgRating, 2) AS averageRating,
       ratingCount
ORDER BY avgRating DESC;

// Запит 5. Рекомендація фільмів користувачу

MATCH (u:User {userId: 1})-[r1:RATED]->(m:Movie)
      <-[r2:RATED]-(similar:User)
WHERE r1.rating >= 4 AND r2.rating >= 4
      AND u <> similar
WITH u, similar, count(DISTINCT m) AS commonMovies
WHERE commonMovies >= 3
MATCH (similar)-[r:RATED]->(rec:Movie)
WHERE r.rating >= 4
      AND NOT (u)-[:RATED]->(rec)
RETURN rec.title AS movie,
       count(DISTINCT similar) AS recommendations,
       round(avg(r.rating), 2) AS averageRating
ORDER BY recommendations DESC, averageRating DESC
LIMIT 10;

// Запит 6. Найкоротший шлях між двома користувачами

MATCH (u1:User {userId: 1}),
      (u2:User {userId: 2})
MATCH p = shortestPath((u1)-[:RATED*]-(u2))
RETURN p AS path,
       length(p) AS pathLength;