#!/bin/bash

#=================================================
# COMMON VARIABLES AND CUSTOM HELPERS
#=================================================

# The JVM router takes minutes to boot; harnesses and admins curl the
# console the moment the op returns. Wait for it (silent curl: stderr
# noise lands in the op log and trips CI's warning counter).
_i2pplus_wait_console() {
    local port="${1:-$port}"
    for _ in $(seq 1 60); do
        curl -fsS -o /dev/null -m 3 "http://127.0.0.1:$port/" 2>/dev/null && return 0
        sleep 5
    done
    ynh_die "I2P+ console did not come up on port $port within 5 minutes."
}

# Unpack the release deb fetched by ynh_setup_source (extract=false drops
# the raw $install_dir/i2pplus.deb) into the install dir as the I2P+ base.
_i2pplus_unpack_deb() {
    local tmp
    tmp=$(mktemp -d)
    dpkg-deb -x "$install_dir/i2pplus.deb" "$tmp"
    cp -a "$tmp/usr/share/i2p/." "$install_dir/"
    rm -rf "$tmp" "$install_dir/i2pplus.deb"
    chown -R "$app:$app" "$install_dir"
    # deb content arrives 755; CI fails any others-bit on $install_dir
    chmod -R o-rwx "$install_dir"
}
