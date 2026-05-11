# S3 bucket — simple, cheap, good first resource
resource "aws_s3_bucket" "main"{
    bucket = "${var.project}-${var.env}-tfstate-demo"

    tags= {
        Name = "${var.project}-${var.env}"
        Environment = var.env
        ManagedBy = "terraform"
    }

}

resource "aws_s3_bucket_versioning" "main"{
    bucket = aws_s3_bucket.main.id

    versioning_configuration {
        status ="Enabled"
    }
}