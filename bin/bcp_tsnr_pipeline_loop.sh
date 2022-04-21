#!/bin/bash
PROJECT=baby-infant
DATAFOLDER=/home/porto-raid2/nestrasil-data/$PROJECT

NIIFOLDER=$DATAFOLDER/nii
RESULTFOLDER=$DATAFOLDER/results
TABLEFOLDER=$DATAFOLDER/tables

echo -e "SUBID\tb0\tb500\tb1000\tb1500\tb2000\tb2500\tb3000" > $RESULTFOLDER/dmri-6shell_tsnrdwibrain.tsv
echo -e "SUBID\tb0\tb500\tb1000\tb1500\tb2000\tb2500\tb3000" > $RESULTFOLDER/dmri-6shell-nordic_tsnrdwibrain.tsv
echo -e "SUBID\tb0\tb500\tb1000\tb1500\tb2000\tb2500\tb3000" > $RESULTFOLDER/dmri-6shell-offline_tsnrdwibrain.tsv
echo -e "SUBID\tb0\tb1500\tb3000" > $RESULTFOLDER/dmri79_tsnrdwibrain.tsv
echo -e "SUBID\tb0\tb1500\tb3000" > $RESULTFOLDER/dmri79-nordic_tsnrdwibrain.tsv
echo -e "SUBID\tb0\tb1500\tb3000" > $RESULTFOLDER/dmri79-offline_tsnrdwibrain.tsv

echo -e "SUBID\tb0\tb500\tb1000\tb1500\tb2000\tb2500\tb3000" > $RESULTFOLDER/dmri-6shell_fwhm.tsv
echo -e "SUBID\tb0\tb500\tb1000\tb1500\tb2000\tb2500\tb3000" > $RESULTFOLDER/dmri-6shell-nordic_fwhm.tsv
echo -e "SUBID\tb0\tb500\tb1000\tb1500\tb2000\tb2500\tb3000" > $RESULTFOLDER/dmri-6shell-offline_fwhm.tsv
echo -e "SUBID\tb0\tb1500\tb3000" > $RESULTFOLDER/dmri79_fwhm.tsv
echo -e "SUBID\tb0\tb1500\tb3000" > $RESULTFOLDER/dmri79-nordic_fwhm.tsv
echo -e "SUBID\tb0\tb1500\tb3000" > $RESULTFOLDER/dmri79-offline_fwhm.tsv

cd $NIIFOLDER
#for SUB in 20180713-ST001-MNBCP380510-v01-1-19mo; do
for SUB in `ls -d 20*mo`; do
	for PRCTL in 6shell dmri79; do
		for donordic in 2 0 1;do
			if [ $donordic -eq 0 ] && [ $PRCTL == "6shell" ];then
				folder="dmri-$PRCTL"
			elif [ $donordic -eq 1 ] && [ $PRCTL == "6shell" ];then
				folder="dmri-$PRCTL-nordic"
			elif [ $donordic -eq 2 ] && [ $PRCTL == "6shell" ];then
				folder="dmri-$PRCTL-offline"
			elif [ $donordic -eq 0 ] && [ $PRCTL == "dmri79" ];then
				folder="$PRCTL"
			elif [ $donordic -eq 1 ] && [ $PRCTL == "dmri79" ];then
				folder="$PRCTL-nordic"
			elif [ $donordic -eq 2 ] && [ $PRCTL == "dmri79" ];then
				folder="$PRCTL-offline"
			fi
			if [ -f $RESULTFOLDER/$folder/$SUB/data.nii.gz ]; then
				msp_babyinfant_tsnr_pipeline.sh $donordic $PRCTL $SUB
				tail -n 1 $RESULTFOLDER/tsnr-$folder/$SUB/tsnrdwibrain.tsv >> $RESULTFOLDER/${folder}_tsnrdwibrain.tsv
				tail -n 1 $RESULTFOLDER/tsnr-$folder/$SUB/fwhm.tsv >> $RESULTFOLDER/${folder}_fwhm.tsv
			else
				if [ $PRCTL == "6shell" ];then
					echo -e "$SUB\tNaN\tNaN\tNaN\tNaN\tNaN\tNaN\tNaN" >> $RESULTFOLDER/${folder}_tsnrdwibrain.tsv
					echo -e "$SUB\tNaN\tNaN\tNaN\tNaN\tNaN\tNaN\tNaN" >> $RESULTFOLDER/${folder}_fwhm.tsv
				else
					echo -e "$SUB\tNaN\tNaN\tNaN" >> $RESULTFOLDER/${folder}_tsnrdwibrain.tsv
					echo -e "$SUB\tNaN\tNaN\tNaN" >> $RESULTFOLDER/${folder}_fwhm.tsv
				fi
			fi
		done
	done
done

mv $RESULTFOLDER/dmri-6shell_tsnrdwibrain.tsv $TABLEFOLDER/dmri-6shell_tsnrdwibrain.tsv
mv $RESULTFOLDER/dmri-6shell-nordic_tsnrdwibrain.tsv $TABLEFOLDER/dmri-6shell-nordic_tsnrdwibrain.tsv
mv $RESULTFOLDER/dmri-6shell-offline_tsnrdwibrain.tsv $TABLEFOLDER/dmri-6shell-offline_tsnrdwibrain.tsv
mv $RESULTFOLDER/dmri79_tsnrdwibrain.tsv $TABLEFOLDER/dmri79_tsnrdwibrain.tsv
mv $RESULTFOLDER/dmri79-nordic_tsnrdwibrain.tsv $TABLEFOLDER/dmri79-nordic_tsnrdwibrain.tsv
mv $RESULTFOLDER/dmri79-offline_tsnrdwibrain.tsv $TABLEFOLDER/dmri79-offline_tsnrdwibrain.tsv

mv $RESULTFOLDER/dmri-6shell_fwhm.tsv $TABLEFOLDER/dmri-6shell_fwhm.tsv
mv $RESULTFOLDER/dmri-6shell-nordic_fwhm.tsv $TABLEFOLDER/dmri-6shell-nordic_fwhm.tsv
mv $RESULTFOLDER/dmri-6shell-offline_fwhm.tsv $TABLEFOLDER/dmri-6shell-offline_fwhm.tsv
mv $RESULTFOLDER/dmri79_fwhm.tsv $TABLEFOLDER/dmri79_fwhm.tsv
mv $RESULTFOLDER/dmri79-nordic_fwhm.tsv $TABLEFOLDER/dmri79-nordic_fwhm.tsv
mv $RESULTFOLDER/dmri79-offline_fwhm.tsv $TABLEFOLDER/dmri79-offline_fwhm.tsv
