# federated-infra

用 Terraform build（AWS VPC + EKS + NLB）

## 架构概览

```
       public subnet----> igw
VPC----LB subnet ----NLB---->EIP----->IGW
       private subnet-----> nat gateway

EKS: provision cluster

```

## 资源清单

| 资源 | 说明 |
|------|------|
| `aws_vpc.task1` 创建task1 vpc
| `aws_vpc_ipv4_cidr_block_association` | 第二个 vpc CIDR (10.100.0.0/16) 给 K8s Pod |
| `aws_subnet.public` 
| `aws_subnet.private` 
| `aws_subnet.lb_subnet` 
| `aws_internet_gateway.igw` 
| `aws_nat_gateway.nat` 
| `aws_lb.nlb` 
| `aws_lb_target_group.nlb_tg` 
| `module.eks` 


## 使用方法

```bash
# init
terraform init

# plan
terraform plan

# apply
terraform apply -auto-approve

# destroy
terraform destroy
```


## 输出

| 输出 | 说明 |
|------|------|
| `vpc_id` | VPC ID |
| `eks_cluster_name` | cluster 集群名称 |
| `eks_cluster_endpoint` | EKS API Server endpoint |