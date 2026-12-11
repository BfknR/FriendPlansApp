SELECT movies.title, boxoffice.domestic_sales, boxoffice.international_sales 
    FROM movies JOIN boxoffice ON movies.id = boxoffice.movie_id;

SELECT movies.title, boxoffice.domestic_sales, boxoffice.international_sales 
    FROM movies JOIN boxoffice ON movies.id = boxoffice.movie_id 
    WHERE boxoffice.domestic_sales < boxoffice.international_sales;

SELECT movies.title FROM movies JOIN boxoffice ON movies.id = boxoffice.movie_id ORDER BY boxoffice.rating DESC;