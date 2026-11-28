USE booking_engine;
SET @theatre_id=1;
SET @show_date='2026-12-01';
SELECT m.id AS movie_id,m.title,l.name AS language,sc.name AS screen_name,sh.id AS show_id,sh.starts_at,TIME(sh.starts_at) AS show_time
FROM theatres t JOIN screens sc ON sc.theatre_id=t.id JOIN shows sh ON sh.screen_id=sc.id JOIN movies m ON m.id=sh.movie_id JOIN languages l ON l.id=sh.language_id
WHERE t.id=@theatre_id AND sh.starts_at>=@show_date AND sh.starts_at<DATE_ADD(@show_date,INTERVAL 1 DAY)
ORDER BY m.title,sh.starts_at;
