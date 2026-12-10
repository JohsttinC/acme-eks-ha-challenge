variable "aws_region" {
  description = "Región de AWS donde se desplegará la infraestructura"
  type        = string
  default     = "us-east-2"
}

variable "cluster_name" {
  description = "Nombre del clúster Amazon EKS"
  type        = string
  default     = "acme-eks-cluster"
}

variable "vpc_cidr" {
  description = "Bloque CIDR principal para la VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "node_instance_types" {
  description = "Tipos de instancia EC2 para el Managed Node Group de EKS"
  type        = list(string)
  default     = ["t3.small"]
}

variable "node_min_size" {
  description = "Número mínimo de nodos worker"
  type        = number
  default     = 2
}

variable "node_desired_size" {
  description = "Número deseado de nodos worker"
  type        = number
  default     = 2
}

variable "node_max_size" {
  description = "Número máximo de nodos worker"
  type        = number
  default     = 3
}
