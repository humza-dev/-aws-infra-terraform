variable "bucket_name" {
    description = "Name of Bucket"
    type = string

}

variable "env" {
    description = "Environment"
    type = string
}

variable "versioning_enabled" {
    description = "Enable Versioning"
    type = bool
    default = true
}

variable "encryption_enabled" {
    description = "enable server-side encryption"
    type = bool
    default = true
}