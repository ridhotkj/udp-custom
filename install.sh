#!/bin/bash
# Update & Install dependency tanpa lolcat
apt update -y
apt upgrade -y
apt --fix-broken install -y
apt install figlet neofetch screenfetch unzip wget -y

# Matikan systemd-resolved agar Port 53 bisa dipakai UDP-Custom
echo "Stopping systemd-resolved..."
systemctl stop systemd-resolved
systemctl disable systemd-resolved
service systemd-resolved stop
# Hapus atau backup resolv.conf agar tidak bentrok
rm /etc/resolv.conf
echo "nameserver 8.8.8.8" > /etc/resolv.conf
echo "nameserver 8.8.4.4" > /etc/resolv.conf

cd
rm -rf /root/udp
mkdir -p /root/udp

# Banner tanpa lolcat
clear
echo "          ░█▀▀▀█ ░█▀▀▀█ ░█─── ─█▀▀█ ░█▀▀█   ░█─░█ ░█▀▀▄ ░█▀▀█ "
echo "          ─▀▀▀▄▄ ─▀▀▀▄▄ ░█─── ░█▄▄█ ░█▀▀▄   ░█─░█ ░█─░█ ░█▄▄█ "
echo "          ░█▄▄▄█ ░█▄▄▄█ ░█▄▄█ ░█─░█ ░█▄▄█   ─▀▄▄▀ ░█▄▄▀ ░█─── "
echo ""
echo "          INSTALLING UDP-CUSTOM WITHOUT LOLCAT"
sleep 3

# Set Timezone
ln -fs /usr/share/zoneinfo/Asia/Jakarta /etc/localtime

# Install udp-custom
echo "Downloading udp-custom..."
wget "https://github.com/noobconner21/UDP-Custom-Script/raw/main/udp-custom-linux-amd64" -O /root/udp/udp-custom
chmod +x /root/udp/udp-custom

echo "Downloading default config..."
wget "https://raw.githubusercontent.com/noobconner21/UDP-Custom-Script/main/config.json" -O /root/udp/config.json
chmod 644 /root/udp/config.json

# Konfigurasi Systemd Service
if [ -z "$1" ]; then
cat <<EOF > /etc/systemd/system/udp-custom.service
[Unit]
Description=UDP Custom Service
After=network.target

[Service]
User=root
Type=simple
ExecStart=/root/udp/udp-custom server
WorkingDirectory=/root/udp/
Restart=always
RestartSec=2s

[Install]
WantedBy=default.target
EOF
else
cat <<EOF > /etc/systemd/system/udp-custom.service
[Unit]
Description=UDP Custom Service
After=network.target

[Service]
User=root
Type=simple
ExecStart=/root/udp/udp-custom server -exclude $1
WorkingDirectory=/root/udp/
Restart=always
RestartSec=2s

[Install]
WantedBy=default.target
EOF
fi

# Setup Menu & Tools
mkdir -p /etc/Sslablk
cd /etc/Sslablk
wget https://github.com/noobconner21/UDP-Custom-Script/raw/main/system.zip
unzip -o system.zip
cd /etc/Sslablk/system
mv menu /usr/local/bin
chmod +x *.sh
chmod +x /usr/local/bin/menu
cd /etc/Sslablk
rm system.zip

echo "UDP Install Script Finished"
echo "Starting service..."
systemctl daemon-reload
systemctl start udp-custom
systemctl enable udp-custom

echo "Script sukses diinstall. Sistem akan reboot dalam 5 detik."
sleep 5
reboot
