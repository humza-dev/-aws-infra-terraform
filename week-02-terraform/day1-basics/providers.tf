terraform{
    required_version = ">= 1.0"

    required_providers {
        aws = {
            source = "hashicorp/aws"
            version= "~> 5.0"
        }
    }

    backend s3 {
        bucket = "hamza-learning-dev-tfstate-demo" 
        force_destroy = true                                                                                                                                                

        key = "day1/terraform.tfstate"
        region = "us-east-1"
        dynamodb_table = "terraform-locks"
        encrypt = true

    }




}

provider "aws" {
    region = "us-east-1"
}