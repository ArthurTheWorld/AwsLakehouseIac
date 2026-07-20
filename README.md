# AWS Lakehouse IaC

Data lake provisionado via Terraform na AWS, seguindo arquitetura medallion
(bronze/silver/gold), com pipeline de ingestão em Glue e transformação final
em Databricks (Delta Lake).

## Arquitetura

```
Terraform
  ├── S3 (data lake: bronze / silver / gold)
  ├── Glue (catalog database + job de ingestão bronze -> silver, agendado via trigger)
  ├── IAM (role dedicada para o Glue, least privilege sobre o bucket)
  └── Secrets Manager (credenciais de APIs externas)

Pipeline de dados
  API pública -> bronze (S3, JSON cru)
             -> Glue Job -> silver (S3, Parquet limpo)
             -> Databricks notebook -> gold (Delta Lake, tabela agregada)
             -> consumo (Power BI / BI tool)
```

## Pré-requisitos

- Conta AWS (free tier cobre S3 e IAM; Glue cobra por DPU-hora, atenção ao uso)
- Terraform >= 1.5.0
- AWS CLI configurado (`aws configure`) com um usuário/role com permissão de
  criar S3, IAM, Glue e Secrets Manager
- Workspace Databricks (Community Edition serve para rodar o notebook gold)

## Como rodar

```bash
git clone <este-repo>
cd aws-lakehouse-iac

cp environments/dev/terraform.tfvars.example environments/dev/terraform.tfvars
# edite terraform.tfvars se quiser mudar região/nome do projeto

terraform init
terraform plan -var-file=environments/dev/terraform.tfvars
terraform apply -var-file=environments/dev/terraform.tfvars
```

Após o apply, os outputs mostram o nome do bucket, o database do Glue e o
ARN da role. Suba um arquivo JSON de teste em `s3://<bucket>/bronze/` para
disparar o pipeline manualmente (`aws glue start-job-run --job-name <nome>`)
ou aguarde o trigger diário (06:00 UTC).

Para a parte gold, importe `notebooks/silver_to_gold.py` no Databricks e
rode passando o nome do bucket como widget.

## Custos

Recurso com maior atenção: **Glue Job** (cobra por DPU-hora, mínimo de 1 min
por execução). S3, IAM e Secrets Manager ficam essencialmente no free tier
para volumes de teste. Recomendo `terraform destroy` depois de validar, para
não deixar o trigger agendado rodando.

## Destruir a infra

```bash
terraform destroy -var-file=environments/dev/terraform.tfvars
```

## Stack

Terraform, AWS (S3, Glue, IAM, Secrets Manager), PySpark, Databricks, Delta Lake.
