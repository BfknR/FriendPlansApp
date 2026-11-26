DROP TABLE IF EXISTS movies;
CREATE TABLE movies (
    id INTEGER PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    title TEXT NOT NULL,
    year INTEGER NOT NULL,
    director TEXT NOT NULL,
    length_minutes INTEGER NOT NULL
);
INSERT INTO movies (title, year, director, length_minutes) VALUES
    ('Toy Story', 1995, 'John Lasseter', 81),
    ('A Bug''s Life', 1998, 'John Lasseter', 95),
    ('Toy Story 2', 1999, 'John Lasseter', 93),
    ('Monsters, Inc.', 2001, 'Pete Docter', 92),
    ('Finding Nemo', 2003, 'Andrew Stanton', 107),
    ('The Incredibles', 2004, 'Brad Bird', 116),
    ('Cars', 2006, 'John Lasseter', 117),
    ('Ratatouille', 2007, 'Brad Bird', 115),
    ('WALL-E', 2008, 'Andrew Stanton', 104),
    ('Up', 2009, 'Pete Docter', 101),
    ('Toy Story 3', 2010, 'Lee Unkrich', 103),
    ('Cars 2', 2011, 'John Lasseter', 120),
    ('Brave', 2012, 'Brenda Chapman', 102),
    ('Monsters University', 2013, 'Dan Scanlon', 110);