# TFLint Configuration for YOLOv8 MLOps Project
# https://github.com/terraform-linters/tflint

config {
  # Enable module inspection
  call_module_type = "all"

  # Force flag for overriding disabled plugins
  force = false

  # Disable terraform providers check
  disabled_by_default = false
}

# AWS Plugin
plugin "aws" {
  enabled = true
  version = "0.30.0"
  source  = "github.com/terraform-linters/tflint-ruleset-aws"
}

# Terraform Plugin (built-in rules)
plugin "terraform" {
  enabled = true
  preset  = "recommended"
}

# Rule configurations

# Terraform naming conventions
rule "terraform_naming_convention" {
  enabled = true

  variable {
    format = "snake_case"
  }

  locals {
    format = "snake_case"
  }

  output {
    format = "snake_case"
  }

  resource {
    format = "snake_case"
  }

  module {
    format = "snake_case"
  }

  data {
    format = "snake_case"
  }
}

# Ensure variables have descriptions
rule "terraform_documented_variables" {
  enabled = true
}

# Ensure outputs have descriptions
rule "terraform_documented_outputs" {
  enabled = true
}

# Ensure modules have type constraints
rule "terraform_typed_variables" {
  enabled = true
}

# Disallow deprecated syntax
rule "terraform_deprecated_index" {
  enabled = true
}

rule "terraform_deprecated_interpolation" {
  enabled = true
}

# Require standard module structure
rule "terraform_module_pinned_source" {
  enabled = true
  style   = "flexible"
}

rule "terraform_module_version" {
  enabled = false  # We use local modules
}

# Unused declarations
rule "terraform_unused_declarations" {
  enabled = true
}

# AWS specific rules
rule "aws_resource_missing_tags" {
  enabled = true
  tags = [
    "Environment",
    "Project",
    "ManagedBy"
  ]
}

# Security rules
rule "aws_iam_policy_document_gov_friendly_arns" {
  enabled = false  # Not required for this project
}

rule "aws_iam_role_policy_document_gov_friendly_arns" {
  enabled = false  # Not required for this project
}

# EKS specific rules
rule "aws_eks_cluster_invalid_version" {
  enabled = true
}

# ECR rules
rule "aws_ecr_repository_invalid_image_scanning_configuration" {
  enabled = true
}

# VPC rules
rule "aws_vpc_invalid_cidr_block" {
  enabled = true
}

# S3 rules
rule "aws_s3_bucket_invalid_acl" {
  enabled = true
}

rule "aws_s3_bucket_invalid_region" {
  enabled = true
}

# DynamoDB rules
rule "aws_dynamodb_table_invalid_billing_mode" {
  enabled = true
}

# Disable rules for specific patterns
rule "aws_instance_invalid_type" {
  enabled = true
}

# Performance rules
rule "terraform_required_version" {
  enabled = true
}

rule "terraform_required_providers" {
  enabled = true
}

# Best practices
rule "terraform_standard_module_structure" {
  enabled = true
}

rule "terraform_workspace_remote" {
  enabled = false  # Not using Terraform Cloud
}
