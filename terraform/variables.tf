variable "project_name" {
  description = "Nom du projet utilisé pour le nommage des ressources"
  type        = string
  default     = "az-sec-3tier"
}

variable "environment" {
  description = "Environnement de déploiement (dev, prod)"
  type        = string
  default     = "prod"
}

variable "location" {
  description = "Région Azure de déploiement"
  type        = string
  default     = "francecentral"
}

variable "vnet_address_space" {
  description = "Plage CIDR globale du Virtual Network"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "db_admin_username" {
  description = "Nom d'utilisateur administrateur PostgreSQL"
  type        = string
  default     = "pgadmin"
}



variable "tags" {
  description = "Tags FinOps et gouvernance appliqués à toutes les ressources"
  type        = map(string)
  default = {
    Project     = "Cloud-Security-Portfolio"
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}

