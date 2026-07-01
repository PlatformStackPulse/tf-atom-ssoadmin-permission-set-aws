# Unit Tests for tf-atom-ssoadmin-permission-set-aws
#
# These tests use a mock AWS provider — no real AWS calls are made.
# Assertions target plan-KNOWN values only (tf-label id, input pass-throughs,
# resource count). Computed attributes such as arn/created_date are unknown
# under a mock provider and are NOT asserted on directly.
#
# Run:         terraform test -test-directory=tests/unit
# Run verbose: terraform test -test-directory=tests/unit -verbose

mock_provider "aws" {}

variables {
  # tf-label context
  namespace = "eg"
  stage     = "test"
  name      = "thing"

  # module-specific required input
  instance_arn = "arn:aws:sso:::instance/ssoins-0123456789abcdef"

  # module-specific optional inputs with explicit values
  session_duration = "PT8H"
}

# ---------------------------------------------------------------------------
# Test: module creates the permission set when enabled (default)
# ---------------------------------------------------------------------------
run "creates_when_enabled" {
  command = plan

  assert {
    condition     = length(aws_ssoadmin_permission_set.this) == 1
    error_message = "Expected exactly one permission set to be planned when enabled."
  }

  assert {
    condition     = aws_ssoadmin_permission_set.this[0].name == "eg-test-thing"
    error_message = "Permission set name must equal the tf-label id 'eg-test-thing'."
  }

  assert {
    condition     = aws_ssoadmin_permission_set.this[0].instance_arn == "arn:aws:sso:::instance/ssoins-0123456789abcdef"
    error_message = "instance_arn input must be passed through to the resource."
  }

  assert {
    condition     = aws_ssoadmin_permission_set.this[0].session_duration == "PT8H"
    error_message = "session_duration input must be passed through to the resource."
  }

  assert {
    condition     = aws_ssoadmin_permission_set.this[0].description == "Permission set eg-test-thing"
    error_message = "description must default to 'Permission set <id>' when not provided."
  }
}

# ---------------------------------------------------------------------------
# Test: module creates nothing when disabled
# ---------------------------------------------------------------------------
run "disabled_creates_nothing" {
  command = plan

  variables {
    enabled = false
  }

  assert {
    condition     = length(aws_ssoadmin_permission_set.this) == 0
    error_message = "Expected no permission set to be planned when enabled = false."
  }

  assert {
    condition     = output.arn == null
    error_message = "arn output must be null when the module is disabled."
  }
}
