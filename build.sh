#!/bin/bash
# ------------------------------------------------------------------
# build.sh - Builds a PHP-FPM development environment.
#
# Usage:   ./build.sh [php_version]
# Example: ./build.sh 8.4
#
# Generates docker-compose.yml from the docker-compose.tpl template
# by substituting placeholders, then builds the Docker images.
# ------------------------------------------------------------------

# List of supported PHP versions for this environment
ALLOWED_ENVIRONMENTS=(8.3 8.4 8.5 8.6)

# Fallback version used when no argument is given or the argument is invalid
DEFAULT_ENVIRONMENT=8.6

# Take the first script argument; fall back to the default if none was provided
ENVIRONMENT="${1:-$DEFAULT_ENVIRONMENT}"

# Flag used to validate the requested environment against the allowed list
IS_VALID=false

# Check whether the requested environment is in the allowed list
for value in "${ALLOWED_ENVIRONMENTS[@]}"; do
    if [[ "$ENVIRONMENT" == "$value" ]]; then
        IS_VALID=true
        break
    fi
done

# If the requested version is not supported, warn and fall back to the default
if [[ "$IS_VALID" == false ]]; then
    echo "WARNING: Environment '$ENVIRONMENT' is invalid."
    echo "SHOULD be: ${ALLOWED_ENVIRONMENTS[*]}"
    echo "Default used: $DEFAULT_ENVIRONMENT"

    ENVIRONMENT="$DEFAULT_ENVIRONMENT"
fi

# Name of the Docker container used by this environment
CONTAINER_NAME="dev_phpfpm"

# If a container with that name is already running, tear down the old
# environment first (docker inspect fails silently if it doesn't exist)
if [ "$(docker inspect -f '{{.State.Running}}' "$CONTAINER_NAME" 2>/dev/null)" == "true" ]; then
    echo "----------------------------------------"
    echo "Shutdown existing ENV"
    echo "----------------------------------------"
    docker compose down
fi

# Export variables so they are available to the template substitution
# and potentially to other tooling in the build process
export CURRENT_USER=$USER
export ENVIRONMENT="$ENVIRONMENT"

echo "----------------------------------------"
echo "Building environment: $ENVIRONMENT"
echo "----------------------------------------"

# Create docker-compose.yml from the template file
cp docker-compose.tpl docker-compose.yml

# Replace the template placeholders with the actual values
sed -i "s/__CURRENT_USER__/${CURRENT_USER}/g" docker-compose.yml
sed -i "s/__ENVIRONMENT__/${ENVIRONMENT}/g" docker-compose.yml

# Validate/render the final compose configuration and save it for reference
docker compose config > config.log

# Rebuild the images from scratch (no cached layers)
docker compose build --no-cache

echo "----------------------------------------"
echo "PHP $ENVIRONMENT Env built, run up.sh to start it"
echo "----------------------------------------"
