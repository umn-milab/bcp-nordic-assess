#!/bin/bash
PREPROCMETHOD=$1
PRTCL=$2
SUB=$3
DATAFOLDER=$4
STAGE=$5
MAXCPUS=$6
DSICPUS=$7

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

DICOMFOLDER=$DATAFOLDER/dicom
NIIFOLDER=$DATAFOLDER/nii
RESULTFOLDER=$DATAFOLDER/results
EXCLUDELISTFOLDER=$RESULTFOLDER/exclude
MODFILEFOLDER=$RESULTFOLDER/manual-modification

if [ $PREPROCMETHOD -eq 1 ];then
	DMRI79RESULT=$RESULTFOLDER/dmri79-nordic
	DMRI6SHELLRESULT=$RESULTFOLDER/dmri-6shell-nordic
elif [ $PREPROCMETHOD -eq 2 ];then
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

if [ $PREPROCMETHOD -eq 1 ];then
	if [ -f $NORDICRESULT/$SUB/NORDIC_2*DWIdir79AP*.nii.gz ] && [ $PRTCL == "dmri79" ];then
		nice -n19 bcp_dmri_process.sh $NIIFOLDER/$SUB $DMRI79RESULT/$SUB $NORDICRESULT/$SUB $SUB dmri79-nordic $MODFILEFOLDER $STAGE $MAXCPUS $DSICPUS
	fi
	if [ -f $NORDICRESULT/$SUB/NORDIC_2*DWIAPbHCPpilotoption16shell*.nii.gz ] && [ $PRTCL == "6shell" ];then
		nice -n19 bcp_dmri_process.sh $NIIFOLDER/$SUB $DMRI6SHELLRESULT/$SUB $NORDICRESULT/$SUB $SUB dmri-6shell-nordic $MODFILEFOLDER $STAGE $MAXCPUS $DSICPUS
	fi
elif [ $PREPROCMETHOD -eq 2 ];then
	if [ -f $OFFLINERESULT/$SUB/offline_2*DWIdir79AP*.nii.gz ] && [ $PRTCL == "dmri79" ];then
		nice -n19 bcp_dmri_process.sh $NIIFOLDER/$SUB $DMRI79RESULT/$SUB $OFFLINERESULT/$SUB $SUB dmri79-offline $MODFILEFOLDER $STAGE $MAXCPUS $DSICPUS
	fi
	if [ -f $OFFLINERESULT/$SUB/offline_2*DWIAPbHCPpilotoption16shell*.nii.gz ] && [ $PRTCL == "6shell" ];then
		nice -n19 bcp_dmri_process.sh $NIIFOLDER/$SUB $DMRI6SHELLRESULT/$SUB $OFFLINERESULT/$SUB $SUB dmri-6shell-offline $MODFILEFOLDER $STAGE $MAXCPUS $DSICPUS
	fi
else
	if [ -f $NIIFOLDER/$SUB/2*DWIdir79AP*.bval ] && [ $PRTCL == "dmri79" ];then
		nice -n19 bcp_dmri_process.sh $NIIFOLDER/$SUB $DMRI79RESULT/$SUB $NORDICRESULT/$SUB $SUB dmri79 $MODFILEFOLDER $STAGE $MAXCPUS $DSICPUS
	fi
	if [ -f $NIIFOLDER/$SUB/2*DWIAPbHCPpilotoption16shell*.bval ] && [ $PRTCL == "6shell" ];then
		nice -n19 bcp_dmri_process.sh $NIIFOLDER/$SUB $DMRI6SHELLRESULT/$SUB $NORDICRESULT/$SUB $SUB dmri-6shell $MODFILEFOLDER $STAGE $MAXCPUS $DSICPUS
	fi
fi
