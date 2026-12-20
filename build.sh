#!/bin/bash


ALLOWED_ENVIRONMENTS=(8.3 8.4 8.5 8.6)
DEFAULT_ENVIRONMENT=8.6

ENVIRONMENT="${1:-$DEFAULT_ENVIRONMENT}"

IS_VALID=false

for value in "${ALLOWED_ENVIRONMENTS[@]}"; do
    if [[ "$ENVIRONMENT" == "$value" ]]; then
        IS_VALID=true
        break
    fi
done

if [[ "$IS_VALID" == false ]]; then
    echo "WARNING: Environment '$ENVIRONMENT' is invalid."
    echo "SHOULD be: ${ALLOWED_ENVIRONMENTS[*]}"
    echo "Default used: $DEFAULT_ENVIRONMENT"

    ENVIRONMENT="$DEFAULT_ENVIRONMENT"
fi

export CURRENT_USER=$USER
export ENVIRONMENT="$ENVIRONMENT"

echo "----------------------------------------"
echo "Shutdown existing ENV"
echo "----------------------------------------"
docker compose down

echo "----------------------------------------"
echo "Building environment: $ENVIRONMENT"
echo "----------------------------------------"

cp docker-compose.tpl docker-compose.yml
sed -i "s/__CURRENT_USER__/${CURRENT_USER}/g" docker-compose.yml
sed -i "s/__ENVIRONMENT__/${ENVIRONMENT}/g" docker-compose.yml
docker compose config > config.log
docker compose build --no-cache

echo "----------------------------------------"
echo "PHP $ENVIRONMENT Env built, run up.sh to start it"
echo "----------------------------------------"