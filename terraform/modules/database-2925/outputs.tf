output "db_name" {
  value = azurerm_postgresql_flexible_server.db.name
}

output "database_name" {
  value = azurerm_postgresql_flexible_server_database.appdb.name
}

output "db_fqdn" {
  value = azurerm_postgresql_flexible_server.db.fqdn
}
