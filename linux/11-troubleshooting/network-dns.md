# Network & DNS Problems

Work **bottom-up**:

| Layer | Test | Failure means |
|-------|------|---------------|
| Link | `ip link`, `ethtool eth0` | Cable/NIC/VM NIC down |
| IP | `ip -br a` | No address (DHCP/static misconfig) |
| Gateway | `ping $(ip r \| awk '/default/{print $3}')` | LAN/VLAN/switch issue |
| Internet | `ping 1.1.1.1` | Routing/ISP/firewall |
| DNS | `dig example.com`, `resolvectl query example.com` | Resolver problem |
| App | `curl -v https://example.com` | TLS/proxy/app problem |

**Pings by IP work but names fail → DNS.**
```bash
cat /etc/resolv.conf ; resolvectl status
dig @1.1.1.1 example.com          # bypass local resolver
sudo resolvectl flush-caches
```
**Works by IP, slow connect →** IPv6 timeout or reverse DNS: `curl -4 ...`, `ssh -v`.

**Intermittent drops:** `mtr -rwc 50 host`, check MTU (`ping -M do -s 1472 host`), duplex, `ip -s link` error counters.

**Port not reachable:**
```bash
ss -tlnp | grep :PORT        # is it listening, on which address?
sudo ufw status ; sudo iptables -S ; sudo nft list ruleset
nc -zv host PORT             # from the client
```
Use [`../03-networking/scripts/net-diagnose.sh`](../03-networking/scripts/net-diagnose.sh) to automate this.
