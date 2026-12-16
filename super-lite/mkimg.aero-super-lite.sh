profile_aero_super_lite() {
  profile_standard
  title="Aero OS Super Lite"
  desc="A lightweight Alpine Linux desktop with the Aero Qt shell."
  profile_abbrev="aero"
  image_name="aero-os-super-lite"
  output_filename="Aero-OS-Super-Lite-${RELEASE}-x86_64.iso"
  arch="x86_64"
  output_format="iso"
  modloop_sign=no
  apkovl="aero-super-lite.apkovl.sh"
  apks="$apks $(tr '\n' ' ' < "${AERO_PACKAGES_FILE:-/work/super-lite/packages.txt}")"
}
