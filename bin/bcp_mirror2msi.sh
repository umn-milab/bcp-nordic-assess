#!/bin/bash
DATAFOLDER=/home/porto-raid3/nestrasil-data/baby-infant
MIRRORFOLDER=rlaboune@mesabi.msi.umn.edu:/home/shapiroe/shared/baby-infant

rsyncommand="rsync -e ssh -avzur --no-o --no-g --relative"

if [ ! -d $MIRRORFOLDER ];then
	mkdir -p $MIRRORFOLDER
	chmod 770 $MIRRORFOLDER
fi

cd $DATAFOLDER
`echo $rsyncommand nii results/dmri-offline-preproc results/dmri-nordic-preproc results/dmri79 results/dmri-6shell results/snr-dmri79 results/snr-dmri-6shell results/tsnr-dmri79 results/tsnr-dmri-6shell $MIRRORFOLDER` # results/dmri79 results/dmri-6shell results/snr-dmri79 results/snr-dmri-6shell results/tsnr-dmri79 results/tsnr-dmri-6shell
