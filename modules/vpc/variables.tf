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

