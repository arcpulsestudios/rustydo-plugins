#!/bin/sh
# Sets up the RustyDo relay as a service on a Linux server with systemd. Running it again updates it and keeps the key.
#   sudo sh install-relay.sh [--port 47610]
#   sudo sh install-relay.sh --remove
set -eu
place=https://github.com/arcpulsestudios/rustydo-plugins/releases/download/relay
program=/usr/local/bin/rustydo-relay
unit=/etc/systemd/system/rustydo-relay.service
port=47610

[ "$(id -u)" = 0 ] || { echo "Run it with sudo." >&2; exit 1; }
command -v systemctl >/dev/null || { echo "This server has no systemd. See \"Without the script\" in MY_SERVER.md." >&2; exit 1; }
case "${1:-}" in
	"") ;;
	--port)
		port=${2:-}
		case "$port" in ""|*[!0-9]*) echo "The port is a number." >&2; exit 1 ;; esac ;;
	--remove)
		systemctl disable --now rustydo-relay 2>/dev/null || true
		rm -f "$unit" "$program"
		systemctl daemon-reload
		echo "Removed. The key is still in /var/lib/rustydo-relay; delete that folder if you do not need it any more."
		exit 0 ;;
	*) echo "Unknown: $1" >&2; exit 1 ;;
esac
case "$(uname -m)" in
	x86_64|amd64) file=rustydo-relay-linux-x64 ;;
	aarch64|arm64) file=rustydo-relay-linux-arm64 ;;
	*) echo "There is no relay for $(uname -m) yet." >&2; exit 1 ;;
esac

dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
cd "$dir"
for f in "$file" SHA256SUMS; do
	if command -v curl >/dev/null; then curl -fsSL -o "$f" "$place/$f"; else wget -qO "$f" "$place/$f"; fi
done
grep " $file\$" SHA256SUMS | sha256sum -c - >/dev/null || { echo "The download is damaged. Nothing was changed." >&2; exit 1; }
install -m 755 "$file" "$program"

cat > "$unit" <<UNIT
[Unit]
Description=RustyDo relay
After=network-online.target
Wants=network-online.target

[Service]
ExecStart=$program --port $port --data /var/lib/rustydo-relay
DynamicUser=yes
StateDirectory=rustydo-relay
StateDirectoryMode=0700
Restart=always
RestartSec=3
NoNewPrivileges=yes
ProtectSystem=strict
ProtectHome=yes
PrivateTmp=yes
PrivateDevices=yes
CapabilityBoundingSet=
RestrictAddressFamilies=AF_INET AF_INET6
MemoryMax=128M
LimitNOFILE=2048

[Install]
WantedBy=multi-user.target
UNIT
systemctl daemon-reload
systemctl enable rustydo-relay >/dev/null 2>&1
systemctl restart rustydo-relay
n=0
until [ -s /var/lib/rustydo-relay/key ]; do
	n=$((n + 1))
	[ "$n" -lt 20 ] || { echo "The relay did not start. See: journalctl -u rustydo-relay" >&2; exit 1; }
	sleep 0.5
done
echo "The relay runs. Open port $port (TCP) in the firewall of the server and of its provider."
echo
echo "Paste this line into RustyDo on the Mac, Plugins > My server:"
echo
"$program" line --port "$port" --data /var/lib/rustydo-relay
