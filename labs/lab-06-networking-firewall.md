# Lab 06 - Networking & Firewall 🟡
**Time:** 60 min · **Needs:** Ubuntu VM(s)

## Steps
1. **Map the network:** `ip -br a`, `ip route`, `resolvectl status`, `ss -tulpn`.
2. **Run [`net-diagnose.sh`](../linux/03-networking/scripts/net-diagnose.sh)** and read each result.
3. **Static IP** with Netplan (see networking notes); use `netplan try`.
4. **Firewall:**
   ```bash
   sudo ufw default deny incoming && sudo ufw allow OpenSSH && sudo ufw allow 80/tcp && sudo ufw enable
   sudo apt install -y nginx
   ```
   From another machine: `nc -zv server 80` (open), `nc -zv server 8080` (blocked).
5. **Capture traffic:** `sudo tcpdump -i any port 80 -nn` while running `curl localhost`.
6. **DNS:** `dig +trace example.com`, edit `/etc/hosts` to override a name, test with `getent hosts`.
7. **Limit by source:** `sudo ufw allow from 10.0.0.0/24 to any port 22`.

## Verify
Only ports 22/80 reachable; tcpdump shows the HTTP request/response.

## Challenge
Create two network namespaces and connect them with a veth pair:
```bash
sudo ip netns add a ; sudo ip netns add b
sudo ip link add va type veth peer name vb
sudo ip link set va netns a ; sudo ip link set vb netns b
sudo ip -n a addr add 10.9.0.1/24 dev va ; sudo ip -n b addr add 10.9.0.2/24 dev vb
sudo ip -n a link set va up ; sudo ip -n b link set vb up
sudo ip netns exec a ping -c2 10.9.0.2
```
