terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
  
  backend "azurerm" {
  resource_group_name  = "rg-terraform-state"
  storage_account_name = "tfstate182736"
  container_name       = "tfstate"
  key                  = "aks-demo.tfstate"
  use_azuread_auth     = true
  use_oidc             = true
  }
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}

resource "azurerm_resource_group" "aks_rg" {
  name     = "rg-aks-demo"
  location = var.location
}

resource "azurerm_kubernetes_cluster" "aks" {
  name                = "aks-demo-cluster"
  location            = azurerm_resource_group.aks_rg.location
  resource_group_name = azurerm_resource_group.aks_rg.name

  dns_prefix = "aksdemo"

  default_node_pool {
    name       = "default"
    node_count = 1
    vm_size    = "Standard_D2ads_v7" #standard_d128ads_v7 - Standard_D2ads_v7
  }

  identity {
    type = "SystemAssigned"
  }

  tags = {
    Environment = "Demo"
    ManagedBy   = "Terraform"
  }
}

