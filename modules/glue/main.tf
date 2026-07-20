resource "aws_glue_catalog_database" "lake_db" {
  name = "${var.project_name}_${var.environment}"
}

resource "aws_s3_object" "job_script" {
  bucket = var.bucket_name
  key    = "scripts/bronze_to_silver.py"
  source = "${path.module}/../../scripts/bronze_to_silver.py"
  etag   = filemd5("${path.module}/../../scripts/bronze_to_silver.py")
}

resource "aws_glue_job" "bronze_to_silver" {
  name     = "${var.project_name}-bronze-to-silver-${var.environment}"
  role_arn = var.glue_role_arn

  command {
    name            = "glueetl"
    script_location = "s3://${var.bucket_name}/scripts/bronze_to_silver.py"
    python_version  = "3"
  }

  default_arguments = {
    "--job-language"                    = "python"
    "--bucket_name"                     = var.bucket_name
    "--enable-metrics"                  = "true"
    "--enable-continuous-cloudwatch-log" = "true"
  }

  glue_version      = "4.0"
  worker_type       = "G.1X"
  number_of_workers = 2
  timeout           = 30
}

resource "aws_glue_trigger" "daily_ingest" {
  name     = "${var.project_name}-daily-trigger-${var.environment}"
  type     = "SCHEDULED"
  schedule = "cron(0 6 * * ? *)"

  actions {
    job_name = aws_glue_job.bronze_to_silver.name
  }
}
