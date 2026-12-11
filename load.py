import io
import pandas as pd
import pyarrow.parquet as pq
from sqlalchemy import create_engine

engine = create_engine("postgresql+psycopg2://postgres:taxipass@localhost:5432/taxi")

# zones (small, to_sql is fine)
pd.read_csv("taxi_zone_lookup.csv").to_sql("zones", engine, if_exists="replace", index=False)

cols = ["tpep_pickup_datetime", "tpep_dropoff_datetime", "passenger_count",
        "trip_distance", "PULocationID", "DOLocationID", "payment_type",
        "fare_amount", "tip_amount", "total_amount"]

pf = pq.ParquetFile("yellow_tripdata_2024-01.parquet")
conn = engine.raw_connection()
cur = conn.cursor()
first = True
total = 0

for batch in pf.iter_batches(batch_size=500_000, columns=cols):
    df = batch.to_pandas()
    int_cols = ["passenger_count", "PULocationID", "DOLocationID", "payment_type"]
    df[int_cols] = df[int_cols].astype("Int64")
    if first:
        # create an empty table with the right column types
        df.head(0).to_sql("trips", engine, if_exists="replace", index=False)
        first = False
    buf = io.StringIO()
    df.to_csv(buf, index=False, header=False)
    buf.seek(0)
    cur.copy_expert("COPY trips FROM STDIN WITH CSV", buf)
    conn.commit()
    total += len(df)
    print(f"loaded {total} rows")

cur.close()
conn.close()
