---
name: netlify
description: "Deploy to Netlify and manage DNS records. Supports site deployments, DNS management, and environment variables."
emoji: "🌊"
metadata:
  clawdhub:
    requires:
      bins: ["curl", "jq"]
    env: ["NETLIFY_AUTH_TOKEN"]
---

# Netlify Skill

Deploy to Netlify and manage DNS records using the Netlify REST API.

## Prerequisites

1. **Netlify account** and site(s)
2. **Personal Access Token** — Generate from https://app.netlify.com/user/applications/personal

## Configuration

Set the `NETLIFY_AUTH_TOKEN` environment variable:

```bash
export NETLIFY_AUTH_TOKEN="your-personal-access-token"
```

Or use the config command:
```bash
netlify-config set --token "your-token"
```

## Sites & Deployments

### List all sites
```bash
netlify site list
```

### Get site details
```bash
netlify site get <site-id>
```

### Deploy a site
```bash
netlify deploy create --dir <path> --site <site-id>
```

### List deployments
```bash
netlify deploy list --site <site-id>
```

### Rollback deployment
```bash
netlify deploy rollback --site <site-id> --deployment <id>
```

## DNS Records Management

### List DNS records for a site
```bash
netlify dns list --site <site-id>
```

### Get a DNS record
```bash
netlify dns get --site <site-id> --record <record-id>
```

### Add a DNS record
```bash
netlify dns create \
  --site <site-id> \
  --hostname <subdomain> \
  --type A \
  --value <ip-address>
```

**Supported DNS record types:** `A`, `AAAA`, `CNAME`, `MX`, `TXT`, `NS`, `SRV`

### Update a DNS record
```bash
netlify dns update \
  --site <site-id> \
  --record <record-id> \
  --value <new-value>
```

### Delete a DNS record
```bash
netlify dns delete --site <site-id> --record <record-id>
```

## Environment Variables

### List environment variables for a site
```bash
netlify env list --site <site-id>
```

### Set environment variable
```bash
netlify env set \
  --site <site-id> \
  --key <name> \
  --value <value> \
  [--scope builds|runtime|functions|post-processing]
```

### Delete environment variable
```bash
netlify env delete --site <site-id> --key <name>
```

**Scopes:**
- `builds` — Available at build time
- `runtime` — Available at function runtime
- `functions` — Available for post-processing
- `post-processing` — Available for post-processing events

## Configuration Files

### List files
```bash
netlify file list --site <site-id>
```

### Get file content
```bash
netlify file get --site <site-id> --path <file-path>
```

### Update file
```bash
netlify file update \
  --site <site-id> \
  --path <file-path> \
  --content <content>
```

### Delete file
```bash
netlify file delete --site <site-id> --path <file-path>
```

## Forms & Submissions

### List forms
```bash
netlify form list --site <site-id>
```

### List form submissions
```bash
netlify form submissions --site <site-id> --form <form-id>
```

## Hooks

### List webhooks for a site
```bash
netlify hook list --site <site-id>
```

### Create a webhook
```bash
netlify hook create \
  --site <site-id> \
  --type deploy_success \
  --url https://your-webhook-url.com
```

**Event types:** `deploy_created`, `deploy_failed`, `deploy_unlocked`, `split_test_failed`, `site_changed`, `ssl_updated`

### Delete a webhook
```bash
netlify hook delete --site <site-id> --hook <hook-id>
```

## Utility Commands

### Check API connection
```bash
netlify status
```

### View current config
```bash
netlify config show
```

### Get account information
```bash
netlify account
```

## API Reference

Base URL: `https://api.netlify.com/api/v1`

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/sites` | GET | List all sites |
| `/sites/{site_id}` | GET | Get site details |
| `/sites/{site_id}/deploys` | GET | List deployments |
| `/sites/{site_id}/deploys/{deploy_id}` | GET | Get deployment |
| `/sites/{site_id}/deploys` | POST | Create deployment |
| `/sites/{site_id}/deploys/{deploy_id}/rollback` | POST | Rollback deployment |
| `/sites/{site_id}/dns` | GET | List DNS records |
| `/sites/{site_id}/dns/{dns_zone_id}` | GET/PUT/DELETE | Manage DNS record |
| `/sites/{site_id}/env` | GET/POST/DELETE | Manage env vars |
| `/sites/{site_id}/files` | GET | List files |
| `/sites/{site_id}/files/{file_path}` | GET/PUT/DELETE | Manage files |
| `/sites/{site_id}/forms` | GET | List forms |
| `/sites/{site_id}/forms/{form_id}/submissions` | GET | List submissions |
| `/sites/{site_id}/hooks` | GET/POST | Manage webhooks |

## Notes

- All API requests require the `Authorization: Bearer <token>` header
- Sites are identified by their `site_id` (not domain name)
- DNS records are managed at the site level, not globally
- Use `jq` for JSON parsing in scripts
