SELECT DISTINCT building FROM employees;
SELECT building_name, capacity FROM buildings;
SELECT DISTINCT buildings.building_name, employees.role FROM buildings LEFT JOIN employees ON building_name = building;
SELECT buildings.building_name FROM buildings LEFT JOIN employees ON building_name = building WHERE employees.building IS NULL;