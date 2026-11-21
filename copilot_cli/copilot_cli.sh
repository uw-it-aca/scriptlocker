#!/bin/bash

COPILOT_CLI_IMAGE=copilot_cli

usage() {
  echo "Usage: $0 [ -h ] [ -i <copilot_image> ] [ -v <additional volume mount> ] [ <path_to_application, default $PWD >" ]
}

VOLUMES=()

while getopts ":h:i:v:" opt; do
  case $opt in
    h)  usage
        exit;;
    i) COPILOT_CLI_IMAGE="$OPTARG"
        ;;
    v) VOLUMES+=("-v $OPTARG")
        ;;
    \?) echo "Invalid option -$OPTARG" >&2
        usage
        exit 1;;
  esac
done

shift $((OPTIND-1))

APP_DIR=$PWD
if [ "$#" -eq 1 ]; then
    APP_DIR=$(realpath "$1")
fi

VOLUMES+=("-v ${APP_DIR}:/app/${APP_DIR##*/}")

if [ -z "$(docker images -q ${COPILOT_CLI_IMAGE}:latest)" ]; then
    docker build -t $COPILOT_CLI_IMAGE .
fi

docker run --user ubuntu --workdir /app -it ${VOLUMES[@]} $COPILOT_CLI_IMAGE bash
