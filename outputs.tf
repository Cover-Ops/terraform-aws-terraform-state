output "tags" {
  description = "The mandatory tags. Pass them to your provider's default_tags so everything you build carries them."
  value       = local.tags
}

output "bucket_name" {
  description = "The state bucket."
  value       = aws_s3_bucket.state.id
}

output "bucket_arn" {
  description = "The state bucket's ARN, for IAM policies of the roles that run Terraform."
  value       = aws_s3_bucket.state.arn
}

output "backend_config" {
  description = "A backend block to paste into each Terraform root module (change key per stack)."
  value       = <<-EOT
    terraform {
      backend "s3" {
        bucket       = "${aws_s3_bucket.state.id}"
        key          = "${var.environment}/terraform.tfstate"
        region       = "${data.aws_region.this.region}"
        encrypt      = true
        use_lockfile = true
      }
    }
  EOT
}
