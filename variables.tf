variable "log_analytics_workspace_table_custom_logs" {
  description = <<EOT
Map of log_analytics_workspace_table_custom_logs, attributes below
Required:
    - name
    - workspace_id
    - column (block):
        - description (optional)
        - display_name (optional)
        - name (required)
        - type (required)
Optional:
    - description
    - display_name
    - plan
    - retention_in_days
    - total_retention_in_days
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    name                    = string
    workspace_id            = string
    description             = optional(string)
    display_name            = optional(string)
    plan                    = optional(string)
    retention_in_days       = optional(number)
    total_retention_in_days = optional(number)
    column = list(object({
      description  = optional(string)
      display_name = optional(string)
      name         = string
      type         = string
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.log_analytics_workspace_table_custom_logs : (
        length(v.column) >= 1
      )
    ])
    error_message = "Each column list must contain at least 1 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.log_analytics_workspace_table_custom_logs : (
        can(regex("_CL$", v.name))
      )
    ])
    error_message = "must end with '_CL'."
  }
  validation {
    condition = alltrue([
      for k, v in var.log_analytics_workspace_table_custom_logs : (
        can(regex("^(/[^/]+/[^/]+)+$", v.workspace_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.log_analytics_workspace_table_custom_logs : (
        v.description == null || (length(v.description) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.log_analytics_workspace_table_custom_logs : (
        v.display_name == null || (length(v.display_name) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.log_analytics_workspace_table_custom_logs : (
        v.plan == null || (contains(["Analytics", "Basic"], v.plan))
      )
    ])
    error_message = "must be one of: \"Analytics\", \"Basic\""
  }
  validation {
    condition = alltrue([
      for k, v in var.log_analytics_workspace_table_custom_logs : (
        v.retention_in_days == null || (v.retention_in_days >= 4 && v.retention_in_days <= 730)
      )
    ])
    error_message = "must be between 4 and 730"
  }
  validation {
    condition = alltrue([
      for k, v in var.log_analytics_workspace_table_custom_logs : (
        v.total_retention_in_days == null || ((v.total_retention_in_days >= 4 && v.total_retention_in_days <= 730) || (contains([1095, 1460, 1826, 2191, 2556, 2922, 3288, 3653, 4018, 4383], v.total_retention_in_days)))
      )
    ])
    error_message = "any of: must be between 4 and 730; must be one of: 1095, 1460, 1826, 2191, 2556, 2922, 3288, 3653, 4018, 4383"
  }
}

