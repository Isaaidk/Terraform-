# TechUStart: VM de desarrollo en Azure

Configuración Terraform para desplegar una VM Ubuntu en Azure, instalar Apache
al iniciar y permitir únicamente tráfico HTTP entrante en el puerto 80 mediante
un grupo de seguridad de red.

## Requisitos

- Terraform 1.5 o superior.
- Azure CLI autenticada con `az login` y una suscripción seleccionada.
- Una clave pública SSH. Por ejemplo, créala con `ssh-keygen -t ed25519`.

El proveedor `azurerm` está restringido a la serie 4.x. Ejecuta `terraform init`
una vez y guarda el archivo `.terraform.lock.hcl` generado en el repositorio
para conservar la versión exacta del proveedor y sus checksums entre ejecuciones.
`azure_region` controla la ubicación de la VM y la red; `resource_group_region`
controla la del grupo de recursos. Se mantienen separadas para permitir que los
recursos usen una región disponible sin reemplazar el grupo de recursos existente.
La imagen de Ubuntu usa la referencia de Canonical indicada en `main.tf`.

La suscripción Azure for Students usada para validar este proyecto solo permite
ciertas regiones y no habilita `Standard_B1s` en ninguna de ellas. Para esta
suscripción, `southcentralus` y `Standard_B2ps_v2` están permitidos; este tamaño
usa ARM64, por lo que Terraform selecciona la SKU ARM64 de Ubuntu al pasar ese
tamaño. El valor por defecto `Standard_B1s` se conserva para cumplir el
requisito original.

## Despliegue

Desde este directorio:

```sh
export ARM_SUBSCRIPTION_ID="$(az account show --query id -o tsv)"
terraform init
terraform fmt -check
terraform validate
terraform plan -var="azure_region=southcentralus" -var="tamano_vm=Standard_B2ps_v2" -var="ssh_public_key=$(cat ~/.ssh/techustart_dev.pub)"
terraform apply -var="azure_region=southcentralus" -var="tamano_vm=Standard_B2ps_v2" -var="ssh_public_key=$(cat ~/.ssh/techustart_dev.pub)"
```

La IP pública se muestra en el output `public_ip_address`. Al finalizar, abre
`http://<IP_PUBLICA>` para comprobar la página de Apache. No se habilita SSH
entrante en el NSG; para administrar la VM, usa Azure Bastion/Run Command o
agrega explícitamente una regla SSH restringida a tu IP de origen.

## Limpieza

```sh
terraform destroy -var="azure_region=southcentralus" -var="tamano_vm=Standard_B2ps_v2" -var="ssh_public_key=$(cat ~/.ssh/techustart_dev.pub)"
```

Azure puede generar cargos mientras los recursos estén desplegados. Revisa los
costos y la disponibilidad del tamaño elegido antes de aplicar.