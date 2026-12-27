# Terraform state on S3

A CoverOps Marketplace kit. Terraform state holds every resource ID and often secrets; a laptop or an unversioned bucket loses it. This kit makes **one private, encrypted, versioned S3 bucket** for state, with **S3-native locking** (`use_lockfile`, Terraform 1.10+), so no DynamoDB table is needed. Old state versions expire after the newest few. Terraform ≥ 1.6 or OpenTofu ≥ 1.6 to apply the kit; Terraform ≥ 1.10 for `use_lockfile` in the stacks that use it. AWS provider 6.x. Apache 2.0.

> Status: **v0.1.0, tested on 2026-12-05**: applied, re-planned with no changes and destroyed on a sandbox AWS account (ap-south-1), nothing left behind. Run `terraform plan` before you apply it to your account.

## What it creates

| Resource | Why | Cost |
|---|---|---|
| S3 bucket, versioned, public access blocked, owner-enforced | State is private and every write can be rolled back | A few rupees a month (state files are small) |
| Default encryption (SSE-S3, or your KMS key) | State is encrypted at rest | Free with SSE-S3 |
| Bucket policy refusing plain HTTP | State only travels over TLS | Free |
| Lifecycle rule: old versions kept 90 days, newest 10 always kept; unfinished uploads removed after 7 days | Versions don't pile up for ever | Free |

**Estimated monthly cost: ₹0–₹10** (estimate, at AWS list prices: S3 Standard about US$0.025 per GB a month in Mumbai; a startup's state is a few MB). A KMS key, if you pass one, is US$1 a month plus requests.

## Mandatory tags
The kit's `tags` output is `Project`, `Environment`, `Owner`, `CostCentre`, `ManagedBy` and `Kit`.

## Before you apply
- Apply this kit with **local state** first (it creates the bucket its own state would live in). Then, if you like, add the `backend_config` output to this stack too and run `terraform init -migrate-state`.
- Pick the region you will keep: moving state buckets later means copying every state file.
- Already using a DynamoDB lock table? `use_lockfile = true` and `dynamodb_table` can be set together while you move; drop the table once every stack uses the lock file.

## Use

```hcl
module "terraform_state" {
  source = "github.com/Cover-Ops/terraform-aws-terraform-state?ref=v0.1.0"

  project     = "acme"
  environment = "production"
  owner       = "platform@acme.example"
}
```

Then in each stack (a different `key` per stack):

```hcl
terraform {
  backend "s3" {
    bucket       = "<bucket_name output>"
    key          = "web/production.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}
```

Full example: [`examples/basic`](examples/basic).

## Inputs

| Name | Description | Default |
|---|---|---|
| `project` | Short name of the product or company, used in names and the Project tag (lowercase, digits, hyphens). | required |
| `environment` | Which environment this is: production, staging or development. | required |
| `owner` | Who answers for spend on what this kit manages: a team or a person's email. Goes in the Owner tag. | required |
| `cost_centre` | Cost centre or budget line for the CostCentre tag, e.g. engineering. | `engineering` |
| `bucket_name` | Name for the state bucket. null makes <project>-tfstate-<account ID>-<region>, which is unique. | `null` |
| `kms_key_arn` | Your own KMS key for the state. null uses S3-managed keys (SSE-S3), which cost nothing. | `null` |
| `noncurrent_version_days` | Delete an old state version this many days after it was replaced (the newest keep_versions are always kept). | `90` |
| `keep_versions` | How many old versions of each state file to keep whatever their age, for rollback. | `10` |
| `force_destroy` | Let terraform destroy delete the bucket with all state in it. Leave false: state is hard to rebuild. | `false` |
| `extra_tags` | More tags to add to everything this kit creates. | `{}` |

## Outputs
`tags`, `bucket_name`, `bucket_arn`, `backend_config`.

## Before you destroy
- **Destroying deletes the bucket.** With `force_destroy = false` (the default) the destroy stops while any state is in it, which is what you want. Move every stack's state elsewhere first (`terraform init -migrate-state`), then empty the bucket by hand.
- Stacks still pointing at the bucket will fail at `init`.

## Good to know
- The roles that run Terraform need `s3:ListBucket` on the bucket and `s3:GetObject`, `s3:PutObject`, `s3:DeleteObject` on `<key>` and `<key>.tflock`.
- Recover a broken state: S3 console → the object → Versions → download the one before.

## Support
Open an issue on GitHub. Want Coverops engineers to apply it for you? See the setup service on marketplace.coverops.dev.

## Trademarks
Not affiliated with, endorsed by or sponsored by the owners of AWS, Terraform, OpenTofu and GitHub. These names are used only to describe what the kit works with; any trademarks belong to their owners.
