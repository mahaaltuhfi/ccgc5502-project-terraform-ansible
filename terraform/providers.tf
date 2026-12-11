terraform {
  required_version = ">= 1.4" # terraform_data needs 1.4 or newer

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id # value comes from terraform.tfvars
}
