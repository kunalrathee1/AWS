# AWS Architecture Design: VetCare Animal Healthcare Cloud
## Architect: AWS Solutions Architect

This document details the foundational cloud infrastructure for the VetCare platform, designed to align with essential cloud computing best practices and specific B.Tech CSE deployment requirements.

---

### 1. AWS Architecture Diagram Description
The architecture is deployed within a single AWS Region using fundamental core services to demonstrate solid cloud concepts.

*   **Networking Layer:** A secure Virtual Private Cloud (VPC).
    *   **Public Subnets:** Contains the Application Server accessible via the internet.
    *   **Private Subnets:** Contains the backend Database, securely isolated from direct internet access.
*   **Compute Layer:** An Amazon EC2 instance running Linux, hosting the containerized web services (Nginx and Docker).
*   **Database Layer:** An Amazon RDS MySQL instance for reliable, automated operational records management.
*   **Storage Layer:** Amazon S3 bucket used for scalable object storage, such as medical records and backups.
*   **Monitoring Layer:** Amazon CloudWatch metrics tracking CPU, memory, and application logs.
*   **Security Layer:** IAM Users and Roles defining access privileges across all services.

---

### 2. Draw.io Architecture Layout (XML)
*Save the following block as a `.drawio` file or copy-paste it into [app.diagrams.net](https://app.diagrams.net).*

```xml
<mxfile host="app.diagrams.net" modified="2024-01-01T00:00:00.000Z" agent="Antigravity" version="21.0.0" type="device">
  <diagram id="VetCareArchBase" name="VetCare AWS Foundation">
    <mxGraphModel dx="1000" dy="800" grid="1" gridSize="10" guides="1" tooltips="1" connect="1" arrows="1" fold="1" page="1" pageScale="1" pageWidth="850" pageHeight="1100" math="0" shadow="0">
      <root>
        <mxCell id="0" />
        <mxCell id="1" parent="0" />
        <mxCell id="VPC" value="Amazon VPC (10.0.0.0/16)" style="swimlane;whiteSpace=wrap;html=1;dashed=1;dashPattern=8 8;strokeColor=#232F3E;fillColor=none;" vertex="1" parent="1">
          <mxGeometry x="120" y="80" width="600" height="480" as="geometry" />
        </mxCell>
        <mxCell id="PublicSubnet" value="Public Subnet (10.0.1.0/24)" style="swimlane;whiteSpace=wrap;html=1;strokeColor=#232F3E;fillColor=#E8F5E9;" vertex="1" parent="VPC">
          <mxGeometry x="40" y="60" width="240" height="360" as="geometry" />
        </mxCell>
        <mxCell id="EC2" value="EC2 Instance&#10;(Nginx + Docker App)" style="outlineConnect=0;fontColor=#232F3E;gradientColor=none;fillColor=#FF9900;strokeColor=none;dashed=0;verticalLabelPosition=bottom;verticalAlign=top;align=center;html=1;fontSize=12;fontStyle=0;aspect=fixed;shape=mxgraph.aws4.ec2;" vertex="1" parent="PublicSubnet">
          <mxGeometry x="80" y="140" width="80" height="80" as="geometry" />
        </mxCell>
        <mxCell id="PrivateSubnet" value="Private Subnet (10.0.2.0/24)" style="swimlane;whiteSpace=wrap;html=1;strokeColor=#232F3E;fillColor=#FFEBEE;" vertex="1" parent="VPC">
          <mxGeometry x="320" y="60" width="240" height="360" as="geometry" />
        </mxCell>
        <mxCell id="RDS" value="RDS MySQL Database" style="outlineConnect=0;fontColor=#232F3E;gradientColor=none;fillColor=#3333FF;strokeColor=none;dashed=0;verticalLabelPosition=bottom;verticalAlign=top;align=center;html=1;fontSize=12;fontStyle=0;aspect=fixed;shape=mxgraph.aws4.rds;" vertex="1" parent="PrivateSubnet">
          <mxGeometry x="80" y="140" width="80" height="80" as="geometry" />
        </mxCell>
        <mxCell id="S3" value="Amazon S3&#10;(Backups &amp; Media)" style="outlineConnect=0;fontColor=#232F3E;gradientColor=none;fillColor=#3F8624;strokeColor=none;dashed=0;verticalLabelPosition=bottom;verticalAlign=top;align=center;html=1;fontSize=12;fontStyle=0;aspect=fixed;shape=mxgraph.aws4.s3;" vertex="1" parent="1">
          <mxGeometry x="380" y="620" width="80" height="80" as="geometry" />
        </mxCell>
        <mxCell id="CloudWatch" value="Amazon CloudWatch" style="outlineConnect=0;fontColor=#232F3E;gradientColor=none;fillColor=#E7157B;strokeColor=none;dashed=0;verticalLabelPosition=bottom;verticalAlign=top;align=center;html=1;fontSize=12;fontStyle=0;aspect=fixed;shape=mxgraph.aws4.cloudwatch;" vertex="1" parent="1">
          <mxGeometry x="760" y="280" width="80" height="80" as="geometry" />
        </mxCell>
        <mxCell id="edge1" style="edgeStyle=orthogonalEdgeStyle;rounded=0;orthogonalLoop=1;jettySize=auto;html=1;exitX=1;exitY=0.5;exitDx=0;exitDy=0;entryX=0;entryY=0.5;entryDx=0;entryDy=0;" edge="1" parent="1" source="EC2" target="RDS">
          <mxGeometry relative="1" as="geometry" />
        </mxCell>
      </root>
    </mxGraphModel>
  </diagram>
</mxfile>
```

---

### 3. AWS Service Justification
| Service | Rubric Requirement | Rationale |
| :--- | :--- | :--- |
| **Amazon VPC** | Networking | Provides isolated cloud networking. Includes 1 Public Subnet for web access and 1 Private Subnet for data security. |
| **Amazon EC2** | Compute / Linux Admin | Hosts the containerized VetCare platform. Configured with shell scripts for user management, permissions, and cron jobs. |
| **Amazon RDS (MySQL)** | Database | Manages operational records with automated backups. Preferred over local DB for cloud demonstration purposes. |
| **Amazon S3** | Storage | Provides scalable object storage for application assets and backup destination. |
| **Security Groups** | Security / Networking | Implements firewall rules: EC2 allows HTTP/HTTPS (Port 80/443), RDS only allows traffic from EC2 (Port 3306). |
| **Amazon CloudWatch** | Monitoring | Tracks EC2 CPU/Memory metrics and application logs to ensure system reliability. |
| **IAM Users & Roles** | Security | Enforces least privilege. EC2 uses an IAM Role to securely write backups to S3 without hardcoded credentials. |

---

### 4. Data Flow Architecture
1.  **Request Initiation:** User accesses the platform via the EC2 instance's Public IP / DNS.
2.  **Traffic Control:** The Security Group accepts HTTP (Port 80) traffic.
3.  **Application Processing:** Nginx acts as a reverse proxy on the EC2 instance, routing traffic to the internal Docker container (`vetcare-app`).
4.  **Data Persistence:** The application securely reads/writes to the **RDS MySQL** instance located in the private subnet.
5.  **Monitoring:** EC2 pushes metrics and logs to **CloudWatch**.
6.  **Backups:** A Cron job on the EC2 instance periodically writes database dumps and application states to the **S3 Bucket**.

---

### 5. Security Posture
*   **Network Security:** Database is not internet-facing. Only the web server can communicate with the database via Security Group rules.
*   **Identity & Access:** 
    *   No long-term AWS access keys stored on the server; AWS IAM Roles are attached directly to EC2.
    *   Specific IAM Users created for administrators with MFA enforced.
*   **Linux Administration:** 
    *   SSH access secured with key pairs (no password login).
    *   Enterprise groups (`vet_devops`) and scoped permissions (`775` on `/var/www/vetcare`).

---
