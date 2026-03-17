# jakarta-ec2

Terraform project to provision a free tier Ubuntu 24.04 LTS EC2 instance on AWS with Node.js and agentic AI tools (Claude Code, Gemini CLI) pre-installed via cloud-init.

## What This Creates

| Resource | Details |
|----------|---------|
| EC2 Instance | t3.micro (free tier), Ubuntu 24.04 LTS |
| Region | ap-southeast-3 (Jakarta) — configurable |
| Root Volume | 20 GiB gp3 |
| Security Group | SSH (22) + ICMP (ping) inbound, all outbound |
| Key Pair | Uses `~/.ssh/id_ed25519.pub` |
| Pre-installed | openssh-server, Node.js 22 LTS, claude-code, gemini-cli |

## Prerequisites

- [AWS CLI](https://aws.amazon.com/cli/) configured with profile `affanzbasalamah`
- [Terraform](https://www.terraform.io/downloads) >= 1.0
- SSH key pair at `~/.ssh/id_ed25519`

## Usage

### 1. Initialize Terraform

```bash
terraform init
```

### 2. Preview changes

```bash
terraform plan
```

### 3. Deploy

```bash
terraform apply
```

### 4. SSH into the instance

```bash
# The exact command is shown in the output after apply:
terraform output ssh_command

# Or manually:
ssh -i ~/.ssh/id_ed25519 ubuntu@<PUBLIC_IP>
```

### 5. Verify installed tools (wait ~2 min for cloud-init to finish)

```bash
node --version
claude --version
gemini --version

# Full cloud-init log:
sudo cat /var/log/cloud-init-versions.log
sudo cat /var/log/cloud-init-output.log
```

### 6. Delete the Instance

#### Step 1 — Preview what will be destroyed (dry run)

Always run this first to see exactly which resources Terraform will delete before committing:

```bash
terraform plan -destroy
```

#### Step 2 — Destroy all resources

```bash
terraform destroy
```

Terraform will print a destruction plan and prompt you to confirm:

```
Do you really want to destroy all resources?
  Terraform will destroy all your managed infrastructure, as shown above.
  There is no undo. Only 'yes' will be accepted to confirm.

  Enter a value: yes
```

Type `yes` and press Enter. Terraform deletes resources in the correct dependency order (instance → security group → key pair).

#### Destroy without confirmation prompt (scripting / CI)

```bash
terraform destroy -auto-approve
```

#### Destroy only the EC2 instance (keep key pair and security group)

```bash
terraform destroy -target=aws_instance.main
```

You can re-create just the instance later with:

```bash
terraform apply -target=aws_instance.main
```

#### What gets deleted

| Resource | Terraform ID | Notes |
|----------|-------------|-------|
| EC2 Instance | `aws_instance.main` | VM terminated |
| Root EBS Volume | _(attached to instance)_ | Deleted automatically (`delete_on_termination = true`) |
| Security Group | `aws_security_group.main` | SSH + ICMP rules removed |
| Key Pair | `aws_key_pair.main` | Removed from AWS; your local `~/.ssh/id_ed25519` is **not** deleted |

#### Step 3 — Verify deletion

```bash
# Terraform state should be empty
terraform state list

# Confirm no managed resources remain
terraform show

# Cross-check with AWS CLI
aws ec2 describe-instances \
  --filters "Name=tag:Name,Values=affanz-jakarta-ec2" \
  --query "Reservations[].Instances[].{ID:InstanceId,State:State.Name}" \
  --region ap-southeast-3 \
  --profile affanzbasalamah
```

## Switching Regions

**Option A — Edit `variables.tf`** (permanent):
```hcl
variable "aws_region" {
  default = "ap-southeast-1"  # Singapore
}
```

**Option B — CLI flag** (one-off):
```bash
terraform apply -var="aws_region=ap-southeast-1"
```

**Option C — Environment variable**:
```bash
export TF_VAR_aws_region=us-east-1
terraform apply
```

### Common Region Codes

| Region | Code |
|--------|------|
| Jakarta | `ap-southeast-3` |
| Singapore | `ap-southeast-1` |
| Sydney | `ap-southeast-2` |
| Tokyo | `ap-northeast-1` |
| US East | `us-east-1` |

## Pre-installed AI Tools

| Tool | Purpose | Docs |
|------|---------|------|
| `claude` | Claude Code CLI (Anthropic) | Requires `ANTHROPIC_API_KEY` env var |
| `gemini` | Gemini CLI (Google) | Requires `GEMINI_API_KEY` env var |

Set your API keys after SSH in:
```bash
export ANTHROPIC_API_KEY=sk-ant-...
export GEMINI_API_KEY=AI...
```
