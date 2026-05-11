#!/usr/bin/env bash
  set -euo pipefail

  echo "Script name: $0"
  echo "Number of args: $#"
  echo "All args: $@"

  name="${1:-}"   # use first arg, or empty if not given

  if [ -z "$name" ]; then
      echo "Error: please provide a name" >&2
      exit 1
  fi

  echo "Hello, $name!"
  echo "Today is $(date +%Y-%m-%d)"
  exit 0

