output "bucket_name" {
  value = module.s3.bucket_name
}

output "glue_database" {
  value = module.glue.database_name
}

output "glue_job_name" {
  value = module.glue.job_name
}

output "glue_role_arn" {
  value = module.iam.glue_role_arn
}
