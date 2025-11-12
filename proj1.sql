-- Before running drop any existing views
DROP VIEW IF EXISTS q0;
DROP VIEW IF EXISTS q1i;
DROP VIEW IF EXISTS q1ii;
DROP VIEW IF EXISTS q1iii;
DROP VIEW IF EXISTS q1iv;
DROP VIEW IF EXISTS q2i;
DROP VIEW IF EXISTS q2ii;
DROP VIEW IF EXISTS q2iii;
DROP VIEW IF EXISTS q3i;
DROP VIEW IF EXISTS q3ii;
DROP VIEW IF EXISTS q3iii;
DROP VIEW IF EXISTS q4i;
DROP VIEW IF EXISTS q4ii;
DROP VIEW IF EXISTS q4iii;
DROP VIEW IF EXISTS q4iv;
DROP VIEW IF EXISTS q4v;

-- Question 0
CREATE VIEW q0(era)
AS
  SELECT MAX(era)
  FROM pitching
;

-- Question 1i
CREATE VIEW q1i(namefirst, namelast, birthyear)
AS
  SELECT namefirst, namelast, birthyear
  FROM people
  WHERE weight > 300
;

-- Question 1ii
CREATE VIEW q1ii(namefirst, namelast, birthyear)
AS
  SELECT namefirst, namelast, birthyear
  FROM people
  WHERE namefirst LIKE '% %'
  ORDER BY namefirst, namelast
;

-- Question 1iii
CREATE VIEW q1iii(birthyear, avgheight, count)
AS
  SELECT birthyear, AVG(height), COUNT(*)
  FROM people
  GROUP BY birthyear
  ORDER BY birthyear
;

-- Question 1iv
CREATE VIEW q1iv(birthyear, avgheight, count)
AS
    SELECT birthyear, AVG(height), COUNT(birthyear)
    FROM people
    GROUP BY birthyear
    HAVING AVG(height) > 70
    ORDER BY birthyear
;

-- Question 2i
CREATE VIEW q2i(namefirst, namelast, playerid, yearid)
AS
  SELECT p.namefirst, p.namelast, p.playerid, h.yearid
  FROM people AS p INNER JOIN halloffame AS h ON p.playerid = h.playerid
  WHERE inducted = 'Y'
  ORDER BY h.yearid DESC, p.playerid
;

-- Question 2ii
CREATE VIEW q2ii(namefirst, namelast, playerid, schoolid, yearid)
AS
  SELECT p.namefirst, p.namelast, p.playerid, c.schoolid, h.yearid
  FROM (((people AS p INNER JOIN halloffame AS h ON p.playerid = h.playerid)
  INNER JOIN collegeplaying AS c ON p.playerid = c.playerid)
  INNER JOIN schools AS s on c.schoolid = s.schoolid)
  WHERE h.inducted = 'Y' AND s.schoolstate = 'CA'
  ORDER BY h.yearid DESC, c.schoolid, p.playerid
;

-- Question 2iii
CREATE VIEW q2iii(playerid, namefirst, namelast, schoolid)
AS
  SELECT p.playerid, p.namefirst, p.namelast, c.schoolid
  FROM ((people AS p INNER JOIN halloffame AS h ON p.playerid = h.playerid)
  LEFT JOIN collegeplaying AS c ON p.playerid = c.playerid)
  WHERE h.inducted = 'Y'
  ORDER BY p.playerid DESC, c.schoolid
;

-- Question 3i
CREATE VIEW q3i(playerid, namefirst, namelast, yearid, slg)
AS
  SELECT p.playerid, p.namefirst, p.namelast, b.yearid, CAST(((b.h - b.h2b -
  b.h3b - b.hr) + (b.h2b * 2.0) + (b.h3b * 3.0) + (b.hr * 4.0))
  AS float) / b.ab AS slg
  FROM people AS p INNER JOIN batting AS b ON p.playerid = b.playerid
  WHERE b.ab > 50
  ORDER BY slg DESC, b.yearid, p.playerid
  LIMIT 10
;

-- Question 3ii
CREATE VIEW q3ii(playerid, namefirst, namelast, lslg)
AS
  SELECT p.playerid, p.namefirst, p.namelast, CAST(((SUM(b.h) -
  SUM(b.h2b) - SUM(b.h3b) - SUM(b.hr)) + (SUM(b.h2b) * 2.0) + (SUM(b.h3b) * 3.0)
  + (SUM(b.hr) * 4.0)) AS float) / SUM(b.ab) AS lslg
    FROM people AS p INNER JOIN batting AS b ON p.playerid = b.playerid
    GROUP BY p.playerid
    HAVING SUM(b.ab) > 50
    ORDER BY lslg DESC, p.playerid
    LIMIT 10
;

-- Question 3iii
CREATE VIEW q3iii(namefirst, namelast, lslg)
AS
    SELECT p.namefirst, p.namelast, CAST(((SUM(b.h) -
    SUM(b.h2b) - SUM(b.h3b) - SUM(b.hr)) + (SUM(b.h2b) * 2.0) + (SUM(b.h3b) * 3.0)
    + (SUM(b.hr) * 4.0)) AS float) / SUM(b.ab) AS lslg
      FROM people AS p INNER JOIN batting AS b ON p.playerid = b.playerid
      GROUP BY p.playerid
      HAVING SUM(b.ab) > 50 AND lslg >
      (SELECT CAST(((SUM(b.h) - SUM(b.h2b) - SUM(b.h3b) - SUM(b.hr)) +
      (SUM(b.h2b) * 2.0) + (SUM(b.h3b) * 3.0) + (SUM(b.hr) * 4.0))
      AS float) / SUM(b.ab)
      FROM people AS p INNER JOIN batting AS b ON p.playerid = b.playerid
      WHERE p.playerid = 'mayswi01')
;

-- Question 4i
CREATE VIEW q4i(yearid, min, max, avg)
AS
  SELECT yearid, MIN(salary), MAX(salary), AVG(salary)
  FROM salaries
  GROUP BY yearid
  ORDER BY yearid
;

-- Question 4ii
CREATE VIEW q4ii(binid, low, high, count)
AS
    WITH salaryHelper (max1, min1) AS
    (SELECT MAX(salary) AS max1, MIN(salary) AS min1
    FROM salaries
    WHERE yearid = 2016),

    boundHelper (binid, lbound, ubound) AS
    (SELECT binid, binid * ((max1 - min1) / 10.0) + min1 AS lbound, (binid + 1) *
    ((max1 - min1) / 10.0) + min1 AS ubound
    FROM binids, salaryHelper)

    SELECT binid, lbound, ubound, COUNT(*)
    FROM boundHelper LEFT JOIN salaries ON (lbound <= salary AND salary < ubound
    AND binid != 9 AND yearid = 2016) OR (lbound <= salary AND salary <= ubound
    AND binid = 9 AND yearid = 2016)
    GROUP BY binid
    ORDER BY binid
;

-- Question 4iii
CREATE VIEW q4iii(yearid, mindiff, maxdiff, avgdiff)
AS
    WITH salaryHelper (yearid, min, max, avg) AS
    (SELECT yearid, MIN(salary), MAX(salary), AVG(salary)
    FROM salaries
    GROUP BY yearid
    )
    SELECT s2.yearid, s2.min - s1.min, s2.max - s1.max, s2.avg - s1.avg
    FROM salaryHelper AS s1, salaryHelper AS s2
    WHERE s2.yearid = s1.yearid + 1
    ORDER BY s2.yearid ASC
;

-- Question 4iv
CREATE VIEW q4iv(playerid, namefirst, namelast, salary, yearid)
AS
  WITH s00H (max00) AS
  (SELECT MAX(salary)
  FROM people AS p INNER JOIN salaries AS s ON p.playerid = s.playerid
  WHERE yearid = 2000)
  SELECT p.playerid, p.namefirst, p.namelast, s.salary, s.yearid
  FROM s00H, people AS p INNER JOIN salaries AS s ON p.playerid = s.playerid
  WHERE (yearid = 2000 AND s.salary = s00H.max00) OR
  (yearid = 2001) AND salary =
  (SELECT MAX(salary)
  FROM salaries
  WHERE yearid = 2001)
  GROUP BY yearid
  ORDER BY yearid DESC
;
-- Question 4v
CREATE VIEW q4v(team, diffAvg) AS
  SELECT a.teamid, MAX(salary) - MIN(salary)
  FROM allstarfull AS a INNER JOIN salaries AS s on a.playerid = s.playerid
  WHERE a.yearid = 2016 AND s.yearid = 2016
  GROUP BY a.teamid
;
