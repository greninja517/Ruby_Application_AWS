role_name = "s3-ecr-for-ec2"

ec2_instance_profile_name = "ruby-ec2-profile"

vpc = {
    name = "ruby-vpc"
    cidr = "192.168.1.0/24"
}

subnets = {
    subnet-1 = {
        name = "ruby-public-subnet-1a"
        zone = "ap-south-1a"
        cidr = "192.168.1.0/26"
    },
    subnet-2 = {
        name = "ruby-public-subnet-1b"
        zone = "ap-south-1b"
        cidr = "192.168.1.64/26"
    }
}

security_groups = {
  ruby-app-sg = {
    name        = "allow-3000"
    description = "Allow 3000 inbound traffic from anywhere"
    ingress = [
      {
        from_port = 3000
        to_port   = 3000
        cidr      = "0.0.0.0/0"
      },
      {
        from_port = 22
        to_port   = 22
        cidr      = "0.0.0.0/0"
      }
    ]
    egress = [
      {
        protocol  = "-1"
        cidr      = "0.0.0.0/0"
      }
    ]
  },
  ruby-app-alb-sg = {
    name        = "allow-80"
    description = "Allow 80 inbound traffic from anywhere"
    ingress = [
      {
        from_port = 80
        to_port   = 80
        cidr      = "0.0.0.0/0"
      }
    ]
    
    egress = [
      {
        protocol  = "-1"
        cidr      = "0.0.0.0/0"
      }
    ]
  },
  rds-sg = {
    name        = "allow-5432"
    description = "Allow postgres inbound traffic from anywhere"
    ingress = [
      {
        from_port = 5432
        to_port   = 5432
        cidr      = "0.0.0.0/0"
      }
    ]

    egress = [
      {
        protocol  = "-1"
        cidr      = "0.0.0.0/0"
      }
    ]
  }

}

db_subnet_group = {
    name = "ruby-postgres-subnet-group"
}

postgres_db = {
  instance_name =  "ruby-postgres"
  allocated_storage = 20
    db_name = "ruby_db"
    engine = "postgres"
    engine_version = "14.15"
    instance_class = "db.t3.micro"
    username = ""
    password = ""
    publicy_accessible = ""
    multi_az = ""
}

launch_template = {
  name = "ruby-app-launch-template"
  instance_type = "t3.micro"
  image_id = "ami-0f9708d1cd2cfee41" # Amazon Linux 2 AMI (HVM), SSD Volume Type - ami-0c5204531f799e0c6 (ap-south-1)
  user_data_filepath = "./scripts/user_script.sh"
}

target_groups = {
  "tg-1" = {
    name = "ruby-app-tg"
    port = 3000
    protocol = "HTTP"
  }
}

lb_name = "ruby-app-alb"

lb_listeners = {
  "listener-1" = {
    port = 80
    protocol = "HTTP"
    target_group_key_name = "tg-1"
  }
}

asg = {
  name = "ruby-app-asg"
  max_size = 2
  min_size = 1
  desired_capacity = 1
}


