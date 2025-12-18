data "aws_ami" "ubuntu" {
  most_recent = true

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["099720109477"]
}
resource "aws_instance" "example" {
  ami                  = data.aws_ami.ubuntu.id
  instance_type        = "t3.micro"
  depends_on           = [aws_security_group.allow_tls]
  security_groups      = [aws_security_group.allow_tls.name]
  key_name             = "ec2-key"
  iam_instance_profile = aws_iam_instance_profile.ec2_profile.name
  user_data            = <<-EOF
 #!/bin/bash
 apt update -y
 apt install awscli
 echo "Hello World" > /tmp/foo.txt
 aws s3 cp /tmp/foo.txt s3://test-bucket-tg12345
 EOF

  tags = {
    Name = "TG-EC2-Instance"
  }
}
output "aws_public_ip" {
  value      = aws_instance.example.public_ip
  depends_on = [aws_iam_instance_profile.ec2_profile, aws_s3_bucket.my_bucket]
}