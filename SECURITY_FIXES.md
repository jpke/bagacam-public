# Security Fixes Branch - bagacam

## Branch Purpose

This branch contains critical security fixes and improvements for the BagaCam application in preparation for making the repository public.

## Context

As part of preparing the portfolio projects for public release, a comprehensive security audit was performed. This audit identified several issues that needed to be addressed before the codebase could be safely made public.

## Changes on This Branch

### 1. Lambda CORS Security Fix (CRITICAL)

**File:** `backend/src/handlers/get_kvs_streaming_session_url/main.py`

**Problem:** The Lambda function was returning `Access-Control-Allow-Origin: *` on all responses, allowing any website to make requests to the API.

**Solution:**
- Added `get_cors_headers(event)` function that validates the request origin against an allowed list
- `ALLOWED_ORIGINS` environment variable (comma-separated) controls which origins are permitted
- Only returns `Access-Control-Allow-Origin` header if the origin is in the allowed list
- Logs warnings for unauthorized origin attempts
- Removed detailed error messages from responses (information disclosure fix)

### 2. Lambda Environment Variable Configuration

**File:** `infrastructure/environments/dev/lambda/lambda_get_kvs_url/terragrunt.hcl`

**Change:** Added `ALLOWED_ORIGINS` environment variable that reads the domain from encrypted secrets.

### 3. CI/CD Pipeline Improvements

**File:** `.github/workflows/ci.yml`

**Changes:**
- Added `security-audit` job (npm audit)
- Added `typecheck` job (TypeScript compiler check)
- Now matches the more comprehensive pipeline in chroma_cal

### 4. Rsync Script Updates

**File:** `scripts/sync-to-public.sh`

**Changes:** Added missing exclusions:
- `.mcp.json` and `.mcp.json.example`
- `.env.production` and `.env.preview`
- `.githooks/`
- `deployment.md`

### 5. Documentation Updates

**Files:** `README.md`, `ARCHITECTURE.md`

**Changes:**
- Added Mermaid diagrams for system architecture, user flow, and data flow
- Improved README with comprehensive quick start guide
- Added license reference

### 6. License

**File:** `LICENSE`

**Change:** Added MIT License

## Testing Required

### CORS Fix Testing

1. **Deploy the Lambda changes:**
   ```bash
   cd infrastructure/environments/dev/lambda/lambda_get_kvs_url
   terragrunt apply
   ```

2. **Test from valid origin:**
   - Access the app from the production domain (configured in secrets)
   - Open browser DevTools > Network tab
   - Verify video streaming requests succeed
   - Verify response includes `Access-Control-Allow-Origin: https://your-domain.com`

3. **Test from invalid origin:**
   - Run the app locally (`npm run dev`)
   - Try to access the production API
   - Should see CORS error in console
   - Response should NOT include `Access-Control-Allow-Origin` header

4. **Test with no ALLOWED_ORIGINS configured:**
   - Temporarily remove the env var from Lambda
   - Should see warning in CloudWatch logs: "ALLOWED_ORIGINS not configured"
   - Falls back to `*` for backwards compatibility (not recommended for production)

### CI/CD Testing

1. **Create a PR to trigger the workflow**
2. **Verify all jobs pass:**
   - Secrets scan (gitleaks)
   - Security audit (npm audit)
   - Type check (tsc --noEmit)
   - Build (vite build)

## Rollback Plan

If issues are discovered:

1. **CORS causing access issues:**
   - Add additional origins to `ALLOWED_ORIGINS` (comma-separated)
   - Or temporarily set to empty string to fall back to `*`

2. **Lambda deployment issues:**
   ```bash
   cd infrastructure/environments/dev/lambda/lambda_get_kvs_url
   terragrunt plan  # Review changes
   terragrunt apply
   ```

## Next Steps After Testing

1. Merge this branch to main
2. Run rsync to public repo: `./scripts/sync-to-public.sh`
3. Clean up public repo (remove any leaked files)
4. Reset git history in public repo if needed
5. Final manual review before making public
