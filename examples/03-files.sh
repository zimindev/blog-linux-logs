sudo tail -F /var/log/nginx/error.log    # a large F survives rotation
sudo less +G /var/log/syslog             # open from the end; ? searches upwards
zgrep 'error' /var/log/nginx/*.gz        # inside compressed ones
