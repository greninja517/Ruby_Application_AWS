# Create a launch template for ASG
resource "aws_launch_template" "ruby-app-template" {
    name = var.launch_template.name
    instance_type = var.launch_template.instance_type
    image_id = var.launch_template.image_id

    instance_initiated_shutdown_behavior = "terminate"
    vpc_security_group_ids = var.ec2_security_group_ids

    iam_instance_profile{
        name = var.ec2_profile_name
    }

    user_data = filebase64(var.launch_template.user_data_filepath)
}


# Create a target group for ALB to forward traffic into and for ASG to scale
resource "aws_lb_target_group" "ruby-app-tg" {
  for_each = var.target_groups
  name     = each.value.name
  port     = each.value.port
  protocol = each.value.protocol
  vpc_id   = var.vpc_id
}

# Create am application load balancer
resource "aws_lb" "ruby-app-alb" {
  name               = var.lb_name
  internal           = false
  load_balancer_type = "application"
  security_groups    = var.lb_security_group_ids
  subnets            = var.lb_subnet_ids
}

# Create a listener for ALB and forward traffic to target group
resource "aws_lb_listener" "alb_listener" {
  for_each = var.lb_listeners
  load_balancer_arn = aws_lb.ruby-app-alb.arn
  port              = each.value.port
  protocol          = each.value.protocol

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.ruby-app-tg[each.value.target_group_key_name].arn
  }
}

# Create an auto scaling group
resource "aws_autoscaling_group" "ruby-app-asg" {
  name                      = var.asg.name
  max_size                  = var.asg.max_size
  min_size                  = var.asg.min_size
  health_check_grace_period = 300
  health_check_type         = "ELB"
  desired_capacity          = var.asg.desired_capacity
  vpc_zone_identifier       = var.lb_subnet_ids
  
  launch_template {
    id = aws_launch_template.ruby-app-template.id
    version = "$Latest"
  }

}

# Create an ALB Target Group attachment
resource "aws_autoscaling_attachment" "a" {
  for_each = aws_lb_target_group.ruby-app-tg
  autoscaling_group_name = aws_autoscaling_group.ruby-app-asg.name
  lb_target_group_arn    = each.value.arn
}

# Create a scaling policy for ASG
resource "aws_autoscaling_policy" "cpu_scale_up_policy" {
  name                   = "cpu-scale-up-policy"
  policy_type            = "TargetTrackingScaling"
    target_tracking_configuration {
        predefined_metric_specification {
            predefined_metric_type = "ASGAverageCPUUtilization"
        }
        target_value = 80.0
    }
  autoscaling_group_name = aws_autoscaling_group.ruby-app-asg.name
}
