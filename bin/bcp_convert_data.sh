#!/bin/bash
#DATAFOLDER=/home/range1-raid1/labounek/data-on-range4/renda/CSPINE
#DATAFOLDER=/home/labounek/data/ALD
DATAFOLDER=/home/range1-raid1/labounek/data-on-porto/baby-infant

STEENFOLDER=/home/naxos2-raid9/moeller-data/Evaluations/Baby_connectome_DWI_NORDIC

NIFTITOOLS=/home/range1-raid1/labounek/toolbox/matlab/NIfTI_tools
BINDIR=/home/range1-raid1/labounek/bin
MATLABDIR=/opt/local/matlab2017b

LIST=$DATAFOLDER/subject_list_20210503.txt
#LIST=$DATAFOLDER/subject_list_20210902.txt
DICOMFOLDER=$DATAFOLDER/dicom
NIIFOLDER=$DATAFOLDER/nii
RESULTFOLDER=$DATAFOLDER/results

EXPORTNORDIC=0

run_matlab()
{
	# Run Matlab without GUI in bash command line
	$MATLABDIR/bin/matlab -nosplash -nodisplay -nodesktop -r  "$1"
}

OLDFOLDER=`pwd`
cd $DICOMFOLDER
for SUB in `cat $LIST`;do
	DATE=$( echo $SUB | cut -d "-" -f1)
	SBID=$( echo $SUB | cut -d "-" -f3)
	cd $DICOMFOLDER/$SUB
	if [ ! -d $NIIFOLDER/${SUB} ];then
		mkdir $NIIFOLDER/${SUB}
		chmod 770 $NIIFOLDER/${SUB}
	fi
	if [ ! -d $RESULTFOLDER/dmri-nordic-preproc/${SUB} ];then
		mkdir $RESULTFOLDER/dmri-nordic-preproc/${SUB}
		chmod 770 $RESULTFOLDER/dmri-nordic-preproc/${SUB}
	fi
	if [ ! -d $RESULTFOLDER/dmri-offline-preproc/${SUB} ];then
		mkdir $RESULTFOLDER/dmri-offline-preproc/${SUB}
		chmod 770 $RESULTFOLDER/dmri-offline-preproc/${SUB}
	fi
	if [ ! -f $NIIFOLDER/$SUB/mprage.nii.gz ];then
		MPRFOLDERS=`ls -d MR-SE*-T1w_MPR*`
		for SCAN in $MPRFOLDERS; do
			STRING=$SCAN
		done
		if [ -d $DICOMFOLDER/$SUB/$STRING ];then
			echo "${SUB}: mprage export from DICOM to NIFTI"
			mkdir $NIIFOLDER/${SUB}/temp
			dcm2niix -z y -o $NIIFOLDER/${SUB}/temp $DICOMFOLDER/${SUB}/$STRING/* > /dev/null
			cp $NIIFOLDER/${SUB}/temp/*$STRING*.nii.gz $NIIFOLDER/${SUB}/mprage.nii.gz
			cp $NIIFOLDER/${SUB}/temp/*$STRING*.json $NIIFOLDER/${SUB}/mprage.json
			rm -r $NIIFOLDER/${SUB}/temp
			echo $STRING > $NIIFOLDER/${SUB}/mprage.txt
			chmod 660 $NIIFOLDER/${SUB}/mprage.*
		fi
	fi
	if [ ! -f $NIIFOLDER/$SUB/t2-spc.nii.gz ];then
		SPCFOLDERS=`ls -d MR-SE*-T2w_SPC*`
		for SCAN in $SPCFOLDERS; do
			STRING=$SCAN
		done
		if [ -d $DICOMFOLDER/$SUB/$STRING ];then
			echo "${SUB}: t2-spc export from DICOM to NIFTI"
			mkdir $NIIFOLDER/${SUB}/temp
			dcm2niix -z y -o $NIIFOLDER/${SUB}/temp $DICOMFOLDER/${SUB}/$STRING/* > /dev/null
			cp $NIIFOLDER/${SUB}/temp/*$STRING*.nii.gz $NIIFOLDER/${SUB}/t2-spc.nii.gz
			cp $NIIFOLDER/${SUB}/temp/*$STRING*.json $NIIFOLDER/${SUB}/t2-spc.json
			rm -r $NIIFOLDER/${SUB}/temp
			echo $STRING > $NIIFOLDER/${SUB}/t2-spc.txt
			chmod 660 $NIIFOLDER/${SUB}/t2-spc.*
		fi
	fi

	for PH in PA AP;do
		WILD=DWI_${PH}_bHCP_pilot_option1_6shells
		PROTOCOL=DWI${PH}bHCPpilotoption16shells
		FILENAME=$DATE-$SBID-$PROTOCOL
		if [ ! -f $NIIFOLDER/$SUB/$FILENAME.nii.gz ] && [ $EXPORTNORDIC -eq 1 ];then
			echo "$SUB: $PROTOCOL export from DICOM to NIFTI"
			mkdir $NIIFOLDER/$SUB/temp
			dcm2niix -z y -o $NIIFOLDER/$SUB/temp $DICOMFOLDER/$SUB/MR-SE*$WILD/* > /dev/null
			cp $NIIFOLDER/$SUB/temp/*$WILD*.nii.gz $NIIFOLDER/$SUB/$FILENAME.nii.gz
			cp $NIIFOLDER/$SUB/temp/*$WILD*.bval $NIIFOLDER/$SUB/$FILENAME.bval
			cp $NIIFOLDER/$SUB/temp/*$WILD*.bvec $NIIFOLDER/$SUB/$FILENAME.bvec
			cp $NIIFOLDER/$SUB/temp/*$WILD*.json $NIIFOLDER/$SUB/$FILENAME.json
			rm -r $NIIFOLDER/$SUB/temp
			chmod 660 $NIIFOLDER/$SUB/$FILENAME.*
		fi
		NORDICLINK=$RESULTFOLDER/dmri-nordic-preproc/$SUB/wronghdr_NORDIC_$FILENAME
		if [ ! -L $NORDICLINK.nii ] && [ $EXPORTNORDIC -eq 1 ];then
			echo "$SUB: $PROTOCOL symlink NORDIC data"
			INPUT=`ls $STEENFOLDER/$SUB/UPDATE_KSP_MR_${DATE}_*DWI_${PH}_bHCP_pilot_option1_6STANDARD_SORT2kernel12.nii`
			ln -s $INPUT $NORDICLINK.nii
		fi
		NORDICFILE=$RESULTFOLDER/dmri-nordic-preproc/$SUB/NORDIC_$FILENAME
		if [ -f $NORDICFILE.nii.gz ] && [ $EXPORTNORDIC -eq 1 ];then
			echo "$SUB: $PROTOCOL update header NORDIC data"
			gunzip $NIIFOLDER/$SUB/$FILENAME.nii.gz
			run_matlab "addpath('$NIFTITOOLS'),addpath('$BINDIR/matlab_scripts'),msp_copyhdr_dmri('$NIIFOLDER/$SUB/$FILENAME.nii','$NORDICLINK.nii','$NORDICFILE.nii'),msp_flip_dmri_lr('$NORDICFILE.nii','$NORDICFILE.nii'),exit"
			#run_matlab "addpath('$NIFTITOOLS'),addpath('$BINDIR/matlab_scripts'),msp_copyhdr_dmri('$NIIFOLDER/$SUB/$FILENAME.nii','$NORDICLINK.nii','$NORDICFILE.nii'),msp_flip_dmri_si('$NORDICFILE.nii','$NORDICFILE.nii'),exit"
			gzip $NIIFOLDER/$SUB/$FILENAME.nii
			gzip $NORDICFILE.nii
		fi

		OFFLINELINK=$RESULTFOLDER/dmri-offline-preproc/$SUB/wronghdr_offline_$FILENAME
		if [ ! -L $OFFLINELINK.nii ];then
			echo "$SUB: $PROTOCOL symlink offline data"
			INPUT=`ls $STEENFOLDER/$SUB/TMP/MR_20*_[0-9]*_DWI_${PH}_bHCP_pilot_option1_6STANDARD.nii`
			#INPUT=`ls $STEENFOLDER/$SUB/MR_${DATE}_*DWI_${PH}_bHCP_pilot_option1_6STANDARD.nii`
			ln -s $INPUT $OFFLINELINK.nii
		fi
		OFFLINEFILE=$RESULTFOLDER/dmri-offline-preproc/$SUB/offline_$FILENAME
		if [ ! -f $OFFLINEFILE.nii.gz ];then
			echo "$SUB: $PROTOCOL update header offline data"
			gunzip $NIIFOLDER/$SUB/$FILENAME.nii.gz
			run_matlab "addpath('$NIFTITOOLS'),addpath('$BINDIR/matlab_scripts'),msp_copyhdr_dmri('$NIIFOLDER/$SUB/$FILENAME.nii','$OFFLINELINK.nii','$OFFLINEFILE.nii'),msp_flip_dmri_lr('$OFFLINEFILE.nii','$OFFLINEFILE.nii'),exit"
			#run_matlab "addpath('$NIFTITOOLS'),addpath('$BINDIR/matlab_scripts'),msp_copyhdr_dmri('$NIIFOLDER/$SUB/$FILENAME.nii','$OFFLINELINK.nii','$OFFLINEFILE.nii'),msp_flip_dmri_si('$OFFLINEFILE.nii','$OFFLINEFILE.nii'),exit"
			gzip $NIIFOLDER/$SUB/$FILENAME.nii
			gzip $OFFLINEFILE.nii
		fi

		WILD=DWI_dir79_$PH
		PROTOCOL=DWIdir79$PH
		FILENAME=$DATE-$SBID-$PROTOCOL
		if [ ! -f $NIIFOLDER/$SUB/$FILENAME.nii.gz ] && [ $EXPORTNORDIC -eq 1 ];then
			echo "$SUB: $PROTOCOL export from DICOM to NIFTI"
			mkdir $NIIFOLDER/$SUB/temp
			dcm2niix -z y -o $NIIFOLDER/$SUB/temp $DICOMFOLDER/$SUB/MR-SE*$WILD/* > /dev/null
			cp $NIIFOLDER/$SUB/temp/*$WILD*.nii.gz $NIIFOLDER/$SUB/$FILENAME.nii.gz
			cp $NIIFOLDER/$SUB/temp/*$WILD*.bval $NIIFOLDER/$SUB/$FILENAME.bval
			cp $NIIFOLDER/$SUB/temp/*$WILD*.bvec $NIIFOLDER/$SUB/$FILENAME.bvec
			cp $NIIFOLDER/$SUB/temp/*$WILD*.json $NIIFOLDER/$SUB/$FILENAME.json
			rm -r $NIIFOLDER/$SUB/temp
			chmod 660 $NIIFOLDER/$SUB/$FILENAME.*
		fi
	done

	if  [ $EXPORTNORDIC -eq 1 ];then
		PH=PA
		for INPUT in `ls $STEENFOLDER/$SUB/UPDATE_KSP_MR_20*_[0-9]*DWI_diSTANDARD*.nii`;do
		#for INPUT in `ls $STEENFOLDER/$SUB/UPDATE2_KSP_*DWIdir*.nii`;do
			#BASENAME=$(echo $INPUT | sed 's|.*/||' | cut -d "." -f1 | cut -d "_" -f 2-)
			#ls $STEENFOLDER/$SUB/$BASENAME.mat
			PROTOCOL=DWIdir79$PH
			FILENAME=$DATE-$SBID-$PROTOCOL
			NORDICLINK=$RESULTFOLDER/dmri-nordic-preproc/$SUB/wronghdr_NORDIC_$FILENAME
			if [ ! -L $NORDICLINK.nii ];then
				echo "$SUB: $PROTOCOL symlink NORDIC data"
				ln -s $INPUT $NORDICLINK.nii
			fi
			NORDICFILE=$RESULTFOLDER/dmri-nordic-preproc/$SUB/NORDIC_$FILENAME
			if [ ! -f $NORDICFILE.nii.gz ];then
				echo "$SUB: $PROTOCOL update header NORDIC data"
				gunzip $NIIFOLDER/$SUB/$FILENAME.nii.gz
				if [ $PH == "PA" ];then
					run_matlab "addpath('$NIFTITOOLS'),addpath('$BINDIR/matlab_scripts'),msp_copyhdr_dmri('$NIIFOLDER/$SUB/$FILENAME.nii','$NORDICLINK.nii','$NORDICFILE.nii'),msp_rot270_dmri('$NORDICFILE.nii','$NORDICFILE.nii'),exit"
					#run_matlab "addpath('$NIFTITOOLS'),addpath('$BINDIR/matlab_scripts'),msp_copyhdr_dmri('$NIIFOLDER/$SUB/$FILENAME.nii','$NORDICLINK.nii','$NORDICFILE.nii'),msp_flip_dmri_si('$NORDICFILE.nii','$NORDICFILE.nii'),exit"
				elif [ $PH == "AP" ];then
					run_matlab "addpath('$NIFTITOOLS'),addpath('$BINDIR/matlab_scripts'),msp_copyhdr_dmri('$NIIFOLDER/$SUB/$FILENAME.nii','$NORDICLINK.nii','$NORDICFILE.nii'),msp_rot90_dmri('$NORDICFILE.nii','$NORDICFILE.nii'),exit"
					#run_matlab "addpath('$NIFTITOOLS'),addpath('$BINDIR/matlab_scripts'),msp_copyhdr_dmri('$NIIFOLDER/$SUB/$FILENAME.nii','$NORDICLINK.nii','$NORDICFILE.nii'),msp_flip_dmri_si('$NORDICFILE.nii','$NORDICFILE.nii'),exit"
				fi 
				gzip $NIIFOLDER/$SUB/$FILENAME.nii
				gzip $NORDICFILE.nii
			fi
			
			if [ $PH == "PA" ]; then
				PH=AP
			elif [ $PH == "AP" ]; then
				PH=PA
			fi
		done
	fi

	PH=PA
	if [ -d $STEENFOLDER/$SUB/TMP ];then
		FILELISTSTRING=$STEENFOLDER/$SUB/TMP/MR_20*_[0-9]*_DWI_diSTANDARD.nii
	else
		FILELISTSTRING=$STEENFOLDER/$SUB/MR_20*_[0-9]*_DWI_diSTANDARD.nii
	fi	
	for INPUT in `ls $FILELISTSTRING`;do
		PROTOCOL=DWIdir79$PH
		FILENAME=$DATE-$SBID-$PROTOCOL

		OFFLINELINK=$RESULTFOLDER/dmri-offline-preproc/$SUB/wronghdr_offline_$FILENAME
		if [ ! -L $OFFLINELINK.nii ];then
			echo "$SUB: $PROTOCOL symlink offline data"
			ln -s $INPUT $OFFLINELINK.nii
		fi

		OFFLINEFILE=$RESULTFOLDER/dmri-offline-preproc/$SUB/offline_$FILENAME
		if [ ! -f $OFFLINEFILE.nii.gz ];then
			echo "$SUB: $PROTOCOL update header offline data"
			gunzip $NIIFOLDER/$SUB/$FILENAME.nii.gz
			if [ $PH == "PA" ];then
				run_matlab "addpath('$NIFTITOOLS'),addpath('$BINDIR/matlab_scripts'),msp_copyhdr_dmri('$NIIFOLDER/$SUB/$FILENAME.nii','$OFFLINELINK.nii','$OFFLINEFILE.nii'),msp_flip_dmri_lr('$OFFLINEFILE.nii','$OFFLINEFILE.nii'),exit"
				#run_matlab "addpath('$NIFTITOOLS'),addpath('$BINDIR/matlab_scripts'),msp_copyhdr_dmri('$NIIFOLDER/$SUB/$FILENAME.nii','$OFFLINELINK.nii','$OFFLINEFILE.nii'),msp_rot270_dmri('$OFFLINEFILE.nii','$OFFLINEFILE.nii'),exit"
				#run_matlab "addpath('$NIFTITOOLS'),addpath('$BINDIR/matlab_scripts'),msp_copyhdr_dmri('$NIIFOLDER/$SUB/$FILENAME.nii','$OFFLINELINK.nii','$OFFLINEFILE.nii'),msp_flip_dmri_si('$OFFLINEFILE.nii','$OFFLINEFILE.nii'),exit"
			elif [ $PH == "AP" ];then
				run_matlab "addpath('$NIFTITOOLS'),addpath('$BINDIR/matlab_scripts'),msp_copyhdr_dmri('$NIIFOLDER/$SUB/$FILENAME.nii','$OFFLINELINK.nii','$OFFLINEFILE.nii'),msp_flip_dmri_lr('$OFFLINEFILE.nii','$OFFLINEFILE.nii'),exit"
				#run_matlab "addpath('$NIFTITOOLS'),addpath('$BINDIR/matlab_scripts'),msp_copyhdr_dmri('$NIIFOLDER/$SUB/$FILENAME.nii','$OFFLINELINK.nii','$OFFLINEFILE.nii'),msp_rot90_dmri('$OFFLINEFILE.nii','$OFFLINEFILE.nii'),exit"
				#run_matlab "addpath('$NIFTITOOLS'),addpath('$BINDIR/matlab_scripts'),msp_copyhdr_dmri('$NIIFOLDER/$SUB/$FILENAME.nii','$OFFLINELINK.nii','$OFFLINEFILE.nii'),msp_flip_dmri_si('$OFFLINEFILE.nii','$OFFLINEFILE.nii'),exit"
			fi 
			gzip $NIIFOLDER/$SUB/$FILENAME.nii
			gzip $OFFLINEFILE.nii
		fi
		
		if [ $PH == "PA" ]; then
			PH=AP
		elif [ $PH == "AP" ]; then
			PH=PA
		fi
	done
done
