module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 21.0"
  name               = "eks-gemini-cluster"
  kubernetes_version = "1.32"

  endpoint_public_access = false
  endpoint_private_access = true
  enable_cluster_creator_admin_permissions = true

  access_entries = {
    bastion_iam_role_access = {
      principal_arn = aws_iam_role.bastion_iam_role.arn

      policy_associations = {
        admin_policy = {
          policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
          access_scope = {
            type       = "cluster"
          }
        }
      }
    }
  }

  security_group_additional_rules = {
    ingress_from_bastion = {
      source_security_group_id = aws_security_group.bastion_host_sg.id
      description = "Ingress from Bastion to Cluster API"
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      type        = "ingress"
    }
  }

  addons = {
    coredns                = {}
    eks-pod-identity-agent = {
      before_compute = true
    }
    kube-proxy             = {}
    vpc-cni                = {
      before_compute = true
    }
    aws-ebs-csi-driver = {
      service_account_role_arn = module.ebs_csi_driver_irsa.arn
    }
  }

  eks_managed_node_groups = {
    gemini-app-nodes = {
      ami_type       = "AL2023_x86_64_STANDARD"
      instance_types = ["c7i-flex.large"]
      capacity_type  = "SPOT"
      min_size     = 1
      max_size     = 3
      desired_size = 2
      labels = {
        nodegroup = "app"
        }
         }

    system-nodes = {
      ami_type       = "AL2023_x86_64_STANDARD"
      instance_types = ["c7i-flex.large"]
      capacity_type  = var.my_env=="prd" ? "ON_DEMAND" : "SPOT"
      min_size     = 1
      max_size     = 3
      desired_size = 2
      labels = {
        nodegroup = "system"
        }
      taints = {
        system-taint = {
          key    = "nodegroup"
          value  = "system"
          effect = "NO_SCHEDULE"
          }
      }
         }
  }

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnets

  tags = {
    Environment = var.my_env
    Terraform   = "true"
  }
}

