#!/usr/bin/env bash
# Genera los assets de marca de Pedimany a partir de los SVG fuente.
# Requiere Google Chrome/Chromium (rasterizado antialias fiable) e ImageMagick.
set -euo pipefail

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd -- "${script_dir}/.." && pwd)"

source_dir="${repo_root}/assets/brand/source"
brand_dir="${repo_root}/assets/brand"
android_res="${repo_root}/android/app/src/main/res"
ios_icons="${repo_root}/ios/Runner/Assets.xcassets/AppIcon.appiconset"

chrome_bin=""
for candidate in google-chrome chromium chromium-browser; do
  if command -v "${candidate}" >/dev/null 2>&1; then
    chrome_bin="$(command -v "${candidate}")"
    break
  fi
done
if [[ -z "${chrome_bin}" ]]; then
  echo "No se encontró Google Chrome ni Chromium para rasterizar los SVG." >&2
  exit 1
fi
if ! command -v magick >/dev/null 2>&1; then
  echo "No se encontró ImageMagick (magick)." >&2
  exit 1
fi

tmp_base="/tmp/opencode"
if [[ ! -d "${tmp_base}" ]]; then
  tmp_base="${TMPDIR:-/tmp}"
fi
tmp_dir="$(mktemp -d "${tmp_base}/pedimany-brand.XXXXXX")"
trap 'rm -rf "${tmp_dir}"' EXIT
profile_dir="${tmp_dir}/chrome-profile"
mkdir -p "${profile_dir}" "${brand_dir}"

# Rasteriza un SVG fuente al tamaño exacto indicado con fondo transparente.
render_svg() {
  local svg_path="$1"
  local output_path="$2"
  local size="$3"
  "${chrome_bin}" \
    --headless \
    --disable-gpu \
    --hide-scrollbars \
    --force-device-scale-factor=1 \
    --user-data-dir="${profile_dir}" \
    --default-background-color=00000000 \
    --window-size="${size},${size}" \
    --screenshot="${output_path}" \
    "file://${svg_path}" >/dev/null 2>&1
}

render_svg "${source_dir}/pedimany-logo.svg" "${tmp_dir}/logo.png" 512
magick "${tmp_dir}/logo.png" -strip "PNG32:${brand_dir}/pedimany-logo.png"

render_svg "${source_dir}/pedimany-logo-dark.svg" "${tmp_dir}/logo-dark.png" 512
magick "${tmp_dir}/logo-dark.png" -strip "PNG32:${brand_dir}/pedimany-logo-dark.png"

render_svg "${source_dir}/pedimany-icon.svg" "${tmp_dir}/icon.png" 1024
magick "${tmp_dir}/icon.png" -background white -alpha remove -alpha off \
  -strip "PNG24:${brand_dir}/pedimany-icon.png"

while read -r density size; do
  magick "${brand_dir}/pedimany-icon.png" -resize "${size}x${size}" \
    -strip "PNG24:${android_res}/mipmap-${density}/ic_launcher.png"
done <<'ANDROID_SIZES'
mdpi 48
hdpi 72
xhdpi 96
xxhdpi 144
xxxhdpi 192
ANDROID_SIZES

while read -r filename size; do
  magick "${brand_dir}/pedimany-icon.png" -resize "${size}x${size}" \
    -strip "PNG24:${ios_icons}/${filename}"
done <<'IOS_SIZES'
Icon-App-20x20@1x.png 20
Icon-App-20x20@2x.png 40
Icon-App-20x20@3x.png 60
Icon-App-29x29@1x.png 29
Icon-App-29x29@2x.png 58
Icon-App-29x29@3x.png 87
Icon-App-40x40@1x.png 40
Icon-App-40x40@2x.png 80
Icon-App-40x40@3x.png 120
Icon-App-60x60@2x.png 120
Icon-App-60x60@3x.png 180
Icon-App-76x76@1x.png 76
Icon-App-76x76@2x.png 152
Icon-App-83.5x83.5@2x.png 167
Icon-App-1024x1024@1x.png 1024
IOS_SIZES

echo "Assets de marca de Pedimany generados correctamente."
