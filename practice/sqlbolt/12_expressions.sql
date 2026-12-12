SELECT title, 
    ROUND((boxoffice.domestic_sales + boxoffice.international_sales) / 1000000.0, 3) AS total_sales_millions 
    FROM movies JOIN boxoffice ON boxoffice.movie_id = movies.id;

SELECT title, rating * 10 AS rating_percent FROM movies JOIN boxoffice ON boxoffice.movie_id = movies.id;
SELECT title, year FROM movies where year % 2 = 0;