# An empty S3 bucket. AWS adds a unique ending to the name.
resource "aws_s3_bucket" "demo" {
  bucket_prefix = "plan-reviewer-demo-"
}

# A small private network to hold the security group.
resource "aws_vpc" "demo" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "plan-reviewer-demo"
  }
}

# A security group (firewall). Nothing is attached to it.
resource "aws_security_group" "demo" {
  name        = "plan-reviewer-demo"
  description = "Demo security group for the plan reviewer"
  vpc_id      = aws_vpc.demo.id
}

# Allow HTTPS, but only from inside the private network.
resource "aws_vpc_security_group_ingress_rule" "https_internal" {
  security_group_id = aws_security_group.demo.id
  description       = "HTTPS from inside the VPC only"
  cidr_ipv4         = "10.0.0.0/16"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}
