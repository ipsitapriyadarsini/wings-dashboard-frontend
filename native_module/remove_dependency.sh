#!/bin/bash

# Check if the dependency name is provided
if [ -z "$1" ]; then
  echo "Usage: $0 <dependency-name>"
  exit 1
fi

# Store the dependency name
DEPENDENCY_NAME=$1

# Path to pubspec.lock
PUBSPEC_LOCK_FILE="pubspec.lock"

# Check if pubspec.lock exists
if [ ! -f "$PUBSPEC_LOCK_FILE" ]; then
  echo "Error: $PUBSPEC_LOCK_FILE not found!"
  exit 1
fi

# Detect OS to handle sed differences
if [[ "$(uname)" == "Darwin" ]]; then
  # macOS
  sed -i "" -e "/^  $DEPENDENCY_NAME:/,/^    version:/d" $PUBSPEC_LOCK_FILE
else
  # Linux
  sed -i -e "/^  $DEPENDENCY_NAME:/,/^    version:/d" $PUBSPEC_LOCK_FILE
fi

# Output result
echo "$DEPENDENCY_NAME removed from $PUBSPEC_LOCK_FILE"
