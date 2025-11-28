#! /bin/bash
texte="* * * * 1 root /fichier_quota.sh"
if ! grep -Fxq "$texte" /etc/crontab; then
    	echo "$texte" >> /etc/crontab
	#pour /home
	sed -i '/ \/home /s/defaults[^ ]*/&,usrquota,grpquota/' /etc/fstab
	systemctl daemon-reload
	mount -o remount /home/
	quotacheck -cum /home
	quotacheck -cgm /home
	quotaon /home
	#pour /data
	sed -i '/ \/data /s/defaults[^ ]*/&,usrquota,grpquota/' /etc/fstab
        systemctl daemon-reload
        mount -o remount /data/
        quotacheck -cum /data
        quotacheck -cgm /data
        quotaon /data
fi
# definir les quota pour /home et fait les verification pour  /home
awk -F: '$3<6000&&$3>=1000 {print $1}' /etc/passwd > /tmp/usr
model_usr=$(head -n 1 /tmp/usr) 
setquota $model_usr 1000000 1500000 0 0 /home #definir le quota d'un groupe et l utilise comme model apres 
awk -F: '$3<6000&&$3>=1000 {print $1}' /etc/group > /tmp/grp
model_grp=$(head -n 1 /tmp/grp)
setquota $model_grp 10000000 15000000 0 0 /home #definir le quota d'un groupe et l utilise comme model apres
#pour tous les utilisateur
while read user
do
    	edquota -p $model_usr $user
done < /tmp/usr
#pour tous les groupe
awk -F: '$3<6000&&$3>=1000 {print $1}' /etc/group > /tmp/grp
while read grp
do
    	edquota -p $model_grp -g $grp
done < /tmp/grp

repquota /home | awk 'NR>3 { if ($3 > $4) print $1 }' > /tmp/depass
while read  usr0
do
	echo "Votre quota est depasse " | mail -s "Alerte quota" $usr0
done < /tmp/depass

# et voila pour /data
awk -F: '$3<6000&&$3>=1000 {print $1}' /etc/passwd > /tmp/usr1
model_usr1=$(head -n 1 /tmp/usr1) 
setquota $model_usr1 0 0 1000 1200 /data #definir le quota d'un groupe et l utilise comme model apres  mm principe de /home
awk -F: '$3<6000&&$3>=1000 {print $1}' /etc/group > /tmp/grp1
model_gr1p=$(head -n 1 /tmp/grp1)
setquota $model_grp1 0 0 10000 12000 /data #definir le quota d'un groupe et l utilise comme model apres
#pour tous les utilisateur
while read user1
do
        edquota -p $model_usr1 $user1
done < /tmp/usr1
#pour tous les groupe
awk -F: '$3<6000&&$3>=1000 {print $1}' /etc/group > /tmp/grp1
while read grp1
do
        edquota -p $model_grp1 -g $grp1
done < /tmp/grp1

repquota /data | grep -i + | awk '{  print $1 }' > /tmp/depass1
while read  usr2
do
        echo "Votre quota est depasse " | mail -s "Alerte quota" $usr2
done
