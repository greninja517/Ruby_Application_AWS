variable "role_name" {
  type = string
}

variable "ec2_instance_profile_name" {
  type = string
}

variable "vpc" {
  type        = object({
    name = string
    cidr = string
  })  
}

variable "subnets" {
  type = map(object({
    name = string
    zone = string
    cidr = string
  }))
}

variable "security_groups" {
  type = map(object({
    name        = string
    description = string

    ingress = optional(list(object({
      from_port = optional(number)
      to_port   = optional(number)
      protocol  = optional(string, "tcp")
      cidr      = optional(string, "0.0.0.0/0")
    })), [])

    egress = optional(list(object({
      from_port = optional(number)
      to_port   = optional(number)
      protocol  = optional(string, "-1")
      cidr      = optional(string, "0.0.0.0/0")
    })), [])
  }))
}

variable "db_subnet_group" {
  type = object({
    name       = string
    # subnet_ids = list(string)
  })
}

variable "postgres_db" {
  type = object({
    instance_name          = string
    allocated_storage      = number
    db_name                = string
    engine                 = string
    engine_version         = string
    instance_class         = string
    username               = string
    password               = string
    publicy_accessible     = bool
    multi_az               = bool
    # vpc_security_group_ids = list(string)
  })
}

# ec2 related variables
variable "launch_template" {
  type = object({
    name = string
    instance_type = string
    image_id = string
    user_data_filepath = string
  })
}

variable "target_groups" {
  type = map(object({
    name = string
    port = number
    protocol = string
  }))
}

variable "lb_name" {
  type = string
}

variable "lb_listeners" {
  type = map(object({
    port = number
    protocol = string
    target_group_key_name = string # "tg1"
  }))
}

variable "asg" {
  type = object({
    name = string
    max_size = number
    min_size = number
    desired_capacity = number
  })
}
