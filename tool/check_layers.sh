#!/usr/bin/env bash
# Keeps the app split in two: the backend (core, data, domain, providers,
# config) never imports the UI, and the UI (presentation) reaches data only
# through domain and providers, never the API client, databases or services
# (core clients may still be imported for their static URLs and helpers).
# main.dart and app.dart wire the two together and are not checked.
# presentation/shell (logic), kit (shared parts) and utils serve every
# skin and import none of them.
#
# Files listed in tool/layer_allowlist.txt are known UI offenders still being
# moved; the list may only shrink, so a listed file that is clean fails too.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"
allowlist="tool/layer_allowlist.txt"
status=0

backend_dirs=(lib/src/core lib/src/data lib/src/domain lib/src/providers lib/src/config)
ui_forbidden='package:jplayer/src/(data/(api|storages|providers|cloud)/|data/services/(?!image_service\.dart|artwork_cache\.dart)|data/backend/media_server_client\.dart)'

backend_hits=$(find "${backend_dirs[@]}" -name '*.dart' ! -name '*.g.dart' ! -name '*.freezed.dart' -print0 |
  xargs -0 grep -nE "^(import|export) 'package:jplayer/src/presentation/" 2>/dev/null || true)
if [[ -n "$backend_hits" ]]; then
  echo "Backend code imports the UI:" >&2
  echo "$backend_hits" >&2
  status=1
fi

shell_hits=$(find lib/src/presentation/shell lib/src/presentation/kit lib/src/presentation/utils -name '*.dart' -print0 |
  xargs -0 grep -nE "^(import|export) 'package:jplayer/src/presentation/(widgets|pages|tiles|tv|themes)/" 2>/dev/null || true)
if [[ -n "$shell_hits" ]]; then
  echo "Shell/kit code imports a skin (they must stay skin-neutral):" >&2
  echo "$shell_hits" >&2
  status=1
fi

declare -A allowed=()
if [[ -f "$allowlist" ]]; then
  while IFS= read -r line; do
    line="${line%%#*}"
    line="${line//[[:space:]]/}"
    [[ -n "$line" ]] && allowed["$line"]=1
  done <"$allowlist"
fi

declare -A offenders=()
while IFS= read -r hit; do
  [[ -z "$hit" ]] && continue
  offenders["${hit%%:*}"]=1
done < <(find lib/src/presentation -name '*.dart' ! -name '*.g.dart' ! -name '*.freezed.dart' -print0 |
  xargs -0 grep -nP "^(import|export) '$ui_forbidden" 2>/dev/null || true)

for file in "${!offenders[@]}"; do
  if [[ -z "${allowed[$file]:-}" ]]; then
    echo "UI imports data directly (go through domain/providers): $file" >&2
    grep -nP "^(import|export) '$ui_forbidden" "$file" >&2
    status=1
  fi
done

for file in "${!allowed[@]}"; do
  if [[ -z "${offenders[$file]:-}" ]]; then
    echo "$file is clean now; remove it from $allowlist" >&2
    status=1
  fi
done

if [[ $status -eq 0 ]]; then
  echo "layers ok (${#allowed[@]} UI files still allow-listed)"
fi
exit $status
