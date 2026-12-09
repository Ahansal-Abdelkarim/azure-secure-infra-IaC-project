# 1. IP Publique Standard pour le Load Balancer
resource "azurerm_public_ip" "lb_pip" {
  name                = "pip-lb-${var.project_name}-${var.environment}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = ["1", "2", "3"]
  tags                = var.tags
}

# 2. Azure Load Balancer Standard
resource "azurerm_lb" "web_lb" {
  name                = "lb-${var.project_name}-${var.environment}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  sku                 = "Standard"
  tags                = var.tags

  frontend_ip_configuration {
    name                 = "PublicIPAddress"
    public_ip_address_id = azurerm_public_ip.lb_pip.id
  }
}

# 3. Pool Backend (Relie le Load Balancer au VMSS)
resource "azurerm_lb_backend_address_pool" "web_bepool" {
  loadbalancer_id = azurerm_lb.web_lb.id
  name            = "bepool-web-vmss"
}

# 4. Sonde d'intégrité HTTP sur /health
resource "azurerm_lb_probe" "http_probe" {
  loadbalancer_id     = azurerm_lb.web_lb.id
  name                = "probe-http-80"
  protocol            = "Http"
  request_path        = "/health"
  port                = 80
  interval_in_seconds = 5
  number_of_probes    = 2
}

# 5. Règle de routage du trafic HTTP (Port 80)
resource "azurerm_lb_rule" "http_rule" {
  loadbalancer_id                = azurerm_lb.web_lb.id
  name                           = "rule-http-80"
  protocol                       = "Tcp"
  frontend_port                  = 80
  backend_port                   = 80
  frontend_ip_configuration_name = "PublicIPAddress"
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.web_bepool.id]
  probe_id                       = azurerm_lb_probe.http_probe.id
  disable_outbound_snat          = true
}

# 6. NAT Gateway pour l'accès Internet sortant sécurisé des VM privées
resource "azurerm_public_ip" "nat_pip" {
  name                = "pip-nat-${var.project_name}-${var.environment}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = ["1"]
  tags                = var.tags
}

resource "azurerm_nat_gateway" "nat_gw" {
  name                    = "natgw-${var.project_name}-${var.environment}"
  location                = azurerm_resource_group.rg.location
  resource_group_name     = azurerm_resource_group.rg.name
  sku_name                = "Standard"
  idle_timeout_in_minutes = 10
  zones                   = ["1"]
  tags                    = var.tags
}

resource "azurerm_nat_gateway_public_ip_association" "nat_pip_assoc" {
  nat_gateway_id       = azurerm_nat_gateway.nat_gw.id
  public_ip_address_id = azurerm_public_ip.nat_pip.id
}

resource "azurerm_subnet_nat_gateway_association" "web_nat_assoc" {
  subnet_id      = azurerm_subnet.web_tier.id
  nat_gateway_id = azurerm_nat_gateway.nat_gw.id
}
