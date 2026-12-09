resource "azurerm_linux_virtual_machine_scale_set" "web_vmss" {
  name                = "vmss-${var.project_name}-${var.environment}"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  sku                 = "Standard_B1s"
  instances           = 2
  zones               = ["1", "2"]
  admin_username      = "azureuser"

  # Sécurité : Authentification par clé SSH uniquement
  disable_password_authentication = true

  admin_ssh_key {
    username   = "azureuser"
    public_key = tls_private_key.linux_ssh.public_key_openssh
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  os_disk {
    storage_account_type = "StandardSSD_LRS"
    caching              = "ReadWrite"
  }

  # Injection du script cloud-init encodé en Base64 avec l'adresse privée PostgreSQL
  custom_data = base64encode(templatefile("${path.module}/cloud-init.yaml", {
    db_host = azurerm_postgresql_flexible_server.pg_server.fqdn
  }))

  network_interface {
    name    = "nic-vmss-${var.project_name}"
    primary = true

    ip_configuration {
      name                                   = "internal"
      primary                                = true
      subnet_id                              = azurerm_subnet.web_tier.id
      load_balancer_backend_address_pool_ids = [azurerm_lb_backend_address_pool.web_bepool.id]
    }
  }

  upgrade_mode = "Automatic"
  tags         = var.tags

  depends_on = [azurerm_nat_gateway_public_ip_association.nat_pip_assoc]
}
