terraform {
  required_version = ">= 1.14, < 2.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0, < 7.0"
    }
    newrelic = {
      source  = "newrelic/newrelic"
      version = ">= 3.102, < 4.0"
    }
  }
}
