terraform {
  required_version = ">= 1.6.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.16"
      # azurerm      => the landing zone (spoke) subscription
      # azurerm.hub  => the connectivity subscription that owns the hub VNet
      configuration_aliases = [azurerm.hub]
    }
  }
}
