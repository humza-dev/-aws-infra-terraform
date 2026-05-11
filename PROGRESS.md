# DevOps Recovery — Progress Log

Owner: Muhammad Hamza Bashir
Start: 2026-04-21
Repo: `/home/hamza/Downloads/Work/Work/learning/devops_hamza/`

---

## Files in this repo
- `MASTER_PROMPT.md` — paste at start of every new session
- `WEEKLY_PROMPTS.md` — short per-week prompts (token-saver)
- `ROADMAP.md` — full 8-week plan + interview answers + cheat sheet
- `week-XX-*/EXERCISES.md` — exercises per week
- `PROGRESS.md` — this file (update daily)

---

## Week 1 — Bash Fluency
**Status:** Partial (Block A done, started Block B). Switched to Terraform.

- ✅ Variables, quoting, exit codes
- ✅ `set -euo pipefail`, special vars, `${var:-default}`
- ✅ Wrote `hello.sh`
- ⏭️ Returning to bash after Terraform if time permits

---

## Week 2 — Terraform Core + Modules
**Status:** Days 1-6 done. Day 7 in progress.

### Day 1 (2026-04-21) ✅
- Created first .tf project (S3 bucket)
- `terraform init/plan/apply/destroy`
- Migrated state local → S3 backend
- Created DynamoDB lock table (later replaced with `use_lockfile`)
- Cleaned up versioned bucket via CLI

### Day 2 ✅
- Built reusable S3 module
- Called module twice for dev/prod
- Added conditional encryption with `count = bool ? 1 : 0`
- Resource addressing: `module.X.aws_s3_bucket.this`

### Day 3 ✅
- Built VPC module from scratch
- 14 resources: VPC + IGW + 2 public + 2 private + EIP + NAT + 2 RTs + 4 RT assocs
- Used `count.index` + list iteration
- Caught own bug: `{var.env}` missing `$`

### Day 4 ✅
- Built EC2 module
- Module composition (VPC outputs → EC2 inputs)
- Stateful security groups
- Imported SSH key pair via AWS CLI
- Validated bastion → app SSH hop
- Confirmed NAT works (app `curl ifconfig.me` shows NAT EIP)

### Day 5 ✅
- Built RDS module
- DB subnet group + SG-to-SG ingress
- `sensitive = true`, `TF_VAR_db_password`
- Tested MySQL connection from app instance
- Full 3-tier architecture validated

### Day 6 ✅
- Switched state to `use_lockfile = true` (S3 native locking, no DynamoDB)
- Created state bucket `hamza-terraform-state-609425363830`
- Workspaces: default + prod
- `terraform.workspace` + `locals.env` + ternary for env-specific sizing
- Both workspaces deployed and destroyed cleanly

### Day 7 (2026-05-11) ✅
- [x] Topic: for_each refactor + GitHub push
- [x] What I built: Refactored VPC module from count → for_each. Deployed full 3-tier stack (21 resources). Pushed code to public GitHub repo (aws-infra-terraform).
- [x] What I learned: for_each addresses by key ["1a"] not index [0] — removing a subnet only destroys that one. values(map)[0] to get first element of a map. For expressions replace splat for for_each outputs. Root call site must pass map(object({cidr,az})) not lists.
- [x] Homework for tomorrow: Answer cold — "why is for_each safer than count?" (keys stable, no destroy/recreate on removal)

---

## Interview Bullets Earned

1. ✅ "Built modular Terraform 3-tier AWS infra (VPC, EC2, RDS) with SG isolation and bastion-private pattern. Validated end-to-end."
2. ✅ "Implemented multi-environment via Terraform workspaces with env-specific resource sizing."
3. ✅ "Used S3 native state locking (use_lockfile, Provider 5.x) — eliminated DynamoDB dependency."
4. ✅ "Refactored VPC module from count to for_each — stable key-based addressing, no destroy/recreate on subnet removal."
5. ⏭️ Coming: terraform import, drift detection, AWS Organizations, EKS, GitHub Actions OIDC.

---

## Key Lessons (interview gold)

- State bucket must be created BEFORE Terraform manages anything (bootstrap problem)
- Forced bucket destroy needs `force_destroy = true` for versioned buckets
- `count` is dangerous for any resource with identity — use `for_each`
- `data` blocks for AMI lookups (Amazon's AMI ID rotates)
- SG-to-SG ingress > CIDR for service-to-service (autoscaling-safe)
- `terraform.workspace` lets one codebase serve multiple environments
- `sensitive = true` hides logs only — state file still has plaintext
- Never put secrets in tfvars (git history); use `TF_VAR_*` env or Secrets Manager

---

## Costs Burned So Far
- ~30 min NAT Gateway × multiple sessions ≈ <$0.50
- RDS db.t3.micro × ~30 min ≈ <$0.05
- All destroyed cleanly after each session

---

## Daily Template (copy below this line)

### Day X (YYYY-MM-DD)
- [ ] Topic:
- [ ] What I built:
- [ ] What I broke:
- [ ] What I learned:
- [ ] Homework for tomorrow:
