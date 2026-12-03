resource "terraform_data" "prerequisite" {
  input = "ready"
}

module "batch" {
  source = "../.."
  assertions = [
    { condition = true, error_message = "unused" },
    {
      condition     = terraform_data.prerequisite.output == "ready"
      error_message = "Unexpected value: ${terraform_data.prerequisite.output}"
    },
  ]
}

resource "terraform_data" "consumer" {
  input = module.batch.checked
}
