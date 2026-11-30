#!/bin/sh
# Apache2
# 2026/05/02
# 2026/11/30 override
#
echo "apache2"
#
onver=onap

docroot_dir=$homedir/rfriends3/script/html

cd $curdir/skel_apache

# sed -i は使用しないこと(bsd対策)

sed -e s%rfriendshomedir%$homedir%g apache2.conf.skel > apache2.conf
sed -e s%rfriendsuser%$user%g   envvars.skel > envvars
sed -e s%rfriendsport%$port%g ports.conf.skel > ports.conf

sed -e s%rfriendshomedir%$homedir%g 000-default.conf.skel > 000-default.conf1
sed -e s%rfriendsport%$port%g 000-default.conf1 > 000-default.conf

sudo cp -f apache2.conf $apache_conf_dir/apache2.conf
sudo cp -f envvars      $apache_conf_dir/envvars
sudo cp -f ports.conf   $apache_conf_dir/ports.conf

sudo cp -f 000-default.conf $apache_conf_dir/sites-enabled/000-default.conf

# override
if [ $sys -eq 1 ]; then
  #cd $curdir/skel_apache
  sudo mkdir -p /etc/systemd/system/apache2.service.d/
  sed -e s%rfriendshomedir%$homedir%g apache2_override.conf.skel > apache2_override.conf
  sudo cp apache2_override.conf /etc/systemd/system/apache2.service.d/override.conf
  sudo systemctl daemon-reload
  echo apache2_override on
fi

# webdav

sudo a2enmod dav
sudo a2enmod dav_fs
sudo a2enmod allowmethods

cd $homedir/rfriends3/script/html
ln -nfs temp webdav

if [ $sys -eq 1 ]; then
  sudo systemctl restart  $apache2
  sudo systemctl enable  $apache2
  sudo systemctl status  $apache2
else 
  sudo service $apache2 restart
  sudo service $apache2 enable
  sudo service $apache2 status
fi
sudo touch $apache_conf_dir/$onver
exit 0
