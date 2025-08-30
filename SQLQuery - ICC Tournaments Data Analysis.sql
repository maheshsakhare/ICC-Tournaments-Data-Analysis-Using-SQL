-- This project is based on ICC tournaments data. I have created four different tables.
-- Based on the four tables tried extracting data using complex queries.

-- Created and connected a new Database called ICC.

CREATE DATABASE ICC;

USE ICC

-- Created first table called, Tournaments.

CREATE TABLE Tournaments(
	tournament_id INT PRIMARY KEY,
	name VARCHAr(50),
	year INT,
	host_country VARCHAR(50)
);

-- INSERTED Data into create table called tournament.

INSERT INTO Tournaments VALUES
(1,'ICC World Cup',2019,'England'),
(2,'ICC T20 World Cup',2021,'UAE'),
(3,'ICC World Cup',2023,'INDIA');

SELECT * FROM Tournaments;

-- Created seoncd table called, Teams.

CREATE TABLE Teams(
	team_id INT PRIMARY KEY,
	team_name VARCHAR(50),
	country VARCHAR(50)
);

-- INSERTED Data into create table called Teams.

INSERT INTO Teams VALUES
(1,'India','India'),
(2,'Australia','Australia'),
(3,'Pakistan','Pakistan'),
(4,'New Zealand','New Zealand'),
(5,'England','England');

SELECT * FROM Teams;

-- Created Third table called, Matches.

CREATE TABLE Matches(
	match_id INT PRIMARY KEY,
	tournament_id INT,
	team1_id INT,
	team2_id INT,
	winner_team_id INT,
	venue VARCHAR(50),
	match_date DATE,
	FOREIGN KEY (tournament_id) REFERENCES Tournaments(tournament_id),
	FOREIGN KEY (team1_id) REFERENCES Teams(team_id),
	FOREIGN KEY (team2_id) REFERENCES Teams(team_id),
	FOREIGN KEY (winner_team_id) REFERENCES Teams(team_id)
);

SELECT * FROM Matches;
-- INSERTED Data into create table called Matches.

INSERT INTO Matches VALUES
(101, 1, 1, 2, 2, 'Lords', '2019-06-09'),
(102, 1, 3, 4, 3, 'Oval', '2019-06-10'),
(103, 2, 1, 4, 1, 'Dubai', '2021-10-24'),
(104, 2, 2, 5, 5, 'Abu Dhabi', '2021-10-25'),
(105, 3, 1, 3, 1, 'Ahmedabad', '2023-11-10'),
(106, 3, 2, 5, 2, 'Mumbai', '2023-11-11');


SELECT * FROM Matches;

-- Created Fourth table called, Players.

CREATE TABLE Players(
	palyer_id INT PRIMARY KEY,
	player_name VARCHAr(50),
	team_id INT,
	role VARCHAR(50),
	matches_played INT,
	runs INT,
	wickets INT, 
	FOREIGN KEY (team_id) REFERENCES Teams(team_id)
);


-- INSERTED Data into create table called Players.

INSERT INTO Players VALUES
(1,'Virat Kohli',1,'Batsman',250,12000,4),
(2, 'Rohit Sharma', 1, 'Batsman', 230, 10000, 8),
(3, 'Pat Cummins', 2, 'Bowler', 150, 800, 300),
(4, 'David Warner', 2, 'Batsman', 200, 9500, 5),
(5, 'Joe Root', 3, 'Batsman', 180, 8500, 10),
(6, 'Babar Azam', 4, 'Batsman', 150, 7000, 2),
(7, 'Kane Williamson', 5, 'Batsman', 160, 6500, 3);

SELECT * FROM Tournaments;
SELECT * FROM Teams;
SELECT * FROM Matches;
SELECT * FROM Players;

-- Advance SQl Questions.
-- Q1- Find total matches won by each team across all tournaments.

SELECT t.team_name, COUNT(m.match_id) AS total_matches
FROM Teams t
JOIN Matches m
ON t.team_id = m.winner_team_id
GROUP BY t.team_name
ORDER BY total_matches DESC;

--Q2- Find Top 3 run scorer using window function..

SELECT * FROM
(SELECT player_name,runs,
row_number() OVER(ORDER BY runs DESC) rank_position
FROM Players) AS high_socrer
WHERE rank_position <=3;

-- Q2-- Find the team with maximum win in each tournament.
WITH ranked_teams AS(
	SELECT tour.name, 
	tour.year,
	t.team_name,
	COUNT(m.match_id) AS wins,
	RANK() OVER(
		PARTITION BY tour.tournament_id 
		ORDER BY  COUNT(m.match_id) DESC
	) AS rnk
	FROM Tournaments  tour
	JOIN Matches m ON tour.tournament_id = m.tournament_id
	JOIN Teams t ON m.winner_team_id = t.team_id
	GROUP BY tour.name,tour.year,t.team_name,tour.tournament_id
)
	SELECT name,year,team_name,wins
	FROM ranked_teams
	WHERE rnk =1;


SELECT * FROM Players;

-- Q3--	Find the average runs socred by players_role_wise

SELECT * FROM 
(SELECT player_name, role,
AVG(runs) OVER(PARTITION BY player_name ORDER BY runs DESC) AS avg_runs
FROM Players) AS rnked_player
ORDER BY avg_runs DESC;

-- OR 
SELECT player_name,role,AVG(runs) AS Avg_runs
FROM Players
GROUP BY player_name,role
ORDER BY AVG(runs) DESC;

-- Q4- Show Players ranked by wickets within theier team.

SELECT * FROM Players;

SELECT *, 
RANK() OVER(PARTITION BY team_id ORDER BY wickets DESC) AS wicket_ranks
FROM Players;




