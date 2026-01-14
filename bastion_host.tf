data "aws_ami" "Amazon_linux" {
  most_recent = true
  owners = ["137112412989"] 
  
  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
}

resource "aws_instance" "my_bastion_instance" {
  ami           = data.aws_ami.Amazon_linux.id
  instance_type = "t3.small"
  iam_instance_profile = aws_iam_instance_profile.my_bastion_instance_profile.name
  subnet_id = module.vpc.private_subnets[0]
  vpc_security_group_ids = [aws_security_group.bastion_host_sg.id]
  user_data = file("${path.module}/bastion_script.sh")
  tags = {
    Name = "Bastion-host-Instance"
    Environment = var.my_env
  }
}

