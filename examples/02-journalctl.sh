journalctl -u nginx              # one service
journalctl -u nginx -f           # live
journalctl -b                    # since the last boot; -b -1 is the one before
journalctl -p err -b             # only errors
journalctl --since '10 min ago'
journalctl --since '2026-12-31 10:00' --until '10:05'
journalctl -k                    # the kernel: disks, memory, USB
journalctl _UID=1000             # one user
journalctl -g 'timeout|refused'  # search in the text
