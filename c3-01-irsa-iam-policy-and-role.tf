# output "aws_iam_openid_connect_provider_arn" {
#   description = "aws_iam_openid_connect_provider_arn"
#   value = local.aws_iam_openid_connect_provider_arn
# }

# Resource: IAM Policy for Cluster Autoscaler
resource "aws_iam_policy" "irsa_iam_policy" {
  name        = "${local.name}-IRSAPolicy"
  path        = "/"
  description = "IRSA IAM Policy"

  # Terraform's "jsonencode" function converts a
  # Terraform expression result to valid JSON syntax.
  policy = var.json_policy
}

data "aws_eks_cluster" "eks_k8s" {
  name = var.cluster_id
}

# Resource: Create IAM Role and associate the EBS IAM Policy to it
resource "aws_iam_role" "irsa_iam_role" {
  name = "${local.name}-irsa-iam-role"

  # Terraform's "jsonencode" function converts a Terraform expression result to valid JSON syntax.
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRoleWithWebIdentity"
        Effect = "Allow"
        Sid    = ""
        Principal = {
          Federated = local.aws_iam_openid_connect_provider_arn
        }
        Condition = {
          StringLike = {            
            "${local.aws_iam_openid_connect_provider_extract_from_arn}:sub": "system:serviceaccount:${var.k8s_namespace}:${var.k8s_service_account}"
          }
        }        

      },
    ]
  })

  tags = {
    tag-key = "${local.name}-irsa-iam-role"
  }
}

# Associate IAM Role and Policy
resource "aws_iam_role_policy_attachment" "irsa_iam_role_policy_attach" {
  policy_arn = aws_iam_policy.irsa_iam_policy.arn 
  role       = aws_iam_role.irsa_iam_role.name
}

output "irsa_iam_role_arn" {
  description = "IRSA Demo IAM Role ARN. You need add this values to serviceAccount.annotations with key `eks.amazonaws.com/role-arn`"
  value = aws_iam_role.irsa_iam_role.arn
}

output "aws_iam_openid_connect_provider_arn" {
  description = "Computed OIDC provider ARN for the target EKS cluster"
  value       = local.aws_iam_openid_connect_provider_arn
}