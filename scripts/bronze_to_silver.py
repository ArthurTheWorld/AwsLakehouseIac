"""
Job Glue: le dados brutos da camada bronze (JSON vindo de API publica),
limpa e normaliza, e grava em Parquet particionado na camada silver.

Args esperados (passados via default_arguments no Terraform):
    --bucket_name : nome do bucket do data lake
"""
import sys
from awsglue.utils import getResolvedOptions
from awsglue.context import GlueContext
from awsglue.job import Job
from pyspark.context import SparkContext
from pyspark.sql import functions as F

args = getResolvedOptions(sys.argv, ["JOB_NAME", "bucket_name"])

sc = SparkContext()
glueContext = GlueContext(sc)
spark = glueContext.spark_session
job = Job(glueContext)
job.init(args["JOB_NAME"], args)

bucket = args["bucket_name"]
bronze_path = f"s3://{bucket}/bronze/"
silver_path = f"s3://{bucket}/silver/jobs/"

# Leitura da camada bronze
df_raw = spark.read.option("multiline", "true").json(bronze_path)

# Limpeza e normalizacao basica
df_clean = (
    df_raw
    .filter(F.col("title").isNotNull())
    .withColumn("ingested_at", F.current_timestamp())
    .withColumn("title", F.trim(F.col("title")))
    .dropDuplicates(["id"])
)

# Grava particionado por data de ingestao
(
    df_clean.write
    .mode("append")
    .partitionBy("ingested_at")
    .parquet(silver_path)
)

job.commit()
