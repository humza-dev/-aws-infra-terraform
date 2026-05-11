module "app_bucket_dev" {
    source = "./modules/s3_buckets"
    env = "staging"
    bucket_name = "hamza-app-dev-${random_id.suffix.hex}"
    versioning_enabled = true
    encryption_enabled = true

}

module "app_bucket_prod" {
    source = "./modules/s3_buckets"
    env = "production"
    bucket_name = "hamza-app-prod-${random_id.suffix.hex}"
    versioning_enabled = true
    encryption_enabled = true
}

resource "random_id" "suffix"{
    byte_length = 4

}


