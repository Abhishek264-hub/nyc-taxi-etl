# NYC Taxi ETL Pipeline

A memory-efficient ETL pipeline built with Python, pandas and PyArrow. It processes millions of NYC Yellow Taxi trip records in small batches, so it runs on a laptop with under 4 GB of RAM.

## What it does
- Extract: reads Parquet files in 200,000-row batches, loading only the columns it needs
- Transform: removes invalid trips, converts miles to km, calculates trip duration, adds pickup hour, and joins pickup zone names
- Load: writes cleaned data to Parquet (one file per month) and saves summary CSVs
- Logs row counts and run time for every file

## Outputs
- output/avg_fare_by_hour.csv
- output/top_10_pickup_zones.csv
- output/trips_per_day.csv

## How to run
1. Download the Yellow Taxi Parquet files and the Taxi Zone Lookup CSV from the NYC TLC Trip Record Data page. Put them in the project folder.
2. Set up the environment:
       python3 -m venv venv
       source venv/bin/activate
       pip install -r requirements.txt
3. Run: python etl.py

## Tech
Python, pandas, PyArrow




## SQL Analysis

Cleaned trip data (about 10.5M trips, Jan to Mar 2026) is loaded into a SQLite
database (`nyc.db`, table `trips`) and analysed with SQL in `sql/nyc.sql`.

Queries cover:
- Row counts and KPIs
- Monthly growth (CTE + `LAG`)
- 7-day moving average (window function)
- Demand by hour, weekday vs weekend, top pickup zones
- Top 3 zones per hour (`RANK` + `PARTITION BY`)

### Top 10 pickup zones

| Zone | Trips | Avg fare |
|---|---|---|
| Upper East Side South | 457,756 | $13.95 |
| Upper East Side North | 426,909 | $14.81 |
| Midtown Center | 426,010 | $18.11 |
| JFK Airport | 405,296 | $61.81 |
