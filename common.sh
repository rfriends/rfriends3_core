#!/bin/bash -e
# =========================================
# install rfriends for ubuntu
# =========================================
# 3.0 2023/06/23
# 3.1 2023/07/10 remove chromium-browser
# 3.2 2023/07/12 renew
# 3.3 2023/08/04 add p7zip-full
# 3.4 2024/02/23 full
# 3.5 2024/02/24 add openssh-server
# 3.6 2024/10/29 add webdav
# 3.7 2024/11/04 add dirindex.css
# 4.0 2024/12/13 github
# 4.3 2025/01/02 sub
# 4.4 2025/01/23 renew
# 4.5 2025/02/27 arch
# 4.6 2025/04/15 suse
# 4.7 2025/04/15 alpine
# 4.8 2025/04/18 mod
# 4.9 2025/04/20 bindir
# 5.0 2025/04/21 app
# 5.1 2025/04/26 /usr/lib/tmpfiles.d/
# 5.2 2025/05/03 atomicparsley
# 5.3 2025/07/18 permitroot
# 5.4 2025/07/24 php-dom
# 5.5 2025/07/28 SCRIPT
# 5.6 2025/07/28 SCRIPT
# 5.7 2025/08/14 apache2
# 5.8 2025/08/18 at,cron,conf_dir
# 5.9 2025/09/27 p7zip,pzzip-full
# 6.1 2026/02/17 systemd
# 6.2 2026/03/18 ssh2
# 6.3 2026/06/23 add streamlink
# 6.4 2026/06/26 add mpv
# 6.5 2026/0t/24 add alsa-utils
# 6.6 snap
# 7.0 renew
ver=7.0
# -----------------------------------------
echo
echo start install_common $ver
echo `date`
echo

. ./timer.sh

# -----------------------------------------
export curdir=$(cd $(dirname $0);pwd)
#
if [ -z "$SCRIPT" ]; then
  export SCRIPT=rfriends3_latest_script.zip
fi

if [ -z "$extract" ]; then
  export extract="unzip -q -o "
fi

if [ -z "$job" ]; then
  export job="atcron"
fi

if [ "$job" != "systemd" ]; then
  export job="atcron"
fi
# ----------------------------------------- systemd or init
sys=`pgrep -o systemd`
if [ $? -ne 0 ]; then
  sys=0
fi
export sys

if [ $sys -ne 1 ]; then
  export job="atcron"
fi
# ----------------------------------------- package manager
if [ -z "$distro" ]; then
  #distro="ubuntu"
  echo ディストリビューションが指定されていません。
  exit 1
fi
#
if [ -z "$cmd" ]; then
  export cmd="apt-get install -y"
fi
# ----------------------------------------- 
if [ -z "$port" ]; then
  export port=8000
fi
#
if [ -z "$user" ]; then
  export user=`whoami`
fi
if [ -z "$group" ]; then
  export group=`groups | cut -d " " -f 1`
fi
#
if [ -z $homedir ]; then
  export homedir=`sh -c 'cd && pwd'`
fi
#
if [ -z $PREFIX ]; then
  export PREFIX=""
fi
#
if [ -z $phpdir ]; then
  export phpdir="/usr/bin"
fi
# ----------------------------------------- option
if [ -z "$permitroot" ]; then
  export permitroot="off"
fi
if [ -z "$optlighttpd" ]; then
  export optlighttpd="off"
fi
if [ -z "$optapache2" ]; then
  export optapache2="off"
fi
if [ -z "$optsamba" ]; then
  export optsamba="off"
fi
if [ -z "$optvimrc" ]; then
  export optvimrc="off"
fi
if [ -z "$optat" ]; then
  export optat="on"
fi
if [ -z "$optcron" ]; then
  export optcron="on"
fi
# ----------------------------------------- service
if [ -z "$atd" ]; then
  export atd="atd"
fi
if [ -z "$cron" ]; then
  export cron="cron"
fi
if [ -z "$lighttpd" ]; then
  export lighttpd="lighttpd"
fi
if [ -z "$apache2" ]; then
  export apache2="apache2"
fi
if [ -z "$smbd" ]; then
  export smbd="smbd"
fi
if [ -z "$ipcmd" ]; then
  export ipcmd="ip a"
fi
# ----------------------------------------- app
if [ -z "$app_openssh" ]; then
  export app_openssh="openssh-server"
fi
if [ -z "$app_cron" ]; then
  export app_cron="cron"
fi
if [ -z "$app_ffmpeg" ]; then
  export app_ffmpeg="ffmpeg"
fi
if [ -z "$app_chromium" ]; then
  export app_chromium="chromium-browser"
fi
if [ -z "$app_atomicparsley" ]; then
  export app_atomicparsley="atomicparsley"
fi
if [ -z "$app_iproute" ]; then
  export app_iproute="iproute2"
fi
# =========================================
init_service_manager() {
    [ -n "$INIT_SYS" ] && return 0

    if [ -d /run/systemd/system ]; then
        INIT_SYS="systemd"
    elif [ -d /run/openrc ]; then
        INIT_SYS="openrc"
    elif [ -f /etc/inittab ] || [ "$(cat /proc/1/comm 2>/dev/null)" = "init" ]; then
        INIT_SYS="sysvinit"
        if command -v update-rc.d >/dev/null 2>&1; then
            SYSV_ENABLE_CMD="update-rc.d"
        elif command -v chkconfig >/dev/null 2>&1; then
            SYSV_ENABLE_CMD="chkconfig"
        else
            SYSV_ENABLE_CMD="none"
        fi
    else
        INIT_SYS="unknown"
        return 1
    fi
}

enable_and_start() {
    SVC_NAME="$1"

    if [ -z "$SVC_NAME" ]; then
        echo "error SVC_NAME is empty"
        return 1
    fi
    
    [ -z "$INIT_SYS" ] && init_service_manager

    case "$INIT_SYS" in
        systemd)
            "$PRIV_CMD" systemctl enable --now "$SVC_NAME"
            ;;
        openrc)
            "$PRIV_CMD" rc-update add "$SVC_NAME" default
            "$PRIV_CMD" rc-service "$SVC_NAME" start
            ;;
        sysvinit)
            case "$SYSV_ENABLE_CMD" in
                update-rc.d) "$PRIV_CMD" update-rc.d "$SVC_NAME" defaults ;;
                chkconfig)   "$PRIV_CMD" chkconfig "$SVC_NAME" on ;;
            esac

            if command -v service >/dev/null 2>&1; then
                "$PRIV_CMD" service "$SVC_NAME" start
            elif [ -x "/etc/init.d/$SVC_NAME" ]; then
                "$PRIV_CMD" "/etc/init.d/$SVC_NAME" start
            fi
            ;;
        *)
            echo "error unknown ($INIT_SYS)" >&2
            return 1
            ;;
    esac
}
# =========================================
if [ "$(id -u)" -eq 0 ] && [ $user = "root" ] && [ $permitroot = "off" ]; then
  echo ユーザがrootではインストールできません。
  exit 1
fi
# ========================================= add new
# only sudo
PRIV_CMD='sudo'

<< COMMENT
if command -v sudo >/dev/null 2>&1; then
    PRIV_CMD="sudo"
elif command -v doas >/dev/null 2>&1; then
    PRIV_CMD="doas"
else
    echo "error not found sudo or doas"
    exit 1
fi

if ! "$PRIV_CMD" true; then
    echo "error $PRIV_CMD"
    exit 1
fi
COMMENT

if ! init_service_manager; then
    echo "error init system"
    exit 1
fi

export $INIT_SYS
echo "init : $INIT_SYS "
# =========================================
timer_start
# =========================================
echo
echo set timezone to tokyo
echo
# =========================================
if [ $sys -eq 1 ]; then
  sudo timedatectl set-timezone Asia/Tokyo
else 
  sudo cp -f /usr/share/zoneinfo/Asia/Tokyo /etc/localtime  
fi
# =========================================
echo
echo install tools
echo
echo 共通処理のため、ディストリビューションによりnot found等のエラーが出ます
echo
# =========================================
sudo $cmd unzip nano vim wget curl
#sudo $cmd at
sudo $cmd p7zip
sudo $cmd p7zip-full
sudo $cmd tzdata

sudo $cmd php
sudo $cmd php-common
sudo $cmd php-cli php-zip php-mbstring php-json php-curl 
sudo $cmd php-ctype
sudo $cmd php-intl
sudo $cmd php-xml
sudo $cmd php-simplexml
sudo $cmd php-openssl || true
sudo $cmd php-dom

sudo $cmd libssh2-1
sudo $cmd php-ssh2

sudo $cmd $app_iproute
sudo $cmd $app_openssh
#sudo $cmd $app_cron
sudo $cmd $app_ffmpeg
if [ $? != 0 ]; then
  sudo $cmd ffmpeg
fi
sudo $cmd $app_chromium
sudo $cmd streamlink
sudo $cmd mpv
sudo $cmd alsa-utils
# ----------------------------------------- atomicparsley
ap7=AtomicParsley-0.9.5-13.fc30.x86_64.rpm
ap8=AtomicParsley-0.9.5-16.fc33.x86_64.rpm
ap9=AtomicParsley-0.9.5-19.fc36.x86_64.rpm

ap=0
if [ $app_atomicparsley = "atomicparsley" ]; then
  ap=1
elif [ $app_atomicparsley = "rpm" ]; then
  sudo rpm -i --test $ap7 2> /dev/null
  if [ $? = 0 ]; then
    ap=7
  fi
  sudo rpm -i --test $ap8 2> /dev/null
  if [ $? = 0 ]; then
    ap=8 
  fi
  sudo rpm -i --test $ap9 2> /dev/null
  if [ $? = 0 ]; then
    ap=9
  fi
fi

if [ $ap = 1 ]; then
  echo atomicparsley
  sudo $cmd atomicparsley
elif [ $ap = 7 ]; then
  echo $ap7
  sudo rpm -ivh $ap7
elif [ $ap = 8 ]; then
  echo $ap8
  sudo rpm -ivh $ap8
elif [ $ap = 9 ]; then
  echo $ap9
  sudo rpm -ivh $ap9
else
  echo AtomicParsley not found
fi
# ----------------------------------------- 
if [ ! -e /usr/bin/AtomicParsley ]; then
  # arch
  sudo ln -s /usr/bin/atomicparsley /usr/bin/AtomicParsley
fi
# -----------------------------------------
echo
echo at $optat
if [ $optat = "on" ]; then
  sudo $cmd at
  enable_and_start atd
fi
# -----------------------------------------
echo
echo $cron $optcron
if [ $optcron = "on" ]; then
  sudo $cmd $app_cron
  enable_and_start $cron
fi
# -----------------------------------------
echo
echo vimrc
echo
# -----------------------------------------
echo vimrc $optvimrc
if [ $optvimrc = "on" ]; then
  sh vimrc.sh
fi
# =========================================
echo
echo install rfriends3
echo
# =========================================
echo rfriends3
sh rfriends3.sh
# -----------------------------------------
echo job $job
if [ $job = "systemd" ]; then
  sh systemd.sh
fi
# -----------------------------------------
echo
echo install samba
echo
# -----------------------------------------
echo samba $optsamba
if [ $optsamba = "on" ]; then
  sh samba.sh
  enable_and_start smbd
fi
# -----------------------------------------
echo
echo install lighttpd
echo
# -----------------------------------------
echo lighttpd $optlighttpd
if [ $optlighttpd = "on" ]; then
  sh lighttpd.sh
elif [ $optlighttpd = "on1a" ]; then
  sudo $cmd lighttpd php-cgi
  sudo $cmd lighttpd-mod-webdav
  
  export conf_dir="$PREFIX/etc/lighttpd"
  export cache_dir="$PREFIX/var/cache/lighttpd"
  export log_dir="$PREFIX/var/log/lighttpd"

  export php_dir="$PREFIX/usr/bin"
  export pid_dir="$PREFIX/run"
  export socket_dir="$PREFIX/run/lighttpd"
  sh lighttpd1a.sh
elif [ $optlighttpd = "on2b" ]; then
  sudo $cmd lighttpd
  sudo $cmd php-cgi
  #sudo $cmd fcgi
  sudo $cmd lighttpd-fastcgi

  export usrlocal="$PREFIX"
  export log_root="$PREFIX/var/log/lighttpd"
  export state_dir="$PREFIX/run/lighttpd"
  export home_dir="$PREFIX/var/lib/lighttpd"
  export conf_dir="$PREFIX/etc/lighttpd"
  export cache_dir="$PREFIX/var/cache/lighttpd"
  sh lighttpd2b.sh
fi
if [ $optlighttpd != "off" ]; then
  echo enable $lighttpd
  enable_and_start $lighttpd
fi
# -----------------------------------------
echo
echo install apache2
# -----------------------------------------
echo apache -- 1
if [ $optapache2 = "on" ]; then
  echo apache2 $optapache2 $apache_conf_dir
  sh apache2.sh
fi
#
echo apache -- 2
if [ $optapache2 = "onht" ]; then
  echo apache2 $optapache2 $apache_conf_dir
  sh httpd.sh
fi
#
echo apache -- 3
if [ $optapache2 = "onhtb" ]; then
  echo apache2 $optapache2 $apache_conf_dir
  sh httpdb.sh
fi
if [ $optapache2 != "off" ]; then
  echo enable $apache2
  enable_and_start $apache2
fi
#
# -----------------------------------------
# for snap
#if [ -d "/usr/local/share" ]; then
#    sudo mkdir -p /usr/local/share/doc
#    sudo chmod 755 /usr/local/share/doc
#fi
# =========================================
echo +++++++++++++++++++++++++++++++++++++
echo result of install rfriends3
echo
sh result.sh
# -----------------------------------------
# finish
# -----------------------------------------
echo `date`
echo end install common
echo
# -----------------------------------------
timer_end
exit 0
# -----------------------------------------
