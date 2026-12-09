# 1. Zone DNS Privée pour la résolution de nom interne de PostgreSQL
resource "azurerm_private_dns_zone" "pg_dns" {
  name                = "://azure.com"
  resource_group_name = azurerm_resource_group.rg.name
  tags                = var.tags
}

# 2. Liaison de la Zone DNS Privée au VNet
resource "azurerm_private_dns_zone_virtual_network_link" "pg_dns_link" {
  name                  = "link-pg-dns-${var.environment}"
  private_dns_zone_name = azurerm_private_dns_zone.pg_dns.name
  virtual_network_id    = azurerm_virtual_network.vnet.id
  resource_group_name   = azurerm_resource_group.rg.name
  tags                  = var.tags
}

# 3. Serveur PostgreSQL Flexible (100% Privé - Aucune IP Publique)
resource "azurerm_postgresql_flexible_server" "pg_server" {
  name                          = "psql-${var.project_name}-${var.environment}"
  resource_group_name           = azurerm_resource_group.rg.name
  location                      = azurerm_resource_group.rg.location
  version                       = "15"
  delegated_subnet_id           = azurerm_subnet.data_tier.id
  private_dns_zone_id           = azurerm_private_dns_zone.pg_dns.id
  public_network_access_enabled = false # Sécurité critique : coupe tout accès Internet

  administrator_login    = var.db_admin_username
  administrator_password = random_password.db_password.result

  sku_name   = "B_Standard_B1ms" # Tier économique (1 vCore, 2 Go RAM)
  storage_mb = 32768             # 32 Go minimum

  backup_retention_days        = 7
  geo_redundant_backup_enabled = false

  tags = var.tags

  depends_on = [azurerm_private_dns_zone_virtual_network_link.pg_dns_link]
}
