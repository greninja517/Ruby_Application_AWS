# Create IAM role for EC2 instances with ECR and S3 access
resource "aws_iam_role" "ec2_instance_role" {
  name               = var.role_name
  description        = "Provides EC2 instances access to ECR and S3"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role_policy.json
}

# Attach ECR and S3 policies to the role
resource "aws_iam_role_policy_attachment" "ecr_s3_access" {
  for_each = toset([
    "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly",
    "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess",
  ])
  role       = aws_iam_role.ec2_instance_role.name
  policy_arn = each.value
}

# Create a instance profile for EC2
resource "aws_iam_instance_profile" "ec2_profile" {
  name = var.ec2_instance_profile_name
  role = aws_iam_role.ec2_instance_role.name
}

# Create a VPC network and security groups
module "vpc" {
  source = "./modules/vpc"

  vpc = var.vpc
  subnets = var.subnets
  security_groups = var.security_groups

}

# Create a subnet group for RDS instance
resource "aws_db_subnet_group" "rds_subnet_group" {
  depends_on = [ module.vpc ]
  name       = var.db_subnet_group.name
  subnet_ids = [ for name, id in module.vpc.subnet_ids : id ]
}

# Create a RDS PostgreSQL instance
resource "aws_db_instance" "ruby-postgres" {
  depends_on = [aws_db_subnet_group.rds_subnet_group, module.vpc]

  identifier             = var.postgres_db.instance_name
  allocated_storage      = var.postgres_db.allocated_storage
  db_name                = var.postgres_db.db_name
  engine                 = var.postgres_db.engine
  engine_version         = var.postgres_db.engine_version
  instance_class         = var.postgres_db.instance_class
  username               = var.postgres_db.username
  password               = var.postgres_db.password
  publicly_accessible    = var.postgres_db.publicy_accessible
  db_subnet_group_name   = aws_db_subnet_group.rds_subnet_group.name
  multi_az               = var.postgres_db.multi_az
  vpc_security_group_ids = [ for name, id in module.vpc.security_group_ids : id if name == "rds-sg" ]
  skip_final_snapshot    = true // No backup after instance termination
}


# Create loadbalancer and ASG
module "ec2" {
  depends_on = [ aws_db_instance.ruby-postgres, module.vpc]
  source = "./modules/ec2"

  launch_template = var.launch_template
  ec2_profile_name = aws_iam_instance_profile.ec2_profile.name
  ec2_security_group_ids = [ for name, id in module.vpc.security_group_ids : id if name == "ruby-app-sg" ]
  vpc_id = module.vpc.vpc_id
  target_groups = var.target_groups
  lb_name = var.lb_name
  lb_security_group_ids = [ for name, id in module.vpc.security_group_ids : id if name == "ruby-app-alb-sg" ]
  lb_subnet_ids = [ for name, id in module.vpc.subnet_ids : id ]
  lb_listeners = var.lb_listeners
  asg = var.asg
  
}




