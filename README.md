# ft_ping VM disk

This repository publishes the disk of the ft_ping virtual machine as a GitHub
Release asset, so the VM can be recovered for evaluations. The disk itself is
never committed.

The disk is a zstd-compressed qcow2, booted as it is by QEMU: a minimal Debian
(stable) with gcc, make, git, valgrind, libcap2-bin (setcap) and
inetutils-ping (the subject's reference, to compare outputs with), and the
project in `~/ft_ping`. Its SHA-256 must equal `checksums/disk-image.sha256`
in the ft_ping repository. The scripts refuse to publish or to hand back a
disk that does not match.

## Download and run

This repository is the `ft_ping_machine` submodule of `ft_ping`. With Docker,
`curl` and `ssh` on the host, from `ft_ping`:

```sh
git submodule update --init ft_ping_machine
make vm-recover      # download images/ft_ping.qcow2 and check it
make vm              # boot it: the console is in this terminal
make vm-ssh          # from another terminal: log in over SSH
```

QEMU runs in Docker, with KVM when the host has `/dev/kvm`. The VM writes to
a throwaway layer: the disk, and its checksum, never change. Cloned on its
own, `./download-image.sh` writes `downloads/ft_ping.qcow2` and skips the
comparison with the parent's checksum.

## Maintainer workflow

From `ft_ping`:

```sh
make vm-image        # build images/ft_ping.qcow2, write checksums/disk-image.sha256
make vm-upload       # publish it (needs the GitHub CLI, gh)
```

`upload-release.sh` checks the disk against `checksums/disk-image.sha256`,
then publishes it with its SHA-256 as the `ft_ping-final` release.

This repository is public, and so is the disk. It holds the VM user's password
only hashed; the password itself is given only to the evaluator, never here.
GitHub authentication is needed only by `upload-release.sh`.
