# Terraform AWS Lab 3

## Опис

Проєкт демонструє використання підходу **Infrastructure as Code (IaC)** з Terraform для автоматичного розгортання інфраструктури в AWS (VPC, підмережі, Security Group та EC2 з Apache).

## Передумови (Prerequisites)

* Terraform
* AWS CLI
* Налаштований доступ до AWS (`aws configure`)

## Використання

Ініціалізація проєкту:

```
terraform init
```

Розгортання інфраструктури:

```
terraform apply
```

Видалення інфраструктури:

```
terraform destroy
```
