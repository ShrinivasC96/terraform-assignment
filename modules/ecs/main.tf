resource "aws_ecs_cluster" "this" {
  name = "ecs-cluster"
}

resource "aws_iam_role" "ecs" {
  name = "ecs-instance-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ecs" {
  role       = aws_iam_role.ecs.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonEC2ContainerServiceforEC2Role"
}

resource "aws_iam_instance_profile" "ecs" {
  role = aws_iam_role.ecs.name
}

resource "aws_launch_template" "ecs" {
  image_id      = "ami-0c44f651ab5e9285f"
  instance_type = "t3.micro"

  iam_instance_profile {
    name = aws_iam_instance_profile.ecs.name
  }

  user_data = base64encode("echo ECS_CLUSTER=${aws_ecs_cluster.this.name} >> /etc/ecs/ecs.config")

  network_interfaces {
    security_groups = [var.ecs_sg_id]
  }
}

resource "aws_autoscaling_group" "ecs" {
  desired_capacity    = 2
  max_size            = 4
  min_size            = 2
  vpc_zone_identifier = var.private_subnets

  launch_template {
    id      = aws_launch_template.ecs.id
    version = "$Latest"
  }
}