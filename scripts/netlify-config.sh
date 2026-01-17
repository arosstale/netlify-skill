#!/bin/bash
# Netlify Configuration Management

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

# Get token from env or arg
NETLIFY_AUTH_TOKEN="${NETLIFY_AUTH_TOKEN:-}"

# Get API URL
NETLIFY_API_URL="${NETLIFY_API_URL:-https://api.netlify.com/api/v1}"

# API request
api_request() {
    local method="$1"
    local endpoint="$2"
    local data="$3"
    local url="${NETLIFY_API_URL}${endpoint}"

    if [ -z "$NETLIFY_AUTH_TOKEN" ]; then
        log_error "NETLIFY_AUTH_TOKEN not set"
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

# Command routing
case "$1" in
    show)
        log_info "Netlify API URL: ${NETLIFY_API_URL}"
        log_info "Auth Token: ${NETLIFY_AUTH_TOKEN:0:8}...***"
        ;;
    set)
        shift
        local token=""
        local url=""

        while [[ $# -gt 0 ]]; do
            case "$1" in
                --token)
                    token="$2"
                    shift 2
                    ;;
                --url)
                    url="$2"
                    shift 2
                    ;;
                *)
                    ;;
            esac
        done

        if [ -n "$token" ]; then
            echo "export NETLIFY_AUTH_TOKEN=\"${token}\"" >> ~/.netlifyrc
            log_success "Token saved to ~/.netlifyrc"
        fi

        if [ -n "$url" ]; then
            echo "export NETLIFY_API_URL=\"${url}\"" >> ~/.netlifyrc
            log_success "API URL saved to ~/.netlifyrc"
        fi
        ;;
    *)
        echo "Usage: netlify-config <command>"
        echo ""
        echo "Commands:"
        echo "  show     Show current configuration"
        echo "  set      Set API token or URL"
        echo ""
        echo "Examples:"
        echo "  netlify-config set --token \"nfp_xxx...xxx\""
        echo "  netlify-config show"
        ;;
esac
