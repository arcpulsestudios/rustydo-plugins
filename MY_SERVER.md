# Your phone and your Mac through your own server

With the plugin **My server**, the RustyDo app on your phone reaches your Mac from anywhere, without a VPN. You need a small Linux server with a public address. Everybody else can use Tailscale, which RustyDo offers by itself.

The server only passes bytes on. They are encrypted between the phone and the Mac, with a certificate the phone got from the pairing code, so the server cannot read or change them.

## Set it up

1. On the server:

   ```bash
   curl -fsSLO https://raw.githubusercontent.com/arcpulsestudios/rustydo-plugins/main/install-relay.sh
   ```

   ```bash
   sudo sh install-relay.sh
   ```

2. Open port **47610 (TCP)** in the firewall. Many providers have a second firewall on their website.
3. The script prints a line that begins with `rustydo-relay://`. If it says `YOUR-SERVER`, put the public address or the domain of the server there.
4. On the Mac, open RustyDo > Plugins, install **My server**, paste the line and press Connect.
5. A phone that is already connected learns the new way by itself within seconds, while it can reach the Mac. For a new phone choose **Connect a phone** and scan the code once.

A domain or a certificate is not needed. Another port: `sudo sh install-relay.sh --port 443`.

## Keep the line private

The line holds the key of your relay. Whoever has it can use your server for their own Mac, but cannot get into yours: for that a phone has to be paired. For a new key, delete `/var/lib/rustydo-relay/key`, restart the service, and paste the new line on the Mac. Phones learn the change at home.

Print it again:

```bash
sudo rustydo-relay line
```

If you chose another port, add `--port` with it.

## Update and remove

Run the script again to update; the key stays. To remove it:

```bash
sudo sh install-relay.sh --remove
```

## Without the script

Download `rustydo-relay-linux-x64` or `rustydo-relay-linux-arm64` and `SHA256SUMS` from the [relay release](https://github.com/arcpulsestudios/rustydo-plugins/releases/tag/relay), check the file, make it executable and run it as a normal user. `--help` shows the options. It needs no database and writes nothing but its key.

## What the server sees

When a phone and a Mac are connected, from which addresses, and how much is sent. The relay does not write any of it down. It takes up to 400 connections at a time.

## If it does not connect

| RustyDo says | Look at |
|---|---|
| does not answer | Is port 47610 open in both firewalls? Does `systemctl status rustydo-relay` say running? |
| does not know this key | The line is from another server or an old key. Copy the whole line again |
| something else answers | Another program uses this port. Choose another one |
