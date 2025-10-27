# Define Local Values in Terraform
locals {
  owners = var.business_divsion
  environment = var.environment
  name = "${var.business_divsion}-${var.environment}"
  common_tags = {
    owners = local.owners
    environment = local.environment
  }
  aws_iam_openid_connect_provider_arn = "arn:aws:iam::${element(split(":", data.aws_eks_cluster.eks_k8s.arn), 4)}:oidc-provider/${element(split("//", data.aws_eks_cluster.eks_k8s.identity[0].oidc[0].issuer), 1)}"
  aws_iam_openid_connect_provider_extract_from_arn = element(split("oidc-provider/", local.aws_iam_openid_connect_provider_arn), 1)
} 