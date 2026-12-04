# 🌐 Linux Networking

## Level: Beginner → Advanced

### Interfaces & addresses
```bash
ip -br a                      # brief address list
ip link show
ip route                      # routing table
ip neigh                      # ARP table
sudo ip addr add 192.168.1.50/24 dev eth0
sudo ip link set eth0 up
```
> `ifconfig`/`netstat`/`route` are legacy; use `ip` and `ss`.

### Connectivity tests
```bash
ping -c4 8.8.8.8
traceroute example.com        # or: tracepath / mtr example.com
curl -I https://example.com
curl -v telnet://host:22      # test TCP port
nc -zv host 80 443            # port check
```

### DNS
```bash
dig example.com +short
dig @1.1.1.1 example.com MX
nslookup example.com
resolvectl status             # systemd-resolved
cat /etc/resolv.conf
getent hosts example.com      # what the OS resolver returns
```

### Sockets & ports
```bash
ss -tulpn                     # listening TCP/UDP + process
ss -s                         # summary
sudo lsof -i :80
```

### Firewalls
```bash
# UFW (Ubuntu/Debian)
sudo ufw allow 22/tcp && sudo ufw enable && sudo ufw status verbose
# firewalld (RHEL/Rocky)
sudo firewall-cmd --add-service=http --permanent && sudo firewall-cmd --reload
# nftables
sudo nft list ruleset
```

### Static IP (Netplan example)
```yaml
# /etc/netplan/01-static.yaml
network:
  version: 2
  ethernets:
    eth0:
      addresses: [192.168.1.50/24]
      routes:
        - to: default
          via: 192.168.1.1
      nameservers:
        addresses: [1.1.1.1, 8.8.8.8]
```
`sudo netplan try` (safe rollback) then `sudo netplan apply`.

### Packet capture
```bash
sudo tcpdump -i eth0 port 80 -nn
sudo tcpdump -i any host 10.0.0.5 -w capture.pcap   # open in Wireshark
```

### Subnetting quick table
| CIDR | Netmask | Hosts |
|------|---------|-------|
| /24 | 255.255.255.0 | 254 |
| /25 | 255.255.255.128 | 126 |
| /26 | 255.255.255.192 | 62 |
| /27 | 255.255.255.224 | 30 |
| /30 | 255.255.255.252 | 2 |

### Scripts
- [`scripts/net-diagnose.sh`](scripts/net-diagnose.sh) - layered connectivity diagnosis
- [`scripts/port-check.sh`](scripts/port-check.sh) - check a list of host:port pairs
- [`scripts/ping-sweep.sh`](scripts/ping-sweep.sh) - find live hosts in your own subnet

> Only scan networks you own or have written permission to test.
