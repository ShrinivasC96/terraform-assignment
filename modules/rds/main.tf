resource "aws_db_subnet_group" "this" {
  subnet_ids = var.private_subnets
}

resource "aws_db_instance" "this" {
  engine                 = "postgres"
  instance_class         = "db.t3.micro"
  allocated_storage      = 20
  username               = "postgres"
  password               = "ChangeMe123!"
  multi_az               = true
  skip_final_snapshot    = true
  vpc_security_group_ids = [var.rds_sg_id]
  db_subnet_group_name   = aws_db_subnet_group.this.name
}
