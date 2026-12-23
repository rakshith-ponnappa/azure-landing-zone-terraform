mock_provider "azurerm" {
  mock_data "azurerm_subscription" {
    defaults = {
      subscription_id = "00000000-0000-0000-0000-000000000000"
    }
  }
}

mock_provider "azurerm" {
  alias = "hub"
}

variables {
  location                    = "uksouth"
  subscription_id             = "00000000-0000-0000-0000-000000000000"
  network_resource_group_name = "rg-test-network"

  virtual_network = {
    name          = "vnet-test"
    address_space = ["10.1.0.0/22"]
    subnets = {
      snet-app      = { address_prefixes = ["10.1.0.0/24"] }
      snet-isolated = { address_prefixes = ["10.1.1.0/24"], route_to_firewall = false }
    }
  }

  route_table = {
    name                = "rt-test"
    firewall_private_ip = "10.0.0.4"
  }
}

run "subnets_have_no_implicit_internet_egress" {
  command = plan

  assert {
    condition     = alltrue([for s in azurerm_subnet.this : s.default_outbound_access_enabled == false])
    error_message = "Every spoke subnet must disable default outbound access."
  }

  assert {
    condition     = azurerm_route.default_to_firewall[0].next_hop_in_ip_address == "10.0.0.4"
    error_message = "The default route must point at the hub firewall."
  }

  assert {
    condition     = keys(azurerm_subnet_route_table_association.this) == ["snet-app"]
    error_message = "Only subnets with route_to_firewall should use the route table."
  }

  assert {
    condition     = length(azurerm_network_security_group.this) == 2
    error_message = "Each subnet should get an NSG by default."
  }
}

run "rejects_owner_for_app_team" {
  command = plan

  variables {
    app_team_role_assignments = {
      bad = {
        principal_id         = "00000000-0000-0000-0000-000000000000"
        role_definition_name = "Owner"
      }
    }
  }

  expect_failures = [var.app_team_role_assignments]
}

run "rejects_invalid_cidr" {
  command = plan

  variables {
    virtual_network = {
      name          = "vnet-test"
      address_space = ["10.1.0.0/40"]
      subnets       = {}
    }
  }

  expect_failures = [var.virtual_network]
}
