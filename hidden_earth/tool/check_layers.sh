
#!/usr/bin/env bash
set -euo pipefail

# Hidden Earth - F13 Layer Checker

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

failed=0

while IFS= read -r file; do

  # HTTP imports belong to core/api or repositories.
  if grep -q 'package:http/' "$file"; then
    case "$file" in
      lib/core/api/*|lib/features/*/repositories/*)
        ;;
      *)
        echo "ERROR: HTTP import in wrong layer: $file"
        failed=1
        ;;
    esac
  fi

  # Screens, widgets and providers should not
  # access low-level HTTP or dart:io directly.
  case "$file" in
    lib/features/*/screens/*|\
    lib/features/*/widgets/*|\
    lib/features/*/providers/*)

      if grep -Eq 'package:http/|dart:io' "$file"; then
        echo "ERROR: Network/platform import in UI layer: $file"
        failed=1
      fi
      ;;
  esac

  # Environment variables must be read in core/env.dart.
  if [[ "$file" != "lib/core/env.dart" ]]; then
    if grep -q 'fromEnvironment(' "$file"; then
      echo "ERROR: Environment access outside Env: $file"
      failed=1
    fi
  fi

  # Bare print() is not allowed.
  if grep -Eq '(^|[^[:alnum:]_])print[[:space:]]*\(' "$file"; then
    echo "ERROR: print() found: $file"
    failed=1
  fi

  # Empty catch blocks hide errors.
  if grep -Eq 'catch[[:space:]]*(\([^)]*\))?[[:space:]]*\{[[:space:]]*\}' "$file"; then
    echo "ERROR: Empty catch block: $file"
    failed=1
  fi

done < <(find lib -type f -name '*.dart' | sort)

exit "$failed"
