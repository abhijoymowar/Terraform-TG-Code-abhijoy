resource "aws_s3_bucket" "my_bucket" {
  bucket = "test-bucket-tg12345"

  tags = {
    Name        = "My bucket"
    Environment = "TEST"
  }
}