#!/bin/sh
set -eu

# The node advertises loopback. Use its public ID with the Compose hostname.
node=$(/garage node id -q)
node=${node%@*}
export GARAGE_RPC_HOST="$node@garage:3901"
export RUST_LOG=warn

layout=$(/garage layout show)
if echo "$layout" | grep -q '^Current cluster layout version: 0$'; then
    /garage layout assign -z local1 -c 1G "$node"
    /garage layout apply --version 1
fi

if ! bucket=$(/garage bucket info tiernow 2>&1); then
    case "$bucket" in
        *NoSuchBucket*) /garage bucket create tiernow >/dev/null ;;
        *) echo "$bucket" >&2; exit 1 ;;
    esac
fi
if ! info=$(/garage key info tiernow-app-key 2>&1); then
    case "$info" in
        *" 0 matching keys"*) /garage key create tiernow-app-key >/dev/null ;;
        *) echo "$info" >&2; exit 1 ;;
    esac
fi
/garage bucket allow --read --write --owner tiernow --key tiernow-app-key >/dev/null

# Keep the secret out of Compose logs and publish both fields together.
key=$(/garage key info --show-secret tiernow-app-key)
id=$(echo "$key" | awk '/^Key ID:/ {print $3}')
secret=$(echo "$key" | awk '/^Secret key:/ {print $3}')
if [ -z "$id" ] || [ -z "$secret" ]; then
    echo "Could not read Garage credentials" >&2
    exit 1
fi
umask 077
printf '%s %s\n' "$id" "$secret" > /credentials/garage.tmp
mv /credentials/garage.tmp /credentials/garage
echo "Garage is ready."
