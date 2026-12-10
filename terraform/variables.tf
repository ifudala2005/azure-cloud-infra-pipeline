variable "location" {
  description = "Azure region allowed by subscription policy"
  type        = string
  default     = "belgiumcentral"
}

variable "project_name" {
  description = "Prefix used for naming Azure resources"
  type        = string
  default     = "cloudlab5"
}

variable "admin_username" {
  description = "Admin username for SSH access to the Ubuntu VM"
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key_path" {
  description = "Path to the SSH public key"
  type        = string
  default     = "~/.ssh/azure_cloud_key.pub"
}

variable "vm_size" {
  description = "Virtual machine SKU size"
  type        = string
  default     = "Standard_D2as_v4"
}