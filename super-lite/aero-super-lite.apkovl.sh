#!/bin/sh
set -eu
mkdir -p etc/local.d etc/runlevels/default etc/doas.d home/aero etc/xdg
if [ -f etc/inittab ]; then
  sed -i 's|^tty1::respawn:.*|tty1::respawn:/sbin/agetty --autologin aero --noclear 38400 tty1 linux|' etc/inittab
fi
if ! grep -q '^aero:' etc/passwd 2>/dev/null; then
  echo 'aero:x:1000:1000:Aero Live User:/home/aero:/bin/ash' >> etc/passwd
fi
if ! grep -q '^aero:' etc/group 2>/dev/null; then
  cat >> etc/group <<'GROUPS'
aero:x:1000:
wheel:x:10:aero
audio:x:18:aero
video:x:27:aero
input:x:97:aero
GROUPS
fi
if ! grep -q '^aero:' etc/shadow 2>/dev/null; then
  echo 'aero:!:0:0:99999:7:::' >> etc/shadow
fi
cat > home/aero/.profile <<'PROFILE'
if [ -z "${DISPLAY:-}" ] && [ "$(tty 2>/dev/null || true)" = "/dev/tty1" ]; then
  exec startx
fi
PROFILE
cat > home/aero/.xinitrc <<'XINIT'
#!/bin/sh
export QT_QPA_PLATFORM=xcb
openbox-session &
tint2 &
picom --config /etc/xdg/picom.conf >/tmp/aero-compositor.log 2>&1 &
exec /usr/local/bin/aero-shell
XINIT
chmod 0755 home/aero/.xinitrc
chown -R 1000:1000 home/aero 2>/dev/null || true
cat > etc/doas.d/doas.conf <<'DOAS'
permit persist :wheel
DOAS
chmod 0600 etc/doas.d/doas.conf
cat > etc/xdg/picom.conf <<'PICOM'
backend = "xrender";
vsync = false;
shadow = true;
shadow-radius = 12;
shadow-opacity = 0.35;
PICOM
for service in dbus elogind NetworkManager bluetooth; do
  if [ -e "etc/init.d/$service" ]; then
    ln -sf "/etc/init.d/$service" "etc/runlevels/default/$service"
  fi
done
if [ -n "${AERO_SHELL_BINARY:-}" ] && [ -s "$AERO_SHELL_BINARY" ]; then
  install -D -m 0755 "$AERO_SHELL_BINARY" usr/local/bin/aero-shell
else
  echo "AERO_SHELL_BINARY is missing; refusing to build an ISO without the Aero shell." >&2
  exit 1
fi
mkdir -p usr/share/xsessions
cat > usr/share/xsessions/aero.desktop <<'DESKTOP'
[Desktop Entry]
Name=Aero Desktop
Comment=Aero OS Super Lite desktop
Exec=/usr/local/bin/aero-shell
Type=Application
DESKTOP
