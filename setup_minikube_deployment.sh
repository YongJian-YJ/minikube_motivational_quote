#!/bin/bash

# Define the directory containing the YAML files
DEPLOY_DIR="minikube_deployment"

# Check if the directory exists
if [ ! -d "$DEPLOY_DIR" ]; then
  echo "Error: Directory '$DEPLOY_DIR' not found."
  exit 1
fi

echo "Applying Kubernetes configurations from '$DEPLOY_DIR'..."

# Find all files ending in .yaml or .yml inside the directory and apply them
find "$DEPLOY_DIR" -maxdepth 1 -type f \( -name "*.yaml" -o -name "*.yml" \) -print0 | while IFS= read -r -d $'\0' file; do
    echo "Applying: $file"
    kubectl apply -f "$file"
    if [ $? -ne 0 ]; then
        echo "Error applying $file. Stopping."
        exit 1
    fi
done

echo "All specified configurations applied successfully."