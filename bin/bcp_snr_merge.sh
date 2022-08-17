#!/bin/bash

DATAFOLDER=$1
#DATAFOLDER=/home/porto-raid2/nestrasil-data/baby-infant
#DATAFOLDER=/home/shapiroe/shared/baby-infant

NIIFOLDER=$DATAFOLDER/nii
RESULTFOLDER=$DATAFOLDER/results
TABLEFOLDER=$DATAFOLDER/tables

echo -e "SUBID\tb0\tb500\tb1000\tb1500\tb2000\tb2500\tb3000" > $RESULTFOLDER/dmri-6shell_pa_snrdwibrain.tsv
echo -e "SUBID\tb0\tb500\tb1000\tb1500\tb2000\tb2500\tb3000" > $RESULTFOLDER/dmri-6shell_ap_snrdwibrain.tsv
echo -e "SUBID\tb0\tb500\tb1000\tb1500\tb2000\tb2500\tb3000" > $RESULTFOLDER/dmri-6shell-nordic_pa_snrdwibrain.tsv
echo -e "SUBID\tb0\tb500\tb1000\tb1500\tb2000\tb2500\tb3000" > $RESULTFOLDER/dmri-6shell-nordic_ap_snrdwibrain.tsv
echo -e "SUBID\tb0\tb500\tb1000\tb1500\tb2000\tb2500\tb3000" > $RESULTFOLDER/dmri-6shell-offline_pa_snrdwibrain.tsv
echo -e "SUBID\tb0\tb500\tb1000\tb1500\tb2000\tb2500\tb3000" > $RESULTFOLDER/dmri-6shell-offline_ap_snrdwibrain.tsv
echo -e "SUBID\tb0\tb1500\tb3000" > $RESULTFOLDER/dmri79_pa_snrdwibrain.tsv
echo -e "SUBID\tb0\tb1500\tb3000" > $RESULTFOLDER/dmri79_ap_snrdwibrain.tsv
echo -e "SUBID\tb0\tb1500\tb3000" > $RESULTFOLDER/dmri79-nordic_pa_snrdwibrain.tsv
echo -e "SUBID\tb0\tb1500\tb3000" > $RESULTFOLDER/dmri79-nordic_ap_snrdwibrain.tsv
echo -e "SUBID\tb0\tb1500\tb3000" > $RESULTFOLDER/dmri79-offline_pa_snrdwibrain.tsv
echo -e "SUBID\tb0\tb1500\tb3000" > $RESULTFOLDER/dmri79-offline_ap_snrdwibrain.tsv

echo -e "SUBID\tb0\tb500\tb1000\tb1500\tb2000\tb2500\tb3000" > $RESULTFOLDER/dmri-6shell_pa_snrdwithalamus.tsv
echo -e "SUBID\tb0\tb500\tb1000\tb1500\tb2000\tb2500\tb3000" > $RESULTFOLDER/dmri-6shell_ap_snrdwithalamus.tsv
echo -e "SUBID\tb0\tb500\tb1000\tb1500\tb2000\tb2500\tb3000" > $RESULTFOLDER/dmri-6shell-nordic_pa_snrdwithalamus.tsv
echo -e "SUBID\tb0\tb500\tb1000\tb1500\tb2000\tb2500\tb3000" > $RESULTFOLDER/dmri-6shell-nordic_ap_snrdwithalamus.tsv
echo -e "SUBID\tb0\tb500\tb1000\tb1500\tb2000\tb2500\tb3000" > $RESULTFOLDER/dmri-6shell-offline_pa_snrdwithalamus.tsv
echo -e "SUBID\tb0\tb500\tb1000\tb1500\tb2000\tb2500\tb3000" > $RESULTFOLDER/dmri-6shell-offline_ap_snrdwithalamus.tsv
echo -e "SUBID\tb0\tb1500\tb3000" > $RESULTFOLDER/dmri79_pa_snrdwithalamus.tsv
echo -e "SUBID\tb0\tb1500\tb3000" > $RESULTFOLDER/dmri79_ap_snrdwithalamus.tsv
echo -e "SUBID\tb0\tb1500\tb3000" > $RESULTFOLDER/dmri79-nordic_pa_snrdwithalamus.tsv
echo -e "SUBID\tb0\tb1500\tb3000" > $RESULTFOLDER/dmri79-nordic_ap_snrdwithalamus.tsv
echo -e "SUBID\tb0\tb1500\tb3000" > $RESULTFOLDER/dmri79-offline_pa_snrdwithalamus.tsv
echo -e "SUBID\tb0\tb1500\tb3000" > $RESULTFOLDER/dmri79-offline_ap_snrdwithalamus.tsv

echo -e "SUBID\tb0\tb500\tb1000\tb1500\tb2000\tb2500\tb3000" > $RESULTFOLDER/dmri-6shell_pa_snrdwicc.tsv
echo -e "SUBID\tb0\tb500\tb1000\tb1500\tb2000\tb2500\tb3000" > $RESULTFOLDER/dmri-6shell_ap_snrdwicc.tsv
echo -e "SUBID\tb0\tb500\tb1000\tb1500\tb2000\tb2500\tb3000" > $RESULTFOLDER/dmri-6shell-nordic_pa_snrdwicc.tsv
echo -e "SUBID\tb0\tb500\tb1000\tb1500\tb2000\tb2500\tb3000" > $RESULTFOLDER/dmri-6shell-nordic_ap_snrdwicc.tsv
echo -e "SUBID\tb0\tb500\tb1000\tb1500\tb2000\tb2500\tb3000" > $RESULTFOLDER/dmri-6shell-offline_pa_snrdwicc.tsv
echo -e "SUBID\tb0\tb500\tb1000\tb1500\tb2000\tb2500\tb3000" > $RESULTFOLDER/dmri-6shell-offline_ap_snrdwicc.tsv
echo -e "SUBID\tb0\tb1500\tb3000" > $RESULTFOLDER/dmri79_pa_snrdwicc.tsv
echo -e "SUBID\tb0\tb1500\tb3000" > $RESULTFOLDER/dmri79_ap_snrdwicc.tsv
echo -e "SUBID\tb0\tb1500\tb3000" > $RESULTFOLDER/dmri79-nordic_pa_snrdwicc.tsv
echo -e "SUBID\tb0\tb1500\tb3000" > $RESULTFOLDER/dmri79-nordic_ap_snrdwicc.tsv
echo -e "SUBID\tb0\tb1500\tb3000" > $RESULTFOLDER/dmri79-offline_pa_snrdwicc.tsv
echo -e "SUBID\tb0\tb1500\tb3000" > $RESULTFOLDER/dmri79-offline_ap_snrdwicc.tsv

for ph in pa ap;do
	for roi in `echo "cc slf cst"`;do
		echo -e "SUBID\tb0\tb500\tb1000\tb1500\tb2000\tb2500\tb3000" > $RESULTFOLDER/dmri-6shell_${ph}_snrdwi_ants_jhu_${roi}.tsv
		echo -e "SUBID\tb0\tb500\tb1000\tb1500\tb2000\tb2500\tb3000" > $RESULTFOLDER/dmri-6shell-nordic_${ph}_snrdwi_ants_jhu_${roi}.tsv
		echo -e "SUBID\tb0\tb500\tb1000\tb1500\tb2000\tb2500\tb3000" > $RESULTFOLDER/dmri-6shell-offline_${ph}_snrdwi_ants_jhu_${roi}.tsv
		echo -e "SUBID\tb0\tb1500\tb3000" > $RESULTFOLDER/dmri79_${ph}_snrdwi_ants_jhu_${roi}.tsv
		echo -e "SUBID\tb0\tb1500\tb3000" > $RESULTFOLDER/dmri79-nordic_${ph}_snrdwi_ants_jhu_${roi}.tsv
		echo -e "SUBID\tb0\tb1500\tb3000" > $RESULTFOLDER/dmri79-offline_${ph}_snrdwi_ants_jhu_${roi}.tsv
	done
done
	

cd $NIIFOLDER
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
			for ph in pa ap;do
			    if [ -f $RESULTFOLDER/snr-$folder/$SUB/${ph}_snrdwibrain.tsv ] && [ $SUB != "20181029-ST001-MNBCP439999-v04-2-20mo" ]; then
				    tail -n 1 $RESULTFOLDER/snr-$folder/$SUB/${ph}_snrdwibrain.tsv >> $RESULTFOLDER/${folder}_${ph}_snrdwibrain.tsv
			    else
			        if [ $PRCTL == "6shell" ];then
					    echo -e "$SUB\tNaN\tNaN\tNaN\tNaN\tNaN\tNaN\tNaN" >> $RESULTFOLDER/${folder}_${ph}_snrdwibrain.tsv
				    else
					    echo -e "$SUB\tNaN\tNaN\tNaN" >> $RESULTFOLDER/${folder}_${ph}_snrdwibrain.tsv
				    fi
			    fi
				if [ -f $RESULTFOLDER/snr-$folder/$SUB/${ph}_snrdwicc.tsv ]; then
					tail -n 1 $RESULTFOLDER/snr-$folder/$SUB/${ph}_snrdwicc.tsv >> $RESULTFOLDER/${folder}_${ph}_snrdwicc.tsv
				fi
				if [ -f $RESULTFOLDER/snr-$folder/$SUB/${ph}_snrdwithalamus.tsv ]; then
					tail -n 1 $RESULTFOLDER/snr-$folder/$SUB/${ph}_snrdwithalamus.tsv >> $RESULTFOLDER/${folder}_${ph}_snrdwithalamus.tsv
				fi
				for roi in `echo "cc slf cst"`;do
				    if [ -f $RESULTFOLDER/snr-$folder/$SUB/${ph}_ants_jhu_${roi}_snr.tsv ] && [ $SUB != "20181029-ST001-MNBCP439999-v04-2-20mo" ]; then
					    tail -n 1 $RESULTFOLDER/snr-$folder/$SUB/${ph}_ants_jhu_${roi}_snr.tsv >> $RESULTFOLDER/${folder}_${ph}_snrdwi_ants_jhu_${roi}.tsv
		            else
		                if [ $PRCTL == "6shell" ];then
					        echo -e "$SUB\tNaN\tNaN\tNaN\tNaN\tNaN\tNaN\tNaN" >> $RESULTFOLDER/${folder}_${ph}_snrdwi_ants_jhu_${roi}.tsv
				        else
					        echo -e "$SUB\tNaN\tNaN\tNaN" >> $RESULTFOLDER/${folder}_${ph}_snrdwi_ants_jhu_${roi}.tsv
				        fi
		            fi
				done
			done
		done
	done
done

chmod 660 $RESULTFOLDER/*_snrdwi*.tsv
mv $RESULTFOLDER/*_snrdwi*.tsv $TABLEFOLDER

# CLEAN RESULTS: and keep extracted data
#cd /home/range1-raid1/labounek/data-on-porto/baby-infant/results
#rm snr-dmri*/20180713-ST001-MNBCP380510-v01-1-19mo/*.tsv
#rm snr-dmri*/20180713-ST001-MNBCP380510-v01-1-19mo/*.txt
#rm snr-dmri*/20180713-ST001-MNBCP380510-v01-1-19mo/*air*
