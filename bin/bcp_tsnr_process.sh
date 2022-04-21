#!/bin/bash
DMRIFOLDER=$1
RESULTFOLDER=$2
NORDICFOLDER=$3
SUB=$4
PROTOCOL=$5

NIFTITOOLS=/home/range1-raid1/labounek/toolbox/matlab/NIfTI_tools
BINDIR=/home/range1-raid1/labounek/bin
MATLABDIR=/opt/local/matlab2017b
SPM=/home/range1-raid1/labounek/toolbox/matlab/spm12

red=`tput setaf 1`
green=`tput setaf 2`
yellow=`tput setaf 3`
cyan=`tput setaf 6`
magneta=`tput setaf 5`
bold=$(tput bold)
normal=$(tput sgr0)

print_help()
{
	LINE="===================================================================================================================="	
	SCRIPT_NAME=${0##*/}
	VERSION=27.10.2021	

	echo -e "Help in progress"

	#echo -e "$LINE\nHelp for script performing analysis of the spinal cord diffusion data (ZOOMit and/or RESOLVE), version $VERSION."
	#echo -e "Analysis contains:\n\tdiffusion preprocessing (merge AP and PA b0 images) with or withnout motion correction by sct_dmri_moco\n\ttopup and eddy (with whole FOV or with manually segmented mask of SC from topup_mean image)\n\tDTI estimation (using dtifit)\n\tregistration between T2TRA and DIFF spaces\n\tvertebrae labeling in DIFF space\n\tmasking results from dtifit by mask of SC"
	#echo -e "REQUIREMENTS: Installed bash interpreter, Matlab, FSL and Spinal Cord Toolbox libraries.\n$LINE"
	#echo -e "USAGE:\n\n$SCRIPT_NAME <path to subjects directory> <subject> <diff. seq. order>\n\nEXAMPLE:\n\n$SCRIPT_NAME /md2/NA-CSD 2007B 11001"
	#echo -e "or\n$SCRIPT_NAME /md2/NA-CSD subjects.txt\n$LINE"
	#echo -e "Valosek, Labounek 2018\tfMRI laboratory, Olomouc, CZ\n$LINE"
	exit
}

run_matlab()
{
	# Run Matlab without GUI in bash command line
	$MATLABDIR/bin/matlab -nosplash -nodisplay -nodesktop -r  "$1"
}

main()
{
	if [ $PROTOCOL == "dmri-6shell-nordic" ] || [ $PROTOCOL == "dmri-6shell" ] || [ $PROTOCOL == "dmri-6shell-offline" ];then
		bserie="0 500 1000 1500 2000 2500 3000"
	else
		bserie="0 1500 3000"
	fi

	DATA=$DMRIFOLDER/data
	BVAL=$DMRIFOLDER/bvals
	BVEC=$DMRIFOLDER/bvecs
	MASK=$DMRIFOLDER/nodif_brain_mask.nii.gz

	if [ ! -d $RESULTFOLDER ];then
		mkdir -p $RESULTFOLDER
		chmod 770 $RESULTFOLDER
	fi

	for bval in `echo $bserie`;do
		if [ ! -f $RESULTFOLDER/data.nii.gz ];then
			fslmaths $DATA.nii.gz -mas $MASK -thr 0 $RESULTFOLDER/data.nii.gz
			fslmaths $RESULTFOLDER/data.nii.gz -div `fslstats $RESULTFOLDER/data.nii.gz -R | cut -d ' ' -f2` $RESULTFOLDER/data.nii.gz		
		fi
		if [ ! -f $RESULTFOLDER/data_b${bval}.nii.gz ];then
			dwiextract -fslgrad $BVEC $BVAL -shells $bval $RESULTFOLDER/data.nii.gz $RESULTFOLDER/data_b${bval}.nii.gz
		fi
		if [ ! -f $RESULTFOLDER/data_b${bval}_mean.nii.gz ];then
			fslmaths $RESULTFOLDER/data_b${bval}.nii.gz -Tmean $RESULTFOLDER/data_b${bval}_mean.nii.gz
		fi
		if [ ! -f $RESULTFOLDER/data_b${bval}_std.nii.gz ];then
			fslmaths $RESULTFOLDER/data_b${bval}.nii.gz -Tstd $RESULTFOLDER/data_b${bval}_std.nii.gz
		fi
		if [ ! -f $RESULTFOLDER/data_b${bval}_tsnr.nii.gz ];then
			fslmaths $RESULTFOLDER/data_b${bval}_mean.nii.gz -div $RESULTFOLDER/data_b${bval}_std.nii.gz $RESULTFOLDER/data_b${bval}_tsnr.nii.gz
		fi
		if [ -f $RESULTFOLDER/data_b${bval}_tsnr.nii.gz ] && [ ! -f $RESULTFOLDER/b${bval}_tsnrdwibrain.txt ];then
			tsnr=`fslstats $RESULTFOLDER/data_b${bval}_tsnr.nii.gz -M`
			echo $tsnr > $RESULTFOLDER/b${bval}_tsnrdwibrain.txt
		fi
		if [ ! -f $RESULTFOLDER/data_b${bval}_fwhm.dat ];then
			mri_fwhm --i $RESULTFOLDER/data_b${bval}.nii.gz --o $RESULTFOLDER/data_b${bval}_fwhm.nii.gz --sum $RESULTFOLDER/data_b${bval}_fwhm.sum --dat $RESULTFOLDER/data_b${bval}_fwhm.dat --mask $MASK
		fi

	done
	
	if [ ! -f $RESULTFOLDER/tsnrdwibrain.tsv ];then
		if [ $PROTOCOL == "dmri-6shell-nordic" ] || [ $PROTOCOL == "dmri-6shell" ] || [ $PROTOCOL == "dmri-6shell-offline" ];then
			echo -e "SUBID\tb0\tb500\tb1000\tb1500\tb2000\tb2500\tb3000" > $RESULTFOLDER/tsnrdwibrain.tsv
			echo -e "$SUB\t`cat $RESULTFOLDER/b0_tsnrdwibrain.txt`\t`cat $RESULTFOLDER/b500_tsnrdwibrain.txt`\t`cat $RESULTFOLDER/b1000_tsnrdwibrain.txt`\t`cat $RESULTFOLDER/b1500_tsnrdwibrain.txt`\t`cat $RESULTFOLDER/b2000_tsnrdwibrain.txt`\t`cat $RESULTFOLDER/b2500_tsnrdwibrain.txt`\t`cat $RESULTFOLDER/b3000_tsnrdwibrain.txt`" >> $RESULTFOLDER/tsnrdwibrain.tsv
		else
			echo -e "SUBID\tb0\tb1500\tb3000" > $RESULTFOLDER/tsnrdwibrain.tsv
			echo -e "$SUB\t`cat $RESULTFOLDER/b0_tsnrdwibrain.txt`\t`cat $RESULTFOLDER/b1500_tsnrdwibrain.txt`\t`cat $RESULTFOLDER/b3000_tsnrdwibrain.txt`" >> $RESULTFOLDER/tsnrdwibrain.tsv
		fi
	fi
	if [ ! -f $RESULTFOLDER/fwhm.tsv ];then
		if [ $PROTOCOL == "dmri-6shell-nordic" ] || [ $PROTOCOL == "dmri-6shell" ] || [ $PROTOCOL == "dmri-6shell-offline" ];then
			echo -e "SUBID\tb0\tb500\tb1000\tb1500\tb2000\tb2500\tb3000" > $RESULTFOLDER/fwhm.tsv
			echo -e "$SUB\t`cat $RESULTFOLDER/data_b0_fwhm.dat`\t`cat $RESULTFOLDER/data_b500_fwhm.dat`\t`cat $RESULTFOLDER/data_b1000_fwhm.dat`\t`cat $RESULTFOLDER/data_b1500_fwhm.dat`\t`cat $RESULTFOLDER/data_b2000_fwhm.dat`\t`cat $RESULTFOLDER/data_b2500_fwhm.dat`\t`cat $RESULTFOLDER/data_b3000_fwhm.dat`" >> $RESULTFOLDER/fwhm.tsv
		else
			echo -e "SUBID\tb0\tb1500\tb3000" > $RESULTFOLDER/fwhm.tsv
			echo -e "$SUB\t`cat $RESULTFOLDER/data_b0_fwhm.dat`\t`cat $RESULTFOLDER/data_b1500_fwhm.dat`\t`cat $RESULTFOLDER/data_b3000_fwhm.dat`" >> $RESULTFOLDER/fwhm.tsv
		fi
	fi
}
#-----------------------------------------------------------------------------------------------------------
#-----------------------------------------------------------------------------------------------------------

#-----------------------------------------------------------------------------------------------------------
#-----------------------------------------------------------------------------------------------------------
dt=$(date '+%Y/%m/%d %H:%M:%S');
echo "$dt $SUB: dMRI tSNR estimation has started"
main
chmod -R g=u $RESULTFOLDER > /dev/null
chmod -R o-rwx $RESULTFOLDER > /dev/null
dt=$(date '+%Y/%m/%d %H:%M:%S');
echo "$dt $SUB: dMRI tSNR estimation is done"
