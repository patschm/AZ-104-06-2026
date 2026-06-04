param name string = 'cappy'
param envName string = 'aca-env'
param regname string = 'psreg'

resource registry 'Microsoft.ContainerRegistry/registries@2021-09-01' existing = {
  name:   regname
}

resource env 'Microsoft.App/managedEnvironments@2026-01-01' existing = {
  name: envName
}


resource cappy 'Microsoft.App/containerApps@2026-01-01' = {
  name: name
  location: resourceGroup().location
  properties: {
    managedEnvironmentId: env.id
    configuration: {
      ingress: {
        external: true
        targetPort: 8080
      }
      registries: [
        {
          server: registry.properties.loginServer
          username: 'psreg'
          passwordSecretRef: 'psreg-password'
        }
      ]
      secrets: [
        {
          name: 'psreg-password'
          value: registry.listCredentials().passwords[0].value
        }
      ]
    }
    template: {
      containers: [
        {
          name: name
          image: 'psreg.azurecr.io/capp:v1'
          resources: {
            cpu: any('0.5')
            memory: '1Gi'
          }
        }
      ]
    }
  }
}
