resource "aws_instance" "test_instances" {
  count         = 2
  ami           = "ami-08c40ec9ead489470" # Amazon Linux 2 us-east-1
  instance_type = "t2.micro"
  subnet_id     = module.vpc.public_subnets[0]

  tags = {
    Name      = "test-ec2-${count.index}"
    AutoDecom = "True"
  }
}
