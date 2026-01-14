resource "aws_iam_role" "bastion_iam_role" {
  name = "bastion_iam_role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Sid    = ""
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      },
    ]
  })
}

resource "aws_iam_role_policy" "bastion_eks_read_access" {
  name = "bastion_eks_read_access"
  role = aws_iam_role.bastion_iam_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "AllowEKSDescribe"
        Action   = [
          "eks:DescribeCluster",
          "eks:ListClusters"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}
resource "aws_iam_role_policy_attachment" "bastion_ssm" {
  role = aws_iam_role.bastion_iam_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore" 
}
# This AWS-managed policy enables Session Manager.Now the AWS SSM can manage this instance.

resource "aws_iam_instance_profile" "my_bastion_instance_profile" {
    name = "bastion-instance-profile"
    role = aws_iam_role.bastion_iam_role.name
}

#SSM uses a pull-based communication model over outbound TLS connections, eliminating the need for inbound access.