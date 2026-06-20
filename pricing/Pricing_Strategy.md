# Infrastructure Pricing Strategy: VetCare Animal Healthcare Cloud
## Target: B.Tech CSE Semester IV Case Study (AWS)

This document provides a comprehensive cost estimation and pricing strategy for the VetCare platform across multiple operational tiers and regions.

---

### 1. Compute Infrastructure (Amazon EC2)
Calculated based on standard 24/7 clinical operations.

| Service Tier | Instance Type | vCPU / RAM | Monthly Cost (Per Instance) |
| :--- | :--- | :--- | :--- |
| **Development** | t3.small | 2 / 2GB | ~$15.00 |
| **Production App** | m5.large | 2 / 8GB | ~$70.00 |
| **Database (Aurora)**| db.r5.large | 2 / 16GB | ~$210.00 |

*Estimated monthly compute (3 Nodes + 2 DB): **$575.00***

---

### 2. Storage & Backup (Amazon S3 & EBS)
Accounting for high-resolution medical imagery and disaster recovery.

| Component | Service | Capacity | Monthly Cost |
| :--- | :--- | :--- | :--- |
| **App Storage** | EBS (gp3) | 500 GB | ~$40.00 |
| **Medical Imagery** | S3 (Standard) | 2 TB | ~$46.00 |
| **Backup Vault** | S3 Glacier | 5 TB | ~$20.00 |

*Estimated monthly storage: **$106.00***

---

### 3. Networking & Global Traffic
| Component | Service | Usage Pattern | Monthly Cost |
| :--- | :--- | :--- | :--- |
| **Load Balancing** | ALB | 2 ALB (DR) | ~$45.00 |
| **DNS & Failover** | Route 53 | 10M Queries | ~$10.00 |
| **Data Transfer** | CloudFront | 1 TB Out | ~$85.00 |

*Estimated monthly networking: **$140.00***

---

### 4. Multi-Region Deployment Cost Matrix
Ensuring disaster recovery readiness with a "Pilot Light" secondary region.

| Configuration | Description | Total Monthly Est. |
| :--- | :--- | :--- |
| **Single Region** | Primary Only (us-east-1) | ~$821.00 |
| **Multi-Region (DR)**| Primary + Standby (us-west-2) | ~$1,150.00 |
| **High Global Mode** | 3 Regions (US, EU, APAC) | ~$2,600.00 |

---

### 5. Monitoring & Analytics Costs
| Tier | Service | SLAs | Monthly Cost |
| :--- | :--- | :--- | :--- |
| **Basic** | CloudWatch | 5 min metrics | Included |
| **Platinum** | CloudWatch + X-Ray | 10 sec metrics, 99.99% | ~$150.00 |

---

### 6. Infrastructure Optimization Recommendations
To reduce Total Cost of Ownership (TCO), we recommend:
1.  **Compute Savings Plans:** 1-year commitment can reduce EC2 costs by up to 27%.
2.  **S3 Intelligent-Tiering:** Automatically moves medical images to cold storage when not accessed for 30 days.
3.  **Spot Instances:** Use for non-critical analytics and reporting batches to save up to 90%.
4.  **Graviton Migration:** Move workloads to `t4g` or `m6g` (ARM-based) instances for 20% better price-performance.

---

### 7. RPO/RTO Alignment
*   **RPO (Recovery Point Objective):** 5 minutes. Enabled via Aurora Global Database replication.
*   **RTO (Recovery Time Objective):** 15 minutes. Enabled via Route 53 DNS Failover and Auto-scaling warmup scripts.
Cost of DR readiness: **~$329.00 / month extra.**
