#!/bin/bash
set -e

Help()
{
    # Display Help
    echo "Add django urls within given image to .gateway.paths in given helm values file."
    echo "Syntax: ${0##*/} [-h] <django-app-image> <helm-values-file>"
    echo "options:"
    echo "h     Print this Help."
    echo
}

while getopts ":h" opt; do
  case $opt in
    h)
        Help
        exit;;
    \?) echo "Invalid option -$OPTARG" >&2
       exit 1;;
  esac
done

DJANGO_APP_URL_DUMPER="/scripts/app_urls.sh"
YQ_IMAGE="mikefarah/yq:latest"

shift $((OPTIND-1))

if [ -z "$1" ]; then
    echo "Django app image is required." >&2
    Help
    exit 1
fi

DJANGO_APP_IMAGE="$1"

if [ -z "$2" ]; then
    echo "Helm values file is required." >&2
    Help
    exit 1
fi

HELM_VALUES_FILE=$(realpath $2)

yq()
{
    MOUNTED_VALUES=/workdir/${HELM_VALUES_FILE##*/}
    DOCKER_ARGS=("run" "-v" "${HELM_VALUES_FILE}:${MOUNTED_VALUES}")

    if [ "$1" = "--docker-env" ]; then
        DOCKER_ARGS+=("-e") ; shift
        DOCKER_ARGS+=("$1") ; shift
    fi

    docker ${DOCKER_ARGS[@]} $YQ_IMAGE "$@" ${MOUNTED_VALUES}
}

echo Verifying gateway enabled...
GATEWAY_ENABLED=$(yq '.gateway.enabled')
if [ "${GATEWAY_ENABLED}" != "true" ]; then
    echo "Gateway is not enabled in ${HELM_VALUES_FILE##*/}. No changes made." >&2
    exit 1
fi

echo Collecting django urls...
DJANGO_APP_URLS=$(docker run $DJANGO_APP_IMAGE $DJANGO_APP_URL_DUMPER)
if [ $? -ne 0 ]; then
    echo "Failed to collect Django app URLs. No changes made." >&2
    exit 1
fi

echo Inserting .gateway.paths into ${HELM_VALUES_FILE##*/}...
yq --docker-env DJANGO_APP_URLS -i '.gateway.paths = strenv(DJANGO_APP_URLS) | .gateway.paths style="literal"'
if [ $? -ne 0 ]; then
    echo "Failed to update ${VALUES_TEMPFILE} with gateway paths. No changes made." >&2
    exit 1
fi

echo ${HELM_VALUES_FILE##*/} updated
