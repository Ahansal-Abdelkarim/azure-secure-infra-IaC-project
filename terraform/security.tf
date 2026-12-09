# Récupération des informations de votre compte Azure actuel (Tenant ID, Object ID)
data "azurerm_client_config" "current" {}

# 1. Génération automatique d'un mot de passe robuste pour PostgreSQL
resource "random_password" "db_password" {
  length           = 20
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

# 2. Génération automatique d'une paire de clés SSH (RSA 4096) pour Linux
resource "tls_private_key" "linux_ssh" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# Suffixe aléatoire pour garantir un nom unique mondialement pour Key Vault
resource "random_string" "kv_suffix" {
  length  = 5
  special = false
  upper   = false
}

# 3. Déploiement d'Azure Key Vault
resource "azurerm_key_vault" "kv" {
  name                        = "kv-${var.project_name}-${random_string.kv_suffix.result}"
  location                    = azurerm_resource_group.rg.location
  resource_group_name         = azurerm_resource_group.rg.name
  enabled_for_disk_encryption = true
  tenant_id                   = data.azurerm_client_config.current.tenant_id
  soft_delete_retention_days  = 7
  purge_protection_enabled    = false # Mis à false pour pouvoir détruire le labo proprement
  sku_name                    = "standard"

  # Donne à votre compte le droit de gérer et lire les secrets
  access_policy {
    tenant_id = data.azurerm_client_config.current.tenant_id
    object_id = data.azurerm_client_config.current.object_id

    secret_permissions = [
      "Get", "List", "Set", "Delete", "Purge", "Recover"
    ]
  }

  tags = var.tags
}

# 4. Stockage du mot de passe PostgreSQL dans Key Vault
resource "azurerm_key_vault_secret" "db_password_secret" {
  name         = "postgres-admin-password"
  value        = random_password.db_password.result
  key_vault_id = azurerm_key_vault.kv.id
}

# 5. Stockage de la clé privée SSH dans Key Vault (pour vous connecter via Bastion)
resource "azurerm_key_vault_secret" "ssh_private_key_secret" {
  name         = "vmss-linux-ssh-private-key"
  value        = tls_private_key.linux_ssh.private_key_pem
  key_vault_id = azurerm_key_vault.kv.id
}
