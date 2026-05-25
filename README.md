# ⚽ European Soccer Database — SQL Analytics Project

<div align="center">

![SQL](https://img.shields.io/badge/SQL-SQLite-003B57?style=for-the-badge&logo=sqlite&logoColor=white)
![Domain](https://img.shields.io/badge/Domain-Data%20Analytics-0078D4?style=for-the-badge)
![Status](https://img.shields.io/badge/Status-Complete-28a745?style=for-the-badge)
![License](https://img.shields.io/badge/License-MIT-yellow?style=for-the-badge)

**A professional end-to-end SQL analytics project exploring 8 seasons of European football data**

*Authored by **Dilan Karunanayake***

</div>

---

## 📌 Project Overview

This project performs a comprehensive data analytics study on the **European Soccer Database** — a rich dataset covering 11 leagues, 299 teams, 11,060 players, and 25,979 matches across 8 seasons (2008–2016). The project is structured as a professional analytics workflow, progressing from raw data exploration to advanced window-function analytics and reusable BI views.

The goal is to answer real business questions about league competitiveness, player performance, team tactics, and match trends — entirely through SQL.

---

## 👤 Author

| Field | Detail |
|---|---|
| **Name** | Dilan Karunanayake |
| **Domain** | Data Analytics |
| **Tool** | SQLite (DB Browser for SQLite / DBeaver) |
| **Project Type** | End-to-End SQL Analytics Portfolio Project |

---

## 🗃️ Dataset

| Table | Rows | Description |
|---|---|---|
| `Match` | 25,979 | Match scores, lineups, betting odds, events |
| `Player_Attributes` | 183,978 | FIFA skill ratings per player per snapshot date |
| `Player` | 11,060 | Player identity — name, DOB, height, weight |
| `Team` | 299 | Team names and IDs |
| `Team_Attributes` | 1,458 | Tactical profiles per team per snapshot date |
| `League` | 11 | European league names |
| `Country` | 11 | Country names |

**Source:** [European Soccer Database — Kaggle](https://www.kaggle.com/datasets/hugomathien/soccer)  
**Seasons covered:** 2008/2009 → 2015/2016  
**Leagues:** England, Spain, Germany, France, Italy, Belgium, Portugal, Poland, Netherlands, Scotland, Switzerland

---

## 🏗️ Project Structure

```
european-soccer-sql-analytics/
│
├──Queries                                  ← Main analytics files
├── README.md                               ← This file
└── database.sqlite                         ← Source database (download from Kaggle)
```

---

## 📐 Schema Diagram

```
Country ──< League ──< Match >── Team ──< Team_Attributes
                                  │
                          (home/away team_api_id)

Player ──< Player_Attributes
```

**Key relationships:**
- `Match.league_id` → `League.id`
- `Match.home_team_api_id` / `away_team_api_id` → `Team.team_api_id`
- `Player_Attributes.player_api_id` → `Player.player_api_id`
- `Team_Attributes.team_api_id` → `Team.team_api_id`

---

## 🔍 Analytics Modules

### Module 0 — Data Quality & Exploration
> Skills: `COUNT`, `DISTINCT`, `UNION ALL`, NULL auditing, `sqlite_master`

- Row count audit across all 7 tables
- NULL value profiling on key columns
- Season and league coverage check
- Data range validation (ratings, goals)

---

### Module 1 — League & Match Analysis
> Skills: `GROUP BY`, `JOIN`, `CASE WHEN`, aggregate functions

| Query | Business Question |
|---|---|
| 1.1 | Which league has the highest average goals per match? |
| 1.2 | Which leagues show the strongest home advantage? |
| 1.3 | How do results (wins/draws/losses) trend across seasons? |
| 1.4 | What are the highest-scoring matches of all time? |
| 1.5 | Is the game becoming more or less goal-heavy over the years? |
| 1.6 | Match result & type classifier (Home Win / Draw / High Scoring) |

---

### Module 2 — Player Performance Analysis
> Skills: Correlated subqueries, `HAVING`, self-join for time comparisons

| Query | Business Question |
|---|---|
| 2.1 | Who are the top 25 players by most recent overall rating? |
| 2.2 | Which players have the biggest gap between potential and current rating? |
| 2.3 | Does preferred foot affect overall rating or skill scores? |
| 2.4 | Which players improved the most between 2010 and 2015? |
| 2.5 | Which players declined the most over the same period? |
| 2.6 | Who are the best finishers, dribblers, passers and goalkeepers? |
| 2.7 | Which players are the most consistent across seasons? |
| 2.8 | At what age do players typically reach their peak rating? |

---

### Module 3 — Team Tactical Analysis
> Skills: Multi-table CTEs, `UNION ALL`, `NULLIF` for safe division

| Query | Business Question |
|---|---|
| 3.1 | All-time team standings by points, goals, and goal difference |
| 3.2 | Which teams have the biggest home vs away win rate gap? |
| 3.3 | What does each team's latest tactical profile look like? |
| 3.4 | Do high-press teams win more matches? |
| 3.5 | Does passing style (Short/Mixed/Long) affect goals scored? |

---

### Module 4 — Advanced Analytics (Window Functions)
> Skills: `RANK()`, `ROW_NUMBER()`, `LAG()`, `PERCENT_RANK()`, `SUM() OVER`, rolling averages

| Query | Technique |
|---|---|
| 4.1 | Rank teams by goals within each season | `RANK() PARTITION BY season` |
| 4.2 | Each team's single best season ever | `ROW_NUMBER()` to pick top 1 |
| 4.3 | Season-over-season change in avg goals | `LAG()` |
| 4.4 | Cumulative goals per stage within a season | `SUM() OVER` running total |
| 4.5 | Track a player's rating journey across all dates | `LAG() PARTITION BY player` |
| 4.6 | Percentile rank of every player by overall rating | `PERCENT_RANK()` |
| 4.7 | 3-season rolling average of goals | `AVG() OVER ROWS BETWEEN` |

---

### Module 5 — Business Intelligence Views
> Skills: `CREATE VIEW`, reusable query objects for dashboards

| View | Purpose |
|---|---|
| `vw_league_summary` | League KPI dashboard — goals, win %, draw % |
| `vw_elite_players` | Roster of players rated 85+ with all key attributes |
| `vw_team_season` | Full season performance card per team per season |

---

### Module 6 — Bonus Challenge Queries
> Real-world analyst thinking: creative problem framing + advanced SQL

| Query | Challenge |
|---|---|
| 6.1 | Most entertaining team — highest avg goals in games they play |
| 6.2 | Most unpredictable league — upset rate from B365 betting odds |
| 6.3 | Composite player scorecard — weighted FIFA-style attribute groups |
| 6.4 | Full team report card — all KPIs in one query |
| 6.5 | Players most often in winning lineups — UNION ALL unpivot of 11 columns |

---

## 🛠️ SQL Skills Demonstrated

```
Fundamentals      →  SELECT, WHERE, GROUP BY, HAVING, ORDER BY, LIMIT
Joins             →  INNER JOIN across 3+ tables
Set Operations    →  UNION ALL for multi-source aggregation
Subqueries        →  Correlated subqueries (latest record per group)
CTEs              →  WITH clause for readable multi-step logic
Conditional Logic →  CASE WHEN for classification and conditional counts
Window Functions  →  RANK, ROW_NUMBER, LAG, PERCENT_RANK, SUM OVER, AVG OVER
NULL Handling     →  IS NULL, COALESCE, NULLIF
Date Functions    →  SUBSTR, julianday (SQLite)
Views             →  CREATE VIEW for reusable BI objects
```

---

## 🚀 How to Run

### Option 1 — DB Browser for SQLite (recommended, free GUI)
1. Download [DB Browser for SQLite](https://sqlitebrowser.org/)
2. Open `database.sqlite`
3. Go to **Execute SQL** tab
4. Paste any query from `European_Soccer_Analytics_Project.sql` and run

### Option 2 — DBeaver (free, multi-database IDE)
1. Download [DBeaver Community](https://dbeaver.io/)
2. New Connection → SQLite → select `database.sqlite`
3. Open the `.sql` file and execute queries

### Option 3 — Python (for scripting / automation)
```python
import sqlite3
import pandas as pd

conn = sqlite3.connect('database.sqlite')

df = pd.read_sql_query("""
    SELECT l.name AS league, ROUND(AVG(m.home_team_goal + m.away_team_goal), 2) AS avg_goals
    FROM Match m JOIN League l ON m.league_id = l.id
    GROUP BY l.name ORDER BY avg_goals DESC
""", conn)

print(df)
conn.close()
```

---

## 📊 Key Findings (Sample Insights)

- **Most goal-heavy league:** Dutch Eredivisie averages the highest goals per match
- **Strongest home advantage:** ~46% of all matches are won by the home team across all leagues
- **Player peak age:** Players typically reach their highest FIFA rating between ages **26–28**
- **Pressing & winning:** Teams with a "High" press defensive style show a higher win rate than "Deep" or "Medium" press teams
- **Upsets:** Betting odds-based upset rates vary significantly by league, revealing which competitions are hardest to predict

---

## 📁 Getting the Database

The `database.sqlite` file is not included in this repository due to its size (~300 MB).

Download it from Kaggle:  
👉 [https://www.kaggle.com/datasets/hugomathien/soccer](https://www.kaggle.com/datasets/hugomathien/soccer)

Place the downloaded `database.sqlite` in the project root folder before running any queries.

---

## 📄 License

This project is licensed under the MIT License. The dataset is sourced from Kaggle and subject to its original terms of use.

---

<div align="center">

Made with ☕ and SQL by **Dilan Karunanayake**

*If you found this project useful, feel free to ⭐ the repository!*

</div>
