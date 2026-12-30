variable "workload" {
  description = "Short workload or application name used in CAF naming (cr<workload><environment>[<location_short>][<instance>])."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9](?:[a-z0-9-]*[a-z0-9])?$", lower(var.workload))) && !strcontains(var.workload, "--")
    error_message = "workload must contain only alphanumeric characters and single hyphens, and cannot start or end with a hyphen."
  }
}

variable "environment" {
  description = "Environment identifier used in CAF naming and default tags (e.g., dev, test, stg, prod)."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9](?:[a-z0-9-]*[a-z0-9])?$", lower(var.environment))) && !strcontains(var.environment, "--")
    error_message = "environment must contain only alphanumeric characters and single hyphens, and cannot start or end with a hyphen."
  }
}

variable "location_short" {
  description = "Optional short Azure region code for CAF naming (e.g., eus, eus2, wus2, weu, neu, uks, cac). Omit to keep names shorter."
  type        = string
  default     = null

  validation {
    condition     = var.location_short == null ? true : can(regex("^[a-z0-9]{2,8}$", lower(var.location_short)))
    error_message = "location_short must be 2 to 8 alphanumeric characters (e.g., eus, eus2, weu)."
  }
}

variable "instance" {
  description = "Optional instance suffix for CAF naming when deploying multiple instances (e.g., 001, 01)."
  type        = string
  default     = null

  validation {
    condition     = var.instance == null ? true : can(regex("^[a-z0-9]{1,6}$", lower(var.instance)))
    error_message = "instance must be 1 to 6 alphanumeric characters (e.g., 001)."
  }
}

variable "name_override" {
  description = "Optional explicit name using the cr CAF prefix. Azure length and character limits still apply."
  type        = string
  default     = null

  validation {
    condition = (
      length(var.name_override == null ? local.generated_name : var.name_override) <= 50 &&
      can(regex("^cr[a-z0-9]{3,48}$", var.name_override == null ? local.generated_name : lower(var.name_override)))
    )
    error_message = "The resolved name must use the cr CAF prefix and contain 5 to 50 characters of lowercase letters and digits."
  }
}

variable "resource_group_name" {
  description = "Resource group name for the container registry."
  type        = string
}

variable "location" {
  description = "Location for the container registry."
  type        = string
}

variable "zone_redundancy_enabled" {
  description = "Zone redundancy enabled for the container registry."
  type        = bool
  default     = null
}

variable "enable_default_tags" {
  description = "When true, merges default CAF-aligned tags (Environment, Workload, ManagedBy) with var.tags."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Map of resource tags to apply to the resources. Overrides default tags on matching keys."
  type        = map(string)
  default     = {}
}

variable "private_endpoint_enabled" {
  description = "Create a private endpoint and its private DNS zone group."
  type        = bool
  default     = false
  nullable    = false
}

variable "private_endpoint_subnet_id" {
  description = "Subnet ID for the private endpoint. Required when enabled."
  type        = string
  default     = null
  validation {
    condition     = !var.private_endpoint_enabled || try(trimspace(var.private_endpoint_subnet_id) != "", false)
    error_message = "Provide private_endpoint_subnet_id when enabling the private endpoint."
  }
}

variable "private_dns_zone_ids" {
  description = "Private DNS zone IDs for the endpoint. Supply at least one when enabled."
  type        = list(string)
  default     = []
  nullable    = false
  validation {
    condition = !var.private_endpoint_enabled || (
      length(var.private_dns_zone_ids) > 0 &&
      alltrue([for id in var.private_dns_zone_ids : try(trimspace(id) != "", false)])
    )
    error_message = "Provide nonempty private_dns_zone_ids when enabling the private endpoint."
  }
}

variable "monitoring" {
  description = "Optional metric rules scoped to this resource. Per-rule action groups override the shared list."
  type = object({
    activity_alerts = optional(map(object({
      enabled          = optional(bool, true)
      operation_name   = string
      status           = optional(string)
      action_group_ids = optional(list(string))
    })), {})
    diagnostics = optional(object({
      workspace_id     = string
      categories       = set(string)
      destination_type = optional(string)
    }))
    enabled          = optional(bool, true)
    instance         = optional(string)
    action_group_ids = optional(list(string), [])
    alerts = optional(map(object({
      metric_name    = string
      aggregation    = optional(string, "Average")
      operator       = optional(string, "GreaterThanOrEqual")
      threshold      = optional(number)
      severity_alias = optional(string)
      dynamic_threshold = optional(object({
        alert_sensitivity        = optional(string, "Medium")
        evaluation_total_count   = optional(number, 4)
        evaluation_failure_count = optional(number, 4)
        ignore_data_before       = optional(string)
      }))
      severity           = optional(number, 2)
      enabled            = optional(bool, true)
      description        = optional(string)
      frequency          = optional(string, "PT1M")
      window_size        = optional(string, "PT5M")
      runbook_url        = optional(string)
      webhook_properties = optional(map(string), {})
      dimensions         = optional(map(object({ operator = optional(string, "Include"), values = list(string) })), {})
      action_group_ids   = optional(list(string))
    })), {})
  })
  default  = {}
  nullable = false
  validation {
    condition     = alltrue([for alert in values(var.monitoring.alerts) : (alert.threshold == null) != (alert.dynamic_threshold == null)])
    error_message = "Each alert requires either threshold or dynamic_threshold."
  }
}
