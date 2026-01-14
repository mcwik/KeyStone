targetScope = 'subscription'

@description('The name of the resource group')
param resourceGroupName string = 'rg-keystone-dev-001'

@description('The location for the resource group')
param location string = 'westeurope'

@description('Tags to apply to the resource group')
param tags object = {
  Environment: 'Dev'
  Project: 'Keystone'
}

resource resourceGroup 'Microsoft.Resources/resourceGroups@2021-04-01' = {
  name: resourceGroupName
  location: location
  tags: tags
}

output resourceGroupName string = resourceGroup.name
output resourceGroupId string = resourceGroup.id
