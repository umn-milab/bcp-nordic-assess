#!/bin/bash
DATAFOLDER=$4
DONORDIC=$1
PRTCL=$2

# Define BINDIR
export BINDIR=$(echo $0 | sed 's:/[^/]*$::' | sed 's:/[^/]*$::')

# Looking for source config file which setup paths to libraries as MATLAB, SPM, FSL or SCT
# There are two possible locations ~/.dcm-pro/config and $BINDIR/etc/config
# ~/.dcm-pro/config overwrites $BINDIR/etc/config setting if same variable is setup over both files
source "$BINDIR"/etc/config
if [ -f ~/.bcp-nordic-assess/config ];then
	source ~/.bcp-nordic-assess/config
fi

source $ANACONDA3/bin/activate

ls ~/.bcp-nordic-assess/config
echo $BINDIR
echo $ANACONDA3
ls $ANACONDA3/bin/activate
which dwiextract
exit

DICOMFOLDER=$DATAFOLDER/dicom
NIIFOLDER=$DATAFOLDER/nii
RESULTFOLDER=$DATAFOLDER/results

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

cd $NIIFOLDER

if [ ! -d $RESULTFOLDER ];then
	mkdir $RESULTFOLDER
        chmod 770 $RESULTFOLDER
fi
if [ ! -d $DMRI79RESULT ];then
	mkdir $DMRI79RESULT
        chmod 770 $DMRI79RESULT
fi
if [ ! -d $DMRI6SHELLRESULT ];then
	mkdir $DMRI6SHELLRESULT
        chmod 770 $DMRI6SHELLRESULT
fi

for SUB in $3;do
	if [ $DONORDIC -eq 1 ];then
		if [ -f $RESULTFOLDER/dmri79-nordic/$SUB/data.nii.gz ] && [ $PRTCL == "dmri79" ];then
			nice -n19 bcp_tsnr_process.sh $RESULTFOLDER/dmri79-nordic/$SUB $DMRI79RESULT/$SUB $NORDICRESULT/$SUB $SUB dmri79-nordic 
		fi
		if [ -f $RESULTFOLDER/dmri-6shell-nordic/$SUB/data.nii.gz ] && [ $PRTCL == "6shell" ];then
			nice -n19 bcp_tsnr_process.sh $RESULTFOLDER/dmri-6shell-nordic/$SUB $DMRI6SHELLRESULT/$SUB $NORDICRESULT/$SUB $SUB dmri-6shell-nordic 
		fi
	elif [ $DONORDIC -eq 2 ];then
		if [ -f $RESULTFOLDER/dmri79-offline/$SUB/data.nii.gz ] && [ $PRTCL == "dmri79" ];then
			nice -n19 bcp_tsnr_process.sh $RESULTFOLDER/dmri79-offline/$SUB $DMRI79RESULT/$SUB $NORDICRESULT/$SUB $SUB dmri79-offline 
		fi
		if [ -f $RESULTFOLDER/dmri-6shell-offline/$SUB/data.nii.gz ] && [ $PRTCL == "6shell" ];then
			nice -n19 bcp_tsnr_process.sh $RESULTFOLDER/dmri-6shell-offline/$SUB $DMRI6SHELLRESULT/$SUB $NORDICRESULT/$SUB $SUB dmri-6shell-offline
		fi
	else
		if [ -f $RESULTFOLDER/dmri79/$SUB/data.nii.gz ] && [ $PRTCL == "dmri79" ];then
			nice -n19 bcp_tsnr_process.sh $RESULTFOLDER/dmri79/$SUB $DMRI79RESULT/$SUB $NORDICRESULT/$SUB $SUB dmri79 
		fi
		if [ -f $RESULTFOLDER/dmri-6shell/$SUB/data.nii.gz ] && [ $PRTCL == "6shell" ];then
			nice -n19 bcp_tsnr_process.sh $RESULTFOLDER/dmri-6shell/$SUB $DMRI6SHELLRESULT/$SUB $NORDICRESULT/$SUB $SUB dmri-6shell 
		fi
	fi
done
