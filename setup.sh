#!/usr/bin/env bash
# syncs dependencies/ with dependencies.txt; does nothing if the hash matches.
set -euo pipefail

cd "$(dirname "$(readlink -f "$0")")"

repo='https://repo1.maven.org/maven2'
hash_file='dependencies/.dependencies-hash'

hash=$(shasum -a 256 dependencies.txt | cut -d' ' -f1)
[ "$(cat "$hash_file" 2>/dev/null || true)" = "$hash" ] && exit 0

mkdir -p dependencies
rm -f "$hash_file" dependencies/*.part

wanted=' '
while read -r coord _ || [ -n "$coord" ]; do
  case "$coord" in ''|'#'*) continue ;; esac
  IFS=: read -r group artifact version extra <<<"$coord"
  if [ -z "$version" ] || [ -n "$extra" ]; then
    echo "setup: expected group:artifact:version, got: $coord" >&2
    exit 1
  fi

  jar="$artifact-$version.jar"
  wanted="$wanted$jar "
  [ -f "dependencies/$jar" ] && continue

  echo "setup: downloading $coord" >&2
  url="$repo/${group//.//}/$artifact/$version/$jar"
  curl -fsSL -o "dependencies/$jar.part" "$url"
  expected=$(curl -fsSL "$url.sha1" | cut -c1-40)
  actual=$(shasum -a 1 "dependencies/$jar.part" | cut -d' ' -f1)
  if [ "$expected" != "$actual" ]; then
    echo "setup: checksum mismatch jar=$jar expected=$expected actual=$actual" >&2
    exit 1
  fi
  mv "dependencies/$jar.part" "dependencies/$jar"
done <dependencies.txt

for path in dependencies/*.jar; do
  case "$wanted" in *" ${path##*/} "*) ;; *) rm -f "$path" ;; esac
done

# written last, so an interrupted run is picked up again
echo "$hash" >"$hash_file"
