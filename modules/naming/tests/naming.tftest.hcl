variables {
  prefix      = "alz"
  workload    = "app1"
  environment = "dev"
  location    = "uksouth"
}

run "builds_caf_names" {
  command = plan

  assert {
    condition     = output.names.virtual_network == "vnet-alz-app1-dev-uks-001"
    error_message = "Unexpected VNet name: ${output.names.virtual_network}"
  }

  assert {
    condition     = can(regex("^[a-z0-9]{3,24}$", output.names.storage_account))
    error_message = "Storage account names must be 3-24 lowercase alphanumerics."
  }
}

run "long_names_stay_within_limits" {
  command = plan

  variables {
    prefix   = "abcdef"
    workload = "abcdefghijkl"
  }

  assert {
    condition     = length(output.names.key_vault) <= 24 && !endswith(output.names.key_vault, "-")
    error_message = "Key Vault names must be at most 24 characters and not end in a hyphen."
  }

  assert {
    condition     = length(output.names.storage_account) <= 24
    error_message = "Storage account names must be at most 24 characters."
  }
}

run "rejects_unknown_environment" {
  command = plan

  variables {
    environment = "prd"
  }

  expect_failures = [var.environment]
}
