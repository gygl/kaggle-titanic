#!/bin/bash
CSV_PATH="$1"
MESSAGE="$2"

kaggle competitions submit -c titanic -f "$1" -m "$2"