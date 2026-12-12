SELECT director, COUNT(*) AS movie_count FROM movies GROUP BY director ORDER BY movie_count DESC;
SELECT director, SUM(boxoffice.domestic_sales + boxoffice.international_sales) AS total_sales
    FROM movies JOIN boxoffice ON boxoffice.movie_id = movies.id 
    GROUP BY director 
    ORDER BY total_sales DESC;