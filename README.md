# Linux Logs: journalctl, /var/log and logrotate 📖

![Linux Logs: journalctl, /var/log and logrotate](cover.png)

> Read logs in Linux: journalctl filters, files in /var/log, finding a problem by time, logger, logrotate, size limits and alerts.

📖 Read on the blog: [blog.zimin.dev/linux-logs-journalctl-logrotate-analyze](https://blog.zimin.dev/linux-logs-journalctl-logrotate-analyze/)

▶️ Live demo: [zimindev.github.io/blog-linux-logs](https://zimindev.github.io/blog-linux-logs/)

Hi, friends! When something breaks, people begin to guess. But the computer has already written down what happened, when and with whom. You just need to know where to look. In the demo there is a log of a site: we find the bad minute, and then teach the log not to grow forever.

```bash
# a log for practice: at 10:02 something went wrong
mkdir -p logs
for i in {1..60}; do
  m=$((i % 5)); code=200
  ((m == 2 && i % 2)) && code=502
  printf '203.0.113.%d [31/Dec/2026:10:%02d:%02d] "GET /shop" %d %d\n' $((i % 7 + 1)) $m $((i % 60)) $code $((RANDOM % 900 + 20))
done | sort -k2 > logs/access.log
tail -2 logs/access.log

# errors by minutes
grep ' 502 ' logs/access.log | grep -oE '10:[0-9]{2}' | sort | uniq -c

# only this minute
awk '/:10:02:/ { n[$5]++ } END { for (c in n) print c, n[c] }' logs/access.log

# write to the log yourself
sudo syslogd
logger -t backup -p user.err 'The disk is full'
sleep 0.5; sudo grep backup /var/log/messages

# rotation: keep 3 pieces, compress the old ones
cat > rotate.conf <<'CFG'
/home/friend/logs/*.log {
    size 1k
    rotate 3
    compress
    delaycompress
    copytruncate
}
CFG
chmod 644 rotate.conf
logrotate -s state rotate.conf
echo 'a new line' >> logs/access.log
logrotate -s state -f rotate.conf
ls -lh logs
zcat logs/access.log.2.gz | wc -l
```

## journalctl

In systems with systemd almost everything goes to one journal:

```bash
journalctl -u nginx              # one service
journalctl -u nginx -f           # live
journalctl -b                    # since the last boot; -b -1 is the one before
journalctl -p err -b             # only errors
journalctl --since '10 min ago'
journalctl --since '2026-12-31 10:00' --until '10:05'
journalctl -k                    # the kernel: disks, memory, USB
journalctl _UID=1000             # one user
journalctl -g 'timeout|refused'  # search in the text
```

Add `-e` to jump to the end, `-n 50` for the last fifty lines, `-o json-pretty` for all the details.

If you see only your own lines, add `sudo` or join the group `systemd-journal`.

## Files

- `/var/log/nginx/`, `/var/log/apache2/`: sites.
- `/var/log/auth.log` (Debian), `/var/log/secure` (Fedora): logins and `sudo`.
- `/var/log/apt/`, `/var/log/pacman.log`: what was installed and when.
- `/var/log/syslog`, `/var/log/messages`: everything together.

```bash
sudo tail -F /var/log/nginx/error.log    # a large F survives rotation
sudo less +G /var/log/syslog             # open from the end; ? searches upwards
zgrep 'error' /var/log/nginx/*.gz        # inside compressed ones
```

## How to look for the reason

- Find out the **time**: when did it break?
- Look at what happened **a minute before**, in all services at once: `journalctl --since … --until …` without `-u`.
- Look for the **first** error. The next hundred are often its consequences.
- Compare: was there an update, a new release, a full disk at this time?

## The journal takes too much

```bash
journalctl --disk-usage
sudo journalctl --vacuum-time=30d
```

`/etc/systemd/journald.conf.d/size.conf`:

```ini
[Journal]
Storage=persistent
SystemMaxUse=500M
```

`persistent` is needed if after a restart the old records disappear.

## logrotate

Your own application writes to a file? Put a rule next to the others:

`/etc/logrotate.d/shop`:

```text
/srv/shop/logs/*.log {
    daily
    rotate 14
    compress
    delaycompress
    missingok
    notifempty
    create 640 www-data adm
    postrotate
        systemctl kill -s USR1 shop.service
    endscript
}
```

```bash
sudo logrotate -d /etc/logrotate.d/shop    # only show
sudo logrotate -f /etc/logrotate.d/shop    # do it now
```

After the rename a program keeps writing to the old file until it is told to open a new one: that is what `postrotate` is for. If the program does not know how to do this, take `copytruncate` as in the demo. A few lines may be lost at that moment.

## What not to write

Passwords, tokens, card numbers. Logs are copied, sent to colleagues and kept for years. And give the files rights 640.

## Do not read by eyes

Nobody opens logs until a client calls. Set up a simple thing: once in five minutes count the errors and send a message if there are more than ten. For several servers there are Grafana Loki, Graylog and Sentry.

## Code examples

The demo is in `index.html`, `style.css` and `script.js`. It runs a real Linux in the browser with [v86](https://github.com/copy/v86) and the system from [blog-linux-playground](https://github.com/zimindev/blog-linux-playground). All snippets from the article as separate files:

- [01-intro.sh](examples/01-intro.sh)
- [02-journalctl.sh](examples/02-journalctl.sh)
- [03-files.sh](examples/03-files.sh)
- [04-the-journal-takes-too-much.sh](examples/04-the-journal-takes-too-much.sh)
- [05-the-journal-takes-too-much.ini](examples/05-the-journal-takes-too-much.ini)
- [06-logrotate.txt](examples/06-logrotate.txt)
- [07-logrotate.sh](examples/07-logrotate.sh)

---

Author: [Sasha Zimin](https://zimin.dev) · Blog: [blog.zimin.dev](https://blog.zimin.dev)
