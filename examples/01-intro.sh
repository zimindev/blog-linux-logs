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
