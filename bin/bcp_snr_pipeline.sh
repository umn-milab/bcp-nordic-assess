#!/bin/bash
DATAFOLDER=$4
DONORDIC=$1
PRTCL=$2
MAXCPUS=$5

# Define BINDIR
export BINDIR=$(echo $0 | sed 's:/[^/]*$::' | sed 's:/[^/]*$::')

# Looking for source config file which setup paths to libraries as MATLAB, SPM, FSL or SCT
# There are two possible locations ~/.dcm-pro/config and $BINDIR/etc/config
# ~/.dcm-pro/config overwrites $BINDIR/etc/config setting if same variable is setup over both files
source "$BINDIR"/etc/config
if [ -f ~/.bcp-nordic-assess/config ];then
	source ~/.bcp-nordic-assess/config
fi

DICOMFOLDER=$DATAFOLDER/dicom
NIIFOLDER=$DATAFOLDER/nii
RESULTFOLDER=$DATAFOLDER/results

NORDICRESULT=$RESULTFOLDER/dmri-nordic-preproc
if [ $DONORDIC -eq 1 ];then
	DMRI79RESULT=$RESULTFOLDER/snr-dmri79-nordic
	DMRI6SHELLRESULT=$RESULTFOLDER/snr-dmri-6shell-nordic	
elif [ $DONORDIC -eq 2 ];then
	DMRI79RESULT=$RESULTFOLDER/snr-dmri79-offline
	DMRI6SHELLRESULT=$RESULTFOLDER/snr-dmri-6shell-offline
	NORDICRESULT=$RESULTFOLDER/dmri-offline-preproc
else
	DMRI79RESULT=$RESULTFOLDER/snr-dmri79
	DMRI6SHELLRESULT=$RESULTFOLDER/snr-dmri-6shell
fi

OFFLINERESULT=$RESULTFOLDER/dmri-offline-preproc
MASKFOLDER=$RESULTFOLDER/snr-mask-manual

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
		if [ -f $NORDICRESULT/$SUB/NORDIC_2*DWIdir79AP*.nii.gz ] && [ $PRTCL == "dmri79" ];then
			nice -n19 bcp_snr_process.sh $NIIFOLDER/$SUB $DMRI79RESULT/$SUB $NORDICRESULT/$SUB $SUB dmri79-nordic $MASKFOLDER/snr-dmri79-nordic/$SUB $MAXCPUS
		fi
		if [ -f $NORDICRESULT/$SUB/NORDIC_2*DWIAPbHCPpilotoption16shell*.nii.gz ] && [ $PRTCL == "6shell" ];then
			nice -n19 bcp_snr_process.sh $NIIFOLDER/$SUB $DMRI6SHELLRESULT/$SUB $NORDICRESULT/$SUB $SUB dmri-6shell-nordic $MASKFOLDER/snr-dmri-6shell-nordic/$SUB $MAXCPUS
		fi
	elif [ $DONORDIC -eq 2 ];then
		if [ -f $NORDICRESULT/$SUB/offline_2*DWIdir79AP*.nii.gz ] && [ $PRTCL == "dmri79" ];then
			nice -n19 bcp_snr_process.sh $NIIFOLDER/$SUB $DMRI79RESULT/$SUB $NORDICRESULT/$SUB $SUB dmri79-offline $MASKFOLDER/snr-dmri79-offline/$SUB $MAXCPUS
		fi
		if [ -f $NORDICRESULT/$SUB/offline_2*DWIAPbHCPpilotoption16shell*.nii.gz ] && [ $PRTCL == "6shell" ];then
			nice -n19 bcp_snr_process.sh $NIIFOLDER/$SUB $DMRI6SHELLRESULT/$SUB $NORDICRESULT/$SUB $SUB dmri-6shell-offline $MASKFOLDER/snr-dmri-6shell-offline/$SUB $MAXCPUS
		fi
	else
		if [ -f $NIIFOLDER/$SUB/2*DWIdir79AP*.bval ] && [ $PRTCL == "dmri79" ];then
			nice -n19 bcp_snr_process.sh $NIIFOLDER/$SUB $DMRI79RESULT/$SUB $NORDICRESULT/$SUB $SUB dmri79 $MASKFOLDER/snr-dmri79/$SUB $MAXCPUS
		fi
		if [ -f $NIIFOLDER/$SUB/2*DWIAPbHCPpilotoption16shell*.bval ] && [ $PRTCL == "6shell" ];then
			nice -n19 bcp_snr_process.sh $NIIFOLDER/$SUB $DMRI6SHELLRESULT/$SUB $NORDICRESULT/$SUB $SUB dmri-6shell $MASKFOLDER/snr-dmri-6shell/$SUB $MAXCPUS
		fi
	fi
done
