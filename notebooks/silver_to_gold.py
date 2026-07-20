# Databricks notebook source
# MAGIC %md
# MAGIC ## Silver -> Gold
# MAGIC Le a camada silver (Parquet) via Auto Loader, aplica agregacoes
# MAGIC de negocio e grava a camada gold como tabela Delta.

# COMMAND ----------

from pyspark.sql import functions as F

BUCKET = dbutils.widgets.get("bucket_name") if "bucket_name" in [w.name for w in dbutils.widgets.getAll()] else "arthur-lakehouse-lake-dev"

silver_path = f"s3://{BUCKET}/silver/jobs/"
gold_path = f"s3://{BUCKET}/gold/jobs_summary/"

# COMMAND ----------

df_silver = spark.read.parquet(silver_path)

df_gold = (
    df_silver
    .groupBy("company", F.to_date("ingested_at").alias("data_ref"))
    .agg(
        F.count("*").alias("total_vagas"),
        F.countDistinct("title").alias("titulos_distintos"),
    )
)

# COMMAND ----------

(
    df_gold.write
    .format("delta")
    .mode("overwrite")
    .option("mergeSchema", "true")
    .save(gold_path)
)

spark.sql(f"""
    CREATE TABLE IF NOT EXISTS gold_jobs_summary
    USING DELTA
    LOCATION '{gold_path}'
""")

# COMMAND ----------

# MAGIC %md
# MAGIC Validacao rapida de qualidade: garante que nao ha linhas com total_vagas nulo
# MAGIC ou negativo antes de expor a tabela para consumo (ex: Power BI).

# COMMAND ----------

assert spark.table("gold_jobs_summary").filter("total_vagas IS NULL OR total_vagas < 0").count() == 0
print("Validacao ok - gold_jobs_summary pronta para consumo.")
