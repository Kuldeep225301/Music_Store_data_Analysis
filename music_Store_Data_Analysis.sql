SELECT * FROM album;
SELECT * FROM employee;
SELECT * FROM invoice;
SELECT * FROM invoice_line;


-- Q1 Who is the senior most employee based on his job titile.

SELECT * FROM employee
ORDER BY levels DESC LIMIT 1;

-- Q2 Which country have the most Invoice;
SELECT COUNT(*) AS c, billing_country FROM invoice
GROUP BY billing_country
ORDER BY c DESC;

-- Q3 What are the top 3 values of total invoice ?

SELECT total FROM invoice
ORDER BY total DESC LIMIT 3;

-- Q4 Which country has the best customer? We would like to throw a promotional Music Festival in the city ae made the most money.
-- Write the query that return the one city that has the highest sum of invoice totals. Return both the city name & sum of all invoice totals.

SELECT SUM(total) AS total_invoice, billing_city  from invoice
GROUP BY billing_city
ORDER BY total_invoice DESC;

-- Q5 who is the best customer? The customer who has spent the most money will be declared the best customer.
--  Write a query that returns the persons who has spent the most money.
SELECT customer.customer_id, customer.first_name, customer.last_name, SUM(invoice.total) AS total_invoice FROM customer
JOIN invoice ON customer.customer_id = invoice.customer_id
GROUP BY customer.customer_id
ORDER BY total_invoice DESC LIMIT 1;

-- QUESTION SET-2 Modearte

-- Q1 wirte query to return the email, first name, last name & Genre all of rock music listeners.Return your list ordered Alphabetically
-- by email Starting with A.
select DISTINCT first_name,last_name,email FROM customer
JOIN invoice ON customer.customer_id = invoice.customer_id
JOIN invoice_line ON invoice.invoice_id = invoice_line.invoice_id
WHERE track_id IN(
			SELECT track_id from track 
			JOIN genre ON track.genre_id = genre.genre_id
			WHERE genre.name LIKE 'Rock'
)
ORDER BY email;

-- Q-2 Let's invite the artist who have written the most rock in music in our dataset. Write a query to return the Artist name and total 
-- track count of the top 10 rock bands.

SELECT artist.artist_id, artist.name, COUNT(artist.artist_id) AS Number_of_songs FROM track
JOIN album ON album.album_id = track.album_id
JOIN artist ON artist.artist_id = album.artist_id
JOIN genre ON genre.genre_id = track.genre_id
WHERE genre.name LIKE 'Rock'
GROUP BY artist.artist_id
ORDER BY Number_of_songs DESC
LIMIT 10;

-- Q3 Return all the track names that have a song length longer than the average song length. Return the name and milliseconds for each track.
-- Order by the song length with the longest sing listed first.
select * from track
select * from album

SELECT  name, milliseconds from track
where milliseconds > (select AVG(milliseconds) AS song_length from track)
ORDER BY milliseconds DESC;

-- QUESTION SET-3  Modearte
-- Q1 Find how much amount spent by each customer on artist?  Write a query to return customer name, artist name and total spent.

WITH best_selling_artist AS(
		SELECT artist.artist_id AS artist_id, artist.name AS artist_name, SUM(invoice_line.unit_price*invoice_line.quantity) AS total_sales
		from invoice_line
		JOIN track ON track.track_id = invoice_line.track_id
		JOIN album ON album.album_id = track.album_id
		JOIN artist ON artist.artist_id = album.artist_id
		GROUP BY 1
		ORDER BY 3 DESC LIMIT 1
)
SELECT customer.customer_id, customer.first_name, customer.last_name, bsa.artist_name, SUM(invoice_line.unit_price*invoice_line.quantity) AS amount_spent
FROM invoice 
JOIN customer ON customer.customer_id = invoice.customer_id
JOIN invoice_line ON invoice_line.invoice_id = invoice.invoice_id
JOIN track ON track.track_id = invoice_line.track_id
JOIN album ON album.album_id = track.album_id
JOIN best_selling_artist bsa ON bsa.artist_id = album.artist_id
GROUP BY 1,2,3,4
ORDER BY 5 DESC;

-- Q2 We want to find out the most popular music genre for each country. We determine the most popular genre as the genre with the highst
-- amount of purchase. write a query that return each country along with the top genre. for countries where the maximum number of purchase
-- is shared return all genres.
select * from genre
select * from invoice

WITH popular_genre as(
			SELECT COUNT(invoice_line.quantity) AS purchase, customer.country, genre.name, genre.genre_id,
			ROW_NUMBER() OVER(PARTITION BY customer.country ORDER BY COUNT(invoice_line.quantity) DESC) AS RowNo
			from invoice_line
			JOIN invoice ON invoice.invoice_id = invoice_line.invoice_id
			JOIN customer ON customer.customer_id = invoice.customer_id
			JOIN track ON track.track_id = invoice_line.track_id
			JOIN genre ON genre.genre_id = track.genre_id
			GROUP BY 2,3,4
			ORDER BY 2 ASC, 1 DESC
)
SELECT * FROM popular_genre WHERE RowNo <=1;

-- Q3 Write a query that determines the customer that has spent the most on music for each country. Write a query that returns the country
-- along with the top customer & how much they spent. For countries where the top amount spent is shared, provide all customer who spent this amount.

WITH RECURSIVE 
	customer_with_country AS (
    SELECT  customer.customer_id,first_name,last_name, billing_country, SUM(total) AS total_spending FROM invoice
    JOIN customer ON customer.customer_id = invoice.customer_id
    GROUP BY 1,2,3,4),
	country_max_spending AS
	(SELECT billing_country,MAX(total_spending) AS max_spending
    FROM customer_with_country
    GROUP BY billing_country
)

SELECT cc.billing_country,cc.total_spending,cc.first_name,cc.last_name,cc.customer_id
 FROM customer_with_country cc
JOIN country_max_spending ms  ON cc.billing_country = ms.billing_country
WHERE cc.total_spending = ms.max_spending
ORDER BY 1;

-- OR

WITH Customer_with_country AS(
	SELECT  customer.customer_id,first_name,last_name, billing_country, SUM(total) AS total_spending,
	ROW_NUMBER() OVER(PARTITION BY billing_country ORDER BY SUM(total) DESC) AS RowNo
	from invoice
	JOIN customer ON customer.customer_id = invoice.customer_id
	GROUP BY 1,2,3,4
	ORDER BY 4 ASC , 5 DESC)
SELECT * FROM Customer_with_country WHERE RowNo <= 1