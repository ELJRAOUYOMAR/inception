#!/bin/bash
set -e

FTP_PASS="$(cat /run/secrets/ftp_password)"

# create ftp user if it doesn't exist
if ! id "${FTP_USER}" &>/dev/null; then
    echo "[inception] Creating FTP user: ${FTP_USER}"
    # -m -> create home directory
    # -d /var/www/html -> set home directory to /var/www/html
    # -s /usr/sbin/nologin -> set shell to nologin(prevent shell login)
    # Allow nologin shell for PAM (pam_shells.so in /etc/pam.d/vsftpd
    # rejects login for any user whose shell isn't listed here)
    grep -qxF '/usr/sbin/nologin' /etc/shells || echo '/usr/sbin/nologin' >> /etc/shells

    useradd -m -d /var/www/html -s /usr/sbin/nologin "${FTP_USER}"
    # set password for ftp user
    echo "${FTP_USER}:${FTP_PASS}" | chpasswd
    # set ownership of /var/www/html to ftp user 
    chown -R "${FTP_USER}:${FTP_USER}" /var/www/html 2>/dev/null || true
fi  

# create vsftpd config
mkdir -p /var/run/vsftpd/empty

cat > /etc/vsftpd.conf <<EOF
# General
listen=YES
listen_ipv6=NO
anonymous_enable=NO
# Enable local users to log in
local_enable=YES
# Enable write permissions for local users
write_enable=YES
# Set default permissions for uploaded files
local_umask=022
# Enable directory messages(shows a welcome message when entering directories)
dirmessage_enable=YES

# Security
# 
chroot_local_user=YES
allow_writeable_chroot=YES
secure_chroot_dir=/var/run/vsftpd/empty

# Passive mode
pasv_enable=YES
pasv_min_port=21100
pasv_max_port=21110
pasv_address=0.0.0.0

# Logging
# This enables FTP transfer logging, useful for debugging.
xferlog_enable=YES
log_ftp_protocol=YES

# Run in foreground
background=NO

# User directory
local_root=/var/www/html
EOF

echo "[inception] Starting vsftpd..."
# Run vsftpd in the foreground with the specified configuration file, exec replaces the shell process with vsftpd
exec vsftpd /etc/vsftpd.conf