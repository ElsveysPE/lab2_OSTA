#!/bin/bash

INPUT_FILE="$1"

if [ -z "$INPUT_FILE" ]; then
    echo "Usage: $0 <input_file>"
    exit 1
fi

if [ ! -f "$INPUT_FILE" ]; then
    echo "Error: file '$INPUT_FILE' not found"
    exit 1
fi

pseudonymize_email() {
    local email="$1"
    
    if [[ "$email" == *"***"* ]]; then
        echo "$email"
        return
    fi
    
    local local_part="${email%@*}"
    local domain="${email##*@}"
    
    local_part="${local_part//./}"
    local_part="${local_part%%+*}"
    
    if [ -z "$local_part" ]; then
        echo "$email"
        return
    fi
    
    local length=${#local_part}
    
    if [ $length -le 2 ]; then
        echo "${local_part}@${domain}"
    elif [ $length -eq 3 ]; then
        echo "${local_part:0:1}*${local_part: -1}@${domain}"
    else
        echo "${local_part:0:2}***${local_part: -2}@${domain}"
    fi
}

escape_for_sed() {
    echo "$1" | sed 's/[&/\]/\\&/g'
}

while IFS= read -r email; do
    if [ -z "$email" ]; then
        continue
    fi
    
    pseudonymized=$(pseudonymize_email "$email")
    
    if [ "$email" = "$pseudonymized" ]; then
        continue
    fi
    
    escaped_email=$(escape_for_sed "$email")
    escaped_pseudo=$(escape_for_sed "$pseudonymized")
    
    sed -i "s/${escaped_email}/${escaped_pseudo}/g" "$INPUT_FILE"
    
done < <(grep -oE '[a-zA-Z0-9][a-zA-Z0-9._%+-]*@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}' "$INPUT_FILE" | sort -u)