#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 path/to/ubuntu-image.img[.xz]" >&2
  exit 1
fi

image_path="$1"

# Decompress xz-compressed images on demand.
if [[ "${image_path}" == *.xz ]]; then
  if ! command -v xz >/dev/null 2>&1; then
    echo "xz utility not found; install xz-utils." >&2
    exit 1
  fi
  echo "Decompressing ${image_path}..."
  xz -dk "${image_path}"
  image_path="${image_path%.xz}"
fi

if [[ ! -f "${image_path}" ]]; then
  echo "Image file ${image_path} not found." >&2
  exit 1
fi

# Ensure local copies of the UEFI firmware blobs recommended by the docs.
ovmf_code=${OVMF_CODE:-OVMF_CODE_4M.secboot.fd}
ovmf_vars=${OVMF_VARS:-OVMF_VARS_4M.ms.fd}

if [[ ! -f "${ovmf_code}" ]]; then
  src=${OVMF_SHARE_DIR:-/usr/share/OVMF}
  echo "Copying OVMF firmware from ${src}..."
  if [[ ! -f "${src}/$(basename "${ovmf_code}")" ]]; then
    echo "Firmware blob $(basename "${ovmf_code}") not found under ${src}." >&2
    exit 1
  fi
  cp "${src}/$(basename "${ovmf_code}")" "${ovmf_code}"
fi

if [[ ! -f "${ovmf_vars}" ]]; then
  src=${OVMF_SHARE_DIR:-/usr/share/OVMF}
  echo "Copying OVMF variables from ${src}..."
  if [[ ! -f "${src}/$(basename "${ovmf_vars}")" ]]; then
    echo "Firmware blob $(basename "${ovmf_vars}") not found under ${src}." >&2
    exit 1
  fi
  cp "${src}/$(basename "${ovmf_vars}")" "${ovmf_vars}"
fi

if ! command -v qemu-system-x86_64 >/dev/null 2>&1; then
  echo "qemu-system-x86_64 not found; install qemu-kvm." >&2
  exit 1
fi

cat <<EOF
Launching QEMU with:
  image: ${image_path}
  ovmf code: ${ovmf_code}
  ovmf vars: ${ovmf_vars}
SSH will be available on localhost:8022 (user credentials depend on the image).
EOF

exec sudo qemu-system-x86_64 \
  -enable-kvm \
  -smp "${QEMU_SMP:-1}" \
  -m "${QEMU_MEM:-2048}" \
  -machine q35 \
  -cpu host \
  -global ICH9-LPC.disable_s3=1 \
  -net nic,model=virtio \
  -net user,hostfwd=tcp::8022-:22 \
  -drive "file=${ovmf_code}",if=pflash,format=raw,unit=0,readonly=on \
  -drive "file=${ovmf_vars}",if=pflash,format=raw,unit=1 \
  -drive "file=${image_path}",if=none,format=raw,id=disk1 \
  -device virtio-blk-pci,drive=disk1,bootindex=1 \
  -serial mon:stdio
