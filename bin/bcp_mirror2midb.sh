#!/bin/bash
DATAFOLDER=/home/range1-raid1/labounek/data-on-porto/baby-infant
MIDBFOLDER=$DATAFOLDER/mirror2midb/baby-infant
NIIFOLDER=$DATAFOLDER/nii

rsyncommand="rsync -avzur --no-o --no-g --relative"

if [ ! -d $MIDBFOLDER ];then
	mkdir -p $MIDBFOLDER
	chmod 770 $MIDBFOLDER
fi

cd $NIIFOLDER
for SUB in `ls -d *mo`;do
	cd $DATAFOLDER
	filelist="dicom/$SUB/MR-SE0*6shells"
	for file in $filelist;do
		`echo $rsyncommand $file $MIDBFOLDER`
	done
done
