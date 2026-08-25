#!/bin/bash
set -e

FTP_PASS="$(cat /run/secrets/ftp_password)"

# Create FTP user if it doesn't exist
if ! id "${FTP_USER}" &>/dev/null; then
	echo "[inception] Creating FTP user: ${FTP_USER}"
	useradd -m -d /var/www/html -s /usr/sbin/nologin "${FTP_USER}"
	echo "${FTP_USER}:${FTP_PASS}" | chpasswd
	chown -R "${FTP_USER}:${FTP_USER}" /var/www/html 2>/dev/null || true
fi

# Create vsftpd config
mkdir -p /var/run/vsftpd/empty

cat > /etc/vsftpd.conf <<EOF
# General
listen=YES
listen_ipv6=NO
anonymous_enable=NO
local_enable=YES
write_enable=YES
local_umask=022
dirmessage_enable=YES

# Security
chroot_local_user=YES
allow_writeable_chroot=YES
secure_chroot_dir=/var/run/vsftpd/empty

# Passive mode
pasv_enable=YES
pasv_min_port=21100
pasv_max_port=21110
pasv_address=0.0.0.0

# Logging
xferlog_enable=YES
log_ftp_protocol=YES

# Run in foreground
background=NO

# User directory
local_root=/var/www/html
EOF

echo "[inception] Starting vsftpd..."
exec vsftpd /etc/vsftpd.conf
