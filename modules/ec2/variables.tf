variable "launch_template" {
  type = object({
    name = string
    instance_type = string
    image_id = string
    user_data_filepath = string
  })
}

variable "ec2_profile_name" {
  type = string
  description = "The name of the EC2 instance profile role"
}

variable "ec2_security_group_ids" {
  type = list(string)
  description = "List of security group IDs to associate with the EC2 instances"
}

variable "vpc_id" {
  type = string
  description = "The ID of the VPC where resources will be created"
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

variable "lb_security_group_ids" {
  type = list(string)
}

variable "lb_subnet_ids" {
  type = list(string)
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
