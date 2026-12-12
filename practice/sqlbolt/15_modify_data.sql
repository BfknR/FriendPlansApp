INSERT INTO movies (title, year, director, length_minutes) VALUES
    ('Toy Story 4', 2019, 'Josh Cooley', 100) RETURNING id;
INSERT INTO boxoffice (movie_id, rating, domestic_sales, international_sales) VALUES
    (15, 8.7, 340000000, 270000000);
UPDATE boxoffice SET domestic_sales = 434000000, international_sales = 640000000 WHERE movie_id = 15;
DELETE FROM boxoffice WHERE movie_id = 15;
DELETE FROM movies WHERE id = 15;