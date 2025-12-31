variable "vpc_id" {

}

variable "private_subnets" { 
    type = list(string) 
}

variable "ecs_sg_id" {

}

variable "target_group_arn" {
    
}
