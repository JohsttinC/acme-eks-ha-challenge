# ACME Financial Platform — AWS EKS High Availability & Auto-Scaling Challenge

Implementación de una arquitectura cloud-native de **Alta Disponibilidad (Multi-AZ)** y **auto-escalamiento dinámico** sobre **Amazon EKS (Kubernetes 1.31)** provisionada mediante **Terraform (IaC)**.

---

## 1. Arquitectura de la Solución

La infraestructura despliega una red aislada en `us-east-2` (Ohio) distribuida en dos Zonas de Disponibilidad (`us-east-2a` y `us-east-2b`):

* **Capa de Red (VPC `10.0.0.0/16`):**
  * **Subredes Públicas (`10.0.1.0/24`, `10.0.2.0/24`):** Alojan el **AWS Network Load Balancer (NLB)** *internet-facing* y el **NAT Gateway** para salida controlada a Internet.
  * **Subredes Privadas (`10.0.11.0/24`, `10.0.12.0/24`):** Alojan los **Worker Nodes EC2 (`t3.small` con Amazon Linux 2023)** sin direcciones IP públicas asignadas.
* **Orquestación y Cómputo (Amazon EKS v1.31):**
  * Managed Node Group con capacidad de 2 a 3 nodos distribuidos entre `us-east-2a` y `us-east-2b`.
  * Add-ons gestionados: `vpc-cni`, `coredns`, `kube-proxy` y **Kubernetes Metrics Server** (desplegado vía Helm) para telemetría en tiempo real.
* **Carga de Trabajo y Resiliencia (`acme-prod`):**
  * **Deployment (`acme-web`):** Contenedores `nginx:1.27-alpine` con *requests/limits* definidos y sondas de salud (`livenessProbe` y `readinessProbe`).
  * **Service (`acme-web-svc`):** Tipo `LoadBalancer` integrado con AWS NLB para balanceo de carga de capa 4.
  * **Horizontal Pod Autoscaler (`acme-web-hpa`):** Escala automáticamente entre **2 y 6 réplicas** cuando la utilización promedio de CPU supera el **50%**.

```text
                        [ Usuarios / Internet ]
                                   │
                                   ▼ (TCP/80)
              ┌─────────────────────────────────────────┐
              │   AWS Network Load Balancer (NLB)       │
              │       (Subredes Públicas Multi-AZ)      │
              └────────────────────┬────────────────────┘
                                   │
                 ┌─────────────────┴─────────────────┐
                 ▼                                   ▼
   ┌───────────────────────────┐       ┌───────────────────────────┐
   │  Subred Privada AZ-2a     │       │  Subred Privada AZ-2b     │
   │  Worker Node (t3.small)   │       │  Worker Node (t3.small)   │
   │  ┌─────────────────────┐  │       │  ┌─────────────────────┐  │
   │  │ Pod: acme-web (1..N)│  │       │  │ Pod: acme-web (1..N)│  │
   │  └─────────────────────┘  │       │  └─────────────────────┘  │
   └─────────────┬─────────────┘       └─────────────┬─────────────┘
                 │                                   │
                 └─────────────────┬─────────────────┘
                                   ▼
                     [ NAT Gateway -> Internet ]