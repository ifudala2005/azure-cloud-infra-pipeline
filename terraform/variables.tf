variable "location" {
  description = "Region Azure z listy dozwolonych przez Azure Policy"
  type        = string
  default     = "belgiumcentral"
}

variable "project_name" {
  description = "Prefiks nazw zasobów"
  type        = string
  default     = "cloudlab5"
}

variable "admin_username" {
  description = "Nazwa użytkownika do logowania SSH na maszynie Ubuntu"
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key_path" {
  description = "Ścieżka do klucza publicznego SSH"
  type        = string
  default     = "~/.ssh/azure_cloud_key.pub"
}

variable "vm_size" {
  description = "Rozmiar maszyny wirtualnej (2 vCPU, 8 GB RAM pod Dockera)"
  type        = string
  default     = "Standard_D2as_v4"
}