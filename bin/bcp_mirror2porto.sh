#!/bin/bash
DATAFOLDER=rlaboune@mesabi.msi.umn.edu:/home/shapiroe/shared/baby-infant
MIRRORFOLDER=/home/porto-raid4/nestrasil-data/msi-rsync
#MIRRORFOLDER=/home/porto-raid3/nestrasil-data/baby-infant

#DATAFOLDER=/home/shapiroe/shared/baby-infant
#MIRRORFOLDER=labounek@porto.cmrr.umn.edu:/home/porto-raid3/nestrasil-data/baby-infant

rsyncommand="rsync -e ssh -avzur --no-o --no-g --relative"

if [ ! -d $MIRRORFOLDER ];then
	mkdir -p $MIRRORFOLDER
	chmod 770 $MIRRORFOLDER
fi

#cd $DATAFOLDER
#`echo $rsyncommand results/dmri79-nordic results/dmri79-offline results/dmri-6shell-nordic results/dmri-6shell-offline results/snr-dmri79-nordic results/snr-dmri79-offline results/snr-dmri-6shell-nordic results/snr-dmri-6shell-offline results/tsnr-dmri79-nordic results/tsnr-dmri79-offline results/tsnr-dmri-6shell-nordic results/tsnr-dmri-6shell-offline $MIRRORFOLDER` # results/dmri79 results/dmri-6shell results/snr-dmri79 results/snr-dmri-6shell results/tsnr-dmri79 results/tsnr-dmri-6shell

`echo $rsyncommand $DATAFOLDER/tables $DATAFOLDER/results/dmri79-nordic $DATAFOLDER/results/dmri79-offline $DATAFOLDER/results/dmri-6shell-nordic $DATAFOLDER/results/dmri-6shell-offline $DATAFOLDER/results/snr-dmri79-nordic $DATAFOLDER/results/snr-dmri79-offline $DATAFOLDER/results/snr-dmri-6shell-nordic $DATAFOLDER/results/snr-dmri-6shell-offline $DATAFOLDER/results/tsnr-dmri79-nordic $DATAFOLDER/results/tsnr-dmri79-offline $DATAFOLDER/results/tsnr-dmri-6shell-nordic $DATAFOLDER/results/tsnr-dmri-6shell-offline $DATAFOLDER/results/dmri79 $DATAFOLDER/results/dmri-6shell $DATAFOLDER/results/snr-dmri79 $DATAFOLDER/results/snr-dmri-6shell $DATAFOLDER/results/tsnr-dmri79 $DATAFOLDER/results/tsnr-dmri-6shell $MIRRORFOLDER` # 
rm -r rlaboune@mesabi.msi.umn.edu\:
