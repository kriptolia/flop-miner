#!/usr/bin/env bash
# Gets a fresh Ubuntu 24.04 NVIDIA VM ready for FLOP's official Testnet installer (miner-pack-testnet-20261227-v0.1.891):
# checks the host, installs the NVIDIA driver and Docker where they are missing, puts the models on an extra disk,
# downloads and verifies the pack, sets it to Qwen3-14B with the values FLOP publishes in releases.json, and fetches the
# images and the model beforehand. It creates no account, signs nothing and asks for no sponsorship: FLOP's own install.sh
# does that, when you run `sudo miner-install`.
# It also leaves four short commands: miner-install, miner-check, miner-backup and miner-set (Turkish: miner-kur,
# miner-kontrol, miner-yedek and miner-ayar).
#   sudo bash flop-miner-setup.sh <DNS name> en            messages and commands in English
#   sudo bash flop-miner-setup.sh <DNS name>               the same in Turkish
# Run it again after an interruption: what is already done is skipped.
set -euo pipefail
umask 022

PACK_URL="${PACK_URL:-https://flop.network/releases/cli/miner-pack-testnet-20261227-v0.1.891/flop-miner-pack-public-testnet.tar.gz}"
PACK_SHA="${PACK_SHA:-0e144340369a883c66a59c1cee1d997a7f32408ffa9b68930ad71d1ecba1cd8a}"
RELEASES_URL="${RELEASES_URL:-https://flop.network/releases.json}"
MODEL_HASH="${MODEL_HASH:-0x4f8fcb1427199f8eaeaab751b6df123366a5792d021a695223c2c78e9e2634ce}" # Qwen/Qwen3-14B, BF16
MODEL_SLUG="${MODEL_SLUG:-qwen/qwen3-14b}"
# Weights (~28 GiB) and one full 40,960-token context (6.25 GiB of KV cache) at the backend's 90% of the card.
MODEL_MIB="${MODEL_MIB:-38912}"
MODEL_GIB="${MODEL_GIB:-60}" # room the models disk must have
WORK="${WORK:-/root/flop}"
HOME_DIR="${HOME_DIR:-/opt/flop-miner}"
DRIVER="${DRIVER:-nvidia-headless-580-server}" # Ubuntu's own package; FLOP's measurement needs CUDA 13, i.e. 580 or later
PACK="$WORK/flop-miner-pack"
BIN="${BIN:-/usr/local/bin}"

HOST="${1:-}"; LNG="${2:-tr}"
[ "$LNG" = en ] || LNG=tr
t() { if [ "$LNG" = en ]; then printf '%s' "$2"; else printf '%s' "$1"; fi; } # t <Turkish> <English>
say() { printf '\n\033[1m%s\033[0m\n' "$*"; }
ok() { printf '  ✓ %s\n' "$*"; }
die() { printf '\n\033[1m%s:\033[0m %s\n' "$(t DURDU STOPPED)" "$*" >&2; exit 1; }
ask() { local a; read -r -p "  $1 $(t '(e/h)' '(y/n)') " a </dev/tty; [[ "$a" = [eEyY]* ]]; }
at_least() { printf '%s\n' "$1" "$2" | sort -V -C; } # at_least <least> <what it is>
# A new machine updates itself first and holds the package lock: wait for it.
packages() {
  apt-get -o DPkg::Lock::Timeout=900 update -q >> "$WORK/setup.log" 2>&1 &&
    apt-get -o DPkg::Lock::Timeout=900 install -y -q "$@" >> "$WORK/setup.log" 2>&1 && return
  tail -n 6 "$WORK/setup.log" >&2; die "$(t 'Paketler kurulamadı' 'Packages could not be installed'): $*"
}
driver_works() { command -v nvidia-smi >/dev/null && nvidia-smi >/dev/null 2>&1; }
driver_version() { driver_works && nvidia-smi --query-gpu=driver_version --format=csv,noheader | head -n 1 | tr -d ' '; }

[[ "$HOST" =~ ^([a-z0-9]([a-z0-9-]*[a-z0-9])?\.)+[a-z]+$ ]] || die "$(t 'Alan adını da yaz' 'Add your DNS name'): sudo bash $(basename "$0") $(t my-miner.duckdns.org 'my-miner.duckdns.org en')"
[ "$(id -u)" = 0 ] || die "$(t 'Başına sudo ekle' 'Put sudo in front'): sudo bash $(basename "$0") $*"

say "1/7 $(t Makine Machine)"
. "${OS_RELEASE:-/etc/os-release}"
[ "$ID" = ubuntu ] && [ "$VERSION_ID" = 24.04 ] || die "$(t 'Ubuntu 24.04 gerekiyor, bu makine' 'Ubuntu 24.04 is needed, this machine has'): $PRETTY_NAME"
export DEBIAN_FRONTEND=noninteractive NEEDRESTART_MODE=a
install -d -m 700 "$WORK"
# Ubuntu's nightly update reloads systemd, and that takes the GPU away from running containers: the miner stops without
# saying so. --no-reload, because a reload here would do the same to a miner that already runs.
systemctl stop apt-daily.timer apt-daily-upgrade.timer >/dev/null 2>&1 || true
systemctl disable --no-reload apt-daily.timer apt-daily-upgrade.timer >/dev/null 2>&1 || true
ok "$(t "Ubuntu'nun otomatik güncellemesi kapatıldı" "Ubuntu's automatic updates are off")"
# An image that comes with an older driver: it goes, packages and all, before the new one is installed.
old="$(driver_version || true)"
if [ -n "$old" ] && ! at_least 580 "$old" && ! dpkg -s "$DRIVER" >/dev/null 2>&1; then
  echo "  $(t "Makinedeki NVIDIA sürücüsü $old; FLOP'un ölçümü 580 istiyor, eskisi kaldırılıyor..." "This machine has NVIDIA driver $old; FLOP's measurement needs 580, removing the old one...")"
  ! command -v nvidia-uninstall >/dev/null || nvidia-uninstall --silent >> "$WORK/setup.log" 2>&1 || true
  mapfile -t gone < <(dpkg-query -W -f='${db:Status-Status} ${Package}\n' | awk '$1 == "installed" && $2 ~ /nvidia|^cuda-drivers|^libxnvctrl/ && $2 !~ /container/ { print $2 }')
  [ ${#gone[@]} -eq 0 ] || apt-get -o DPkg::Lock::Timeout=900 purge -y -q --allow-change-held-packages "${gone[@]}" >> "$WORK/setup.log" 2>&1 ||
    { tail -n 6 "$WORK/setup.log" >&2; die "$(t 'Eski sürücü kaldırılamadı.' 'The old driver could not be removed.')"; }
  replaced=1
fi
if [ -n "${replaced:-}" ] || ! driver_works; then
  boot="$(cat "${BOOT_ID:-/proc/sys/kernel/random/boot_id}")"
  if ! dpkg -s "$DRIVER" >/dev/null 2>&1; then
    echo "  $(t 'NVIDIA sürücüsü kuruluyor (3-5 dakika)...' 'Installing the NVIDIA driver (3-5 minutes)...')"
    packages "linux-headers-$(uname -r)" "$DRIVER" "${DRIVER/headless/utils}"
  fi
  modprobe nvidia >/dev/null 2>&1 || true
  # The old driver stays loaded until a restart.
  if ! at_least 580 "$(driver_version || echo 0)"; then
    [ ! -f "$WORK/restarted" ] || [ "$(cat "$WORK/restarted")" = "$boot" ] || die "$(t 'NVIDIA sürücüsü yeniden başlatmadan sonra da çalışmıyor. Şu iki komutun çıktısını gönder' 'The NVIDIA driver does not work after the restart either. Send the output of these two commands'): dkms status; sudo dmesg | grep -i nvidia | tail"
    echo "$boot" > "$WORK/restarted"
    say "$(t 'Sürücü kuruldu, makine şimdi yeniden başlıyor. 1-2 dakika sonra yeniden bağlan ve aynı komutu çalıştır.' 'Driver installed, the machine restarts now. Connect again in 1-2 minutes and run the same command.')"
    systemctl reboot; exit 0
  fi
fi
IFS=',' read -r gpu mib driver < <(nvidia-smi --query-gpu=name,memory.total,driver_version --format=csv,noheader,nounits)
mib="${mib// /}"; driver="${driver// /}"
[ "$(nvidia-smi --query-gpu=name --format=csv,noheader | wc -l)" = 1 ] || die "$(t 'Bu betik tek kartlı makineler için.' 'This script is for machines with one GPU.')"
[ "$mib" -ge "$MODEL_MIB" ] || die "$gpu $mib MiB; $(t "Qwen3-14B için en az $MODEL_MIB MiB gerekiyor (48 GB kart)." "Qwen3-14B needs at least $MODEL_MIB MiB (a 48 GB card).")"
at_least 580 "$driver" || die "$(t "Sürücü $driver; FLOP'un ölçümü CUDA 13 ister, yani 580 ya da üstü." "Driver $driver; FLOP's measurement needs CUDA 13, that is 580 or later.")"
# An automatic update under a running miner would leave the driver and its libraries at two versions.
dpkg-query -W -f='${db:Status-Status} ${Package}\n' | awk -v s="-${DRIVER##*headless-}" '$1 == "installed" && index($2, s) { print $2 }' | xargs -r apt-mark hold >/dev/null
ok "$gpu, $mib MiB, $(t sürücü driver) $driver"
missing=()
for tool in jq curl openssl gpg tmux; do command -v "$tool" >/dev/null || missing+=("$tool"); done
[ ${#missing[@]} -eq 0 ] || { packages "${missing[@]}"; ok "$(t kuruldu installed): ${missing[*]}"; }
command -v docker >/dev/null || { packages docker.io docker-compose-v2; ok "$(t 'Docker kuruldu' 'Docker installed')"; }
compose="$(docker compose version --short 2>/dev/null || true)"
at_least 2.24.4 "${compose#v}" && [ -n "$compose" ] || die "Docker Compose ${compose:-?}; $(t 'en az 2.24.4 gerekiyor.' 'at least 2.24.4 is needed.')"
if ! command -v nvidia-ctk >/dev/null; then
  # The steps of FLOP's install.sh, without its umask 077: apt cannot read the key it leaves (flop-labs/network #4327).
  curl -fsSL https://nvidia.github.io/libnvidia-container/gpgkey | gpg --dearmor --yes -o /usr/share/keyrings/nvidia-container-toolkit-keyring.gpg
  curl -fsSL https://nvidia.github.io/libnvidia-container/stable/deb/nvidia-container-toolkit.list |
    sed 's#deb https://#deb [signed-by=/usr/share/keyrings/nvidia-container-toolkit-keyring.gpg] https://#' > /etc/apt/sources.list.d/nvidia-container-toolkit.list
  packages nvidia-container-toolkit
  nvidia-ctk runtime configure --runtime=docker >> "$WORK/setup.log" 2>&1; systemctl restart docker
  ok "$(t 'NVIDIA container toolkit kuruldu' 'NVIDIA container toolkit installed')"
fi
ok "Docker Compose $compose"

say "2/7 $(t 'Alan adı' 'DNS name')"
mine="$(curl -4 -fsS --max-time 15 https://api.ipify.org || true)"
seen="$(getent ahostsv4 "$HOST" | awk 'NR == 1 { print $1 }' || true)"
if [ -n "$mine" ] && [ "$seen" = "$mine" ]; then ok "$HOST → $seen"
else printf '  ! %s → %s, %s %s. %s\n' "$HOST" "${seen:-?}" "$(t 'bu makine' 'this machine is')" "${mine:-?}" "$(t "DuckDNS'te IP'yi güncelle, kurulumdan önce doğru olmalı." 'Update the IP on DuckDNS: it must be right before you install.')"; fi

say "3/7 $(t 'Model diski' 'Disk for the model')"
install -d -m 700 "$HOME_DIR" "$HOME_DIR/models"
if mountpoint -q "$HOME_DIR/models"; then ok "$(t 'zaten bağlı' 'already mounted'): $HOME_DIR/models"
else
  # A disk with no partitions, no file system and no mount: the volume attached for this.
  disk="$(lsblk -dbnpo NAME,TYPE,SIZE | awk '$2 == "disk" && $3 > 50e9 { print $1 }' | while read -r d; do
    [ "$(lsblk -nro NAME "$d" | wc -l)" = 1 ] && [ -z "$(blkid -p -o value -s TYPE "$d" 2>/dev/null)" ] && [ -z "$(lsblk -dnro MOUNTPOINTS "$d")" ] && echo "$d"
    true
  done | head -n 1)"
  if [ -n "$disk" ]; then
    printf '  %s: %s (%s)\n' "$(t 'Boş disk' 'Empty disk')" "$disk" "$(lsblk -dnro SIZE "$disk")"
    ask "$(t 'Bu disk model için biçimlendirilsin mi? İçinde bir şey varsa silinir.' 'Format this disk for the model? Anything on it is erased.')" || die "$(t 'Disk biçimlendirilmedi.' 'The disk was not formatted.')"
    mkfs.ext4 -q "$disk"
    printf 'UUID=%s %s ext4 defaults,nofail 0 2\n' "$(blkid -o value -s UUID "$disk")" "$HOME_DIR/models" >> "${FSTAB:-/etc/fstab}"
    mount "$disk" "$HOME_DIR/models"
    chmod 700 "$HOME_DIR/models"
    ok "$disk → $HOME_DIR/models"
  else ok "$(t 'ek disk yok, ana disk kullanılacak' 'no extra disk, the main one is used')"; fi
fi
if [ ! -d "$HOME_DIR/models/checkpoint" ]; then
  free=$(( $(df -Pk "$HOME_DIR/models" | awk 'END { print $4 }') / 1048576 ))
  [ "$free" -ge "$MODEL_GIB" ] || die "$(t "Model için $free GiB boş yer var, en az $MODEL_GIB GiB gerekiyor. Makineye 100 GB'lık bir disk (volume) bağlayıp yeniden çalıştır." "$free GiB free for the model, at least $MODEL_GIB GiB needed. Attach a 100 GB volume to the machine and run this again.")"
  ok "$free GiB $(t boş free)"
fi

say "4/7 $(t 'FLOP kurulum paketi' "FLOP's installer pack")"
# FLOP replaces its pack when the rules change. An earlier one makes way as long as no miner runs from it: the account
# in /opt/flop-miner stays, and install.sh accepts the new pack once the old one's mark is gone.
if [ -d "$PACK" ] && [ "$(cat "$PACK/.source-sha256" 2>/dev/null)" != "$PACK_SHA" ]; then
  [ ! -e "$PACK/miner.env" ] && [ ! -e "$HOME_DIR/sponsored" ] || die "$(t 'Bu makinede başka bir paketle kurulmuş bir miner var; onun paketi değiştirilmez.' 'A miner installed from another pack is on this machine; its pack is left alone.')"
  mv "$PACK" "$PACK.old-$(date -u +%Y%m%d-%H%M%S)"; rm -f "$HOME_DIR/pack.sha256"
  ok "$(t 'eski paket kenara alındı' 'earlier pack moved aside')"
fi
if [ ! -d "$PACK" ]; then
  curl -qfsSL --proto '=https,http' "$PACK_URL" -o "$WORK/pack.tar.gz"
  echo "$PACK_SHA  $WORK/pack.tar.gz" | sha256sum -c --quiet - || die "$(t 'Paketin SHA-256 değeri tutmuyor. Kurma.' 'The SHA-256 of the pack does not match. Do not install it.')"
  tar -xzf "$WORK/pack.tar.gz" -C "$WORK"
  echo "$PACK_SHA" > "$PACK/.source-sha256"
fi
ok "$(t 'paket doğrulandı' 'pack verified'): $PACK"

say "5/7 $(t 'Model ayarı' 'Model setting'): Qwen3-14B"
if [ -e "$HOME_DIR/pack.sha256" ]; then ok "$(t 'kurulum başlamış, ayara dokunulmuyor' 'installation already started, setting left alone')"
else
  [ -f "$PACK/pack.original.json" ] || cp "$PACK/pack.json" "$PACK/pack.original.json"
  curl -qfsSL "$RELEASES_URL" -o "$WORK/releases.json"
  # Exactly what FLOP publishes for this model: its source at a fixed commit and its only allowed decode policy.
  jq -e --arg h "$MODEL_HASH" '.models[$h] | (.decode_policies | length) == 1 and (.source.revision | test("^[0-9a-f]{40}$")) and (has("backend") | not)' \
    "$WORK/releases.json" >/dev/null || die "$(t "FLOP'un releases.json dosyasında bu model beklenen biçimde değil. Kriptolia'ya haber ver." "This model is not in FLOP's releases.json in the expected form. Tell Kriptolia.")"
  jq --arg h "$MODEL_HASH" --arg slug "$MODEL_SLUG" --arg mib "$MODEL_MIB" --slurpfile r "$WORK/releases.json" '
    $r[0].models[$h] as $m | ($m.decode_policies | to_entries[0]) as $p
    | .config.MODEL_NAME = $m.source.repo | .config.MODEL_REVISION = $m.source.revision | .config.OPENROUTER_MODEL_SLUG = $slug
    | .config.MODEL_HASH = $h | .config.DECODE_POLICY = ($p.value | tojson) | .config.DECODE_POLICY_HASH = $p.key
    | .config.MAX_MODEL_LEN = ($p.value.serving.max_model_len | tostring) | .config.MAX_NEW_TOKENS = ($p.value.serving.max_output_tokens | tostring)
    | .config.MIN_GPU_MEMORY_MIB = $mib' "$PACK/pack.original.json" > "$PACK/pack.json.new"
  mv "$PACK/pack.json.new" "$PACK/pack.json"
  ok "$(jq -r '.config | "\(.MODEL_NAME) @ \(.MODEL_REVISION[0:12]), hash \(.MODEL_HASH[0:12])…"' "$PACK/pack.json")"
fi
if [ ! -f "$PACK/sponsor.pack.sh" ]; then
  mv "$PACK/sponsor.sh" "$PACK/sponsor.pack.sh"
  cat > "$PACK/sponsor.sh" <<'GATE'
#!/usr/bin/env bash
# Waits until FLOP's faucet says miner sponsorship is open, then runs the pack's own sponsor.sh (sponsor.pack.sh). When
# the faucet asks to wait longer than install.sh would (15 minutes), it is waited for here; any other answer goes back to
# install.sh as it came. What happens is written to sponsor-gate.log.
set -uo pipefail
cd "$(dirname "$0")"
URL="${FLOP_LIMITS_URL:-https://faucet.flop.network/limits}"
LOG="${FLOP_GATE_LOG:-../sponsor-gate.log}"
line() { echo "$(date -u +%H:%M:%S) UTC  $*" >> "$LOG"; }
last=none
while :; do
  now="$(curl -fsS --max-time 10 "$URL" 2>/dev/null | jq -r '.sponsor.miner | "\(.status), uncalibrated \(.automatic.uncalibrated)/\(.automatic.max)"' 2>/dev/null)"
  [ "$now" = "$last" ] || line "gate: ${now:-no answer}"
  last="$now"
  if [[ "$now" != open,* ]]; then sleep "${FLOP_GATE_POLL:-10}"; continue; fi
  line 'open, sending the request'
  out="$(./sponsor.pack.sh "$@" 2>&1)"; code=$?
  if [ "$code" -eq 0 ]; then line 'SPONSORED'; printf '%s\n' "$out"; exit 0; fi
  refusal="$(grep '^sponsor refused: ' <<<"$out" | tail -n 1)"
  line "refused: ${refusal:-answer not understood}"
  wait="$(sed -n 's/.*; wait at least \([0-9][0-9]*\)s before retrying.*/\1/p' <<<"$refusal")"
  if [[ "$refusal" != *' (retry_later): '* || "${wait:-0}" -le 900 ]]; then printf '%s\n' "$out"; exit "$code"; fi
  line "waiting as long as the faucet asks: $((wait / 60)) minutes"
  sleep "$((wait + ${FLOP_GATE_EXTRA:-5}))"
  last=none
done
GATE
  chmod 755 "$PACK/sponsor.sh"
  ok "$(t 'sponsorluk isteği, yer açılınca gönderilecek' 'the sponsorship request will go out when a place is open')"
fi

say "6/7 $(t 'Program dosyaları (büyük; birkaç dakika)' 'Program images (large; a few minutes)')"
get() { jq -er --arg k "$1" '.config[$k]' "$PACK/pack.json"; }
for image in "$(get FLOP_CLI)" "$(get FLOP_WORKER_IMAGE)" "$(get GPU_PROBE_IMAGE)" "$(get FLOP_BACKEND_IMAGE)" caddy:2-alpine; do
  docker pull -q "$image" >/dev/null || die "$(t 'Dosya inmedi, aynı komutu yeniden çalıştır' 'Not downloaded, run the same command again'): $image"
  ok "${image%%@*}"
done

say '7/7 Model (~30 GB)'
model="$HOME_DIR/models/checkpoint"
if [ -d "$model" ]; then ok "$(t 'zaten inmiş' 'already here')"
else
  "$PACK/fetch-model.sh" "$(get MODEL_NAME)" "$(get MODEL_REVISION)" "$model.partial" --resume > "$WORK/model.log" 2>&1 || { tail -n 5 "$WORK/model.log" >&2; die "$(t 'Model inmedi; aynı komutu yeniden çalıştır.' 'The model was not downloaded; run the same command again.')"; }
  mv "$model.partial" "$model"
  ok "$(du -sh "$model" | cut -f1) $(t indi downloaded)"
fi

# Four short commands, so that nothing long has to be typed later.
install -d -m 755 "$BIN"
INSTALL="$(t miner-kur miner-install)"; CHECK="$(t miner-kontrol miner-check)"; BACKUP="$(t miner-yedek miner-backup)"; SET="$(t miner-ayar miner-set)"
write() { sed -e "s|@PACK@|$PACK|g" -e "s|@HOST@|$HOST|g" -e "s|@HOME_DIR@|$HOME_DIR|g" -e "s|@LNG@|$LNG|g" \
  -e "s|@INSTALL@|$INSTALL|g" -e "s|@CHECK@|$CHECK|g" -e "s|@BACKUP@|$BACKUP|g" -e "s|@SET@|$SET|g" -e "s|@NORMAL@|$(t normal default)|g" -e "s|@WORK@|$WORK|g" -e "s|@AGAIN@|$(t olc measure)|g" > "$BIN/$1.new"; chmod 755 "$BIN/$1.new"; mv "$BIN/$1.new" "$BIN/$1"; }
write "$INSTALL" <<'KUR'
#!/usr/bin/env bash
# FLOP's own install.sh inside tmux, so that a dropped connection does not stop it. Run it again to come back to it.
#   sudo @INSTALL@              installs, or goes on where it stopped
#   sudo @INSTALL@ @AGAIN@      measures the GPU again (install.sh --remeasure; it refuses while a session is open)
[ "$(id -u)" = 0 ] || exec sudo "$0" "$@"
t() { if [ '@LNG@' = en ]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }
case "${1:-}" in
  '' | @AGAIN@) exec tmux new-session -A -s flop "$0 inside ${1:-}" ;;
  inside) ;;
  *) echo "$(t 'Kullanım: sudo @INSTALL@  ya da' 'Use: sudo @INSTALL@  or')  sudo @INSTALL@ @AGAIN@"; exit 2 ;;
esac
cd '@PACK@' || exit 1
extra=(); [ "${2:-}" != @AGAIN@ ] || extra=(--remeasure)
# What @SET@ chose. Compose prefers these to miner.env, which stays as install.sh wrote it.
[ ! -f '@WORK@/miner-settings.env' ] || { set -a; . '@WORK@/miner-settings.env'; set +a; }
if ./install.sh miner-01 --public-host '@HOST@' "${extra[@]}"; then
  printf '\n\033[1m%s\033[0m %s\n' "$(t 'KURULUM BİTTİ.' 'INSTALLED.')" "$(t 'Şimdi şunları çalıştır: sudo @CHECK@, sonra sudo @BACKUP@' 'Now run: sudo @CHECK@, then sudo @BACKUP@')"
else
  printf '\n\033[1m%s\033[0m %s: sudo @INSTALL@%s\n' "$(t 'KURULUM DURDU.' 'STOPPED.')" "$(t 'Nedeni hemen yukarıda yazıyor. Aynı komut kaldığı yerden sürer' 'The reason is just above. The same command goes on where it stopped')" "${2:+ $2}"
fi
read -r -p "$(t 'Kapatmak için Enter tuşuna bas.' 'Press Enter to close.') " _
KUR
write "$CHECK" <<'KONTROL'
#!/usr/bin/env bash
# FLOP's own self-check.sh (read-only), with its result said plainly.
[ "$(id -u)" = 0 ] || exec sudo "$0" "$@"
t() { if [ '@LNG@' = en ]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }
cd '@PACK@' || exit 1
[ -f miner.env ] || { echo "$(t 'Miner henüz kurulmamış. Önce' 'The miner is not installed yet. First'): sudo @INSTALL@"; exit 1; }
result="$(./self-check.sh --json 2>/dev/null)"
jq -e .checks >/dev/null 2>&1 <<<"$result" || { echo "$(t "Kontrol çalışmadı. FLOP'un kendi çıktısı" "The check did not run. FLOP's own output"):"; ./self-check.sh; exit 1; }
jq -r '.checks[] | ({pass: "  ✓", fail: "  ✗", warn: "  !", skip: "  –"}[.status] // "  ?") + " " + .id + (if .status == "fail" or .status == "warn" then ": " + .detail + (if .next then "\n      → " + .next else "" end) else "" end)' <<<"$result"
address="$(jq -r '.address // empty' <<<"$result")"
[ -z "$address" ] || printf '\n%s: %s\n%s: https://testnet.flopscan.io/mining/%s\n' "$(t 'Miner adresin' 'Your miner')" "$address" "$(t Sayfan 'Its page')" "$address"
if [ "$(jq -r .ok <<<"$result")" = true ]; then printf '\n\033[1m%s\033[0m\n' "$(t 'HER ŞEY YOLUNDA.' 'ALL GOOD.')"
else printf '\n\033[1m%s\033[0m %s\n' "$(t 'SORUN VAR.' 'SOMETHING IS WRONG.')" "$(t 'İlk ✗ satırına bak: neden orada yazıyor.' 'Look at the first ✗ line: the reason is there.')"; exit 1; fi
KONTROL
write "$BACKUP" <<'YEDEK'
#!/usr/bin/env bash
# The miner's account, keys and settings in one encrypted file, for the owner's own computer.
set -uo pipefail
[ "$(id -u)" = 0 ] || exec sudo "$0" "$@"
t() { if [ '@LNG@' = en ]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }
stop() { printf '\n\033[1m%s:\033[0m %s\n' "$(t 'YEDEK ALINAMADI' 'NO BACKUP MADE')" "$*" >&2; rm -f "${out:-}.new" 2>/dev/null; exit 1; }
[ -f '@PACK@/miner.env' ] || stop "$(t 'miner henüz kurulmamış. Önce' 'the miner is not installed yet. First'): sudo @INSTALL@"
user="${SUDO_USER:-ubuntu}"; home="$(getent passwd "$user" | cut -d: -f6)"; [ -d "$home" ] || stop "$(t 'kullanıcı klasörü bulunamadı' 'user folder not found')"
name="$(t flop-miner-yedek.enc flop-miner-backup.enc)"; out="$home/$name"; umask 077
paths=()
for p in '@HOME_DIR@'/{account,session-keys,audit-keys,tokens.env,pack.sha256} '@PACK@'/{miner.env,pack.json,pack.original.json}; do [ ! -e "$p" ] || paths+=("${p#/}"); done
volume="$(docker volume ls -q | grep -- '_worker-data$' | head -n 1)"
data="$([ -z "$volume" ] || docker volume inspect -f '{{.Mountpoint}}' "$volume")"
if [ -d "$data" ]; then
  if [ "$(du -sm "$data" | cut -f1)" -le "${MAX_DATA_MB:-2000}" ]; then paths+=("${data#/}")
  else for p in "$data"/ghost*; do [ ! -e "$p" ] || paths+=("${p#/}"); done; echo "$(t 'Not: çalışma kayıtları çok büyük, yedeğe yalnız anahtarlar girdi.' 'Note: the work records are very large, only the keys went into the backup.')"; fi
fi
echo "$(t 'Yedek için bir parola belirle ve bir yere not et. Yazarken ekranda görünmez.' 'Choose a password for the backup and write it down. It does not show while you type.')"
read -r -s -p "$(t Parola Password): " one; echo; read -r -s -p "$(t 'Parola (tekrar)' 'Password (again)'): " two; echo
[ -n "$one" ] && [ "$one" = "$two" ] || stop "$(t 'parolalar boş ya da farklı. Komutu yeniden çalıştır.' 'the passwords are empty or different. Run the command again.')"
echo "$(t 'Yedek hazırlanıyor, birkaç dakika sürebilir...' 'Making the backup, this can take a few minutes...')"
# tar answers 1 when a file changed while it was read; the miner keeps running, so that is expected.
{ tar -czf - --warning=no-file-changed --warning=no-file-removed --ignore-failed-read -C / "${paths[@]}"; [ $? -le 1 ]; } |
  openssl enc -aes-256-cbc -pbkdf2 -iter 600000 -salt -pass fd:3 -out "$out.new" 3<<<"$one" || stop "$(t 'dosya yazılamadı' 'the file could not be written')"
files="$(openssl enc -d -aes-256-cbc -pbkdf2 -iter 600000 -pass fd:3 -in "$out.new" 3<<<"$one" | tar -tzf -)" || stop "$(t 'yedek geri okunamadı' 'the backup could not be read back')"
unset one two
grep -q '/account/' <<<"$files" || stop "$(t 'yedekte hesap dosyası yok' 'the account file is not in the backup')"
mv "$out.new" "$out"; chown "$user" "$out"
ip="$(curl -4 -fsS --max-time 15 https://api.ipify.org || echo MACHINE-IP)"
printf '\n\033[1m%s\033[0m (%s). %s:\n\n  scp %s@%s:%s .\n\n' "$(t 'YEDEK HAZIR' 'BACKUP READY')" "$(du -h "$out" | cut -f1)" \
  "$(t 'Kendi bilgisayarında YENİ bir pencere aç ve şunu çalıştır' 'Open a NEW window on your own computer and run')" "$user" "$ip" "$name"
YEDEK

write "$SET" <<'AYAR'
#!/usr/bin/env bash
# The payment a job must bring at least, and how many jobs may run at once: two settings of FLOP's own worker, which works
# out from the payment how many turns it offers. Only the worker restarts, once no job is open; the model stays loaded.
#   sudo @SET@ 20        at least 20 test FLOP a job
#   sudo @SET@ 20 8      the same, up to 8 jobs at once
#   sudo @SET@ @NORMAL@    back to FLOP's own values
set -uo pipefail
[ "$(id -u)" = 0 ] || exec sudo "$0" "$@"
t() { if [ '@LNG@' = en ]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }
stop() { printf '\n\033[1m%s:\033[0m %s\n' "$(t DURDU STOPPED)" "$*" >&2; exit 1; }
cfg='@WORK@/miner-settings.env'
cd '@PACK@' 2>/dev/null && [ -f miner.env ] || stop "$(t 'miner henüz kurulmamış. Önce' 'the miner is not installed yet. First'): sudo @INSTALL@"
use() { echo "  sudo @SET@ 20         $(t 'iş başına en az 20 test FLOP iste' 'ask for at least 20 test FLOP a job')"
  echo "  sudo @SET@ 20 8       $(t 'aynısı, aynı anda en çok 8 iş' 'the same, up to 8 jobs at once')"
  echo "  sudo @SET@ @NORMAL@     $(t 'FLOP'"'"'un kendi değerlerine dön' "back to FLOP's own values")"; }
case "${1:-}" in
  '') echo "$(t 'Şu anki ayar' 'Current setting'): $([ -s "$cfg" ] && tr '\n' ' ' < "$cfg" || echo "@NORMAL@")"; use; exit 0 ;;
  @NORMAL@) [ $# -eq 1 ] || { use; exit 2; }; new='' ;;
  *) [[ "$1" =~ ^([1-9][0-9]{0,2})(\.[0-9]{1,2})?$ ]] && [ $# -le 2 ] || { use; exit 2; }
     new="SESSION_OFFER_MIN_ESCROW_FLOP=$1"$'\n'
     if [ $# -eq 2 ]; then [[ "$2" =~ ^([1-9]|1[0-6])$ ]] || { use; exit 2; }; new+="MINER_MAX_CONCURRENT_SESSIONS=$2"$'\n'; fi ;;
esac
compose=(docker compose --env-file miner.env -f docker-compose.miner.yml -f docker-compose.backend.yml -f docker-compose.tls.yml -f docker-compose.gpu-probe-auto.yml)
info() { curl -fsS --max-time 20 --config '@HOME_DIR@/session.curl' http://127.0.0.1:8645/session/info 2>/dev/null | jq -er "$1" 2>/dev/null; }
apply() { ( if [ -s "$1" ]; then set -a; . "$1"; set +a; fi; "${compose[@]}" config --quiet && "${compose[@]}" up -d --no-deps worker ) >> '@WORK@/setup.log' 2>&1; }
open="$(info .open_sessions)" || stop "$(t 'miner şu an cevap vermiyor. Önce' 'the miner does not answer right now. First'): sudo @CHECK@"
end=$((SECONDS + ${MAX_WAIT:-7200}))
while [ "$open" != 0 ]; do
  [ "${told:-}" = "$open" ] || echo "$(t 'Süren iş' 'Jobs running'): $open. $(t 'Bitmesi bekleniyor, yoksa ödenmezler. Vazgeçmek için Ctrl+C.' 'Waiting for them to finish, they would not be paid otherwise. Ctrl+C to give up.')"
  told="$open"
  [ "$SECONDS" -lt "$end" ] || stop "$(t 'işler bitmedi, hiçbir şey değişmedi. Daha sakin bir saatte yeniden dene.' 'the jobs did not finish, nothing was changed. Try again at a quieter time.')"
  sleep "${POLL:-20}"; open="$(info .open_sessions || echo '?')"
done
printf '%s' "$new" > "$cfg.new"
if ! apply "$cfg.new"; then
  rm -f "$cfg.new"; touch "$cfg"; apply "$cfg"
  stop "$(t 'ayar uygulanamadı, eskisi geri kondu. Ayrıntı' 'the setting could not be applied, the old one is back. Details'): @WORK@/setup.log"
fi
mv "$cfg.new" "$cfg"
echo "$(t 'Ayar kondu, miner yeniden açılıyor (birkaç dakika)...' 'Setting in place, the miner is starting again (a few minutes)...')"
end=$((SECONDS + ${READY_WAIT:-900}))
until [ "$(info .is_ready)" = true ]; do
  [ "$SECONDS" -lt "$end" ] || stop "$(t 'ayar kondu ama miner henüz hazır değil. Biraz sonra' 'the setting is in place but the miner is not ready yet. In a while') sudo @CHECK@; $(t 'geri dönmek için' 'to go back') sudo @SET@ @NORMAL@"
  sleep "${POLL:-20}"
done
printf '\n\033[1m%s\033[0m %s\n' "$(t TAMAM. DONE.)" "$([ -s "$cfg" ] && tr '\n' ' ' < "$cfg" || echo "@NORMAL@")"
AYAR

say "$(t 'HAZIR. Sıradaki komut:' 'READY. Next command:')"
printf '\n  sudo %s\n\n' "$INSTALL"
