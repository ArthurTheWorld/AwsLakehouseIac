output "database_name" {
  value = aws_glue_catalog_database.lake_db.name
}

output "job_name" {
  value = aws_glue_job.bronze_to_silver.name
}
