resource "aws_s3_bucket" "bronze" {
  bucket = var.bucket-bronze
}
resource "aws_s3_bucket" "silver" {
  bucket = var.bucket-silver
}
resource "aws_s3_bucket" "gold" {
  bucket = var.bucket-gold
}