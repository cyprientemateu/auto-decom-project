resource "aws_db_instance" "test_db" {
  allocated_storage = 20
  engine            = "mysql"
  engine_version    = "8.0"
  instance_class    = "db.t3.micro"
  #name                 = "testdb"
  username             = "admin"
  password             = "TestPass123!"
  skip_final_snapshot  = true
  db_subnet_group_name = module.vpc.database_subnet_group_name

  tags = {
    Name      = "test-rds"
    AutoDecom = "True"
  }
}
