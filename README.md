# Personal Linux Fleet

I value simplicity and minimalism. Even as a computer scientist, I use as little software as possible. I want my operating system to be lightweight, performant, and free from telemetry and spyware. Full configurability and complete control over my system are essential to me. Therefore, I exclusively use [Arch Linux](https://archlinux.org/).

The base install is managed by [`install.sh`](install.sh), and I have a [`just` command](justfile) for each of my device setups. Any and all manual steps are documented below.

## Pre-installation

1. Flash the [Arch Linux ISO](https://www.archlinux.org/download/) to a USB drive.

2. Insert the USB drive into the computer and temporarily boot into it via the BIOS boot menu.

3. Enter the Arch Linux live environment.

4. If using a wireless network, connect to it over WiFi. The install script falls back to `iwctl` if it cannot reach a network, so connect beforehand:

   List available devices:

   ```bash
   iwctl device list
   ```

   Scan for available networks:

   ```bash
   iwctl station <device> scan
   ```

   List available networks:

   ```bash
   iwctl station <device> get-networks
   ```

   Connect to the network:

   ```bash
   iwctl --passphrase <password> station <device> connect <network>
   ```

   Test the connection:

   ```bash
   ping archlinux.org
   ```

## Installation

5. Fetch the install script:

   ```bash
   curl -O https://raw.githubusercontent.com/dan-smith-tech/rig/main/install.sh
   ```

6. Make the script executable:

   ```bash
   chmod +x install.sh
   ```

7. Run the install and follow the prompts:

   ```bash
   ./install.sh
   ```

8. Reboot the device.

## Post-installation

9. Log in and, if using a wireless network, connect to it over WiFi:

   ```bash
   nmcli device wifi connect <network> --ask
   ```

10. Clone this repo:

    ```bash
    git clone https://github.com/dan-smith-tech/rig.git
    ```

11. Run the setup for the relevant device:

    ```bash
    just <device>
    ```

12. Reboot the device.

## Manual Steps

### Plasma

1. Open **System Settings** and configure:

   1. Global Theme Colours, Icons, Login Screen
   1. Keyboard -> Virtual Keyboard -> Plasma Keyboard
   1. Display & Monitor -> HDR
   1. Wallpaper (plus Layout set to `Desktop`)
   1. Screen Locking
   1. Power Management
   1. Users
   1. Session

2. Right click on the Panel and select `Panel Configuration` to set up and manage the applets on the bar.

3. Right click on the Panel and select `Add or Manage Widgets...`, then select and remove the KDE Logo, Task Manager, Pager, and replace the Peek with a Margins Separator.

4. Press `Meta + T` to configure the window layout settings.

5. Create shortcuts:

   1. Plasma Workspace: `Meta`

### Brave

1. Install the Proton Pass extension.

1. Sync settings at brave://settings/braveSync/setup.

1. Open brave://settings and configure:

   1. Get started:
      1. On startup
      1. Customise new tab page
   1. Appearance
   1. Content:
      1. Containers
   1. Shields
      1. Forget me
      1. Content filtering
      1. Social media blocking
   1. Privacy and security
      1. Data collection
   1. Leo
   1. Autofill and passwords
   1. Downloads
   1. System:
      1. Show full-screen reminder to press Esc on exit
      1. Memory saver

1. Customise the toolbar icons.

### GitHub

1. Copy public key:
   ```bash
   wl-copy < ~/.ssh/id_ed25519.pub
   ```
1. Open [GitHub Settings -> SSH and GPG keys](https://github.com/settings/keys)
1. Select `New SSH key`, paste the content, and save.
1. Switch this repository to the SSH remote:
   ```bash
   git remote set-url origin git@github.com:dan-smith-tech/rig.git
   ```

### Zed

#### Context7

1. Open **Settings** -> **AI** -> **MCP Servers** and select the sign-in link for `context7`. Zed opens a browser.

1. Sign in with GitHub and authorise Context7.

1. Back in Zed, `context7` should show as active and its tools available to the agent.

When the token expires, the server shows as offline and its tools stop working. Repeat the steps above to re-authenticate.

#### RTK

1. After a few days of usage check the token savings:

   ```bash
   rtk gain
   ```

### Steam

1. Add the following Gamescope settings to launch settings:

   ```bash
   gamescope -W 3440 -H 1440 -r 144 --hdr-enabled --fullscreen --force-grab-cursor -- env DXVK_HDR=1 %command% --launcher-skip
   ```

### SSH

The pc's IP `192.168.1.15` is reserved in the router for its MAC (`10:7c:61:3e:15:f7`), so it is reachable from any VPN client (the tunnel routes `192.168.1.0/24`).

#### Client

1. Add a host entry to `~/.ssh/config` (using the server's LAN IP - find it on the server with `ip a`):

   ```ssh-config
   Host homelab
       HostName 192.168.x.x
       User dan
       IdentityFile ~/.ssh/id_ed25519

   Host pc
       HostName 192.168.1.15
       User dan
       IdentityFile ~/.ssh/id_ed25519
   ```

2. On the client, the first connection to each destination (the homelab and the pc) installs your public key on that machine; enter its password when prompted:

   ```bash
   ssh-copy-id homelab
   ssh-copy-id pc
   ```

3. On the client, test key-based login to each destination:

   ```bash
   ssh homelab
   ssh pc
   ```

4. Once key-based login works, disable password authentication on that machine (re-run on the homelab and the pc):

   ```bash
   cat <<'EOF' | sudo tee /etc/ssh/sshd_config.d/10-no-password.conf > /dev/null
   PasswordAuthentication no
   EOF
   sudo systemctl reload sshd
   ```

   > Verify from the client that password login is now refused (keep the key-based session open):
   >
   > ```bash
   > ssh -o PubkeyAuthentication=no <host>
   > ```
   >
   > It should fail immediately with `Permission denied (publickey)` rather than prompting for a password.

### VPN

#### Router

1. **Disable CGN**: A dedicated public IP is required. Disable "Carrier-Grade NAT" or "Large Scale NAT" in the router settings.
2. **Static IP or DynDNS**:
   - If a static public IP is available, use it directly as the client endpoint.
   - Otherwise, set up DynDNS (No-IP) to give the changing public IP a stable hostname:
     - Create a free account at [No-IP](https://www.noip.com).
     - Add a hostname record (e.g., `myhomelab.ddns.net`) and **enable Dynamic DNS**.
     - In the router's DynDNS tab, set service to No-IP and enter the hostname, username, and password.
3. **Port Forwarding**: Assign a static LAN IP to the homelab server, then add a NAT/PAT rule to the router:
   - Internal/External Port: `51820`
   - Protocol: `UDP`
   - Target: Server static LAN IP

#### Keys

1. Generate a keypair on both the server and the client:

   ```bash
   umask 077
   wg genkey > ~/.wg-private.key
   wg pubkey < ~/.wg-private.key > ~/.wg-public.key
   ```

#### Server

1. Create `/etc/wireguard/wg0.conf`:

   ```ini
   [Interface]
   Address = 192.168.2.1/24
   ListenPort = 51820
   PrivateKey = <contents of server ~/.wg-private.key>

   [Peer]
   PublicKey = <contents of client ~/.wg-public.key>
   AllowedIPs = 192.168.2.2/32
   ```

   Add a separate `[Peer]` block for each client, with `AllowedIPs` set to that client's tunnel address.

2. Start the interface, and enable IP forwarding so LAN devices can reply to tunnel traffic:

   ```bash
   sudo wg-quick up wg0
   sudo systemctl enable wg-quick@wg0
   echo "net.ipv4.ip_forward=1" | sudo tee -a /etc/sysctl.d/99-wireguard.conf
   sudo sysctl -p /etc/sysctl.d/99-wireguard.conf
   ```

3. Persist the NAT rules for the `br0` bridge across reboots:

   ```bash
   cat <<'EOF' | sudo tee /etc/nftables.conf > /dev/null
   table ip nat {
       chain postrouting {
           type nat hook postrouting priority srcnat; policy accept;
           oifname "br0" masquerade
       }
   }
   EOF
   sudo systemctl enable --now nftables
   ```

#### Client

1. Create `/etc/wireguard/wg0.conf`:

   ```ini
   [Interface]
   Address = 192.168.2.2/24
   PrivateKey = <contents of client ~/.wg-private.key>

   [Peer]
   PublicKey = <contents of server ~/.wg-public.key>
   Endpoint = <no-ip-hostname-or-static-public-ip>:51820
   AllowedIPs = 192.168.2.1/32, 192.168.1.0/24
   ```

   The last octet of the client `Address` (`.2`) is its index within the `192.168.2.0/24` subnet — `.2` for the first client, `.3` for the second, and so on.

2. Connect to the tunnel

   ```bash
   sudo wg-quick up wg0
   sudo systemctl enable wg-quick@wg0
   ```

#### Test

1. From a remote client, verify tunnel and LAN access:

   ```bash
   ping 192.168.2.1
   curl http://192.168.1.21:8123
   ```

### Wake-on-LAN

1. Enable in BIOS (Advanced -> APM Configuration -> Power On by PCI-E).
2. Find the MAC address to use:

   ```bash
   ip link show
   ```

### HTPC

The homelab doubles as the HTPC. Plasma is not started at boot. Home Assistant starts it over SSH when an app is chosen, and the app opens fullscreen. Choosing `off` stops the session. Browser apps open in Brave; `Steam` streams the pc's display (see below).

#### Home Assistant SSH key

1. In the Home Assistant VS Code add-on, open a terminal and generate a key into the config folder so it survives updates:

   ```bash
   mkdir -p /config/.ssh
   ssh-keygen -t ed25519 -N "" -C homeassistant -f /config/.ssh/id_ed25519
   cat /config/.ssh/id_ed25519.pub
   ```

2. Copy the public key output.

3. On the homelab, add it to `~/.ssh/authorized_keys`, prefixed so the key can only run `htpc-launch`:

   ```bash
   restrict,command="/usr/local/bin/htpc-launch" ssh-ed25519 AAAA... homeassistant
   ```

4. Reserve the homelab's IP address in the router, as the Home Assistant config below uses it.

5. Test from the Home Assistant terminal, using the homelab's LAN address (find it with `ip -4 addr show br0`):

   ```bash
   ssh -i /config/.ssh/id_ed25519 dan@192.168.1.20 https://www.youtube.com/tv
   ssh -i /config/.ssh/id_ed25519 dan@192.168.1.20 off
   ```

Accept the host key on the first connection. The first command should start Plasma and Brave on the TV, and the second should stop them.

#### Home Assistant config

1. Add the shell command to `configuration.yaml`, then check the configuration and restart. This step has no UI equivalent:

   ```yaml
   shell_command:
     htpc_launch: "ssh -i /config/.ssh/id_ed25519 -o UserKnownHostsFile=/config/.ssh/known_hosts -o StrictHostKeyChecking=accept-new dan@192.168.1.20 '{{ app }}'"
   ```

2. Create the dropdown: Settings -> Devices & services -> Helpers -> Create helper -> Dropdown.

   1. Name: `HTPC app`
   1. Options: `Off`, `YouTube`, `Netflix`, `Prime`, `Steam`
   1. Icon: `mdi:television`

   This creates `input_select.htpc_app`.

3. Create the `HTPC app changed` automation (Settings -> Automations & scenes). It runs when `input_select.htpc_app` changes and does three things:

   1. Toggles the TV power (`script.toggle_tv_power`) when the choice and `input_boolean.is_tv_on` disagree: an app picked while the TV is off, or `Off` picked while the TV is on.
   2. Sends the URL to the HTPC via `shell_command.htpc_launch`, looked up in a `url_map` automation variable keyed by the dropdown option: `YouTube: https://www.youtube.com/tv`, `Netflix: https://www.netflix.com`, `Prime: https://www.primevideo.com`, `Steam: steam`. `Off` is not in the map, so the lookup falls back to `off` and the HTPC stops. The keys must match the option values exactly, case included. The `Steam` value is not a URL; `htpc-launch` handles it as a special app.
   3. Notifies the phone to launch the matching app: YouTube ReVanced for YouTube, KDE Connect for Netflix and Prime.

4. Add the `HTPC app` dropdown to a dashboard. In other automations, set it with the `input_select.select_option` action.

#### Plasma

1. Choose `YouTube` in the `HTPC app` dropdown, plug in a keyboard, and open **System Settings** to configure:

1. Screen Locking (disable)
1. Power Management (never sleep, never turn off the screen)
1. Display and Monitor (check the TV resolution and scale)

#### KDE Connect

Use the phone as a mouse and keyboard to drive the HTPC. `kdeconnect` is installed and its daemon auto-starts with the Plasma session, so it only needs the session running.

1. Install the [KDE Connect](https://kdeconnect.kde.org/) app on the phone, enable it, and make sure the phone and HTPC share a network.
2. Start the HTPC session (pick any app in the `HTPC app` dropdown) and, for this one-time pairing, plug in a keyboard.
3. From the phone, request pairing with the HTPC and then mouse and keyboard, and accept the prompts on the HTPC itself.

#### YouTube pairing

1. Choose `YouTube` in the `HTPC app` dropdown.
2. With a keyboard (or KDE Connect), open Settings in the YouTube TV interface and choose `Link with TV code`.
3. In the YouTube phone app, go to Settings -> Watch on TV -> Enter TV code.
4. The pairing lives in `~/.config/brave-htpc`, so it only needs doing once.

#### Steam

`Steam` is not a browser app. The games run on the pc (novigrad), and the homelab streams the pc's display to the TV: Moonlight on the homelab, paired with Sunshine on the pc. `moonlight-qt` and `sunshine` are installed from the justfile. Pair once on first use: Sunshine shows a PIN that you enter in the Moonlight client; the pairing then persists in `~/.config/sunshine` on the pc and `~/.config/Moonlight Game Streaming Project` on the homelab.

Sunshine does not start on boot. To start streaming:

1. On the pc, set the monitor to 16:9 (1920x1080) and turn HDR off, as the TV is SDR. 1920x1080 is used for streaming because the panel/driver rejects 2560x1440.
2. Choose `Steam` in the dropdown. The homelab starts (or restarts) its Plasma session (so the stream starts fresh) and `htpc-session` runs `moonlight stream` on the `Steam` app at 1080p60. It simply waits until the pc is ready.
3. On the pc, open the **Sunshine** app, which starts the Sunshine user service. Moonlight connects and the stream begins. Sunshine opens Steam Big Picture when the stream starts and closes it when the stream ends.

When done, choose `Off` in the dropdown to stop the stream, then restore the monitor to the 21:9 desktop (3440x1440) and turn HDR back on.

Sunshine keeps running on the pc after the stream ends; stop it with `systemctl --user stop app-dev.lizardbyte.app.Sunshine` if you want.

Nothing on the pc is automated in this flow; the display is set manually. The `Steam` cases in `htpc-launch` and `htpc-session` are generated on the homelab by `_homelab` in the justfile.

#### Adding an app

This flow is for URL apps; `Steam` is a special app handled by `htpc-launch`.

1. Add the name to the `input_select` options in Home Assistant.
2. Add `Name: https://...` to the `url_map` in the HTPC automation.
3. Optionally, add a `choose` branch in the automation so the phone launches the matching app.
4. Only if the app needs special browser flags: add a `case` in `htpc-session` inside the justfile.
