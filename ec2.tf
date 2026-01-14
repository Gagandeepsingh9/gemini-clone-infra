resource "aws_key_pair" "my_key" {
    key_name = "jenkins-key"
    public_key = file("${path.module}/keys/mega_key.pub")
}

data "aws_ami" "ubuntu" {
  most_recent = true

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
  owners = ["099720109477"] 
}

resource "aws_instance" "my_instance" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = "m7i-flex.large"
  key_name = aws_key_pair.my_key.key_name
  subnet_id = module.vpc.public_subnets[0]
  vpc_security_group_ids = [aws_security_group.my_sg.id]
  instance_market_options {
    market_type = "spot"
    spot_options {
      max_price = 0.04
    }
  }
  root_block_device {
    volume_size = var.my_env == "prd" ? 25 : 20
    volume_type = "gp3"
  }
  user_data = file("install_tools.sh")

  tags = {
    Name = "Jenkins-CI-Instance"
    Environment = var.my_env
  }
}
