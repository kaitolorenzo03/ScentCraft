resource "azurerm_resource_group" "rg" {
  name     = "rg-${var.project_name}-infra"
  location = var.location

  tags = {
    Project     = "ScentCraft"
    Environment = "Development"
    ManagedBy   = "Terraform"
  }
}

resource "azurerm_virtual_network" "vnet" {
  name                = "vnet-${var.project_name}"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
}

resource "azurerm_subnet" "subnet" {
  name                 = "snet-${var.project_name}-backend"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.1.0/24"]
}

resource "azurerm_public_ip" "pip" {
  name                = "pip-${var.project_name}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_network_security_group" "nsg" {
  name                = "nsg-${var.project_name}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  security_rule {
    name                       = "AllowSSH"
    priority                   = 1001
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "AllowScentCraftAPI"
    priority                   = 1002
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "8000-8002"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

resource "azurerm_network_interface" "nic" {
  name                = "nic-${var.project_name}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.pip.id
  }
}

resource "azurerm_network_interface_security_group_association" "nsg_assoc" {
  network_interface_id      = azurerm_network_interface.nic.id
  network_security_group_id = azurerm_network_security_group.nsg.id
}

resource "azurerm_linux_virtual_machine" "vm" {
  name                = "vm-${var.project_name}-api"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  size                = var.vm_size
  admin_username      = var.admin_username
  custom_data         = filebase64("${path.module}/cloud-init.yaml")

  lifecycle {
    ignore_changes = [custom_data]
  }
  network_interface_ids = [
    azurerm_network_interface.nic.id,
  ]

  admin_ssh_key {
    username   = var.admin_username
    public_key = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQCnaWwMcwxJeYmitjBRyJK/j5F1+6OGlmOAlekSpO04sOPllnIXws271xXX8z6q1CGtpIpVsuSimTaxrEqk8gz6J4AAfUNe9qR7f6EEDOlwKAuU7++VTFnbeno0c550b9enhlH7aDeRdJ59br5zHHZEgNMJX6aj6tktjDZG6gR6U9g7ilaeazDRneTlIvUi+hID3NWHk2BZ1H3vq3k3skxd4EgEN+VAFSfOmocWrIN7zkFCxDbgvkRySK35K0GlkjZ2CJ+fdHgA6bXukVhHTI8T77HnhGQXQnbxCXacw5wVEcOLAU0ACWLG7ShxAdFwzCG4Q/7Q10+T1WUsoWaHRYwnXLRECUvVmrie9JI9CC+snbck8MbiKmPX9qnibtBs58FSXDQDzqNiYYzhqN69N2DG17N19RUh5Q4Riu/XzlD2t2cNMLfzSuQEAjeyfMq8bRJ5M+geJlXaGyE/Ieyx2mxssyU2iQCFtSgMT9NBeBvNAi2PpHnk8Jnz4CZR+UK/g7BwozSuc2G1WaGtNU0bwfwW9ESL4NQ2mWPwM1c93TK4JLvU1c1AQI83iRFxhNpIIPsbhtDUp6hazSKpmwNuZH8pq8NE0fL9Gjduo8h8/FXhNUAp65s/QMovAYbgmy9ITS63kEoJv2vezKqgUMxzIK4p3nmK5P7YfbGb7dLMwVsBPQ== kaiti@Kaitichi"
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }
}

