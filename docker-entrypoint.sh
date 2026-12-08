#!/bin/sh
set -eu
umask 077
DATA_DIR=${XCCX_DATA_DIR:-/home/xccx/.blockchaincoinx}
CONF="$DATA_DIR/blockchaincoinx.conf"
mkdir -p "$DATA_DIR"
if [ ! -e "$CONF" ]; then
    user="xccx_$(od -An -N16 -tx1 /dev/urandom | tr -d ' \n')"
    password=$(od -An -N32 -tx1 /dev/urandom | tr -d ' \n')
    {
        printf 'server=1\n'
        printf 'daemon=0\n'
        printf 'staking=0\n'
        printf 'port=33090\n'
        printf 'rpcport=33091\n'
        printf 'rpcbind=127.0.0.1\n'
        printf 'rpcbind=%s\n' "${XCCX_RPC_BIND:-10.240.47.2}"
        printf 'rpcallowip=127.0.0.1\n'
        printf 'rpcallowip=%s\n' "${XCCX_RPC_ALLOW_IP:-10.240.47.0/24}"
        printf 'rpcuser=%s\n' "$user"
        printf 'rpcpassword=%s\n' "$password"
    } > "$CONF"
    chmod 600 "$CONF"
fi
exec /usr/local/bin/blockchaincoinxd "$@"
