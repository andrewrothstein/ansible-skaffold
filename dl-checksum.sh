#!/usr/bin/env sh
set -e
MIRROR=https://storage.googleapis.com/skaffold/releases

DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT

dl()
{
    local ver=$1
    local os=$2
    local arch=$3
    local platform="$os-$arch"
    local file="skaffold-${platform}"
    local url="$MIRROR/$ver/${file}"
    # https://storage.googleapis.com/skaffold/releases/v2.25.0/skaffold-linux-amd64.sha256
    local lsum="$DIR/${file}-${ver}.sha256"
    local sum

    if ! curl -fsSL --proto '=https' --tlsv1.2 -o "$lsum" "${url}.sha256";
    then
        echo "ERROR: unable to fetch ${url}.sha256" >&2
        exit 1
    fi
    sum=$(awk -v f="$file" '{ n = $2; sub(/^[*]/, "", n); sub(/^.*\//, "", n); if (n == f) print $1 }' "$lsum")

    if ! printf '%s' "$sum" | grep -Eq '^[0-9a-f]{64}$';
    then
        echo "ERROR: no valid sha256 for ${file} in ${url}.sha256" >&2
        exit 1
    fi

    printf "    # %s\n" "$url"
    printf "    %s: sha256:%s\n" "$platform" "$sum"
}

dlver () {
    local ver=$1
    printf "  %s:\n" "$ver"
    dl "$ver" darwin amd64
    dl "$ver" darwin arm64
    dl "$ver" linux amd64
    dl "$ver" linux arm64
}

for v in "${@:-v2.25.0}"
do
    dlver "$v"
done
