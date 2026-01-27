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

@description('The name of the storage account')
param storageAccountName string = 'stkeystone${uniqueString(subscription().subscriptionId)}'

@description('The SKU name for the storage account')
@allowed([
  'Standard_LRS'
  'Standard_GRS'
  'Standard_RAGRS'
  'Standard_ZRS'
  'Premium_LRS'
  'Premium_ZRS'
])
param storageAccountSku string = 'Standard_LRS'

@description('The name of the AI Search service')
param searchServiceName string = 'srch-keystone-${uniqueString(subscription().subscriptionId)}'

@description('The SKU name for the AI Search service')
@allowed([
  'free'
  'basic'
  'standard'
  'standard2'
  'standard3'
  'storage_optimized_l1'
  'storage_optimized_l2'
])
param searchServiceSku string = 'basic'

resource resourceGroup 'Microsoft.Resources/resourceGroups@2021-04-01' = {
  name: resourceGroupName
  location: location
  tags: tags
}

module storageAccount 'br/public:avm/res/storage/storage-account:0.9.0' = {
  scope: resourceGroup
  name: 'storageAccountDeployment'
  params: {
    name: storageAccountName
    location: location
    skuName: storageAccountSku
    tags: tags
    kind: 'StorageV2'
    allowBlobPublicAccess: false
    minimumTlsVersion: 'TLS1_2'
    supportsHttpsTrafficOnly: true
  }
}

module searchService 'br/public:avm/res/search/search-service:0.6.0' = {
  scope: resourceGroup
  name: 'searchServiceDeployment'
  params: {
    name: searchServiceName
    location: location
    sku: searchServiceSku
    tags: tags
    replicaCount: 1
    partitionCount: 1
    publicNetworkAccess: 'Enabled'
    disableLocalAuth: false
  }
}

output searchServiceName string = searchService.outputs.name
output searchServiceId string = searchService.outputs.resourceId
output searchServiceEndpoint string = 'https://${searchServiceName}.search.windows.net'

output resourceGroupName string = resourceGroup.name
output resourceGroupId string = resourceGroup.id
output storageAccountName string = storageAccount.outputs.name
output storageAccountId string = storageAccount.outputs.resourceId
