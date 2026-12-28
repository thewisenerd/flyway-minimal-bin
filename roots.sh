# shared by lock.sh and setup.sh; run from this directory.
repo='https://repo1.maven.org/maven2'

# hand-written entries of dependencies.txt, without comments and blank lines
roots() {
  sed '/^# --- generated/,$d' dependencies.txt | sed -E '/^[[:space:]]*(#|$)/d'
}

roots_hash() { roots | shasum -a 256 | cut -d' ' -f1; }
