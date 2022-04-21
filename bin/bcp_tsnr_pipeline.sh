#!/bin/bash
PROJECT=baby-infant
DATAFOLDER=/home/porto-raid2/nestrasil-data/$PROJECT
DONORDIC=$1
PRTCL=$2

LIST=$DATAFOLDER/subject_list_20210327.txt
DICOMFOLDER=$DATAFOLDER/dicom
NIIFOLDER=$DATAFOLDER/nii
RESULTFOLDER=$DATAFOLDER/results

#MPRRESULT=$RESULTFOLDER/mprage
NORDICRESULT=$RESULTFOLDER/dmri-nordic-preproc
if [ $DONORDIC -eq 1 ];then
	DMRI79RESULT=$RESULTFOLDER/tsnr-dmri79-nordic
	DMRI6SHELLRESULT=$RESULTFOLDER/tsnr-dmri-6shell-nordic
elif [ $DONORDIC -eq 2 ];then
	DMRI79RESULT=$RESULTFOLDER/tsnr-dmri79-offline
	DMRI6SHELLRESULT=$RESULTFOLDER/tsnr-dmri-6shell-offline
	NORDICRESULT=$RESULTFOLDER/dmri-offline-preproc
else
	DMRI79RESULT=$RESULTFOLDER/tsnr-dmri79
	DMRI6SHELLRESULT=$RESULTFOLDER/tsnr-dmri-6shell
fi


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
		if [ -f $RESULTFOLDER/dmri79-nordic/$SUB/data.nii.gz ] && [ $PRTCL == "dmri79" ];then
			nice -n19 msp_babyinfant_tsnr_process.sh $RESULTFOLDER/dmri79-nordic/$SUB $DMRI79RESULT/$SUB $NORDICRESULT/$SUB $SUB dmri79-nordic 
		fi
		if [ -f $RESULTFOLDER/dmri-6shell-nordic/$SUB/data.nii.gz ] && [ $PRTCL == "6shell" ];then
			nice -n19 msp_babyinfant_tsnr_process.sh $RESULTFOLDER/dmri-6shell-nordic/$SUB $DMRI6SHELLRESULT/$SUB $NORDICRESULT/$SUB $SUB dmri-6shell-nordic 
		fi
	elif [ $DONORDIC -eq 2 ];then
		if [ -f $RESULTFOLDER/dmri79-offline/$SUB/data.nii.gz ] && [ $PRTCL == "dmri79" ];then
			nice -n19 msp_babyinfant_tsnr_process.sh $RESULTFOLDER/dmri79-offline/$SUB $DMRI79RESULT/$SUB $NORDICRESULT/$SUB $SUB dmri79-offline 
		fi
		if [ -f $RESULTFOLDER/dmri-6shell-offline/$SUB/data.nii.gz ] && [ $PRTCL == "6shell" ];then
			nice -n19 msp_babyinfant_tsnr_process.sh $RESULTFOLDER/dmri-6shell-offline/$SUB $DMRI6SHELLRESULT/$SUB $NORDICRESULT/$SUB $SUB dmri-6shell-offline
		fi
	else
		if [ -f $RESULTFOLDER/dmri79/$SUB/data.nii.gz ] && [ $PRTCL == "dmri79" ];then
			nice -n19 msp_babyinfant_tsnr_process.sh $RESULTFOLDER/dmri79/$SUB $DMRI79RESULT/$SUB $NORDICRESULT/$SUB $SUB dmri79 
		fi
		if [ -f $RESULTFOLDER/dmri-6shell/$SUB/data.nii.gz ] && [ $PRTCL == "6shell" ];then
			nice -n19 msp_babyinfant_tsnr_process.sh $RESULTFOLDER/dmri-6shell/$SUB $DMRI6SHELLRESULT/$SUB $NORDICRESULT/$SUB $SUB dmri-6shell 
		fi
	fi
done
