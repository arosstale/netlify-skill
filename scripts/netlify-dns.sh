#!/bin/bash
# Netlify DNS Management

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

# List DNS records for a site
list_dns() {
    local site_id="$1"

    if [ -z "$site_id" ]; then
        log_error "Usage: netlify dns list --site <site-id>"
        exit 1
    fi

    log_info "Fetching DNS records for site $site_id..."
    local response=$(api_request_json "GET" "/sites/$site_id/dns")
    
    echo "$response" | jq -r '.[] | "ID: \(.dns_zone_id)\n  Type: \(.type)\n  Hostname: \(.hostname)\n  Value: \(.value)\n  TTL: \(.ttl // \"N/A\")"' 2>/dev/null || log_error "Failed to fetch DNS records"
}

# Get a specific DNS record
get_dns() {
    local site_id="$1"
    local record_id="$2"

    if [ -z "$site_id" ] || [ -z "$record_id" ]; then
        log_error "Usage: netlify dns get --site <site-id> --record <record-id>"
        exit 1
    fi

    log_info "Fetching DNS record $record_id for site $site_id..."
    local response=$(api_request_json "GET" "/sites/$site_id/dns/$record_id")
    echo "$response" | jq '.' 2>/dev/null || log_error "Failed to fetch DNS record"
}

# Create a DNS record
create_dns() {
    local site_id="$1"
    shift
    local hostname=""
    local type="A"
    local value=""
    local ttl="3600"

    while [[ $# -gt 0 ]]; do
        case "$1" in
            --hostname)
                hostname="$2"
                shift 2
                ;;
            --type)
                type="$2"
                shift 2
                ;;
            --value)
                value="$2"
                shift 2
                ;;
            --ttl)
                ttl="$2"
                shift 2
                ;;
            *)
                ;;
        esac
    done

    if [ -z "$site_id" ] || [ -z "$hostname" ] || [ -z "$value" ]; then
        log_error "Usage: netlify dns create --site <id> --hostname <subdomain> --value <ip-address> [--type A|AAAA|CNAME] [--ttl <seconds>]"
        exit 1
    fi

    log_info "Creating DNS record for site $site_id..."
    
    # Get DNS zone ID for the site
    local dns_info=$(api_request_json "GET" "/sites/$site_id/dns")
    local dns_zone_id=$(echo "$dns_info" | jq -r '.[0].dns_zone_id' 2>/dev/null)

    if [ -z "$dns_zone_id" ]; then
        log_error "Failed to get DNS zone for site"
        exit 1
    fi

    local data=$(jq -n \
        --arg hostname "$hostname" \
        --arg type "$type" \
        --arg value "$value" \
        --arg ttl "$ttl" \
        '{
            "type": $type,
            "hostname": $hostname,
            "value": $value,
            "ttl": ($ttl | tonumber)
        }')

    local response=$(api_request_json "POST" "/sites/$site_id/dns/$dns_zone_id" "$data")
    
    if echo "$response" | jq -e '.hostname' > /dev/null 2>&1; then
        log_success "DNS record created: $hostname -> $value"
    else
        log_error "Failed to create DNS record"
        echo "$response" | jq '.'
        exit 1
    fi
}

# Update a DNS record
update_dns() {
    local site_id="$1"
    local record_id="$2"
    shift
    local value=""

    while [[ $# -gt 0 ]]; do
        case "$1" in
            --value)
                value="$2"
                shift 2
                ;;
            *)
                ;;
        esac
    done

    if [ -z "$site_id" ] || [ -z "$record_id" ] || [ -z "$value" ]; then
        log_error "Usage: netlify dns update --site <id> --record <record-id> --value <new-value>"
        exit 1
    fi

    log_info "Updating DNS record $record_id for site $site_id..."
    local data=$(jq -n --arg value "$value" '{"value": $value}')
    local response=$(api_request_json "PUT" "/sites/$site_id/dns/$record_id" "$data")
    
    if echo "$response" | jq -e '.hostname' > /dev/null 2>&1; then
        log_success "DNS record updated"
    else
        log_error "Failed to update DNS record"
        echo "$response" | jq '.'
        exit 1
    fi
}

# Delete a DNS record
delete_dns() {
    local site_id="$1"
    local record_id="$2"

    if [ -z "$site_id" ] || [ -z "$record_id" ]; then
        log_error "Usage: netlify dns delete --site <id> --record <record-id>"
        exit 1
    fi

    log_warn "Are you sure you want to delete DNS record $record_id?"
    read -p "Type 'yes' to confirm: " confirm

    if [ "$confirm" != "yes" ]; then
        log_info "Cancelled"
        exit 0
    fi

    log_info "Deleting DNS record $record_id for site $site_id..."
    local response=$(api_request_json "DELETE" "/sites/$site_id/dns/$record_id")
    
    if echo "$response" | jq -e '.' > /dev/null 2>&1; then
        log_success "DNS record deleted"
    else
        log_error "Failed to delete DNS record"
        echo "$response" | jq '.'
        exit 1
    fi
}

# Command routing
case "$1" in
    list)
        list_dns "$2"
        ;;
    get)
        get_dns "$2" "$3"
        ;;
    create)
        create_dns "$2"
        ;;
    update)
        update_dns "$2" "$3"
        ;;
    delete)
        delete_dns "$2" "$3"
        ;;
    *)
        echo "Usage: netlify dns <command>"
        echo ""
        echo "Commands:"
        echo "  list               List DNS records for a site"
        echo "  get --site <id> --record <id>  Get a DNS record"
        echo "  create --site <id> --hostname <name> --value <ip> [options]"
        echo "  update --site <id> --record <id> --value <val>  Update DNS record"
        echo "  delete --site <id> --record <id>   Delete a DNS record"
        echo ""
        echo "Options:"
        echo "  --type <type>       Record type (A, AAAA, CNAME, MX, TXT, NS, SRV)"
        echo "  --ttl <seconds>     Time to live (default: 3600)"
        ;;
esac
