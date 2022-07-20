#!/bin/bash
NIIFOLDER=$1
RESULTFOLDER=$2
PREPROCFOLDER=$3
SUB=$4
PROTOCOL=$5
MASKFOLDER=$6
MAXCPUS=$7

export ITK_GLOBAL_DEFAULT_NUMBER_OF_THREADS=$MAXCPUS

zroistart=45
snrcoef=1.526399746
snrdticoef=0.655

kc=27.5
n=3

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

create_segjob()
{
	VOL=$1
	RESFOLDER=$2

	echo "matlabbatch{1}.spm.spatial.preproc.channel.vols = {'${VOL},1'};" > $RESFOLDER/segjob.m
	echo "matlabbatch{1}.spm.spatial.preproc.channel.biasreg = 0.001;" >> $RESFOLDER/segjob.m
	echo "matlabbatch{1}.spm.spatial.preproc.channel.biasfwhm = 60;" >> $RESFOLDER/segjob.m
	echo "matlabbatch{1}.spm.spatial.preproc.channel.write = [0 0];" >> $RESFOLDER/segjob.m
	echo "matlabbatch{1}.spm.spatial.preproc.tissue(1).tpm = {'${SPM}/tpm/TPM.nii,1'};" >> $RESFOLDER/segjob.m
	echo "matlabbatch{1}.spm.spatial.preproc.tissue(1).ngaus = 1;" >> $RESFOLDER/segjob.m
	echo "matlabbatch{1}.spm.spatial.preproc.tissue(1).native = [1 0];" >> $RESFOLDER/segjob.m
	echo "matlabbatch{1}.spm.spatial.preproc.tissue(1).warped = [0 0];" >> $RESFOLDER/segjob.m
	echo "matlabbatch{1}.spm.spatial.preproc.tissue(2).tpm = {'${SPM}/tpm/TPM.nii,2'};" >> $RESFOLDER/segjob.m
	echo "matlabbatch{1}.spm.spatial.preproc.tissue(2).ngaus = 1;" >> $RESFOLDER/segjob.m
	echo "matlabbatch{1}.spm.spatial.preproc.tissue(2).native = [1 0];" >> $RESFOLDER/segjob.m
	echo "matlabbatch{1}.spm.spatial.preproc.tissue(2).warped = [0 0];" >> $RESFOLDER/segjob.m
	echo "matlabbatch{1}.spm.spatial.preproc.tissue(3).tpm = {'${SPM}/tpm/TPM.nii,3'};" >> $RESFOLDER/segjob.m
	echo "matlabbatch{1}.spm.spatial.preproc.tissue(3).ngaus = 2;" >> $RESFOLDER/segjob.m
	echo "matlabbatch{1}.spm.spatial.preproc.tissue(3).native = [1 0];" >> $RESFOLDER/segjob.m
	echo "matlabbatch{1}.spm.spatial.preproc.tissue(3).warped = [0 0];" >> $RESFOLDER/segjob.m
	echo "matlabbatch{1}.spm.spatial.preproc.tissue(4).tpm = {'${SPM}/tpm/TPM.nii,4'};" >> $RESFOLDER/segjob.m
	echo "matlabbatch{1}.spm.spatial.preproc.tissue(4).ngaus = 3;" >> $RESFOLDER/segjob.m
	echo "matlabbatch{1}.spm.spatial.preproc.tissue(4).native = [1 0];" >> $RESFOLDER/segjob.m
	echo "matlabbatch{1}.spm.spatial.preproc.tissue(4).warped = [0 0];" >> $RESFOLDER/segjob.m
	echo "matlabbatch{1}.spm.spatial.preproc.tissue(5).tpm = {'${SPM}/tpm/TPM.nii,5'};" >> $RESFOLDER/segjob.m
	echo "matlabbatch{1}.spm.spatial.preproc.tissue(5).ngaus = 4;" >> $RESFOLDER/segjob.m
	echo "matlabbatch{1}.spm.spatial.preproc.tissue(5).native = [1 0];" >> $RESFOLDER/segjob.m
	echo "matlabbatch{1}.spm.spatial.preproc.tissue(5).warped = [0 0];" >> $RESFOLDER/segjob.m
	echo "matlabbatch{1}.spm.spatial.preproc.tissue(6).tpm = {'${SPM}/tpm/TPM.nii,6'};" >> $RESFOLDER/segjob.m
	echo "matlabbatch{1}.spm.spatial.preproc.tissue(6).ngaus = 2;" >> $RESFOLDER/segjob.m
	echo "matlabbatch{1}.spm.spatial.preproc.tissue(6).native = [0 0];" >> $RESFOLDER/segjob.m
	echo "matlabbatch{1}.spm.spatial.preproc.tissue(6).warped = [0 0];" >> $RESFOLDER/segjob.m
	echo "matlabbatch{1}.spm.spatial.preproc.warp.mrf = 1;" >> $RESFOLDER/segjob.m
	echo "matlabbatch{1}.spm.spatial.preproc.warp.cleanup = 1;" >> $RESFOLDER/segjob.m
	echo "matlabbatch{1}.spm.spatial.preproc.warp.reg = [0 0.001 0.5 0.05 0.2];" >> $RESFOLDER/segjob.m
	echo "matlabbatch{1}.spm.spatial.preproc.warp.affreg = 'mni';" >> $RESFOLDER/segjob.m
	echo "matlabbatch{1}.spm.spatial.preproc.warp.fwhm = 0;" >> $RESFOLDER/segjob.m
	echo "matlabbatch{1}.spm.spatial.preproc.warp.samp = 3;" >> $RESFOLDER/segjob.m
	echo "matlabbatch{1}.spm.spatial.preproc.warp.write = [0 0];" >> $RESFOLDER/segjob.m

	echo "nrun = 1;" > $RESFOLDER/segjobfile.m
	echo "jobfile = {'$RESFOLDER/segjob.m'};" >> $RESFOLDER/segjobfile.m
	echo "jobs = repmat(jobfile, 1, nrun);" >> $RESFOLDER/segjobfile.m
	echo "inputs = cell(0, nrun);" >> $RESFOLDER/segjobfile.m
	#for crun = 1:nrun
	#end
	echo "spm('defaults', 'FMRI');" >> $RESFOLDER/segjobfile.m
	echo "spm_jobman('run', jobs, inputs{:});" >> $RESFOLDER/segjobfile.m
}

ants_reg()
{
	RESULTFOLDER=$2
	ph=$3

	if [ ! -f $RESULTFOLDER/JHU-ICBM-FA-1mm_mask.nii.gz ];then
		fslmaths $FSLDIR/data/atlases/JHU/JHU-ICBM-FA-1mm.nii.gz -bin $RESULTFOLDER/JHU-ICBM-FA-1mm_mask.nii.gz
	fi
	DIM=3
	II=$FSLDIR/data/atlases/JHU/JHU-ICBM-DWI-1mm.nii.gz
	JJ=$1

	OUTPUTNAME=$RESULTFOLDER/${ph}_ants  # define the output prefix
	ITS=" -i 100x100x30 " # 3 optimization levels

	# different transformation models you can choose
	TSYNWITHTIME=" -t SyN[0.25,5,0.01] -r Gauss[3,0] " # spatiotemporal (full) diffeomorphism
	TGREEDYSYN=" -t SyN[0.15] -r Gauss[3,0] "         # fast symmetric normalization
	TELAST=" -t Elast[1] -r Gauss[0.5,3] "           # elastic
	TEXP=" -t Exp[0.5,10] -r Gauss[0.5,3] "          # exponential

	# different metric choices for the user
	INTMSQ=" -m MSQ[${II},${JJ},1,0] "
	INTMI=" -m MI[${II},${JJ},1,32] "
	INTCC=" -m CC[${II},${JJ},1,4] "

	# these are the forward and backward warps.
	INVW=" -i ${OUTPUTNAME}Affine.txt ${OUTPUTNAME}InverseWarp.nii.gz "
	FWDW=" ${OUTPUTNAME}Warp.nii.gz ${OUTPUTNAME}Affine.txt "

	# SETUP HERE THE REGISTRATION
	# __________________________________________________________________
	INT=$INTCC  # choose a  metric ( here , cross-correlation )
	TRAN=$TGREEDYSYN  # choose a transformation
	#____________________________________________________________________
	
	# run the registration
	${ANTSPATH}/ANTS $DIM -o $OUTPUTNAME $ITS $TRAN $INT -x $RESULTFOLDER/JHU-ICBM-FA-1mm_mask.nii.gz

	# this is how you apply the output transformation
	#${ANTSPATH}/WarpImageMultiTransform $DIM ${II} ${OUTPUTNAME}IItoJJ.nii.gz -R ${JJ} $INVW
	#${ANTSPATH}/WarpImageMultiTransform $DIM ${JJ} ${OUTPUTNAME}JJtoII.nii.gz -R ${II} $FWDW

	${ANTSPATH}/WarpImageMultiTransform $DIM ${II} ${OUTPUTNAME}JHU-ICBM-DWI-1mm.nii.gz -R ${JJ} $INVW
	${ANTSPATH}/WarpImageMultiTransform $DIM $FSLDIR/data/atlases/JHU/JHU-ICBM-labels-1mm.nii.gz ${OUTPUTNAME}_jhu_labels.nii.gz -R ${JJ} $INVW --use-NN
}

# Run bias field correction to correct low frequency intensity non-uniformities
# https://simpleitk.readthedocs.io/en/master/link_N4BiasFieldCorrection_docs.html
run_n4_correction()
{
  local file="$1"
  if [[ ! -f ${file}_nobiascorr.nii.gz ]];then
        cp ${file}.nii.gz ${file}_nobiascorr.nii.gz
  	N4BiasFieldCorrection -d 3 -i ${file}.nii.gz -o ${file}.nii.gz
  fi
}

main()
{
	if [ $PROTOCOL == "dmri-6shell-nordic" ] || [ $PROTOCOL == "dmri-6shell" ] || [ $PROTOCOL == "dmri-6shell-offline" ];then
		bserie="500 1000 1500 2000 2500 3000"
	else
		bserie="1500 3000"
	fi

	if [ ! -d $RESULTFOLDER ];then
		mkdir -p $RESULTFOLDER
		chmod 770 $RESULTFOLDER
	fi

	if [ $PROTOCOL == "dmri79-nordic" ];then
	    if [ -f $PREPROCFOLDER/B_NORDIC_2*DWIdir79AP*.nii.gz ];then
			DMRI_AP=$PREPROCFOLDER/B_NORDIC_2*DWIdir79AP*.nii.gz
			DMRI_PA=$PREPROCFOLDER/B_NORDIC_2*DWIdir79PA*.nii.gz
		elif [ -f $PREPROCFOLDER/NORDIC_2*DWIdir79AP*_flip.nii.gz ];then
			DMRI_AP=$PREPROCFOLDER/NORDIC_2*DWIdir79AP*_flip.nii.gz
			DMRI_PA=$PREPROCFOLDER/NORDIC_2*DWIdir79PA*_flip.nii.gz
		else
			DMRI_AP=$PREPROCFOLDER/NORDIC_2*DWIdir79AP*.nii.gz
			DMRI_PA=$PREPROCFOLDER/NORDIC_2*DWIdir79PA*.nii.gz
		fi
		READOUT=0.09174
		BVAL_AP=$NIIFOLDER/2*DWIdir79AP*.bval
		BVAL_PA=$NIIFOLDER/2*DWIdir79PA*.bval
		BVEC_AP=$NIIFOLDER/2*DWIdir79AP*.bvec
		BVEC_PA=$NIIFOLDER/2*DWIdir79PA*.bvec
	elif [ $PROTOCOL == "dmri-6shell-nordic" ];then
	    if [ -f $PREPROCFOLDER/B_NORDIC_2*DWIAPbHCPpilotoption16shell*.nii.gz ];then
			DMRI_AP=$PREPROCFOLDER/B_NORDIC_2*DWIAPbHCPpilotoption16shell*.nii.gz
			DMRI_PA=$PREPROCFOLDER/B_NORDIC_2*DWIPAbHCPpilotoption16shell*.nii.gz
		elif [ -f $PREPROCFOLDER/NORDIC_2*DWIAPbHCPpilotoption16shell*_flip.nii.gz ];then
			DMRI_AP=$PREPROCFOLDER/NORDIC_2*DWIAPbHCPpilotoption16shell*_flip.nii.gz
			DMRI_PA=$PREPROCFOLDER/NORDIC_2*DWIPAbHCPpilotoption16shell*_flip.nii.gz
		else
			DMRI_AP=$PREPROCFOLDER/NORDIC_2*DWIAPbHCPpilotoption16shell*.nii.gz
			DMRI_PA=$PREPROCFOLDER/NORDIC_2*DWIPAbHCPpilotoption16shell*.nii.gz
		fi
		READOUT=0.09452
		BVAL_AP=$NIIFOLDER/2*DWIAPbHCPpilotoption16shell*.bval
		BVAL_PA=$NIIFOLDER/2*DWIPAbHCPpilotoption16shell*.bval
		BVEC_AP=$NIIFOLDER/2*DWIAPbHCPpilotoption16shell*.bvec
		BVEC_PA=$NIIFOLDER/2*DWIPAbHCPpilotoption16shell*.bvec
	elif [ $PROTOCOL == "dmri79-offline" ];then
	    if [ -f $PREPROCFOLDER/A_offline_2*DWIdir79AP*.nii.gz ];then
			DMRI_AP=$PREPROCFOLDER/A_offline_2*DWIdir79AP*.nii.gz
			DMRI_PA=$PREPROCFOLDER/A_offline_2*DWIdir79PA*.nii.gz
		else
		    DMRI_AP=$PREPROCFOLDER/offline_2*DWIdir79AP*.nii.gz
		    DMRI_PA=$PREPROCFOLDER/offline_2*DWIdir79PA*.nii.gz
	    fi
		READOUT=0.09174
		BVAL_AP=$NIIFOLDER/2*DWIdir79AP*.bval
		BVAL_PA=$NIIFOLDER/2*DWIdir79PA*.bval
		BVEC_AP=$NIIFOLDER/2*DWIdir79AP*.bvec
		BVEC_PA=$NIIFOLDER/2*DWIdir79PA*.bvec
		nvols=`${FSLDIR}/bin/fslval $DMRI_AP dim4`
		if [ $nvols -eq 83 ];then
			if [ ! -f $RESULTFOLDER/xxxap_data.nii.gz ];then
				fslsplit ${DMRI_AP} tmpap
				rm `ls tmpap*.nii.gz | tail -3`
				DMRI_AP=$RESULTFOLDER/xxxap_data.nii.gz
				fslmerge -a ${DMRI_AP} tmpap*.nii.gz
				fslsplit ${DMRI_PA} tmppa
				rm `ls tmppa*.nii.gz | tail -3`
				DMRI_PA=$RESULTFOLDER/xxxpa_data.nii.gz
				fslmerge -a ${DMRI_PA} tmppa*.nii.gz
				rm tmp*.nii.gz
			else
				DMRI_AP=$RESULTFOLDER/xxxap_data.nii.gz
				DMRI_PA=$RESULTFOLDER/xxxpa_data.nii.gz
			fi
		fi
	elif [ $PROTOCOL == "dmri-6shell-offline" ];then
	    if [ -f $PREPROCFOLDER/A_offline_2*DWIAPbHCPpilotoption16shell*.nii.gz ];then
			DMRI_AP=$PREPROCFOLDER/A_offline_2*DWIAPbHCPpilotoption16shell*.nii.gz
			DMRI_PA=$PREPROCFOLDER/A_offline_2*DWIPAbHCPpilotoption16shell*.nii.gz
		else
		    DMRI_AP=$PREPROCFOLDER/offline_2*DWIAPbHCPpilotoption16shell*.nii.gz
		    DMRI_PA=$PREPROCFOLDER/offline_2*DWIPAbHCPpilotoption16shell*.nii.gz
		fi
		READOUT=0.09452
		BVAL_AP=$NIIFOLDER/2*DWIAPbHCPpilotoption16shell*.bval
		BVAL_PA=$NIIFOLDER/2*DWIPAbHCPpilotoption16shell*.bval
		BVEC_AP=$NIIFOLDER/2*DWIAPbHCPpilotoption16shell*.bvec
		BVEC_PA=$NIIFOLDER/2*DWIPAbHCPpilotoption16shell*.bvec
		nvols=`${FSLDIR}/bin/fslval $DMRI_AP dim4`
		if [ $nvols -eq 154 ];then
			if [ ! -f $RESULTFOLDER/xxxap_data.nii.gz ];then
				fslsplit ${DMRI_AP} tmpap
				rm `ls tmpap*.nii.gz | tail -3`
				DMRI_AP=$RESULTFOLDER/xxxap_data.nii.gz
				fslmerge -a ${DMRI_AP} tmpap*.nii.gz
				fslsplit ${DMRI_PA} tmppa
				rm `ls tmppa*.nii.gz | tail -3`
				DMRI_PA=$RESULTFOLDER/xxxpa_data.nii.gz
				fslmerge -a ${DMRI_PA} tmppa*.nii.gz
				rm tmp*.nii.gz
			else
				DMRI_AP=$RESULTFOLDER/xxxap_data.nii.gz
				DMRI_PA=$RESULTFOLDER/xxxpa_data.nii.gz
			fi
		fi
	elif [ $PROTOCOL == "dmri79" ];then
		if [ -f $NIIFOLDER/2*DWIdir79AP*_flip.nii.gz ];then
			DMRI_AP=$NIIFOLDER/2*DWIdir79AP*_flip.nii.gz
			DMRI_PA=$NIIFOLDER/2*DWIdir79PA*_flip.nii.gz
		else
			DMRI_AP=$NIIFOLDER/2*DWIdir79AP*.nii.gz
			DMRI_PA=$NIIFOLDER/2*DWIdir79PA*.nii.gz
		fi
		READOUT=0.09174
		BVAL_AP=$NIIFOLDER/2*DWIdir79AP*.bval
		BVAL_PA=$NIIFOLDER/2*DWIdir79PA*.bval
		BVEC_AP=$NIIFOLDER/2*DWIdir79AP*.bvec
		BVEC_PA=$NIIFOLDER/2*DWIdir79PA*.bvec
	elif [ $PROTOCOL == "dmri-6shell" ];then
		if [ -f $NIIFOLDER/2*DWIAPbHCPpilotoption16shell*_flip.nii.gz ];then
			DMRI_AP=$NIIFOLDER/2*DWIAPbHCPpilotoption16shell*_flip.nii.gz
			DMRI_PA=$NIIFOLDER/2*DWIPAbHCPpilotoption16shell*_flip.nii.gz
		else
			DMRI_AP=$NIIFOLDER/2*DWIAPbHCPpilotoption16shell*.nii.gz
			DMRI_PA=$NIIFOLDER/2*DWIPAbHCPpilotoption16shell*.nii.gz
		fi
		READOUT=0.09452
		BVAL_AP=$NIIFOLDER/2*DWIAPbHCPpilotoption16shell*.bval
		BVAL_PA=$NIIFOLDER/2*DWIPAbHCPpilotoption16shell*.bval
		BVEC_AP=$NIIFOLDER/2*DWIAPbHCPpilotoption16shell*.bvec
		BVEC_PA=$NIIFOLDER/2*DWIPAbHCPpilotoption16shell*.bvec
	fi

	for ph in pa ap;do
		if [ ! -f $RESULTFOLDER/data_${ph}.nii.gz ];then
			if [ $ph == "pa" ]; then
				fslmaths $DMRI_PA -div `fslstats $DMRI_PA -R | cut -d ' ' -f2` $RESULTFOLDER/data_${ph}.nii.gz
			elif [ $ph == "ap" ]; then	
				fslmaths $DMRI_AP -div `fslstats $DMRI_AP -R | cut -d ' ' -f2` $RESULTFOLDER/data_${ph}.nii.gz
			fi
		fi
		if [ ! -f $RESULTFOLDER/data_${ph}_b0.nii.gz ];then
			if [ $ph == "pa" ]; then
				dwiextract -fslgrad $BVEC_PA $BVAL_PA -shells 0 $RESULTFOLDER/data_${ph}.nii.gz $RESULTFOLDER/data_pa_b0.nii.gz
			elif [ $ph == "ap" ]; then
				dwiextract -fslgrad $BVEC_AP $BVAL_AP -shells 0 $RESULTFOLDER/data_${ph}.nii.gz $RESULTFOLDER/data_ap_b0.nii.gz
			fi
		fi
		if [ ! -f $RESULTFOLDER/data_${ph}_b0_mean.nii.gz ];then
			fslmaths $RESULTFOLDER/data_${ph}_b0.nii.gz -Tmean $RESULTFOLDER/data_${ph}_b0_mean.nii.gz
		fi

		if [ ! -f $RESULTFOLDER/data_${ph}_b0_mean_brain.nii.gz ];then
			bet $RESULTFOLDER/data_${ph}_b0_mean.nii.gz $RESULTFOLDER/data_${ph}_b0_mean_brain -m -s -f 0.2
		fi

		if [ ! -f $RESULTFOLDER/data_${ph}_b0_mean_air.nii.gz ];then
			#xmax=`fslval $RESULTFOLDER/data_${ph}_b0_mean.nii.gz dim1`
			xmax=25
			ymax=`fslval $RESULTFOLDER/data_${ph}_b0_mean.nii.gz dim2`
			zmax=`fslval $RESULTFOLDER/data_${ph}_b0_mean.nii.gz dim3`
			zsize=$(($zmax-$zroistart))
			fslmaths $RESULTFOLDER/data_${ph}_b0_mean_brain_mask.nii.gz -dilM -dilM -dilM -dilM -dilM -dilM -dilM -dilM -dilM -dilM -bin -add 1 -uthr 1.5 -roi 0 $xmax 0 $ymax $zroistart $zsize 0 1 $RESULTFOLDER/data_${ph}_b0_mean_air.nii.gz
		fi

		for bval in `echo $bserie`;do
			if [ ! -f $RESULTFOLDER/data_${ph}_${bval}.nii.gz ];then
				if [ $ph == "pa" ]; then
					dwiextract -fslgrad $BVEC_PA $BVAL_PA -shells $bval -export_grad_fsl $RESULTFOLDER/bvecs.pa_$bval $RESULTFOLDER/bvals.pa_$bval $RESULTFOLDER/data_${ph}.nii.gz $RESULTFOLDER/data_pa_$bval.nii.gz
				elif [ $ph == "ap" ]; then
					dwiextract -fslgrad $BVEC_AP $BVAL_AP -shells $bval -export_grad_fsl $RESULTFOLDER/bvecs.ap_$bval $RESULTFOLDER/bvals.ap_$bval $RESULTFOLDER/data_${ph}.nii.gz $RESULTFOLDER/data_ap_$bval.nii.gz
				fi
			fi
			if [ ! -f $RESULTFOLDER/data_${ph}_${bval}_brain.nii.gz ];then
				fslmaths $RESULTFOLDER/data_${ph}_${bval}.nii.gz -mas $RESULTFOLDER/data_${ph}_b0_mean_brain_mask.nii.gz $RESULTFOLDER/data_${ph}_${bval}_brain.nii.gz
			fi
			if [ -f $RESULTFOLDER/data_${ph}_${bval}_brain.nii.gz ] && [ ! -f $RESULTFOLDER/${ph}_b${bval}_meandwibrain.txt ];then
				dwimean=`fslstats $RESULTFOLDER/data_${ph}_${bval}_brain.nii.gz -M`
				echo $dwimean > $RESULTFOLDER/${ph}_b${bval}_meandwibrain.txt
			fi
			if [ ! -f $RESULTFOLDER/data_${ph}_${bval}_air.nii.gz ];then
				fslmaths $RESULTFOLDER/data_${ph}_${bval}.nii.gz -mas $RESULTFOLDER/data_${ph}_b0_mean_air.nii.gz $RESULTFOLDER/data_${ph}_${bval}_air.nii.gz
			fi
			if [ -f $RESULTFOLDER/data_${ph}_${bval}_air.nii.gz ] && [ ! -f $RESULTFOLDER/${ph}_b${bval}_stddwiair.txt ];then
				dwistd=`fslstats $RESULTFOLDER/data_${ph}_${bval}_air.nii.gz -S`
				echo $dwistd > $RESULTFOLDER/${ph}_b${bval}_stddwiair.txt
			fi
			if [ ! -f $RESULTFOLDER/${ph}_b${bval}_snrdwibrain.txt ] && [ -f $RESULTFOLDER/${ph}_b${bval}_meandwibrain.txt ] && [ -f $RESULTFOLDER/${ph}_b${bval}_stddwiair.txt ];then
				dwibrainmean=`cat $RESULTFOLDER/${ph}_b${bval}_meandwibrain.txt`
				dwiairstd=`cat $RESULTFOLDER/${ph}_b${bval}_stddwiair.txt`
				echo "scale=6; $dwibrainmean / ($snrcoef * $dwiairstd)" | bc -l > $RESULTFOLDER/${ph}_b${bval}_snrdwibrain.txt
			fi
			if [ -f $MASKFOLDER/mask_${ph}_ventricles-manual.nii.gz ];then
				if [ ! -f $RESULTFOLDER/data_${ph}_${bval}_ventricles.nii.gz ];then
					fslmaths $RESULTFOLDER/data_${ph}_${bval}.nii.gz -mas $MASKFOLDER/mask_${ph}_ventricles-manual.nii.gz $RESULTFOLDER/data_${ph}_${bval}_ventricles.nii.gz
				fi
				if [ ! -f $RESULTFOLDER/${ph}_b${bval}_stddwiventricles.txt ];then
					dwistd=`fslstats $RESULTFOLDER/data_${ph}_${bval}_ventricles.nii.gz -S`
					echo $dwistd > $RESULTFOLDER/${ph}_b${bval}_stddwiventricles.txt
				fi
				if [ -f $MASKFOLDER/mask_${ph}_cc-manual.nii.gz ];then
					if [ ! -f $RESULTFOLDER/data_${ph}_${bval}_cc.nii.gz ];then
						fslmaths $RESULTFOLDER/data_${ph}_${bval}.nii.gz -mas $MASKFOLDER/mask_${ph}_cc-manual.nii.gz $RESULTFOLDER/data_${ph}_${bval}_cc.nii.gz
					fi
					if [ ! -f $RESULTFOLDER/${ph}_b${bval}_meandwicc.txt ];then
						dwimean=`fslstats $RESULTFOLDER/data_${ph}_${bval}_cc.nii.gz -M`
						echo $dwimean > $RESULTFOLDER/${ph}_b${bval}_meandwicc.txt
					fi
					if [ ! -f $RESULTFOLDER/${ph}_b${bval}_snrdwicc.txt ];then
						dwimean=`cat $RESULTFOLDER/${ph}_b${bval}_meandwicc.txt`
						dwistd=`cat $RESULTFOLDER/${ph}_b${bval}_stddwiventricles.txt`
						echo "scale=6; $dwimean / $dwistd" | bc -l > $RESULTFOLDER/${ph}_b${bval}_snrdwicc.txt
					fi
				fi
				if [ -f $MASKFOLDER/mask_${ph}_thalamus-manual.nii.gz ];then
					if [ ! -f $RESULTFOLDER/data_${ph}_${bval}_thalamus.nii.gz ];then
						fslmaths $RESULTFOLDER/data_${ph}_${bval}.nii.gz -mas $MASKFOLDER/mask_${ph}_thalamus-manual.nii.gz $RESULTFOLDER/data_${ph}_${bval}_thalamus.nii.gz
					fi
					if [ ! -f $RESULTFOLDER/${ph}_b${bval}_meandwithalamus.txt ];then
						dwimean=`fslstats $RESULTFOLDER/data_${ph}_${bval}_thalamus.nii.gz -M`
						echo $dwimean > $RESULTFOLDER/${ph}_b${bval}_meandwithalamus.txt
					fi
					if [ ! -f $RESULTFOLDER/${ph}_b${bval}_snrdwithalamus.txt ];then
						dwimean=`cat $RESULTFOLDER/${ph}_b${bval}_meandwithalamus.txt`
						dwistd=`cat $RESULTFOLDER/${ph}_b${bval}_stddwiventricles.txt`
						echo "scale=6; $dwimean / $dwistd" | bc -l > $RESULTFOLDER/${ph}_b${bval}_snrdwithalamus.txt
					fi
				fi
			fi
		done

		if [ ! -f $RESULTFOLDER/data_${ph}_dwi.nii.gz ];then
			if [ $PROTOCOL == "dmri-6shell-nordic" ] || [ $PROTOCOL == "dmri-6shell" ] || [ $PROTOCOL == "dmri-6shell-offline" ];then
				fslmerge -t $RESULTFOLDER/data_${ph}_dwi.nii.gz $RESULTFOLDER/data_${ph}_500.nii.gz $RESULTFOLDER/data_${ph}_1000.nii.gz $RESULTFOLDER/data_${ph}_1500.nii.gz $RESULTFOLDER/data_${ph}_2000.nii.gz $RESULTFOLDER/data_${ph}_2500.nii.gz $RESULTFOLDER/data_${ph}_3000.nii.gz
			else
				fslmerge -t $RESULTFOLDER/data_${ph}_dwi.nii.gz $RESULTFOLDER/data_${ph}_1500.nii.gz $RESULTFOLDER/data_${ph}_3000.nii.gz
			fi
		fi
		if [ ! -f $RESULTFOLDER/data_${ph}_dwi_mean.nii.gz ];then
			fslmaths $RESULTFOLDER/data_${ph}_dwi.nii.gz -Tmean $RESULTFOLDER/data_${ph}_dwi_mean.nii.gz
		fi
		if [ ! -f $RESULTFOLDER/data_${ph}_dwi_mean_brain.nii.gz ];then
			fslmaths $RESULTFOLDER/data_${ph}_dwi_mean.nii.gz -mas $RESULTFOLDER/data_${ph}_b0_mean_brain_mask.nii.gz $RESULTFOLDER/data_${ph}_dwi_mean_brain.nii.gz
			run_n4_correction $RESULTFOLDER/data_${ph}_dwi_mean_brain
		fi
		
		if [ ! -f $RESULTFOLDER/${ph}_ants_jhu_labels.nii.gz ];then
			dt=$(date '+%Y/%m/%d %H:%M:%S');
			echo "$dt $SUB $PROTOCOL: JHU-FA to diff registration started"
			ants_reg $RESULTFOLDER/data_${ph}_dwi_mean_brain.nii.gz $RESULTFOLDER $ph
			dt=$(date '+%Y/%m/%d %H:%M:%S');
			echo "$dt $SUB $PROTOCOL: JHU-FA to diff registration done"
		fi
		if [ ! -f $RESULTFOLDER/${ph}_ants_jhu_labels_cc.nii.gz ];then
			fslmaths $RESULTFOLDER/${ph}_ants_jhu_labels.nii.gz -thr 3 -uthr 5 -bin $RESULTFOLDER/${ph}_ants_jhu_labels_cc.nii.gz
		fi
		if [ ! -f $RESULTFOLDER/${ph}_ants_jhu_labels_slf.nii.gz ];then
			fslmaths $RESULTFOLDER/${ph}_ants_jhu_labels.nii.gz -thr 41 -uthr 42 -bin $RESULTFOLDER/${ph}_ants_jhu_labels_slf.nii.gz
		fi
		if [ ! -f $RESULTFOLDER/${ph}_ants_jhu_labels_cst.nii.gz ];then
			fslmaths $RESULTFOLDER/${ph}_ants_jhu_labels.nii.gz -thr 7 -uthr 8 -bin $RESULTFOLDER/tmp1.nii.gz
			fslmaths $RESULTFOLDER/${ph}_ants_jhu_labels.nii.gz -thr 15 -uthr 16 -bin $RESULTFOLDER/tmp2.nii.gz
			fslmaths $RESULTFOLDER/${ph}_ants_jhu_labels.nii.gz -thr 19 -uthr 20 -bin $RESULTFOLDER/tmp3.nii.gz
			fslmaths $RESULTFOLDER/tmp1.nii.gz -add $RESULTFOLDER/tmp2.nii.gz -add $RESULTFOLDER/tmp3.nii.gz -bin $RESULTFOLDER/${ph}_ants_jhu_labels_cst.nii.gz
			rm $RESULTFOLDER/tmp*.nii.gz
		fi
		for bval in `echo $bserie`;do
			if [ ! -f $RESULTFOLDER/data_${ph}_${bval}_brain_noise.nii.gz ];then
				gunzip $RESULTFOLDER/data_${ph}_${bval}_brain.nii.gz
				run_matlab "addpath('$NIFTITOOLS'),addpath('$BINDIR/matlab'),bcp_snr_dmri('$RESULTFOLDER/data_${ph}_${bval}_brain.nii','$RESULTFOLDER/data_${ph}_${bval}_brain_noise.nii',$kc,$n),exit"
				gzip $RESULTFOLDER/data_${ph}_${bval}_brain.nii $RESULTFOLDER/data_${ph}_${bval}_brain_noise.nii
				fslmaths $RESULTFOLDER/data_${ph}_${bval}_brain_noise.nii.gz -mas $RESULTFOLDER/data_${ph}_b0_mean_brain_mask.nii.gz $RESULTFOLDER/data_${ph}_${bval}_brain_noise.nii.gz
			fi	
		done
		for roi in `echo "cc slf cst"`;do
			if [ ! -f $RESULTFOLDER/${ph}_ants_jhu_${roi}_b0_mean.txt ];then
				fslstats $RESULTFOLDER/data_${ph}_b0.nii.gz -k $RESULTFOLDER/${ph}_ants_jhu_labels_${roi}.nii.gz -M > $RESULTFOLDER/${ph}_ants_jhu_${roi}_b0_mean.txt
			fi
			for bval in `echo $bserie`;do
				if [ ! -f $RESULTFOLDER/${ph}_ants_jhu_${roi}_b${bval}_std.txt ];then
					fslstats $RESULTFOLDER/data_${ph}_${bval}_brain_noise.nii.gz -k $RESULTFOLDER/${ph}_ants_jhu_labels_${roi}.nii.gz -s > $RESULTFOLDER/${ph}_ants_jhu_${roi}_b${bval}_std.txt
				fi
				if [ ! -f $RESULTFOLDER/${ph}_ants_jhu_${roi}_b${bval}_snr.txt ];then
					dwimean=`cat $RESULTFOLDER/${ph}_ants_jhu_${roi}_b0_mean.txt`
					dwistd=`cat $RESULTFOLDER/${ph}_ants_jhu_${roi}_b${bval}_std.txt`
					echo "scale=6; $snrdticoef * $dwimean / $dwistd" | bc -l > $RESULTFOLDER/${ph}_ants_jhu_${roi}_b${bval}_snr.txt
				fi
			done
		done
		
		
		
		if [ ! -f $RESULTFOLDER/data_${ph}_b0_brain.nii.gz ];then
			fslmaths $RESULTFOLDER/data_${ph}_b0.nii.gz -mas $RESULTFOLDER/data_${ph}_b0_mean_brain_mask.nii.gz $RESULTFOLDER/data_${ph}_b0_brain.nii.gz
		fi
		if [ ! -f $RESULTFOLDER/data_${ph}_b0_air.nii.gz ];then
			fslmaths $RESULTFOLDER/data_${ph}_b0.nii.gz -mas $RESULTFOLDER/data_${ph}_b0_mean_air.nii.gz $RESULTFOLDER/data_${ph}_b0_air.nii.gz
		fi
		if [ ! -f $RESULTFOLDER/${ph}_b0_meandwibrain.txt ];then
			b0mean=`fslstats $RESULTFOLDER/data_${ph}_b0_brain.nii.gz -M`
			echo $b0mean > $RESULTFOLDER/${ph}_b0_meandwibrain.txt
		fi
		if [ ! -f $RESULTFOLDER/${ph}_b0_stddwiair.txt ];then
			b0std=`fslstats $RESULTFOLDER/data_${ph}_b0_air.nii.gz -S`
			echo $b0std > $RESULTFOLDER/${ph}_b0_stddwiair.txt
		fi
		if [ ! -f $RESULTFOLDER/${ph}_b0_snrdwibrain.txt ];then
			b0brainmean=`cat $RESULTFOLDER/${ph}_b0_meandwibrain.txt`
			b0airstd=`cat $RESULTFOLDER/${ph}_b0_stddwiair.txt`
			echo "scale=6; $b0brainmean / ($snrcoef * $b0airstd)" | bc -l > $RESULTFOLDER/${ph}_b0_snrdwibrain.txt
		fi


		if [ ! -f $RESULTFOLDER/data_${ph}_b0_brain_noise.nii.gz ];then
			gunzip $RESULTFOLDER/data_${ph}_b0_brain.nii.gz
			run_matlab "addpath('$NIFTITOOLS'),addpath('$BINDIR/matlab'),bcp_snr_dmri('$RESULTFOLDER/data_${ph}_b0_brain.nii','$RESULTFOLDER/data_${ph}_b0_brain_noise.nii',$kc,$n),exit"
			gzip $RESULTFOLDER/data_${ph}_b0_brain.nii $RESULTFOLDER/data_${ph}_b0_brain_noise.nii
			fslmaths $RESULTFOLDER/data_${ph}_b0_brain_noise.nii.gz -mas $RESULTFOLDER/data_${ph}_b0_mean_brain_mask.nii.gz $RESULTFOLDER/data_${ph}_b0_brain_noise.nii.gz
		fi
		for roi in `echo "cc slf cst"`;do
			if [ ! -f $RESULTFOLDER/${ph}_ants_jhu_${roi}_b0_std.txt ];then
				fslstats $RESULTFOLDER/data_${ph}_b0_brain_noise.nii.gz -k $RESULTFOLDER/${ph}_ants_jhu_labels_${roi}.nii.gz -s > $RESULTFOLDER/${ph}_ants_jhu_${roi}_b0_std.txt
			fi
			if [ ! -f $RESULTFOLDER/${ph}_ants_jhu_${roi}_b0_snr.txt ];then
				dwimean=`cat $RESULTFOLDER/${ph}_ants_jhu_${roi}_b0_mean.txt`
				dwistd=`cat $RESULTFOLDER/${ph}_ants_jhu_${roi}_b0_std.txt`
				echo "scale=6; $snrdticoef * $dwimean / $dwistd" | bc -l > $RESULTFOLDER/${ph}_ants_jhu_${roi}_b0_snr.txt
			fi
		done

		if [ -f $MASKFOLDER/mask_${ph}_ventricles-manual.nii.gz ];then
			if [ ! -f $RESULTFOLDER/data_${ph}_b0_ventricles.nii.gz ];then
				fslmaths $RESULTFOLDER/data_${ph}_b0.nii.gz -mas $MASKFOLDER/mask_${ph}_ventricles-manual.nii.gz $RESULTFOLDER/data_${ph}_b0_ventricles.nii.gz
			fi
			if [ ! -f $RESULTFOLDER/${ph}_b0_stddwiventricles.txt ];then
				dwistd=`fslstats $RESULTFOLDER/data_${ph}_b0_ventricles.nii.gz -S`
				echo $dwistd > $RESULTFOLDER/${ph}_b0_stddwiventricles.txt
			fi
			if [ -f $MASKFOLDER/mask_${ph}_cc-manual.nii.gz ];then
				if [ ! -f $RESULTFOLDER/data_${ph}_b0_cc.nii.gz ];then
					fslmaths $RESULTFOLDER/data_${ph}_b0.nii.gz -mas $MASKFOLDER/mask_${ph}_cc-manual.nii.gz $RESULTFOLDER/data_${ph}_b0_cc.nii.gz
				fi
				if [ ! -f $RESULTFOLDER/${ph}_b0_meandwicc.txt ];then
					dwimean=`fslstats $RESULTFOLDER/data_${ph}_b0_cc.nii.gz -M`
					echo $dwimean > $RESULTFOLDER/${ph}_b0_meandwicc.txt
				fi
				if [ ! -f $RESULTFOLDER/${ph}_b0_snrdwicc.txt ];then
					dwimean=`cat $RESULTFOLDER/${ph}_b0_meandwicc.txt`
					dwistd=`cat $RESULTFOLDER/${ph}_b0_stddwiventricles.txt`
					echo "scale=6; $dwimean / $dwistd" | bc -l > $RESULTFOLDER/${ph}_b0_snrdwicc.txt
				fi
			fi
			if [ -f $MASKFOLDER/mask_${ph}_thalamus-manual.nii.gz ];then
				if [ ! -f $RESULTFOLDER/data_${ph}_b0_thalamus.nii.gz ];then
					fslmaths $RESULTFOLDER/data_${ph}_b0.nii.gz -mas $MASKFOLDER/mask_${ph}_thalamus-manual.nii.gz $RESULTFOLDER/data_${ph}_b0_thalamus.nii.gz
				fi
				if [ ! -f $RESULTFOLDER/${ph}_b0_meandwithalamus.txt ];then
					dwimean=`fslstats $RESULTFOLDER/data_${ph}_b0_thalamus.nii.gz -M`
					echo $dwimean > $RESULTFOLDER/${ph}_b0_meandwithalamus.txt
				fi
				if [ ! -f $RESULTFOLDER/${ph}_b0_snrdwithalamus.txt ];then
					dwimean=`cat $RESULTFOLDER/${ph}_b0_meandwithalamus.txt`
					dwistd=`cat $RESULTFOLDER/${ph}_b0_stddwiventricles.txt`
					echo "scale=6; $dwimean / $dwistd" | bc -l > $RESULTFOLDER/${ph}_b0_snrdwithalamus.txt
				fi
			fi
		fi


		if [ ! -f $RESULTFOLDER/${ph}_snrdwibrain.tsv ];then
			if [ $PROTOCOL == "dmri-6shell-nordic" ] || [ $PROTOCOL == "dmri-6shell" ] || [ $PROTOCOL == "dmri-6shell-offline" ];then
				echo -e "SUBID\tb0\tb500\tb1000\tb1500\tb2000\tb2500\tb3000" > $RESULTFOLDER/${ph}_snrdwibrain.tsv
				echo -e "$SUB\t`cat $RESULTFOLDER/${ph}_b0_snrdwibrain.txt`\t`cat $RESULTFOLDER/${ph}_b500_snrdwibrain.txt`\t`cat $RESULTFOLDER/${ph}_b1000_snrdwibrain.txt`\t`cat $RESULTFOLDER/${ph}_b1500_snrdwibrain.txt`\t`cat $RESULTFOLDER/${ph}_b2000_snrdwibrain.txt`\t`cat $RESULTFOLDER/${ph}_b2500_snrdwibrain.txt`\t`cat $RESULTFOLDER/${ph}_b3000_snrdwibrain.txt`" >> $RESULTFOLDER/${ph}_snrdwibrain.tsv
			else
				echo -e "SUBID\tb0\tb1500\tb3000" > $RESULTFOLDER/${ph}_snrdwibrain.tsv
				echo -e "$SUB\t`cat $RESULTFOLDER/${ph}_b0_snrdwibrain.txt`\t`cat $RESULTFOLDER/${ph}_b1500_snrdwibrain.txt`\t`cat $RESULTFOLDER/${ph}_b3000_snrdwibrain.txt`" >> $RESULTFOLDER/${ph}_snrdwibrain.tsv
			fi
		fi

		for roi in `echo "cc slf cst"`;do
			if [ ! -f $RESULTFOLDER/${ph}_ants_jhu_${roi}_snr.tsv ];then
				if [ $PROTOCOL == "dmri-6shell-nordic" ] || [ $PROTOCOL == "dmri-6shell" ] || [ $PROTOCOL == "dmri-6shell-offline" ];then
					echo -e "SUBID\tb0\tb500\tb1000\tb1500\tb2000\tb2500\tb3000" > $RESULTFOLDER/${ph}_ants_jhu_${roi}_snr.tsv
					echo -e "$SUB\t`cat $RESULTFOLDER/${ph}_ants_jhu_${roi}_b0_snr.txt`\t`cat $RESULTFOLDER/${ph}_ants_jhu_${roi}_b500_snr.txt`\t`cat $RESULTFOLDER/${ph}_ants_jhu_${roi}_b1000_snr.txt`\t`cat $RESULTFOLDER/${ph}_ants_jhu_${roi}_b1500_snr.txt`\t`cat $RESULTFOLDER/${ph}_ants_jhu_${roi}_b2000_snr.txt`\t`cat $RESULTFOLDER/${ph}_ants_jhu_${roi}_b2500_snr.txt`\t`cat $RESULTFOLDER/${ph}_ants_jhu_${roi}_b3000_snr.txt`" >> $RESULTFOLDER/${ph}_ants_jhu_${roi}_snr.tsv
				else
					echo -e "SUBID\tb0\tb1500\tb3000" > $RESULTFOLDER/${ph}_ants_jhu_${roi}_snr.tsv
					echo -e "$SUB\t`cat $RESULTFOLDER/${ph}_ants_jhu_${roi}_b0_snr.txt`\t`cat $RESULTFOLDER/${ph}_ants_jhu_${roi}_b1500_snr.txt`\t`cat $RESULTFOLDER/${ph}_ants_jhu_${roi}_b3000_snr.txt`" >> $RESULTFOLDER/${ph}_ants_jhu_${roi}_snr.tsv
				fi
			fi
		done

		if [ ! -f $RESULTFOLDER/${ph}_snrdwicc.tsv ] && [ -f $RESULTFOLDER/${ph}_b0_snrdwicc.txt ];then
			if [ $PROTOCOL == "dmri-6shell-nordic" ] || [ $PROTOCOL == "dmri-6shell" ] || [ $PROTOCOL == "dmri-6shell-offline" ];then
				echo -e "SUBID\tb0\tb500\tb1000\tb1500\tb2000\tb2500\tb3000" > $RESULTFOLDER/${ph}_snrdwicc.tsv
				echo -e "$SUB\t`cat $RESULTFOLDER/${ph}_b0_snrdwicc.txt`\t`cat $RESULTFOLDER/${ph}_b500_snrdwicc.txt`\t`cat $RESULTFOLDER/${ph}_b1000_snrdwicc.txt`\t`cat $RESULTFOLDER/${ph}_b1500_snrdwicc.txt`\t`cat $RESULTFOLDER/${ph}_b2000_snrdwicc.txt`\t`cat $RESULTFOLDER/${ph}_b2500_snrdwicc.txt`\t`cat $RESULTFOLDER/${ph}_b3000_snrdwicc.txt`" >> $RESULTFOLDER/${ph}_snrdwicc.tsv
			else
				echo -e "SUBID\tb0\tb1500\tb3000" > $RESULTFOLDER/${ph}_snrdwicc.tsv
				echo -e "$SUB\t`cat $RESULTFOLDER/${ph}_b0_snrdwicc.txt`\t`cat $RESULTFOLDER/${ph}_b1500_snrdwicc.txt`\t`cat $RESULTFOLDER/${ph}_b3000_snrdwicc.txt`" >> $RESULTFOLDER/${ph}_snrdwicc.tsv
			fi
		fi

		if [ ! -f $RESULTFOLDER/${ph}_snrdwithalamus.tsv ] && [ -f $RESULTFOLDER/${ph}_b0_snrdwithalamus.txt ];then
			if [ $PROTOCOL == "dmri-6shell-nordic" ] || [ $PROTOCOL == "dmri-6shell" ] || [ $PROTOCOL == "dmri-6shell-offline" ];then
				echo -e "SUBID\tb0\tb500\tb1000\tb1500\tb2000\tb2500\tb3000" > $RESULTFOLDER/${ph}_snrdwithalamus.tsv
				echo -e "$SUB\t`cat $RESULTFOLDER/${ph}_b0_snrdwithalamus.txt`\t`cat $RESULTFOLDER/${ph}_b500_snrdwithalamus.txt`\t`cat $RESULTFOLDER/${ph}_b1000_snrdwithalamus.txt`\t`cat $RESULTFOLDER/${ph}_b1500_snrdwithalamus.txt`\t`cat $RESULTFOLDER/${ph}_b2000_snrdwithalamus.txt`\t`cat $RESULTFOLDER/${ph}_b2500_snrdwithalamus.txt`\t`cat $RESULTFOLDER/${ph}_b3000_snrdwithalamus.txt`" >> $RESULTFOLDER/${ph}_snrdwithalamus.tsv
			else
				echo -e "SUBID\tb0\tb1500\tb3000" > $RESULTFOLDER/${ph}_snrdwithalamus.tsv
				echo -e "$SUB\t`cat $RESULTFOLDER/${ph}_b0_snrdwithalamus.txt`\t`cat $RESULTFOLDER/${ph}_b1500_snrdwithalamus.txt`\t`cat $RESULTFOLDER/${ph}_b3000_snrdwithalamus.txt`" >> $RESULTFOLDER/${ph}_snrdwithalamus.tsv
			fi
		fi

	done
}
#-----------------------------------------------------------------------------------------------------------
#-----------------------------------------------------------------------------------------------------------

#-----------------------------------------------------------------------------------------------------------
#-----------------------------------------------------------------------------------------------------------
dt=$(date '+%Y/%m/%d %H:%M:%S');
echo "$dt $SUB $PROTOCOL: dMRI SNR estimation has started"
main
chmod -R g=u $RESULTFOLDER > /dev/null
chmod -R o-rwx $RESULTFOLDER > /dev/null
dt=$(date '+%Y/%m/%d %H:%M:%S');
echo "$dt $SUB $PROTOCOL: dMRI SNR estimation is done"
