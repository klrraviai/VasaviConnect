#!/bin/zsh
set -e
cd "$(dirname "$0")/.."

if [[ ! -f .env.local ]]; then
  echo "Missing .env.local. Copy .env.local.example and add the Supabase values."
  exit 1
fi

flutter run -d chrome --web-port=8080 --dart-define-from-file=.env.local
