# RutabagaCam Deployment Tasks

## Execution Waves

### Wave 1: Git & Config Setup (Sequential)
| Task | Description | Dependencies | Files |
|------|-------------|--------------|-------|
| 1.1 | Update git remote to jpke/bagacam | None | git commands |
| 1.2 | Update app_config.yaml to use "baga" app name | None | `infrastructure/config/app_config.yaml` |

### Wave 2: Infrastructure Migration (Sequential)
| Task | Description | Dependencies | Files |
|------|-------------|--------------|-------|
| 2.1 | Copy environments/dev from common_baseline_baga | 1.2 | `infrastructure/environments/dev/*` |
| 2.2 | Update SOPS secrets with new GitHub repo | 2.1 | `infrastructure/environments/dev/secrets.auto.tfvars.sops.yaml` |
| 2.3 | Remove unnecessary infrastructure modules | 2.1 | Delete unused terragrunt.hcl files |

### Wave 3: Terragrunt Apply (Sequential)
| Task | Description | Dependencies | Files |
|------|-------------|--------------|-------|
| 3.1 | Run terragrunt plan on frontend-hosting | 2.2, 2.3 | Shell commands |
| 3.2 | Run terragrunt apply on frontend-hosting | 3.1 | Shell commands |

### Wave 4: Push & Deploy (Sequential)
| Task | Description | Dependencies | Files |
|------|-------------|--------------|-------|
| 4.1 | Commit all changes | 3.2 | git commands |
| 4.2 | Push to new GitHub repo | 4.1 | git commands |
| 4.3 | Monitor CodePipeline deployment | 4.2 | AWS Console / CLI |

### Wave 5: Validation (Sequential)
| Task | Description | Dependencies | Files |
|------|-------------|--------------|-------|
| 5.1 | Test production site access | 4.3 | Browser |
| 5.2 | Test Google OAuth login | 5.1 | Browser |
| 5.3 | Test video player | 5.2 | Browser |

---

## Detailed Task Specifications

### Task 1.1: Update Git Remote
**Goal**: Point git remote to the new jpke/bagacam repository

**Context**:
- Current remote: `git@github.com-v2v:vibe2viable/bagacam.git`
- New remote: `git@github.com:jpke/bagacam.git`

**Commands**:
```bash
git remote set-url origin git@github.com:jpke/bagacam.git
git remote -v  # Verify
```

---

### Task 1.2: Update app_config.yaml
**Goal**: Change app name from "rutabagacam" to "baga" to reuse existing infrastructure

**File**: `infrastructure/config/app_config.yaml`

**Changes**:
- `app.name`: "rutabagacam" -> "baga"
- `cognito.user_pool_name`: "rutabagacam-users" -> "baga-users"
- etc.

**Why**: The Terraform remote state is keyed by app name. Using "baga" lets us connect to the existing deployed resources.

---

### Task 2.1: Copy Environments Directory
**Goal**: Copy the complete Terragrunt environment configuration

**Source**: `/Users/joshuaearnest/Workspace/ai/common_baseline_baga/infrastructure/environments/dev/`
**Dest**: `/Users/joshuaearnest/Workspace/app_portfolio/bagacam/infrastructure/environments/dev/`

**Files to copy**:
- `env.hcl`
- `secrets.auto.tfvars.sops.yaml`
- `acm/terragrunt.hcl`
- `cognito/terragrunt.hcl`
- `kms/terragrunt.hcl`
- `ssm/terragrunt.hcl`
- `frontend-hosting/terragrunt.hcl`
- `lambda/lambda_get_kvs_url/terragrunt.hcl`

**Do NOT copy**:
- `.terragrunt-cache/` directories
- DynamoDB modules
- API Gateway modules
- Other lambda modules

---

### Task 2.2: Update SOPS Secrets
**Goal**: Update encrypted secrets file with new GitHub repository

**File**: `infrastructure/environments/dev/secrets.auto.tfvars.sops.yaml`

**Change**:
- `github_repository`: old value -> `jpke/bagacam`

**Command** (after copying):
```bash
cd infrastructure/environments/dev
sops secrets.auto.tfvars.sops.yaml
# Edit github_repository field
# Save and exit
```

---

### Task 2.3: Remove Unnecessary Infrastructure
**Goal**: Remove Terragrunt configs for resources we don't need

**Delete these directories if copied**:
- `infrastructure/environments/dev/data_stores/` (DynamoDB tables)
- `infrastructure/environments/dev/api_gw/` (API Gateway)
- `infrastructure/environments/dev/lambda/lambda_health/`
- `infrastructure/environments/dev/lambda/lambda_get_profile/`
- `infrastructure/environments/dev/lambda/lambda_update_profile/`
- `infrastructure/environments/dev/lambda/lambda_social_auth_whitelist_check/`
- etc.

**Keep**:
- `acm/`
- `cognito/`
- `kms/`
- `ssm/`
- `frontend-hosting/`
- `lambda/lambda_get_kvs_url/`

---

### Task 3.1: Run Terragrunt Plan
**Goal**: Preview infrastructure changes

**Context**:
- Most resources already exist in AWS
- Only frontend-hosting should show changes (GitHub repo update)

**Commands**:
```bash
cd infrastructure/environments/dev/frontend-hosting
terragrunt plan
```

**Expected output**:
- CodePipeline source will update (GitHub repo change)
- Other resources should show no changes

---

### Task 3.2: Run Terragrunt Apply
**Goal**: Apply the infrastructure changes

**Command**:
```bash
cd infrastructure/environments/dev/frontend-hosting
terragrunt apply
```

**Note**: May need to run apply on other modules first if they're not yet in state for this repo:
```bash
cd infrastructure/environments/dev/acm && terragrunt apply
cd infrastructure/environments/dev/kms && terragrunt apply
cd infrastructure/environments/dev/ssm && terragrunt apply
cd infrastructure/environments/dev/cognito && terragrunt apply
cd infrastructure/environments/dev/frontend-hosting && terragrunt apply
```

---

### Task 4.1: Commit Changes
**Goal**: Commit all infrastructure and config changes

**Commands**:
```bash
git add -A
git status  # Review changes
git commit -m "feat: Configure infrastructure for deployment to existing BAGA resources"
```

---

### Task 4.2: Push to GitHub
**Goal**: Push code to trigger CodePipeline

**Commands**:
```bash
git push -u origin main
```

**Note**: This should trigger the CodePipeline if configured correctly.

---

### Task 4.3: Monitor Deployment
**Goal**: Verify CodePipeline runs successfully

**Commands**:
```bash
# Check pipeline status
aws codepipeline get-pipeline-state --name baga-dev-frontend-pipeline

# Or watch in AWS Console
open https://console.aws.amazon.com/codesuite/codepipeline/pipelines
```

---

### Task 5.1: Test Production Site
**Goal**: Verify the site is accessible

**Steps**:
1. Get CloudFront domain from terraform output or AWS Console
2. Navigate to the URL
3. Verify landing page loads

---

### Task 5.2: Test OAuth Login
**Goal**: Verify Google OAuth works in production

**Steps**:
1. Click "Sign in with Google"
2. Complete Google login
3. Verify redirect to dashboard
4. Check header shows user avatar and email

---

### Task 5.3: Test Video Player
**Goal**: Verify KVS video streaming works

**Steps**:
1. Verify video player component loads
2. Check if KVS stream connects
3. Verify video playback (if stream is active)
