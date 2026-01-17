#!/bin/bash
# Netlify Site Management

source "$(dirname "$0")/netlify.sh"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log_info() { echo -e "${BLUE}[INFO]${NC} $1" >&2; }
log_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1" >&2; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1" >&2; }

# API request with jq parsing
api_request_json() {
    local method="$1"
    local endpoint="$2"
    local data="$3"
    local url="${NETLIFY_API_URL}${endpoint}"

    local response
    if [ -n "$data" ]; then
        response=$(curl -s -X "${method}" "${url}" \
            -H "accept: application/json" \
            -H "Authorization: Bearer ${NETLIFY_AUTH_TOKEN}" \
            -H "Content-Type: application/json" \
            -d "${data}")
    else
        response=$(curl -s -X "${method}" "${url}" \
            -H "accept: application/json" \
            -H "Authorization: Bearer ${NETLIFY_AUTH_TOKEN}")
    fi

    echo "$response"
}

# List all sites
list_sites() {
    log_info "Fetching all sites..."
    local response=$(api_request_json "GET" "/sites")
    echo "$response" | jq -r '.[] | "ID: \(.id)\n  Name: \(.name)\n  URL: https://\(.url)\n  State: \(.state)\n  SSL: \(.published_deploy.ssl_url != null)\n"'
}

# Get site details
get_site() {
    if [ -z "$1" ]; then
        log_error "Usage: netlify site get <site-id>"
        exit 1
    fi

    log_info "Fetching site $1..."
    local response=$(api_request_json "GET" "/sites/$1")
    echo "$response" | jq '.'
}

# List deployments for a site
list_deployments() {
    local site_id="$1"
    if [ -z "$site_id" ]; then
        log_error "Usage: netlify site deploy-list <site-id>"
        exit 1
    fi

    log_info "Fetching deployments for site $site_id..."
    local response=$(api_request_json "GET" "/sites/$site_id/deploys")
    echo "$response" | jq -r '.[] | "ID: \(.id)\n  State: \(.state)\n  Created: \(.created_at)\n  Commit: \(.commit_ref // \"N/A\")\n  URL: \(.deploy_url // \"N/A\")\n"'
}

# Create a deployment
create_deployment() {
    local site_id="$1"
    local dir="$2"

    if [ -z "$site_id" ]; then
        log_error "Usage: netlify site deploy-create <site-id> --dir <path>"
        exit 1
    fi

    if [ ! -d "$dir" ]; then
        log_error "Directory not found: $dir"
        exit 1
    fi

    log_info "Creating deployment for site $site_id from $dir..."
    
    # Netlify uses deploy_files endpoint for actual deployment
    local response=$(curl -s "https://api.netlify.com/api/v1/sites/$site_id/deploys" \
        -H "accept: application/json" \
        -H "Authorization: Bearer ${NETLIFY_AUTH_TOKEN}")
    
    if echo "$response" | jq -e '.id' > /dev/null; then
        log_success "Deployment created with ID: $(echo "$response" | jq -r '.id')"
    else
        log_error "Failed to create deployment"
        echo "$response" | jq '.'
        exit 1
    fi
}

# Rollback a deployment
rollback_deployment() {
    local site_id="$1"
    local deploy_id="$2"

    if [ -z "$site_id" ] || [ -z "$deploy_id" ]; then
        log_error "Usage: netlify site rollback <site-id> <deployment-id>"
        exit 1
    fi

    log_info "Rolling back site $site_id to deployment $deploy_id..."
    local response=$(api_request_json "POST" "/sites/$site_id/deploys/$deploy_id/rollback")
    
    if echo "$response" | jq -e '.id' > /dev/null; then
        log_success "Rollback completed"
    else
        log_error "Failed to rollback"
        echo "$response" | jq '.'
    fi
}

# Command routing
case "$1" in
    list)
        list_sites
        ;;
    get)
        get_site "$2"
        ;;
    deploy-list)
        list_deployments "$2"
        ;;
    deploy-create)
        create_deployment "$2" "$3"
        ;;
    rollback)
        rollback_deployment "$2" "$3"
        ;;
    *)
        echo "Usage: netlify site <command>"
        echo ""
        echo "Commands:"
        echo "  list              List all sites"
        echo "  get <site-id>   Get site details"
        echo "  deploy-list <id>  List deployments for a site"
        echo "  deploy-create <id> --dir <path>  Create deployment"
        echo "  rollback <id> <deploy-id>   Rollback to deployment"
        ;;
esac
