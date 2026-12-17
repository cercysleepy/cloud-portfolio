# Cloud Engineer Portfolio — Cercy

Hands-on labs and production-style infrastructure projects built on **Ubuntu (WSL2)** and **AWS (`ap-southeast-2`)**, validated with **GitHub Actions CI** and **Trivy**.

## Skills Demonstrated
- **OS & Automation:** Linux (WSL2), Bash scripting, exit codes, SSH (`Ed25519`), Git & GitHub
- **Networking:** Private/Public VPC subnets, CIDR, Internet Gateways, Route Tables, DNS, HTTP/S, Security Groups
- **AWS Cloud:** IAM (Least Privilege & Roles), S3 (Static Hosting & Remote State), EC2 (User Data, IMDSv2, KMS-encrypted EBS), ALB (Multi-AZ), Lambda (Function URL), RDS (Private PostgreSQL), CloudWatch
- **Containers & IaC:** Docker, Docker Compose (service DNS + Redis), Terraform (data sources, remote state locking/versioning), Kubernetes (`kind`, Deployments, Services, rolling updates)
- **CI/CD & Security:** GitHub Actions (`terraform fmt`, `validate`, Docker build), Trivy (IaC, image, and secret scanning)

## Projects
| Lab | Focus | Key Files |
| :--- | :--- | :--- |
| **Linux & Healthcheck** | Host inspection & HTTP exit-code monitoring | `check.sh`, `healthcheck.sh` |
| **Day 9 — S3** | Private-by-default bucket & static site hosting | `day9-s3/` |
| **Day 16 — Docker** | Custom lightweight `nginx:alpine` image | `day16-docker/` |
| **Day 17–18 — Terraform** | S3 & IMDSv2-hardened EC2 web stack | `day17-terraform/`, `day18-terraform-ec2/` |
| **Day 19 — CI/CD** | Automated Terraform & Docker validation pipeline | `.github/workflows/ci.yml` |
| **Day 21 — Kubernetes** | Declarative Deployment/Service & rolling update | `day21-k8s/app.yaml` |
| **Day 23 — FinOps/Audit** | Automated AWS resource audit script | `day23-observability/aws-audit.sh` |
| **Day 24 — Capstone** | Encrypted, IMDSv2-enforced Docker app on AWS via Terraform | `day24-capstone/` |
| **Day 25 — Remote State** | Versioned, encrypted S3 Terraform backend with locking | `day25-remote-state/` |
| **Day 26 — Private RDS** | Multi-AZ subnet group & VPC-only PostgreSQL | `day26-rds/` |
| **Day 27 — Compose** | Multi-container Nginx + Redis stack with internal DNS | `day27-compose/` |

## Security & Cost Practices
- No static AWS keys committed (verified with `trivy fs --scanners secret .`).
- Terraform state files and `.terraform/` excluded via `.gitignore`.
- Temporary cloud labs torn down with `terraform destroy` and audited via `aws-audit.sh`.
