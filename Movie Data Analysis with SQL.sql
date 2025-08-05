-- Segment 1: Understanding Movie and Genre Data

-- Q1. Find the total number of rows in each table of the schema?

SELECT
    (SELECT COUNT(*) FROM movie) AS movie_rows,
    (SELECT COUNT(*) FROM genre) AS genre_rows,
    (SELECT COUNT(*) FROM director_mapping) AS director_mapping_rows,
    (SELECT COUNT(*) FROM role_mapping) AS role_mapping_rows,
    (SELECT COUNT(*) FROM names) AS names_rows,
    (SELECT COUNT(*) FROM ratings) AS ratings_rows;
/* Explanation:
This query uses a subquery for each table to count the total number of rows.

SELECT COUNT(*): This function counts all rows in a table.

FROM table_name: Specifies which table to count rows from.

AS alias_name: Gives a meaningful name to the output column (e.g., movie_rows).
This is useful for quickly getting a sense of the size of each dataset you're working with.
*/

-- Q2. Which columns in the 'movie' table have null values?

SELECT
    SUM(CASE WHEN id IS NULL THEN 1 ELSE 0 END) AS id_nulls,
    SUM(CASE WHEN title IS NULL THEN 1 ELSE 0 END) AS title_nulls,
    SUM(CASE WHEN year IS NULL THEN 1 ELSE 0 END) AS year_nulls,
    SUM(CASE WHEN date_published IS NULL THEN 1 ELSE 0 END) AS date_published_nulls,
    SUM(CASE WHEN duration IS NULL THEN 1 ELSE 0 END) AS duration_nulls,
    SUM(CASE WHEN country IS NULL THEN 1 ELSE 0 END) AS country_nulls,
    SUM(CASE WHEN worldwide_gross_income IS NULL THEN 1 ELSE 0 END) AS worldwide_gross_income_nulls,
    SUM(CASE WHEN languages IS NULL THEN 1 ELSE 0 END) AS languages_nulls,
    SUM(CASE WHEN production_company IS NULL THEN 1 ELSE 0 END) AS production_company_nulls
FROM movie;
/*  Explanation:
This query identifies the number of null values (missing data) in each column of the movie table.

SUM(CASE WHEN column_name IS NULL THEN 1 ELSE 0 END): This is a common pattern to count nulls.

CASE WHEN column_name IS NULL THEN 1 ELSE 0 END: If a value in column_name is NULL, it assigns 1; otherwise, it assigns 0.

SUM(): Then, it sums up all these 1s and 0s, effectively counting the number of NULLs for that column.
This is a crucial data cleaning step to understand data completeness and potential issues for analysis.
*/

-- Q3. Find the total number of movies released in each year. How does the trend look month-wise?

-- Part 1: Total number of movies released in each year
SELECT
    year AS Year,
    COUNT(id) AS number_of_movies
FROM movie
GROUP BY year
ORDER BY year;

-- Part 2: Month-wise trend of movies
SELECT
    MONTH(date_published) AS month_num,
    COUNT(id) AS number_of_movies
FROM movie
GROUP BY MONTH(date_published)
ORDER BY MONTH(date_published);
/* Explanation:
This query provides two insights: yearly and monthly movie release trends.

Part 1 (Yearly):

COUNT(id): Counts the distinct movie IDs.

GROUP BY year: Groups the counts by each unique year.

ORDER BY year: Sorts the results by year.

Part 2 (Monthly):

MONTH(date_published): Extracts the month number from the date_published column.

GROUP BY MONTH(date_published): Groups the counts by month.

ORDER BY MONTH(date_published): Sorts the results by month number.
This helps in understanding release patterns, identifying peak seasons, or seeing how the industry's output changes over time.
*/
Q4. How many movies were produced in the USA or India in the year 2019?

SELECT
    COUNT(DISTINCT id) AS movie_count
FROM movie
WHERE year = 2019 AND (LOWER(country) LIKE '%usa%' OR LOWER(country) LIKE '%india%');
/* Explanation:
This query filters movies based on year and country of production.

COUNT(DISTINCT id): Counts unique movie IDs to avoid double-counting if a movie listed multiple countries (though country here seems to be a single string).

WHERE year = 2019: Filters for movies released in 2019.

LOWER(country) LIKE '%usa%' OR LOWER(country) LIKE '%india%': This is a robust way to check for 'USA' or 'India' in the country column, regardless of case (e.g., 'USA', 'usa', 'UsA') and handles cases where the column might contain multiple countries (e.g., 'USA, UK'). LOWER() converts the string to lowercase, and LIKE '%value%' finds value anywhere within the string.
This answers a specific business question about geographic production focus.
*/
-- Q5. Find the unique list of the genres present in the data set?
SELECT DISTINCT genre
FROM genre
ORDER BY genre;
/* Explanation:
This query lists all unique movie genres available in your dataset.

DISTINCT genre: Returns only the unique values from the genre column.

FROM genre: Specifies the genre table.

ORDER BY genre: Sorts the results alphabetically.
This provides an overview of the content categories available for analysis.
*/
-- Q6. Which genre had the highest number of movies produced overall?
SELECT
    g.genre,
    COUNT(m.id) AS movie_count
FROM movie AS m
INNER JOIN genre AS g
    ON m.id = g.movie_id
GROUP BY
    g.genre
ORDER BY
    movie_count DESC
LIMIT 1;
/* Explanation:
This query identifies the most popular genre by movie count.

INNER JOIN movie AS m INNER JOIN genre AS g ON m.id = g.movie_id: Joins the movie and genre tables on their common movie_id to link movies to their genres.

COUNT(m.id): Counts the number of movies for each genre.

GROUP BY g.genre: Groups the counts by each unique genre.

ORDER BY movie_count DESC: Sorts the genres by movie count in descending order.

LIMIT 1: Returns only the top row (the genre with the highest count).
This helps a production company understand which genre is most actively produced.
*/
-- Q7. How many movies belong to only one genre?

WITH MovieGenreCount AS (
    SELECT
        movie_id,
        COUNT(genre) AS genre_count
    FROM genre
    GROUP BY
        movie_id
)
SELECT
    COUNT(movie_id) AS movies_with_one_genre
FROM MovieGenreCount
WHERE genre_count = 1;
/* Explanation:
This query determines how many movies are assigned to a single genre.

MovieGenreCount CTE (Common Table Expression):

It first groups the genre table by movie_id and counts how many genres each movie_id has (genre_count).

Outer SELECT:

It then selects from this MovieGenreCount CTE.

WHERE genre_count = 1: Filters for only those movies that have exactly one genre.

COUNT(movie_id): Counts how many such movies exist.
This insight is important because movies can often belong to multiple genres, and knowing the count of single-genre films helps understand the dataset's genre assignment complexity.
*/
-- Q8. What is the average duration of movies in each genre?
SELECT
    g.genre,
    ROUND(AVG(m.duration), 2) AS avg_duration
FROM movie AS m
INNER JOIN genre AS g
    ON m.id = g.movie_id
GROUP BY
    g.genre
ORDER BY
    avg_duration DESC;
/* Explanation:
This query calculates the average duration for movies within each genre.

INNER JOIN movie AS m INNER JOIN genre AS g ON m.id = g.movie_id: Joins movie and genre tables.

AVG(m.duration): Calculates the average of the duration column.

ROUND(..., 2): Rounds the average duration to two decimal places for readability.

GROUP BY g.genre: Groups the results by genre to get the average for each.

ORDER BY avg_duration DESC: Sorts genres from longest average duration to shortest.
This helps in understanding the typical length of movies for different types of content, which is useful for production planning.
*/
-- Q9. What is the rank of the ‘thriller’ genre of movies among all the genres in terms of number of movies produced?
WITH GenreMovieCount AS (
    SELECT
        g.genre,
        COUNT(g.movie_id) AS movie_count
    FROM genre AS g
    GROUP BY
        g.genre
)
SELECT
    genre,
    movie_count,
    RANK() OVER (ORDER BY movie_count DESC) AS genre_rank
FROM GenreMovieCount
WHERE genre = 'Thriller';
/* Explanation:
This query ranks genres by the number of movies produced and specifically pulls out the rank for 'Thriller'.

GenreMovieCount CTE: Same as in Q7, it first calculates the movie_count for each genre.

Outer SELECT:

RANK() OVER (ORDER BY movie_count DESC): This is a window function. It assigns a rank to each genre based on its movie_count in descending order. If two genres have the same movie_count, they get the same rank, and the next rank skips a number (e.g., 1, 2, 2, 4).

WHERE genre = 'Thriller': Filters the final result to show only the row for 'Thriller'.
This provides a comparative view of how 'Thriller' ranks against other genres in terms of production volume.
*/
---   Segment 2: Analyzing Ratings Data

-- Q10. Find the minimum and maximum values for each column of the 'ratings' table except the movie_id column.
SELECT
    MIN(avg_rating) AS min_avg_rating,
    MAX(avg_rating) AS max_avg_rating,
    MIN(total_votes) AS min_total_votes,
    MAX(total_votes) AS max_total_votes,
    MIN(median_rating) AS min_median_rating,
    MAX(median_rating) AS max_median_rating
FROM ratings;
/* Explanation:
This query checks the range of values in the ratings table to ensure data quality and identify potential outliers.

MIN(column_name): Returns the smallest value in the specified column.

MAX(column_name): Returns the largest value in the specified column.
This helps confirm if the rating and vote data fall within expected ranges (e.g., ratings usually 1-10, votes non-negative) and detect data entry errors.
*/
-- Q11. What are the top 10 movies based on average rating?
SELECT
    m.title,
    r.avg_rating,
    RANK() OVER (ORDER BY r.avg_rating DESC) AS movie_rank
FROM movie AS m
INNER JOIN ratings AS r
    ON m.id = r.movie_id
ORDER BY
    r.avg_rating DESC
LIMIT 10;
/* Explanation:
This query identifies the top-rated movies.

INNER JOIN movie AS m INNER JOIN ratings AS r ON m.id = r.movie_id: Joins movie and ratings tables.

RANK() OVER (ORDER BY r.avg_rating DESC): Assigns a rank to each movie based on its avg_rating.

ORDER BY r.avg_rating DESC: Sorts movies by average rating in descending order.

LIMIT 10: Returns only the top 10 movies.
This provides a list of highly acclaimed movies, which can be useful for benchmarking or understanding quality.
*/
-- Q12. Summarise the ratings table based on the movie counts by median ratings.
SELECT
    median_rating,
    COUNT(movie_id) AS movie_count
FROM ratings
GROUP BY
    median_rating
ORDER BY
    median_rating;
/* Explanation:
This query counts how many movies fall into each median rating category.

COUNT(movie_id): Counts movies for each median_rating.

GROUP BY median_rating: Groups the counts by each unique median_rating.

ORDER BY median_rating: Sorts the results by median rating.
Median rating can sometimes be a more robust measure than average rating as it's less affected by extreme outliers. This summary shows the distribution of movies across the median rating scale.
*/
-- Q13. Which production house has produced the most number of hit movies (average rating > 8)?

WITH HitMovieProduction AS (
    SELECT
        m.production_company,
        COUNT(DISTINCT m.id) AS movie_count,
        RANK() OVER (ORDER BY COUNT(DISTINCT m.id) DESC) AS prod_company_rank
    FROM movie AS m
    INNER JOIN ratings AS r
        ON m.id = r.movie_id
    WHERE r.avg_rating > 8 AND m.production_company IS NOT NULL
    GROUP BY
        m.production_company
)
SELECT
    production_company,
    movie_count,
    prod_company_rank
FROM HitMovieProduction
WHERE prod_company_rank <= 2;
/* Explanation:
This query finds production companies that consistently produce highly-rated movies.

HitMovieProduction CTE:

Filters movie and ratings for movies with avg_rating > 8 and a non-null production_company.

Counts movies for each production_company.

RANK() OVER (ORDER BY COUNT(DISTINCT m.id) DESC): Ranks production companies based on their count of hit movies.

Outer SELECT:

Filters for prod_company_rank <= 2 to show the top two (or more if tied) production companies.
This helps identify successful partners for future movie projects.
*/
-- Q14. How many movies released in each genre in March 2017 in the USA had more than 1,000 votes?
SELECT
    g.genre,
    COUNT(DISTINCT m.id) AS movie_count
FROM movie AS m
INNER JOIN genre AS g
    ON m.id = g.movie_id
INNER JOIN ratings AS r
    ON m.id = r.movie_id
WHERE
    m.year = 2017
    AND MONTH(m.date_published) = 3
    AND LOWER(m.country) LIKE '%usa%'
    AND r.total_votes > 1000
GROUP BY
    g.genre
ORDER BY
    movie_count DESC;
/* Explanation:
This query combines multiple filtering conditions to find specific movie counts.

INNER JOINs: Connects movie, genre, and ratings tables.

WHERE clause: Filters by:

year = 2017: Only movies from 2017.

MONTH(date_published) = 3: Only movies released in March.

LOWER(country) LIKE '%usa%': Only movies produced in the USA (case-insensitive).

total_votes > 1000: Only movies with substantial audience engagement.

GROUP BY g.genre: Counts movies for each genre matching these criteria.
This helps in understanding niche market performance or specific seasonal trends within a country.
*/
-- Q15. Find the movies in each genre that start with the characters ‘The’ and have an average rating > 8.
SELECT
    m.title,
    r.avg_rating,
    g.genre
FROM movie AS m
INNER JOIN ratings AS r
    ON m.id = r.movie_id
INNER JOIN genre AS g
    ON m.id = g.movie_id
WHERE
    m.title LIKE 'The%'
    AND r.avg_rating > 8
ORDER BY
    r.avg_rating DESC, m.title;
/* Explanation:
This query identifies highly-rated movies with a specific naming convention.

INNER JOINs: Connects movie, ratings, and genre tables.

WHERE m.title LIKE 'The%': Filters for titles that start with "The".

AND r.avg_rating > 8: Filters for movies with an average rating greater than 8.
This is a specific content analysis that might reveal patterns in naming or branding for successful films.
*/
-- Q16. Of the movies released between 1 April 2018 and 1 April 2019, how many were given a median rating of 8?

SELECT
    COUNT(DISTINCT m.id) AS movie_count
FROM movie AS m
INNER JOIN ratings AS r
    ON m.id = r.movie_id
WHERE
    m.date_published BETWEEN '2018-04-01' AND '2019-04-01'
    AND r.median_rating = 8;
/* Explanation:
This query counts movies released within a specific date range that achieved a particular median rating.

INNER JOIN: Connects movie and ratings tables.

WHERE m.date_published BETWEEN '2018-04-01' AND '2019-04-01': Filters movies released within the specified date range.

AND r.median_rating = 8: Further filters for movies with a median rating of 8.
This helps understand the volume of well-received films within a recent production year.
*/
-- Q17. Do German movies get more votes than Italian movies?
SELECT
    SUM(CASE WHEN LOWER(m.languages) LIKE '%german%' THEN r.total_votes ELSE 0 END) AS total_german_votes,
    SUM(CASE WHEN LOWER(m.languages) LIKE '%italian%' THEN r.total_votes ELSE 0 END) AS total_italian_votes
FROM movie AS m
INNER JOIN ratings AS r
    ON m.id = r.movie_id;
/* Explanation:
This query compares the total audience engagement (votes) for movies in two different languages.

SUM(CASE WHEN LOWER(m.languages) LIKE '%german%' THEN r.total_votes ELSE 0 END): This calculates the sum of total_votes only for movies where 'german' is found in the languages column (case-insensitive). If not, it adds 0.

The same logic applies for total_italian_votes.
This is a simple comparative analysis that helps understand the global reach or popularity of movies based on their language.
*/
---  Segment 3: Analyzing Names (People) Data

-- Q18. Find the number of null values in each column of the 'names' table, except for the 'id' column.
SELECT
    SUM(CASE WHEN name IS NULL THEN 1 ELSE 0 END) AS name_nulls,
    SUM(CASE WHEN height IS NULL THEN 1 ELSE 0 END) AS height_nulls,
    SUM(CASE WHEN date_of_birth IS NULL THEN 1 ELSE 0 END) AS date_of_birth_nulls,
    SUM(CASE WHEN known_for_movies IS NULL THEN 1 ELSE 0 END) AS known_for_movies_nulls
FROM names;
/* Explanation:
Similar to Q2, this query performs a data quality check on the names table to see how complete the information is for individuals (actors, directors, etc.).

Uses SUM(CASE WHEN column_name IS NULL THEN 1 ELSE 0 END) for each specified column.
This is essential for understanding what data is reliable or requires imputation/further cleaning if used in analysis.
*/
-- Q19. Who are the top three directors in each of the top three genres whose movies have an average rating > 8?
WITH TopGenres AS (
    SELECT
        g.genre,
        COUNT(g.movie_id) AS movie_count
    FROM genre AS g
    INNER JOIN ratings AS r
        ON g.movie_id = r.movie_id
    WHERE r.avg_rating > 8
    GROUP BY
        g.genre
    ORDER BY
        COUNT(g.movie_id) DESC
    LIMIT 3
),
DirectorRankByGenre AS (
    SELECT
        n.name AS director_name,
        g.genre,
        COUNT(DISTINCT m.id) AS movie_count,
        RANK() OVER (PARTITION BY g.genre ORDER BY COUNT(DISTINCT m.id) DESC) AS director_rank
    FROM names AS n
    INNER JOIN director_mapping AS dm
        ON n.id = dm.name_id
    INNER JOIN movie AS m
        ON dm.movie_id = m.id
    INNER JOIN genre AS g
        ON m.id = g.movie_id
    INNER JOIN ratings AS r
        ON m.id = r.movie_id
    WHERE r.avg_rating > 8 AND g.genre IN (SELECT genre FROM TopGenres)
    GROUP BY
        n.name, g.genre
)
SELECT
    director_name,
    movie_count
FROM DirectorRankByGenre
WHERE director_rank <= 3
ORDER BY
    genre, director_rank;
/* Explanation:
This is a more complex query identifying top directors within specific high-performing genres.

TopGenres CTE: First, it identifies the top 3 genres that have the most movies with avg_rating > 8. This defines the target genres.

DirectorRankByGenre CTE:

Joins names (for director names), director_mapping, movie, genre, and ratings.

Filters for movies where avg_rating > 8 AND the genre is one of the TopGenres.

COUNT(DISTINCT m.id): Counts the number of movies for each director within each genre.

RANK() OVER (PARTITION BY g.genre ORDER BY COUNT(DISTINCT m.id) DESC): This is crucial. It ranks directors separately for each genre. PARTITION BY g.genre means the ranking restarts for every new genre.

Outer SELECT:

Filters DirectorRankByGenre to get only the top 3 directors for each relevant genre.
This helps a production company find directors with a proven track record in successful films within popular genres.
*/
-- Q20. Who are the top two actors whose movies have a median rating >= 8?
SELECT
    n.name AS actor_name,
    COUNT(DISTINCT m.id) AS movie_count
FROM names AS n
INNER JOIN role_mapping AS rm
    ON n.id = rm.name_id
INNER JOIN movie AS m
    ON rm.movie_id = m.id
INNER JOIN ratings AS r
    ON m.id = r.movie_id
WHERE r.median_rating >= 8 AND rm.category = 'actor'
GROUP BY
    n.name
ORDER BY
    movie_count DESC
LIMIT 2;
/* Explanation:
This query identifies actors associated with highly-rated movies based on median rating.

INNER JOINs: Connects names (for actor names), role_mapping (to identify actors), movie, and ratings.

WHERE r.median_rating >= 8 AND rm.category = 'actor': Filters for movies with a median rating of 8 or higher, and ensures the person's role is 'actor'.

COUNT(DISTINCT m.id): Counts the unique movies for each actor.

GROUP BY n.name: Groups by actor name.

ORDER BY movie_count DESC LIMIT 2: Sorts by movie count and takes the top 2.
This helps find actors consistently performing in well-received films.
*/
-- Q21. Which are the top three production houses based on the number of votes received by their movies?
SELECT
    m.production_company,
    SUM(r.total_votes) AS vote_count,
    RANK() OVER (ORDER BY SUM(r.total_votes) DESC) AS prod_comp_rank
FROM movie AS m
INNER JOIN ratings AS r
    ON m.id = r.movie_id
WHERE m.production_company IS NOT NULL
GROUP BY
    m.production_company
ORDER BY
    vote_count DESC
LIMIT 3;
/* Explanation:
This query ranks production houses by the total audience engagement their movies receive.

INNER JOIN movie AS m INNER JOIN ratings AS r ON m.id = r.movie_id: Connects movie details with their ratings.

SUM(r.total_votes): Calculates the sum of all votes for movies produced by each company.

WHERE m.production_company IS NOT NULL: Excludes movies with no listed production company.

GROUP BY m.production_company: Groups the sums by production company.

RANK() OVER (ORDER BY SUM(r.total_votes) DESC): Ranks companies by their total vote count.

ORDER BY vote_count DESC LIMIT 3: Sorts and takes the top 3.
This shows which production houses have the largest and most engaged audience base, valuable for potential collaborations.
*/
-- Q22. Rank actors with movies released in India based on their average ratings. Which actor is at the top of the list?

WITH ActorIndiaMovies AS (
    SELECT
        n.name AS actor_name,
        SUM(r.total_votes) AS total_votes,
        COUNT(DISTINCT m.id) AS movie_count,
        SUM(r.avg_rating * r.total_votes) / SUM(r.total_votes) AS actor_avg_rating -- Weighted average
    FROM names AS n
    INNER JOIN role_mapping AS rm
        ON n.id = rm.name_id
    INNER JOIN movie AS m
        ON rm.movie_id = m.id
    INNER JOIN ratings AS r
        ON m.id = r.movie_id
    WHERE rm.category = 'actor'
      AND LOWER(m.country) LIKE '%india%'
    GROUP BY
        n.name
    HAVING
        COUNT(DISTINCT m.id) >= 5
)
SELECT
    actor_name,
    total_votes,
    movie_count,
    ROUND(actor_avg_rating, 2) AS actor_avg_rating,
    RANK() OVER (ORDER BY actor_avg_rating DESC, total_votes DESC) AS actor_rank
FROM ActorIndiaMovies
ORDER BY
    actor_rank
LIMIT 1;
/* Explanation:
This complex query identifies top Indian actors based on a weighted average rating and a minimum movie count.

ActorIndiaMovies CTE:

Joins names, role_mapping, movie, and ratings.

Filters for actor category and country containing 'India'.

SUM(r.avg_rating * r.total_votes) / SUM(r.total_votes): This is the weighted average rating. It gives more importance to movies with more votes.

HAVING COUNT(DISTINCT m.id) >= 5: Ensures only actors who have acted in at least 5 Indian movies are considered.

Outer SELECT:

RANK() OVER (ORDER BY actor_avg_rating DESC, total_votes DESC): Ranks actors, primarily by weighted average rating, and then uses total_votes as a tie-breaker.

LIMIT 1: Gets the top-ranked actor.
This is a highly relevant business question for a company like RSVP Movies, looking to hire local talent.
*/
-- Q23. Find the top five actresses in Hindi movies released in India based on their average ratings.
WITH ActressHindiIndiaMovies AS (
    SELECT
        n.name AS actress_name,
        SUM(r.total_votes) AS total_votes,
        COUNT(DISTINCT m.id) AS movie_count,
        SUM(r.avg_rating * r.total_votes) / SUM(r.total_votes) AS actress_avg_rating
    FROM names AS n
    INNER JOIN role_mapping AS rm
        ON n.id = rm.name_id
    INNER JOIN movie AS m
        ON rm.movie_id = m.id
    INNER JOIN ratings AS r
        ON m.id = r.movie_id
    WHERE rm.category = 'actress'
      AND LOWER(m.country) LIKE '%india%'
      AND LOWER(m.languages) LIKE '%hindi%'
    GROUP BY
        n.name
    HAVING
        COUNT(DISTINCT m.id) >= 3
)
SELECT
    actress_name,
    total_votes,
    movie_count,
    ROUND(actress_avg_rating, 2) AS actress_avg_rating,
    RANK() OVER (ORDER BY actress_avg_rating DESC, total_votes DESC) AS actress_rank
FROM ActressHindiIndiaMovies
ORDER BY
    actress_rank
LIMIT 5;
/* Explanation:
Similar to Q22, but focuses on Indian actresses in Hindi movies.

ActressHindiIndiaMovies CTE:

Filters for actress category, country 'India', and languages 'Hindi'.

Calculates weighted average rating.

HAVING COUNT(DISTINCT m.id) >= 3: Requires at least 3 movies.

Outer SELECT: Ranks and selects the top 5 actresses using the same weighted average and tie-breaker logic.
This is another critical query for targeted talent acquisition in a specific regional market.
*/

