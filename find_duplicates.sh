#!/bin/bash

# ============================================================================
# Script Name: find_duplicates.sh
# Description: Search a directory for duplicate files using SHA256 hashes
# Author: ChatGPT
# ============================================================================

# Prompt user for directory
read -p "Enter the directory to scan: " SEARCH_DIR

# Verify directory exists
if [ ! -d "$SEARCH_DIR" ]; then
    echo "ERROR: Directory does not exist."
    exit 1
fi

echo ""
echo "Scanning $SEARCH_DIR for duplicate files..."
echo "Please wait..."
echo ""

declare -A HASHES
FOUND_DUPLICATES=0

# Find all files and calculate hashes
while IFS= read -r -d '' FILE; do

    HASH=$(sha256sum "$FILE" | awk '{print $1}')

    if [[ -n "${HASHES[$HASH]}" ]]; then
        if [[ "${HASHES[$HASH]}" != "REPORTED" ]]; then
            echo "=================================================="
            echo "Duplicate File Group Found:"
            echo "Original:"
            echo "${HASHES[$HASH]}"
            echo ""
            echo "Duplicate:"
            echo "$FILE"
            echo ""

            HASHES[$HASH]="REPORTED"
        else
            echo "Additional Duplicate:"
            echo "$FILE"
            echo ""
        fi

        FOUND_DUPLICATES=1
    else
        HASHES[$HASH]="$FILE"
    fi

done < <(find "$SEARCH_DIR" -type f -print0)

if [[ $FOUND_DUPLICATES -eq 0 ]]; then
    echo "No duplicate files found."
else
    echo "=================================================="
    echo "Duplicate file scan completed."
fi
