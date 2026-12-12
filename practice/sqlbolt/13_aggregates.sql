SELECT MAX(years_employed) FROM employees;
SELECT role, AVG(years_employed) FROM employees GROUP BY role;
SELECT building, SUM(years_employed) FROM employees GROUP BY building;
SELECT COUNT(*) FROM employees WHERE role = 'Artist';
SELECT role, COUNT(*) FROM employees GROUP BY role;
SELECT role, COUNT(*) FROM employees GROUP BY role HAVING COUNT(*) >= 4;