# Ubuntu Classical Image Builder

Build custom Ubuntu classical images using ubuntu-image tool with Ansible provisioning.

## Prerequisites

- Ubuntu system (Noble or later recommended)
- `ubuntu-image` tool installed
- `make` utility
- QEMU (for testing)

## Files

- `classical-amd64.yaml` - Image definition file
- `provision.yml` - Ansible playbook for image provisioning
- `Makefile` - Build automation
- `test-qemu.sh` - Script to test the built image in QEMU

## Building the Image

```bash
make build
```

Or directly:

```bash
sudo ubuntu-image classic classical-amd64.yaml
```

## Features

- Based on Ubuntu Noble (24.04)
- Uses PC gadget snap for classical images
- Ansible provisioning during build
- Installs Ansible from official PPA for latest version
- Minimal server configuration

## Customization

Edit `provision.yml` to customize the image provisioning:
- Add/remove packages
- Configure system settings
- Set up users and services

Edit `classical-amd64.yaml` to modify:
- Base packages and components
- Kernel version
- Gadget configuration
- Build artifacts

## Testing

Run the built image in QEMU:

```bash
./test-qemu.sh
```

## Output

The build process generates:
- `ubuntu-classical-amd64.img` - Bootable disk image
- `ubuntu-classical-amd64.manifest` - List of installed packages
