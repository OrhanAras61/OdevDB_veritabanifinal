import pyodbc
import json
from pymongo import MongoClient
from datetime import datetime

conn = pyodbc.connect(
    'DRIVER={ODBC Driver 17 for SQL Server};'
    'SERVER=localhost,1433;'
    'DATABASE=OdevDB;'
    'UID=orhan;'
    'PWD=12345;'
    'TrustServerCertificate=yes;'
)

cursor = conn.cursor()

schema = {
    "tables": {},
    "primary_keys": [],
    "foreign_keys": [],
    "triggers": [],
    "procedures": [],
    "generated_at": datetime.now().isoformat()
}

cursor.execute("""
SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE='BASE TABLE'
""")
tables = [t[0] for t in cursor.fetchall()]

for table in tables:
    cursor.execute(f"""
    SELECT COLUMN_NAME, DATA_TYPE
    FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_NAME = ?
    """, table)

    schema["tables"][table] = [
        {"column": c[0], "type": c[1]} for c in cursor.fetchall()
    ]

cursor.execute("""
SELECT
    tc.TABLE_NAME,
    kc.COLUMN_NAME
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS tc
JOIN INFORMATION_SCHEMA.KEY_COLUMN_USAGE kc
ON tc.CONSTRAINT_NAME = kc.CONSTRAINT_NAME
WHERE tc.CONSTRAINT_TYPE = 'PRIMARY KEY'
""")
schema["primary_keys"] = [
    {"table": r[0], "column": r[1]} for r in cursor.fetchall()
]

cursor.execute("""
SELECT
    OBJECT_NAME(parent_object_id) AS table_name,
    OBJECT_NAME(referenced_object_id) AS referenced_table
FROM sys.foreign_keys
""")
schema["foreign_keys"] = [
    {"table": r[0], "references": r[1]} for r in cursor.fetchall()
]

cursor.execute("SELECT name FROM sys.triggers")
schema["triggers"] = [r[0] for r in cursor.fetchall()]

cursor.execute("SELECT name FROM sys.procedures")
schema["procedures"] = [r[0] for r in cursor.fetchall()]

with open("db_schema.json", "w", encoding="utf-8") as f:
    json.dump(schema, f, indent=4, ensure_ascii=False)

mongo = MongoClient("mongodb://localhost:27017/")
mdb = mongo["OdevDB_Mongo"]

mdb.drop_collection("MigrationReport")
mdb["MigrationReport"].insert_one(schema)

for table in tables:
    mdb.drop_collection(table)

    cursor.execute(f"SELECT * FROM {table}")
    columns = [c[0] for c in cursor.description]

    documents = []
    for row in cursor.fetchall():
        doc = {}
        for i, value in enumerate(row):
            doc[columns[i]] = value.isoformat() if isinstance(value, datetime) else value
        documents.append(doc)

    if documents:
        mdb[table].insert_many(documents)

print("İşlem tamamlandı.")
