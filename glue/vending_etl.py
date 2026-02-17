import sys
from pyspark.context import SparkContext
from awsglue.context import GlueContext
from awsglue.job import Job
from pyspark.sql.functions import col, row_number
from pyspark.sql.window import Window

sc = SparkContext()
glueContext = GlueContext(sc)
spark = glueContext.spark_session
job = Job(glueContext)

# Read Raw Big Table from S3

raw_df = spark.read.parquet("s3://raw-data/vending/")

# Basic Cleaning
clean_df = raw_df.dropDuplicates() \
    .filter(col("transaction_date").isNotNull()) \
    .filter(col("product_name").isNotNull())


# Incremental Load Logic

incremental_df = clean_df.filter(
    col("transaction_date") >= "2024-01-01"
)


#  Create Dimension - Product (from raw)

dim_product_new = incremental_df.select(
    "product_name",
    "category",
    "price"
).dropDuplicates()


# Load Existing Dimension from Redshift

dim_product_existing = spark.read \
    .format("jdbc") \
    .option("url", "jdbc:redshift://your-cluster") \
    .option("dbtable", "dim_product") \
    .option("user", "username") \
    .option("password", "password") \
    .load()


#  Identify New Products Only

dim_product_insert = dim_product_new.join(
    dim_product_existing,
    on="product_name",
    how="left_anti"
)

# Insert only new dimension records
dim_product_insert.write \
    .format("jdbc") \
    .option("dbtable", "dim_product") \
    .mode("append") \
    .save()


# Reload Updated Dimension for Key Mapping

dim_product_final = spark.read \
    .format("jdbc") \
    .option("url", "jdbc:redshift://your-cluster") \
    .option("dbtable", "dim_product") \
    .load()


# Create Fact Table

fact_df = incremental_df.join(
    dim_product_final,
    on="product_name",
    how="left"
).select(
    "product_id",
    "channel_id",
    "customer_id",
    "quantity",
    "sale_amount",
    "transaction_date"
)


# Load Fact to Redshift

fact_df.write \
    .format("jdbc") \
    .option("dbtable", "fact_sales") \
    .mode("append") \
    .save()


job.commit()