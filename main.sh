apt install -y hostapd dnsmasq wireless-tools iw isc-dhcp-server wvdial > /dev/null 2>&1


systemctl stop wpa_supplicant
systemctl stop NetworkManager

cat <<EOF > /etc/dnsmasq.conf
log-facility=/var/log/dnsmasq.log
interface=wlan0
dhcp-range=10.15.0.10,10.15.0.250,12h
dhcp-option=3,10.15.0.1
dhcp-option=6,10.15.0.1
log-queries
EOF

ip link set wlan0 down
ifconfig wlan0 up
ifconfig wlan0 10.15.0.1/24

iptables -t nat -F
iptables -F
iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE
iptables -A FORWARD -i wlan0 -o eth0 -j ACCEPT
echo '1' > /proc/sys/net/ipv4/ip_forward

# cat <<EOF > /etc/dhcp/dhcps.conf


cat <<EOF > /etc/hostapd/hostapd.conf
interface=wlan0
driver=nl80211
channel=3
hw_mode=g

ssid=OrangeAp
wpa=1
wpa_key_mgmt=WPA-PSK
wpa_passphrase=susibaka
wpa_pairwise=TKIP

ieee80211n=0
wmm_enabled=0

EOF

systemctl start hostapd
systemctl start dnsmasq

hostapd -dd /etc/hostapd/hostapd.conf > /var/log/hostapd.log 2>&1 &

