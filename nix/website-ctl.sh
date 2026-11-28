# finanzquest-website-ctl: installs releases of the static FinanzQuest
# website for the host Caddy to serve. Packaged by nix/module.nix, which
# prepends:  STATE_DIR KEEP_RELEASES MAX_BUNDLE_BYTES
#
# Layout:  $STATE_DIR/releases/<sha>/   one prerendered build per commit
#          $STATE_DIR/current           symlink to the live release (Caddy root)
#
# Modes:
#   (no args, via SSH)  forced command of the CI deploy key. Only accepts
#                       SSH_ORIGINAL_COMMAND="deploy <commit sha> <github actor>"
#                       stdin: a tar.gz of the build output (data only:
#                       nothing from it is executed here).
#   list                releases on disk, the live one marked with *
#   rollback [SHA]      switch `current` to SHA (default: the previous release)
#                       sudo -iu finanzquest-website finanzquest-website-ctl rollback

RELEASES="$STATE_DIR/releases"
CURRENT="$STATE_DIR/current"

umask 027 # Caddy reads through the group, nobody else
cd "$STATE_DIR"
mkdir -p "$RELEASES"

log() { printf '==> %s\n' "$*"; }
die() { printf 'error: %s\n' "$*" >&2; exit 1; }

live_sha() { basename "$(readlink "$CURRENT" 2>/dev/null)" 2>/dev/null || true; }

# atomic: a request sees either the old or the new release, never a mix
activate() {
  ln -sfn "releases/$1" "$STATE_DIR/.current.tmp"
  mv -T "$STATE_DIR/.current.tmp" "$CURRENT"
}

# newest first, by install time
releases_by_age() {
  find "$RELEASES" -mindepth 1 -maxdepth 1 -type d ! -name '.*' -printf '%T@ %f\n' \
    | sort -rn | cut -d' ' -f2
}

prune() {
  local live n=0 r
  live=$(live_sha)
  while read -r r; do
    [ -n "$r" ] || continue
    n=$((n + 1))
    if [ "$n" -gt "$KEEP_RELEASES" ] && [ "$r" != "$live" ]; then
      rm -rf "${RELEASES:?}/$r"
    fi
  done < <(releases_by_age)
}

cmd_deploy() {
  local cmd sha actor extra staging size
  read -r cmd sha actor extra <<< "${SSH_ORIGINAL_COMMAND:-}" || true
  [ "${cmd:-}" = deploy ] && [ -z "${extra:-}" ] \
    && [[ "${sha:-}" =~ ^[0-9a-f]{40}$ ]] \
    && [[ "${actor:-}" =~ ^[A-Za-z0-9][A-Za-z0-9-]{0,38}(\[bot\])?$ ]] \
    || die "this key may only run: deploy <40-char commit sha> <github actor>"

  staging=$(mktemp -d "$RELEASES/.incoming.XXXXXX")
  # shellcheck disable=SC2064 # expand $staging now
  trap "rm -rf '$staging' '$staging.tgz'" EXIT

  log "receiving build $sha (by $actor)"
  head -c "$((MAX_BUNDLE_BYTES + 1))" > "$staging.tgz"
  size=$(stat -c %s "$staging.tgz")
  [ "$size" -le "$MAX_BUNDLE_BYTES" ] || die "bundle exceeds $MAX_BUNDLE_BYTES bytes"
  [ "$size" -gt 0 ] || die "empty bundle (expected a tar.gz on stdin)"
  tar -xzf "$staging.tgz" -C "$staging" --no-same-owner --no-same-permissions

  if [ -n "$(find "$staging" ! -type f ! -type d -print -quit)" ]; then
    die "bundle may only contain regular files and directories"
  fi
  [ -f "$staging/index.html" ] || die "bundle has no index.html at its root"

  rm -rf "${RELEASES:?}/$sha"
  mv "$staging" "$RELEASES/$sha"
  touch "$RELEASES/$sha"

  log "activating $sha (previous: $(live_sha || true))"
  activate "$sha"
  prune
  log "deployed $sha"
}

cmd_list() {
  local live r
  live=$(live_sha)
  while read -r r; do
    [ -n "$r" ] || continue
    if [ "$r" = "$live" ]; then echo "* $r"; else echo "  $r"; fi
  done < <(releases_by_age)
}

cmd_rollback() {
  local target=${1:-} live r
  live=$(live_sha)
  if [ -z "$target" ]; then
    while read -r r; do
      if [ -n "$r" ] && [ "$r" != "$live" ]; then target=$r; break; fi
    done < <(releases_by_age)
    [ -n "$target" ] || die "no other release on disk"
  fi
  [[ "$target" =~ ^[0-9a-f]{40}$ ]] && [ -d "$RELEASES/$target" ] \
    || die "no release $target (see: finanzquest-website-ctl list)"
  activate "$target"
  log "rolled back from ${live:-none} to $target"
}

usage="usage: finanzquest-website-ctl list | rollback [SHA] (deploys arrive via SSH)"
case "${1:-}" in
  list) cmd_list ;;
  rollback) cmd_rollback "${2:-}" ;;
  "")
    [ -n "${SSH_ORIGINAL_COMMAND:-}" ] || die "$usage"
    cmd_deploy
    ;;
  *) die "$usage" ;;
esac
