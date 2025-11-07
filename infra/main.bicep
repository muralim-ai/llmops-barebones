// Main infrastructure deployment for LLMOps learning project
// This creates ALL Azure resources needed for the RAG chat app

targetScope = 'subscription'

@description('Name of the resource group')
param resourceGroupName string = 'rg-llmops-learn'

@description('Location for all resources')
param location string = 'eastus'

@description('Your unique project name (lowercase, no spaces)')
param projectName string = 'llmops${uniqueString(subscription().subscriptionId)}'

// Create Resource Group
resource rg 'Microsoft.Resources/resourceGroups@2021-04-01' = {
  name: resourceGroupName
  location: location
}

// Deploy all resources into the resource group
module resources 'resources.bicep' = {
  name: 'deployResources'
  scope: rg
  params: {
    location: location
    projectName: projectName
  }
}

// Outputs for use in CI/CD pipeline
output resourceGroupName string = rg.name
output acrLoginServer string = resources.outputs.acrLoginServer
output aksClusterName string = resources.outputs.aksClusterName
output openAiEndpoint string = resources.outputs.openAiEndpoint
