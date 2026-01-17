# Netlify Skill for Clawdbot

A comprehensive CLI tool for managing Netlify deployments and DNS records.

## Features

- ✅ **Sites Management** — List, get site details
- 🚀 **Deployments** — Create, list, rollback deployments
- 🌐 **DNS Records** — List, get, create, update, delete DNS records
- 🔧 **Environment Variables** — List, set, delete environment variables
- 📁 **File Management** — List, get, update, delete site files
- 📝 **Forms & Submissions** — List forms and submissions
- 🪝 **Webhooks** — Manage deployment hooks

## Quick Start

1. Generate a Personal Access Token from https://app.netlify.com/user/applications/personal

2. Set the token:
```bash
export NETLIFY_AUTH_TOKEN="nfp_xxx...xxx"
```

3. List your sites:
```bash
netlify site list
```

## Usage Examples

### Deploy a site
```bash
netlify site deploy-create --site <site-id> --dir ./dist
```

### Add a DNS A record
```bash
netlify dns create \
  --site <site-id> \
  --hostname www \
  --type A \
  --value 192.0.2.1
```

### Set environment variable
```bash
netlify env set \
  --site <site-id> \
  --key DATABASE_URL \
  --value postgres://localhost/mydb
```

### List DNS records for a site
```bash
netlify dns list --site <site-id>
```

## Installation

The skill is available on [ClawdHub](https://clawdhub.com) (when published):

```bash
clawdhub install netlify
```

Or install manually by copying to your Clawdbot skills directory.

## Requirements

- `curl` — For API requests
- `jq` — For JSON parsing

## License

MIT © 2025 Joshua Riley
