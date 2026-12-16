#!/bin/sh
set -eu
mkdir -p etc/local.d etc/runlevels/default etc/doas.d etc/init.d home/aero etc/xdg
if [ -f etc/inittab ]; then
  sed -i 's|^tty1::respawn:.*|tty1::respawn:/sbin/agetty --autologin aero --noclear 38400 tty1 linux|' etc/inittab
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
cat > etc/init.d/aero-user <<'SERVICE'
#!/sbin/openrc-run
description="Create the Aero live desktop account"
depend() { before local; }
start() {
  ebegin "Preparing Aero live user"
  if ! id aero >/dev/null 2>&1; then adduser -D -u 1000 -G wheel -s /bin/ash aero; fi
  for group in audio video input; do addgroup aero "$group" 2>/dev/null || true; done
  mkdir -p /home/aero
  chown -R aero:aero /home/aero
  eend 0
}
SERVICE
chmod 0755 etc/init.d/aero-user
ln -sf /etc/init.d/aero-user etc/runlevels/default/aero-user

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
