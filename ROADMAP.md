# DevOps Recovery — 8 Week Roadmap

Owner: Muhammad Hamza Bashir
Target: Mid-to-Senior DevOps Engineer
Budget: 2 hours/day

---

## Rules
- AWS Console is BANNED for create/modify. CLI or Terraform only.
- No day passes without typing code.
- Every project lives in this repo. Push to GitHub.
- Break things on purpose. Fix them.
- Explain WHY not just WHAT.

---

## Week 1 — Bash Fluency
- Variables, quoting, command substitution, exit codes
- Conditionals, test operators (`[ ]` vs `[[ ]]`)
- Loops (`for`, `while read`)
- Functions, error handling, traps
- `awk`, `sed`, `grep`, `cut`, pipes
- `set -euo pipefail` always

**Scripts to write from scratch:**
1. `hello.sh` — arg validation, usage
2. `check-url.sh` — curl + HTTP status
3. `disk-check.sh` — alert if >80%
4. `file-check.sh` — loop over `"$@"`
5. `age-check.sh` — if/elif/else
6. `log-parser.sh` — count 5xx by endpoint with `awk`
7. `container-restart.sh` — `docker ps` check
8. `backup-s3.sh` — `tar` + `aws s3 cp` + date stamp

---

## Week 2 — Terraform Core + Modules

### Day 1 — Setup, state, remote backend
- `providers.tf`, `variables.tf`, `main.tf`, `outputs.tf`
- `terraform init / plan / apply / destroy`
- State file purpose
- S3 backend + native locking (`use_lockfile = true`)

### Day 2 — Modules basics
- `source = "./modules/..."`
- Inputs (`var.x`), outputs (`module.x.y`)
- `count = bool ? 1 : 0` for optional resources
- Build reusable S3 module, call twice for dev/prod

### Day 3 — VPC module
- VPC + IGW + public/private subnets (across 2 AZs)
- NAT Gateway + EIP
- Route tables + associations
- `count.index` + list iteration

### Day 4 — EC2 module + Security Groups
- `data "aws_ami"` for latest AMI
- Stateful security groups (ingress/egress)
- Key pairs
- Bastion + private app pattern
- SSH validation: bastion → app, app → internet via NAT

### Day 5 — RDS module
- DB subnet group (where) vs Security Group (who)
- SG-to-SG ingress rules (not CIDR)
- `sensitive = true` for password
- `TF_VAR_*` env vars for secrets
- End-to-end MySQL connection test

### Day 6 — Workspaces
- `terraform workspace new prod`
- `terraform.workspace` + `locals.env`
- Environment-specific sizing via ternary
- Isolated state per workspace

### Day 7 — `for_each`, dynamic blocks, state surgery
- `count` vs `for_each` (THE interview question)
- Map-based subnet definitions
- `[for s in ... : s.id]` for expressions
- `terraform state mv`, `state rm`, `import`
- Why `for_each` is safer than `count`

---

## Week 3 — Terraform Advanced + AWS Organizations

- Module versioning (Git tags, registry)
- Drift detection, `terraform refresh`
- AWS Organizations + SCPs in Terraform
- Multi-account patterns
- `data` sources deep dive
- `terragrunt` overview (just awareness)

---

## Week 4 — Docker Production

- Images, layers, cache mechanics
- Multi-stage builds → <100MB images
- Dockerfile best practices (10 rules)
- Networking (bridge, host, overlay)
- Volumes, bind mounts
- `docker-compose`
- Non-root user, `.dockerignore`
- Trivy scanning

**Project:** Production Dockerfile for Node.js/Python app, <100MB

---

## Week 5 — Kubernetes Local

- Install `kind` or `minikube`
- Pods, Deployments, Services, ConfigMaps, Secrets
- `kubectl` fluency
- Liveness/readiness probes
- Resource limits/requests
- Break a pod intentionally, debug it

---

## Week 6 — Kubernetes on EKS

- EKS cluster via Terraform
- Deploy real app
- Helm charts
- Ingress controllers
- HPA (Horizontal Pod Autoscaler)
- ConfigMap vs Secret in practice

---

## Week 7 — CI/CD + Networking Deep

- GitHub Actions advanced
- Reusable workflows, matrix builds
- **OIDC to AWS** (no static keys)
- VPC peering, transit gateway, CIDR math
- Stateful (SG) vs stateless (NACL) recap
- Full deploy: GH Actions → Terraform → EKS

---

## Week 8 — Python/boto3 + Mock Interviews

**3 scripts:**
1. Unused EC2 finder (no traffic in 30 days)
2. S3 cost analyzer (size + lifecycle status)
3. CloudWatch log downloader

Then daily mock interviews:
- "Walk me through a CI/CD pipeline you built"
- "Tell me about a deployment that failed"
- Live bash task (random pick from Week 1)

---

## Portfolio Milestones

| Week | Project |
|---|---|
| 2 | 3-tier Terraform (VPC + EC2 + RDS) ✅ |
| 2 | Workspaces (dev/prod) ✅ |
| 3 | Multi-account AWS Org via Terraform |
| 4 | Production Dockerfile <100MB |
| 6 | App on EKS + Helm + HPA |
| 7 | GitHub Actions OIDC → Terraform → AWS |
| 8 | 3 boto3 scripts |

---

## Interview Answers to Memorize

### Self-intro (45 sec)
> "Muhammad Hamza, DevOps Engineer, 3 years, AWS triple-certified. Currently at GSC running CI/CD for 10+ ECS services with Terraform and Grafana, reduced AWS spend 30%. Before that NorthBay MSP — 10+ client AWS accounts, incident response, SLA tickets. Comfortable with Docker, Kubernetes, GitHub Actions, Bash."

### Walk me through a VPC
> "10.0.0.0/16 CIDR, 2 public + 2 private subnets across 2 AZs for HA. Public routes 0.0.0.0/0 to IGW, hosts bastion. Private routes through NAT Gateway in public subnet for outbound. App servers in private — no public exposure. SGs are stateful, SSH only from specific CIDRs. Built as Terraform module with `for_each`, parameterized by env."

### Walk me through a deployment failure
> "ECS pipeline was green but service wasn't updating. Root cause: cached `latest` image tag. Fixed by tagging images with git commit SHA. Added health check validations and structured logging so failures surface immediately."

### State locking (modern)
> "Originally DynamoDB. Since Terraform AWS provider 5.x, S3 supports native locking via conditional writes — `use_lockfile = true` in backend config. No DynamoDB needed."

### count vs for_each
> "`count` indexes by position — removing an item shifts everything, destroys/recreates wrong resources. `for_each` indexes by key — stable across changes. I use `count` only for identical resources where order doesn't matter, `for_each` for anything with identity."

### Golden signals
Latency, Traffic, Errors, Saturation (LTES).

### MSP experience
> "At NorthBay, 10+ client AWS accounts, separate accounts per client with SCPs at Org level. SLA-driven tickets, P1 incidents triaged immediately, root-cause analyzed, documented in incident reports for stakeholders. Used Datadog + CloudWatch + Alert Logic for proactive detection."

---

## Cheat Sheet (Morning of Interview)

### Linux
```bash
top / htop                # CPU
free -h                   # memory
df -h                     # disk
du -sh /* | sort -rh      # find big dirs
ss -tlnp                  # ports
journalctl -fu nginx      # logs
find / -name "*.log" -mtime +7
chmod 600 ~/.ssh/key      # SSH key perms
```

### Bash safety
```bash
#!/usr/bin/env bash
set -euo pipefail
trap 'echo "error line $LINENO"' ERR
"${var:-default}"
"${var:?required}"
echo "err" >&2
```

### Docker
```bash
docker logs -f <id>
docker exec -it <id> sh
docker system prune -a
docker inspect <id>
```

### Terraform
```bash
terraform fmt
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
terraform state list
terraform state mv X Y
terraform state rm X
terraform import aws_s3_bucket.x bucket-name
terraform workspace select prod
```

### AWS CLI
```bash
aws sts get-caller-identity
aws ec2 describe-instances
aws s3 ls
aws logs tail /aws/lambda/x --follow
```

### kubectl
```bash
kubectl get pods -A
kubectl describe pod X
kubectl logs -f X
kubectl exec -it X -- sh
kubectl rollout status deployment/X
```
