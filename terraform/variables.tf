variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "location" {
  description = "Azure deployment region"
  type        = string
  default     = "malaysiawest"
}

variable "resource_group_name" {
  description = "Azure resource group name"
  type        = string
  default     = "rg-task-management-dev"
}

variable "vm_name" {
  description = "Linux virtual machine name"
  type        = string
  default     = "vm-task-management-dev"
}

variable "admin_username" {
  description = "Linux administrator username"
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key_path" {
  description = "Path to SSH public key"
  type        = string
  default     = "~/.ssh/task_management_azure.pub"
}

variable "admin_ip_address" {
  description = "Your public IPv4 address allowed to connect over SSH"
  type        = string
}

variable "vm_size" {
  description = "Azure VM size, to be selected after eligibility and cost checks"
  type        = string
}
