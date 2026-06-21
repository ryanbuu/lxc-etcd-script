# lxc-etcd

Community-Scripts style LXC scripts for installing etcd on Proxmox VE.

This follows the ProxmoxVED script split:

- `ct/etcd.sh` runs on the Proxmox host and creates the LXC.
- `install/etcd-install.sh` runs inside the container and installs/configures etcd.

## Usage

These files are intended to live in a ProxmoxVED-compatible repository layout. For fork testing, put them under `ct/` and `install/` in a ProxmoxVED fork, push the branch, then run from the raw URL for that fork.

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/<user>/ProxmoxVED/<branch>/ct/etcd.sh)"
```

If you use a fork or another ProxmoxVED-compatible base URL, set `COMMUNITY_SCRIPTS_URL` so `build.func` can fetch the matching `misc/` and `install/` files:

```bash
COMMUNITY_SCRIPTS_URL="https://raw.githubusercontent.com/<user>/ProxmoxVED/<branch>" \
bash -c "$(curl -fsSL https://raw.githubusercontent.com/<user>/ProxmoxVED/<branch>/ct/etcd.sh)"
```

## Optional Multi-Node Bootstrap

Single-node is the default. For a multi-node cluster, create each LXC with a static IP and pass the etcd cluster variables for that node.

Example for node `etcd1`:

```bash
ETCD_NAME="etcd1" \
ETCD_INITIAL_CLUSTER="etcd1=http://10.0.0.11:2380,etcd2=http://10.0.0.12:2380,etcd3=http://10.0.0.13:2380" \
ETCD_INITIAL_ADVERTISE_PEER_URLS="http://10.0.0.11:2380" \
ETCD_ADVERTISE_CLIENT_URLS="http://10.0.0.11:2379" \
COMMUNITY_SCRIPTS_URL="https://raw.githubusercontent.com/<user>/ProxmoxVED/<branch>" \
bash -c "$(curl -fsSL https://raw.githubusercontent.com/<user>/ProxmoxVED/<branch>/ct/etcd.sh)"
```

Repeat with the corresponding `ETCD_NAME`, peer URL, and client URL for `etcd2` and `etcd3`.

Supported optional variables:

- `ETCD_NAME`
- `ETCD_LISTEN_CLIENT_URLS`
- `ETCD_ADVERTISE_CLIENT_URLS`
- `ETCD_LISTEN_PEER_URLS`
- `ETCD_INITIAL_ADVERTISE_PEER_URLS`
- `ETCD_INITIAL_CLUSTER`
- `ETCD_INITIAL_CLUSTER_STATE`
- `ETCD_INITIAL_CLUSTER_TOKEN`
- `ETCDCTL_ENDPOINTS`

The install script writes `/etc/default/etcd`, stores data in `/var/lib/etcd`, and exposes `/usr/local/bin/etcd`, `/usr/local/bin/etcdctl`, and `/usr/local/bin/etcdutl`.
