provider "aws" {
  region = "ap-south-1"
}

resource "aws_ecr_repository" "learning_app" {
  name = "learning-app"
}

resource "aws_eks_cluster" "learning_cluster" {
  name     = "learning-cluster"
  role_arn = "<eks-role-arn>"
  vpc_config {
    subnet_ids = ["<subnet-id-1>", "<subnet-id-2>"]
  }
}
