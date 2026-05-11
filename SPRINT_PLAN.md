# 3-Week Sprint Plan (Layoff-Adjusted)

**Today:** 2026-05-11
**Last day at job:** 2026-05-31 (~20 days)
**Runway after:** 3 months savings
**Daily budget:** 5-6 hours

This replaces the original 8-week plan. Compressed and ruthless. Goal: interview-ready by **May 31** with portfolio + applications already in flight.

---

## Week 1 — May 11–17: Finish Terraform + start Docker

| Day | Date | Topic |
|---|---|---|
| 1 | May 11 (Mon) | Day 7 for_each refactor + state surgery |
| 2 | May 12 (Tue) | terraform import, drift, state mv/rm exercises |
| 3 | May 13 (Wed) | AWS Organizations + SCPs (concept + Terraform) |
| 4 | May 14 (Thu) | Multi-account Terraform patterns |
| 5 | May 15 (Fri) | Docker basics: layers, cache, multi-stage |
| 6 | May 16 (Sat) | Docker best practices: <100MB image project |
| 7 | May 17 (Sun) | Docker networking, volumes, docker-compose |

**Friday non-negotiable:**
- [ ] 5 applications sent
- [ ] 1 LinkedIn post about what was built this week
- [ ] Public GitHub repo live with README

---

## Week 2 — May 18–24: Kubernetes Foundations + EKS

| Day | Date | Topic |
|---|---|---|
| 8 | May 18 (Mon) | Install kind. Pods, Deployments, Services, kubectl fluency |
| 9 | May 19 (Tue) | ConfigMaps, Secrets, Ingress, probes, resource limits |
| 10 | May 20 (Wed) | Debug CrashLoopBackOff intentionally. Logs, exec, events |
| 11 | May 21 (Thu) | EKS cluster via Terraform (managed node group) |
| 12 | May 22 (Fri) | Deploy real app to EKS. IRSA (pod IAM roles), ALB ingress controller |
| 13 | May 23 (Sat) | Helm basics — install nginx-ingress + cert-manager via Helm |
| 14 | May 24 (Sun) | HPA, autoscaler basics, secrets via External Secrets Operator |

**Friday non-negotiable:**
- [ ] 5 more applications
- [ ] Update LinkedIn — Week 2 progress post (EKS deployment screenshot)

---

## Week 3 — May 25–31: CI/CD + Python + Mocks

| Day | Date | Topic |
|---|---|---|
| 15 | May 25 (Mon) | GitHub Actions: reusable workflows, matrix builds, secrets |
| 16 | May 26 (Tue) | OIDC GitHub → AWS (no static keys). Deploy Terraform via GH Actions |
| 17 | May 27 (Wed) | Full pipeline: GH Actions → Docker → ECR → EKS deploy |
| 18 | May 28 (Thu) | Python/boto3: unused EC2 finder + S3 cost analyzer |
| 19 | May 29 (Fri) | Mock interview #1 (harsh mode) + bash live drill |
| 20 | May 30 (Sat) | Mock interview #2 + identify weak spots |
| 21 | May 31 (Sun) | Polish GitHub READMEs + architecture diagram + resume update |

**Friday non-negotiable:**
- [ ] 5 more applications
- [ ] LinkedIn final-week post: "Just finished a focused 3-week sprint — here's what I built..."

---

## What we're skipping (be honest)

- Custom Kubernetes operators / CRDs
- Service mesh (Istio/Linkerd)
- Authoring complex Helm charts from scratch (we install pre-built ones)
- ArgoCD/GitOps deep (mention in interviews, don't build)
- Terraform Cloud / Sentinel
- AWS Organizations multi-account Terraform (compressed into Week 1)

**Why:** You can learn these on the job. Right now we optimize for **passing mid-senior DevOps interviews**, not for being a senior platform engineer. Order: get hired → keep learning.

**Post-sprint (June onward, during job hunt):**
- 1 deep topic/week — Istio, ArgoCD, custom operators
- Daily mock interviews
- Apply 10/week

---

## Parallel track — START THIS WEEK (non-negotiable)

### Today (May 11)
- [ ] Update LinkedIn headline: "DevOps Engineer | AWS Certified x3 | Terraform | Open to opportunities"
- [ ] LinkedIn About section: rewrite to mention 3-tier Terraform, modules, AWS Organizations

### This week
- [ ] Push `week-02-terraform` code to **public** GitHub
- [ ] Write README with architecture diagram (use Excalidraw / draw.io)
- [ ] Send 5 applications by Friday

### Every Friday (May 15, 22, 29)
- [ ] 5 applications sent
- [ ] 1 LinkedIn post about that week's work
- [ ] Update resume if a new bullet earned

### After May 31 (with 3 months runway)
- 10 applications/week minimum
- 1 mock interview/day
- Network: 5 cold messages/week to ex-colleagues + recruiters

---

## Interview-readiness checklist (by May 31)

- [ ] Self-intro under 45 seconds, memorized
- [ ] Walk-me-through-a-VPC answer cold
- [ ] Walk-me-through-a-CI/CD-pipeline answer cold
- [ ] Walk-me-through-a-deployment-failure answer cold
- [ ] Live bash task: can write 30-line script without Google
- [ ] count vs for_each — cold, with example
- [ ] State locking modern (use_lockfile) — can explain
- [ ] Docker best practices — can list 10
- [ ] Kubernetes pod debug — can do live (kubectl describe, logs, exec)
- [ ] EKS cluster — can explain creation, node groups, IRSA
- [ ] ALB Ingress Controller — can explain how it provisions ALB from manifests
- [ ] AWS Organizations + SCPs — can explain
- [ ] OIDC GitHub → AWS — can explain why no static keys
- [ ] Public GitHub portfolio with 3-tier Terraform repo + EKS app
- [ ] LinkedIn updated + active (3+ posts this month)
- [ ] 15+ applications sent

---

## Daily session protocol (when working with mentor Claude)

1. Open new chat. Paste contents of `MASTER_PROMPT.md`.
2. Paste this week's prompt from `WEEKLY_PROMPTS.md`.
3. Say: "Day X of sprint. Last entry in PROGRESS.md is Y. Continue."
4. End session: update PROGRESS.md + commit to git.

---

## Today's pick (May 11)

Choose ONE to do now:

**A.** Finish Day 7 (for_each refactor) — 1 hour, closes Week 2 of original plan
**B.** Push existing code to public GitHub with README — 30 min, gets applications moving
**C.** Update LinkedIn + first post — 30 min, starts recruiter funnel

Recommendation: Do **B then A** today. Get the public repo first because that unlocks applications immediately. Then come back to Terraform.

---

## Reminders

- 3 months runway = leverage. Don't panic-apply to anything.
- Track every application in a spreadsheet (company, role, date, status).
- After 10 applications with no callbacks = the problem is resume/LinkedIn, not skills. Iterate.
- Once interviews start, treat the first 3 as throwaway practice. Don't take rejections personally — they're calibration.
