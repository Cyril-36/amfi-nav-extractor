#!/bin/bash
# AMFI NAV Data Extractor
# Author: Chaitanya Pudota
# Description: Extracts Scheme Name and Asset Value from AMFI NAVAll.txt and saves as TSV/JSON
# Usage: ./amfi_nav_extractor.sh [output_file] [format]

set -euo pipefail

# Configuration
AMFI_URL="https://www.amfiindia.com/spages/NAVAll.txt"
DEFAULT_OUTPUT="amfi_nav_data"
TEMP_DIR=$(mktemp -d)
LOG_FILE="extraction.log"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to log messages
log_message() {
    local level=$1
    local message=$2
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo "[$timestamp] [$level] $message" | tee -a "$LOG_FILE"
}

# Function to print colored output
print_status() {
    local color=$1
    local message=$2
    echo -e "${color}$message${NC}"
}

# Function to show usage
show_usage() {
    cat << EOF
AMFI NAV Data Extractor

Usage: $0 [OPTIONS]

OPTIONS:
    -o, --output    Output filename (without extension, default: $DEFAULT_OUTPUT)
    -f, --format    Output format: tsv, json, both (default: tsv)
    -h, --help      Show this help message
    -v, --verbose   Enable verbose logging

Examples:
    $0                           # Creates amfi_nav_data.tsv
    $0 -o nav_data -f json       # Creates nav_data.json
    $0 -o schemes -f both        # Creates schemes.tsv and schemes.json

EOF
}

# Function to download AMFI data
download_amfi_data() {
    local temp_file="$TEMP_DIR/navall.txt"
    
    print_status "$BLUE" "📥 Downloading AMFI NAV data..."
    log_message "INFO" "Fetching data from $AMFI_URL"
    
    if curl -sS -f --retry 3 --retry-delay 2 --connect-timeout 30 "$AMFI_URL" -o "$temp_file"; then
        print_status "$GREEN" "✅ Download completed successfully"
        log_message "INFO" "Data downloaded to $temp_file"
        echo "$temp_file"
    else
        print_status "$RED" "❌ Failed to download AMFI data"
        log_message "ERROR" "Download failed from $AMFI_URL"
        exit 1
    fi
}

# Function to extract data to TSV
extract_to_tsv() {
    local input_file=$1
    local output_file=$2
    
    print_status "$BLUE" "🔄 Processing data to TSV format..."
    log_message "INFO" "Converting $input_file to TSV: $output_file"
    
    # Create TSV header
    printf "Scheme Name\tNet Asset Value\n" > "$output_file"
    
    # Process the data with AWK
    awk -F';' '
        BEGIN { 
            OFS="\t"
            count=0
        }
        # Skip header line
        NR==1 { next }
        
        # Skip lines with insufficient fields
        NF < 5 { next }
        
        {
            # Remove carriage return characters
            gsub(/\r$/, "", $0)
            
            scheme_name = $4
            nav_value = $5
            
            # Clean and validate data
            gsub(/^[ \t]+|[ \t]+$/, "", scheme_name)  # Trim whitespace
            gsub(/^[ \t]+|[ \t]+$/, "", nav_value)    # Trim whitespace
            
            # Skip empty or invalid entries
            if (scheme_name == "" || nav_value == "" || 
                scheme_name ~ /^(Scheme Name|TOTAL|Open Ended|Close Ended)/ ||
                nav_value == "-" || nav_value == "N.A.") {
                next
            }
            
            # Print valid entries
            print scheme_name, nav_value
            count++
        }
        
        END {
            if (count > 0) {
                print "# Processed " count " fund schemes" > "/dev/stderr"
            } else {
                print "# Warning: No valid data found" > "/dev/stderr"
            }
        }
    ' "$input_file" >> "$output_file"
    
    local line_count=$(wc -l < "$output_file")
    print_status "$GREEN" "✅ TSV created: $output_file ($((line_count-1)) schemes)"
    log_message "INFO" "TSV file created with $((line_count-1)) entries"
}

# Function to extract data to JSON
extract_to_json() {
    local input_file=$1
    local output_file=$2
    
    print_status "$BLUE" "🔄 Processing data to JSON format..."
    log_message "INFO" "Converting $input_file to JSON: $output_file"
    
    # Create JSON with proper structure
    {
        echo '{'
        echo '  "metadata": {'
        echo '    "source": "AMFI India",'
        echo '    "url": "'"$AMFI_URL"'",'
        echo '    "extracted_at": "'"$(date -u +"%Y-%m-%dT%H:%M:%SZ")"'",'
        echo '    "total_schemes": 0'
        echo '  },'
        echo '  "schemes": ['
        
        # Process data and create JSON entries
        awk -F';' '
            BEGIN { 
                first_entry = 1
                count = 0
            }
            # Skip header line
            NR==1 { next }
            
            # Skip lines with insufficient fields
            NF < 5 { next }
            
            {
                # Remove carriage return characters
                gsub(/\r$/, "", $0)
                
                scheme_name = $4
                nav_value = $5
                
                # Clean and validate data
                gsub(/^[ \t]+|[ \t]+$/, "", scheme_name)
                gsub(/^[ \t]+|[ \t]+$/, "", nav_value)
                
                # Skip invalid entries
                if (scheme_name == "" || nav_value == "" || 
                    scheme_name ~ /^(Scheme Name|TOTAL|Open Ended|Close Ended)/ ||
                    nav_value == "-" || nav_value == "N.A.") {
                    next
                }
                
                # Escape quotes in scheme name
                gsub(/"/, "\\\"", scheme_name)
                
                # Add comma before entry (except first)
                if (!first_entry) print "    ,"
                first_entry = 0
                
                # Create JSON object
                printf "    {\n"
                printf "      \"scheme_name\": \"%s\",\n", scheme_name
                
                # Handle numeric vs string NAV values
                if (nav_value ~ /^[0-9]+\.?[0-9]*$/) {
                    printf "      \"nav\": %s,\n", nav_value
                } else {
                    gsub(/"/, "\\\"", nav_value)
                    printf "      \"nav\": \"%s\",\n", nav_value
                }
                
                printf "      \"scheme_code\": \"%s\"\n", $1
                printf "    }"
                
                count++
            }
            
            END {
                if (count > 0) {
                    print ""
                    print "  ],"
                    print "  \"total_count\": " count
                } else {
                    print "  ],"
                    print "  \"total_count\": 0"
                }
            }
        ' "$input_file"
        
        echo '}'
    } > "$output_file"
    
    # Update metadata with actual count
    local scheme_count=$(grep -c '"scheme_name"' "$output_file" || echo "0")
    sed -i 's/"total_schemes": 0/"total_schemes": '"$scheme_count"'/' "$output_file"
    
    print_status "$GREEN" "✅ JSON created: $output_file ($scheme_count schemes)"
    log_message "INFO" "JSON file created with $scheme_count entries"
}

# Function to validate JSON
validate_json() {
    local json_file=$1
    
    if command -v python3 &> /dev/null; then
        if python3 -m json.tool "$json_file" > /dev/null 2>&1; then
            print_status "$GREEN" "✅ JSON validation passed"
            log_message "INFO" "JSON file is valid"
        else
            print_status "$YELLOW" "⚠️  JSON validation failed"
            log_message "WARN" "JSON file may have syntax errors"
        fi
    fi
}

# Function to cleanup
cleanup() {
    if [[ -d "$TEMP_DIR" ]]; then
        rm -rf "$TEMP_DIR"
        log_message "INFO" "Temporary files cleaned up"
    fi
}

# Set trap for cleanup
trap cleanup EXIT

# Main function
main() {
    local output_name="$DEFAULT_OUTPUT"
    local format="tsv"
    local verbose=false
    
    # Parse command line arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            -o|--output)
                output_name="$2"
                shift 2
                ;;
            -f|--format)
                format="$2"
                shift 2
                ;;
            -v|--verbose)
                verbose=true
                shift
                ;;
            -h|--help)
                show_usage
                exit 0
                ;;
            *)
                print_status "$RED" "Unknown option: $1"
                show_usage
                exit 1
                ;;
        esac
    done
    
    # Validate format
    if [[ ! "$format" =~ ^(tsv|json|both)$ ]]; then
        print_status "$RED" "❌ Invalid format: $format. Use: tsv, json, or both"
        exit 1
    fi
    
    print_status "$BLUE" "🚀 AMFI NAV Data Extractor Starting..."
    log_message "INFO" "Starting extraction with output: $output_name, format: $format"
    
    # Download data
    local temp_file
    temp_file=$(download_amfi_data)
    
    # Create output directory if needed
    local output_dir
    output_dir=$(dirname "$output_name")
    if [[ "$output_dir" != "." && ! -d "$output_dir" ]]; then
        mkdir -p "$output_dir"
        log_message "INFO" "Created output directory: $output_dir"
    fi
    
    # Process based on format
    case $format in
        "tsv")
            extract_to_tsv "$temp_file" "${output_name}.tsv"
            ;;
        "json")
            extract_to_json "$temp_file" "${output_name}.json"
            validate_json "${output_name}.json"
            ;;
        "both")
            extract_to_tsv "$temp_file" "${output_name}.tsv"
            extract_to_json "$temp_file" "${output_name}.json"
            validate_json "${output_name}.json"
            ;;
    esac
    
    print_status "$GREEN" "🎉 Extraction completed successfully!"
    log_message "INFO" "Extraction process completed"
    
    # Show file information
    echo
    print_status "$BLUE" "📁 Generated files:"
    case $format in
        "tsv")
            ls -lh "${output_name}.tsv" 2>/dev/null || true
            ;;
        "json")
            ls -lh "${output_name}.json" 2>/dev/null || true
            ;;
        "both")
            ls -lh "${output_name}.tsv" "${output_name}.json" 2>/dev/null || true
            ;;
    esac
}

# Run main function with all arguments
main "$@"
