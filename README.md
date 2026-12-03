# Terraform Assertion
A provider-free module that stops Terraform when one or more conditions are false. It checks conditions during planning when possible and checks deferred conditions during apply.

## Usage
```
module "assertion_unix_only" {
  source  = "Invicton-Labs/assertion/null"
  
  // The condition to ensure is TRUE
  // In this example, assert that the operating system uses forward slashes for path separators
  condition = dirname("/") == "/"
  
  // The error message to print out if the condition evaluates to FALSE
  error_message = "This Terraform configuration can only be run on Unix-based machines."
}
```

Output on Unix machines:
```
No changes. Your infrastructure matches the configuration.
```

Output on Windows machines:
```
ASSERTION FAILURE: This Terraform configuration can only be run on Unix-based machines.
```

### Multiple Assertions

Use `assertions` instead of `condition` and `error_message` to check multiple conditions in a single module instance. Each entry, its `condition`, and its `error_message` must be non-null. An empty list passes without checking anything.

```
module "assertion_of_validity" {
  source  = "Invicton-Labs/assertion/null"

  assertions = [
    {
      condition = dirname("/") == "/"
      error_message = "This Terraform configuration can only be run on Unix-based machines."
    },
    {
      condition = 1 + 1 == 2
      error_message = "This machine can't do math properly."
    }
  ]
}
```

## Planning, Apply, and Dependencies

A known false condition stops planning even if other conditions or error messages are unknown. Terraform reports the custom messages together when it can render the full diagnostic. Otherwise, it reports a generic `ASSERTION FAILURE`. An unknown message on a passing condition does not prevent it from passing.

If no condition is known to be false but some are still unknown, the remaining checks run during apply. Reference `module.<name>.checked` to make a downstream operation wait for either single or batch assertions. This does not prevent Terraform from creating resources needed to evaluate those assertions, and Terraform does not roll back changes made before an apply-time failure.

## Tests

From the module root, run `terraform init` and `terraform test`. The suite uses only Terraform's built-in provider and does not create external resources.

The tests cover passing and failing single and batch assertions with conditions and error messages that are known or unknown during planning. Terraform tests can only expect failures from the root module, so failures involving plan-time unknown values are covered up to the point where the module must fail; see [tests/combinations.tftest.hcl](tests/combinations.tftest.hcl).
