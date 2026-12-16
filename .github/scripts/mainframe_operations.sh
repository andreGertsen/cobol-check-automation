
#!/usr/bin/env bash

set -uo pipefail

# Check username
if [[ -z "${ZOWE_USERNAME:-}" ]]; then
    echo "ERROR: ZOWE_USERNAME is not set."
    exit 1
fi

echo "Starting mainframe operations..."

# Change to COBOL Check directory
cd cobolcheck || {
    echo "ERROR: cobolcheck directory not found."
    exit 1
}

echo "Current directory: $(pwd)"
ls -la

# Make COBOL Check executable
chmod +x ./cobolcheck
chmod +x ./scripts/linux_gnucobol_run_tests

# Function to run COBOL Check and upload results
run_cobolcheck() {
    local program="$1"
    local output="CC##99.CBL"
    local jcl="${program}.JCL"

    echo "Running COBOL Check for ${program}..."

    # Run COBOL Check without stopping the entire workflow
    if ./cobolcheck -p "$program"; then
        echo "COBOL Check completed for ${program}."
    else
        echo "WARNING: COBOL Check returned an error for ${program}."
    fi

    # Upload generated COBOL file
    if [[ -f "$output" ]]; then
        echo "Uploading ${output}..."

        if zowe zos-files upload file-to-data-set \
            "$output" \
            "${ZOWE_USERNAME}.CBL(${program})"; then
            echo "Successfully uploaded ${output}."
        else
            echo "ERROR: Failed to upload ${output}."
            return 1
        fi
    else
        echo "WARNING: ${output} not found."
    fi

    # Upload JCL if it exists
    if [[ -f "$jcl" ]]; then
        echo "Uploading ${jcl}..."

        if zowe zos-files upload file-to-data-set \
            "$jcl" \
            "${ZOWE_USERNAME}.JCL(${program})"; then
            echo "Successfully uploaded ${jcl}."
        else
            echo "ERROR: Failed to upload ${jcl}."
            return 1
        fi
    else
        echo "WARNING: ${jcl} not found."
    fi
}

# Run COBOL Check for each program
for program in NUMBERS EMPPAY DEPTPAY; do
    run_cobolcheck "$program" || {
        echo "ERROR processing ${program}."
        exit 1
    }
done

echo "Mainframe operations completed."
