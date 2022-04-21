#!/bin/bash
DATAFOLDER=/home/range1-raid1/labounek/data-on-porto/baby-infant
NIIFOLDER=$DATAFOLDER/nii
NORDICFOLDER=$DATAFOLDER/results/dmri-nordic-preproc

LIST=$DATAFOLDER/subject_list_20210503.txt-XXXX

for SUB in `cat $LIST`;do
	SUBID=$(echo $SUB | cut -d '-' -f3)
	DATE=$(echo $SUB | cut -d '-' -f1)
	for SUFFIX in nii.gz bval bvec json;do
		for PH in PA AP;do
			mv $NIIFOLDER/$SUB/${DATE}_*DWIdir79${PH}*.$SUFFIX $NIIFOLDER/$SUB/${DATE}-${SUBID}-DWIdir79${PH}.$SUFFIX
			mv $NIIFOLDER/$SUB/${DATE}_*DWI${PH}bHCPpilotoption16shells*.$SUFFIX $NIIFOLDER/$SUB/${DATE}-${SUBID}-DWI${PH}bHCPpilotoption16shells.$SUFFIX
			if [ $SUFFIX == "nii.gz" ];then
				mv $NORDICFOLDER/$SUB/NORDIC_${DATE}_*DWIdir79${PH}*.$SUFFIX $NORDICFOLDER/$SUB/NORDIC_${DATE}-${SUBID}-DWIdir79${PH}.$SUFFIX
				mv $NORDICFOLDER/$SUB/NORDIC_${DATE}_*DWI${PH}bHCPpilotoption16shells*.$SUFFIX $NORDICFOLDER/$SUB/NORDIC_${DATE}-${SUBID}-DWI${PH}bHCPpilotoption16shells.$SUFFIX
			fi
		done
	done
done


