#!/bin/bash
PROJECT=baby-infant
DATAFOLDER=/home/porto-raid2/nestrasil-data/$PROJECT
DONORDIC=$1
PRTCL=$2

LIST=$DATAFOLDER/subject_list_20210327.txt
DICOMFOLDER=$DATAFOLDER/dicom
NIIFOLDER=$DATAFOLDER/nii
RESULTFOLDER=$DATAFOLDER/results
EXCLUDELISTFOLDER=$RESULTFOLDER/exclude
MODFILEFOLDER=$RESULTFOLDER/manual-modification

#MPRRESULT=$RESULTFOLDER/mprage
if [ $DONORDIC -eq 1 ];then
	DMRI79RESULT=$RESULTFOLDER/dmri79-nordic
	DMRI6SHELLRESULT=$RESULTFOLDER/dmri-6shell-nordic
elif [ $DONORDIC -eq 2 ];then
	DMRI79RESULT=$RESULTFOLDER/dmri79-offline
	DMRI6SHELLRESULT=$RESULTFOLDER/dmri-6shell-offline
else
	DMRI79RESULT=$RESULTFOLDER/dmri79
	DMRI6SHELLRESULT=$RESULTFOLDER/dmri-6shell
fi
NORDICRESULT=$RESULTFOLDER/dmri-nordic-preproc
OFFLINERESULT=$RESULTFOLDER/dmri-offline-preproc

#FSFOLDER=$DATAFOLDER/results/fs
#ITKFOLDER=$DATAFOLDER/results/itk-snap

OLDFOLDER=`pwd`
cd $NIIFOLDER

if [ ! -d $RESULTFOLDER ];then
	mkdir $RESULTFOLDER
        chmod 770 $RESULTFOLDER
fi
#if [ ! -d $MPRRESULT ];then
#		mkdir $MPRRESULT
#        chmod 770 $MPRRESULT
#fi
if [ ! -d $DMRI79RESULT ];then
	mkdir $DMRI79RESULT
        chmod 770 $DMRI79RESULT
fi
if [ ! -d $DMRI6SHELLRESULT ];then
	mkdir $DMRI6SHELLRESULT
        chmod 770 $DMRI6SHELLRESULT
fi

#for SUB in `cat $LIST`;do
for SUB in $3;do #      MNBCP372377 MNBCP552990 MNBCP601017 MNBCP629130 MNBCP981664 MNBCP380510 20180423-ST001-MNBCP726893-v04-1-11mo
	if [ $DONORDIC -eq 1 ];then
		if [ -f $NORDICRESULT/$SUB/NORDIC_2*DWIdir79AP*.nii.gz ] && [ $PRTCL == "dmri79" ];then
			nice -n19 msp_babyinfant_dmri_process.sh $NIIFOLDER/$SUB $DMRI79RESULT/$SUB $NORDICRESULT/$SUB $SUB dmri79-nordic $MODFILEFOLDER
		fi
		if [ -f $NORDICRESULT/$SUB/NORDIC_2*DWIAPbHCPpilotoption16shell*.nii.gz ] && [ $PRTCL == "6shell" ];then
			nice -n19 msp_babyinfant_dmri_process.sh $NIIFOLDER/$SUB $DMRI6SHELLRESULT/$SUB $NORDICRESULT/$SUB $SUB dmri-6shell-nordic $MODFILEFOLDER
		fi
	elif [ $DONORDIC -eq 2 ];then
		if [ -f $OFFLINERESULT/$SUB/offline_2*DWIdir79AP*.nii.gz ] && [ $PRTCL == "dmri79" ];then
			nice -n19 msp_babyinfant_dmri_process.sh $NIIFOLDER/$SUB $DMRI79RESULT/$SUB $OFFLINERESULT/$SUB $SUB dmri79-offline $MODFILEFOLDER
		fi
		if [ -f $OFFLINERESULT/$SUB/offline_2*DWIAPbHCPpilotoption16shell*.nii.gz ] && [ $PRTCL == "6shell" ];then
			nice -n19 msp_babyinfant_dmri_process.sh $NIIFOLDER/$SUB $DMRI6SHELLRESULT/$SUB $OFFLINERESULT/$SUB $SUB dmri-6shell-offline $MODFILEFOLDER
		fi
	else
		if [ -f $NIIFOLDER/$SUB/2*DWIdir79AP*.bval ] && [ $PRTCL == "dmri79" ];then
			nice -n19 msp_babyinfant_dmri_process.sh $NIIFOLDER/$SUB $DMRI79RESULT/$SUB $NORDICRESULT/$SUB $SUB dmri79 $MODFILEFOLDER
		fi
		if [ -f $NIIFOLDER/$SUB/2*DWIAPbHCPpilotoption16shell*.bval ] && [ $PRTCL == "6shell" ];then
			nice -n19 msp_babyinfant_dmri_process.sh $NIIFOLDER/$SUB $DMRI6SHELLRESULT/$SUB $NORDICRESULT/$SUB $SUB dmri-6shell $MODFILEFOLDER
		fi
	fi
done
