-- 1. Output the number of movies in each category, sorted descending.
SELECT 
    c.name, 
    COUNT(fc.film_id) AS film_count
FROM category AS c 
JOIN film_category AS fc 
    ON c.category_id = fc.category_id
GROUP BY  
    c.name
ORDER BY 
    film_count DESC, 
    c.name ASC;


-- 2. Output the 10 actors whose movies rented the most, sorted in descending order.
SELECT
    a.actor_id,
    a.first_name,
    a.last_name,
    COUNT(r.rental_id) AS rent_count
FROM actor AS a
JOIN film_actor AS fa
    ON a.actor_id = fa.actor_id
JOIN inventory AS i
    ON fa.film_id = i.film_id
JOIN rental AS r
    ON i.inventory_id = r.inventory_id
GROUP BY
    a.actor_id,
    a.first_name,
    a.last_name
ORDER BY
    rent_count DESC,
    a.first_name,
    a.last_name
LIMIT 10;


-- 3. Output the category of movies on which the most money was spent.
SELECT 
    c.name, 
    SUM(p.amount) AS total_amount
FROM category AS c 
JOIN film_category AS fc 
    ON c.category_id = fc.category_id 
JOIN film AS f 
    ON fc.film_id = f.film_id 
JOIN inventory AS i 
    ON f.film_id = i.film_id 
JOIN rental AS r 
    ON i.inventory_id = r.inventory_id 
JOIN payment AS p 
    ON r.rental_id = p.rental_id
GROUP BY 
    c.name
ORDER BY 
    total_amount DESC, 
    c.name
LIMIT 1;


-- 4. Print the names of movies that are not in the inventory. 
-- Write a query without using the IN operator.
SELECT 
    f.film_id,
    f.title
FROM film AS f 
LEFT JOIN inventory AS i 
    ON f.film_id = i.film_id
WHERE 
    i.film_id IS NULL;


-- 5. Output the top 3 actors who have appeared the most in movies in the “Children” category.
-- If several actors have the same number of movies, output all of them.
WITH actor_child_category AS (
    SELECT
        a.actor_id,
        a.first_name,
        a.last_name,
        COUNT(*) AS film_count,
        DENSE_RANK() OVER (ORDER BY COUNT(*) DESC) AS rating
    FROM actor AS a
    JOIN film_actor AS fa
        ON a.actor_id = fa.actor_id
    JOIN film_category AS fc
        ON fa.film_id = fc.film_id
    JOIN category AS c
        ON fc.category_id = c.category_id
    WHERE c.name = 'Children'
    GROUP BY
        a.actor_id,
        a.first_name,
        a.last_name
)
SELECT
    actor_id,
    first_name,
    last_name,
    film_count
FROM actor_child_category
WHERE rating <= 3
ORDER BY
    film_count DESC,
    first_name,
    last_name;


-- 6. Output cities with the number of active and inactive customers (active - customer.active = 1). 
-- Sort by the number of inactive customers in descending order.
SELECT 
    ci.city_id, 
    ci.city, 
    SUM(CASE WHEN c.active = 1 THEN 1 ELSE 0 END) AS number_active_customers,
    SUM(CASE WHEN c.active = 0 THEN 1 ELSE 0 END) AS number_inactive_customers
FROM customer AS c 
JOIN address AS a 
    ON c.address_id = a.address_id 
JOIN city AS ci 
    ON a.city_id = ci.city_id
GROUP BY 
    ci.city_id, 
    ci.city
ORDER BY 
    number_inactive_customers DESC, 
    number_active_customers DESC, 
    ci.city;


-- 7. Output the category of movies that have the highest number of total rental hours 
-- in the city (customer.address_id in this city) and that start with the letter “a”. 
-- Do the same for cities that have a “-” in them. Write everything in one query.
WITH base_hours AS (
    SELECT 
        ci.city_id, 
        ci.city, 
        ca.name AS category_name, 
        SUM(EXTRACT(EPOCH FROM (r.return_date - r.rental_date))) / 3600.0 AS raw_hours
    FROM city AS ci 
    JOIN address AS a 
        ON ci.city_id = a.city_id 
    JOIN customer AS cu 
        ON a.address_id = cu.address_id 
    JOIN rental AS r 
        ON cu.customer_id = r.customer_id 
    JOIN inventory AS i 
        ON r.inventory_id = i.inventory_id
    JOIN film AS f 
        ON i.film_id = f.film_id 
    JOIN film_category AS fc 
        ON f.film_id = fc.film_id 
    JOIN category AS ca 
        ON fc.category_id = ca.category_id
    WHERE r.return_date IS NOT NULL
    GROUP BY 
        ci.city_id, 
        ci.city, 
        ca.name
),
ranked_hours AS (
    SELECT 
        city_id, 
        city, 
        category_name, 
        ROUND(raw_hours, 2) AS rental_hours,
        RANK() OVER (
            PARTITION BY city_id 
            ORDER BY raw_hours DESC
        ) AS rating
    FROM base_hours
)
SELECT 
    city_id, 
    city, 
    category_name, 
    rental_hours
FROM ranked_hours
WHERE (city LIKE 'a%' OR city LIKE '%-%') 
  AND rating = 1
ORDER BY 
    city;
