#!/bin/bash
# Netlify CLI - Manage Netlify deployments and DNS

set -e

# Configuration
NETLIFY_API_URL="${NETLIFY_API_URL:-https://api.netlify.com/api/v1}"
NETLIFY_AUTH_TOKEN="${NETLIFY_AUTH_TOKEN:-}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging functions
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1" >&2
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1" >&2
}

# API request helper
api_request() {
    local method="$1"
    local endpoint="$2"
    local data="$3"
    local url="${NETLIFY_API_URL}${endpoint}"

    if [ -z "$NETLIFY_AUTH_TOKEN" ]; then
        log_error "NETLIFY_AUTH_TOKEN not set. Run: export NETLIFY_AUTH_TOKEN='your-token'"
        exit 1
    fi

    if [ -n "$data" ]; then
        curl -s -X "${method}" "${url}" \
            -H "accept: application/json" \
            -H "Authorization: Bearer ${NETLIFY_AUTH_TOKEN}" \
            -H "Content-Type: application/json" \
            -d "${data}"
    else
        curl -s -X "${method}" "${url}" \
            -H "accept: application/json" \
            -H "Authorization: Bearer ${NETLIFY_AUTH_TOKEN}"
    fi
}

# Parse JSON helper (requires jq)
json_get() {
    echo "$1" | jq -r "$2"
}

# Command routing
case "$1" in
    config)
        shift
        bash "${0%/*}/netlify-config.sh" "$@"
        ;;
    site)
        shift
        bash "${0%/*}/netlify-site.sh" "$@"
        ;;
    deploy)
        shift
        bash "${0%/*}/netlify-deploy.sh" "$@"
        ;;
    dns)
        shift
        bash "${0%/*}/netlify-dns.sh" "$@"
        ;;
    env)
        shift
        bash "${0%/*}/netlify-env.sh" "$@"
        ;;
    file)
        shift
        bash "${0%/*}/netlify-file.sh" "$@"
        ;;
    form)
        shift
        bash "${0%/*}/netlify-form.sh" "$@"
        ;;
    hook)
        shift
        bash "${0%/*}/netlify-hook.sh" "$@"
        ;;
    status)
        log_info "Testing API connection..."
        local response=$(api_request "GET" "/user")
        if echo "$response" | jq -e '.id' > /dev/null 2>&1; then
            log_success "Connected to Netlify API as $(echo "$response" | jq -r '.email')"
        else
            log_error "Failed to connect to Netlify API"
            exit 1
        fi
        ;;
    *)
        echo "Netlify CLI - Manage Netlify deployments and DNS"
        echo ""
        echo "Usage: netlify <command> [options]"
        echo ""
        echo "Commands:"
        echo "  status       Check API connection"
        echo "  config       Manage configuration"
        echo "  site         Manage sites"
        echo "  deploy       Manage deployments"
        echo "  dns          Manage DNS records"
        echo "  env          Manage environment variables"
        echo "  file         Manage files"
        echo "  form         Manage forms"
        echo "  hook         Manage webhooks"
        echo ""
        echo "Environment Variables:"
        echo "  NETLIFY_API_URL  Netlify API URL (default: https://api.netlify.com/api/v1)"
        echo "  NETLIFY_AUTH_TOKEN   Personal Access Token"
        echo ""
        echo "Examples:"
        echo "  netlify status"
        echo "  netlify site list"
        echo "  netlify dns list --site <site-id>"
        echo "  netlify deploy create --site <site-id> --dir ./dist"
        ;;
esac
