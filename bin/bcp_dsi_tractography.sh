#!/bin/bash
PROJECT=baby-infant
DATAFOLDER=/home/porto-raid2/nestrasil-data/$PROJECT

NIIFOLDER=$DATAFOLDER/nii
RSFOLDER=$DATAFOLDER/results

DSISTUDIOPATH=/home/range1-raid1/labounek/data-on-porto/lib/dsistudio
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

run_matlab()
{
	# Run Matlab without GUI in bash command line
	$MATLABDIR/bin/matlab -nosplash -nodisplay -nodesktop -r  "$1"
}

cd $NIIFOLDER
#for SUB in `ls -d 20*mo`; do
#for SUB in 20180401-ST001-MNBCP981664-v03-1-8mo 20180408-ST001-MNBCP552990-v04-1-12mo 20180419-ST001-MNBCP372377-v02-1-5mo 20180423-ST001-MNBCP726893-v04-1-11mo 20180502-ST001-MNBCP439083-v02-1-4mo; do
#for SUB in 20180504-ST001-MNBCP601017-v02-2-26mo 20180509-ST001-MNBCP933910-v03-1-15mo 20180510-ST001-MNBCP439999-v02-1-14mo 20180515-ST001-MNBCP629130-2-2-14mo 20180531-ST001-MNBCP470431-v06-1-24mo; do
#for SUB in 20180605-ST001-MNBCP277066-v06-1-24mo 20180625-ST001-MNBCP805063-v06-2-24mo 20180711-ST001-MNBCP706050-v01-1-20mo 20180713-ST001-MNBCP380510-v01-1-19mo 20180718-ST001-MNBCP439083-v03-1-7mo; do
#for SUB in 20180723-ST001-MNBCP629130-v03-1-17mo 20180724-ST001-MNBCP477045-v03-1-16mo 20180725-ST001-MNBCP372377-v03-1-8mo 20180806-ST001-MNBCP933910-v03-1-18mo 20180809-ST001-MNBCP985303-v01-1-15mo; do
#for SUB in 20180810-ST001-MNBCP261266-v01-1-17mo 20180811-ST001-MNBCP938316-v03-1-8mo 20180813-ST001-MNBCP240615-v01-1-16mo 20180908-ST001-MNBCP830201-v02-1-15mo 20180913-ST001-MNBCP684448-v05-2-14mo; do
#for SUB in 20180915-ST001-MNBCP887679-v02-1-4mo 20180921-ST001-MNBCP116056-v05-1-24mo 20180927-ST001-MNBCP458050-v01-1-6mo 20181027-ST001-MNBCP682023-v02-1-4mo 20181029-ST001-MNBCP439999-v04-2-20mo 20181113-ST001-MNBCP469900-v06-1-24mo 20181218-ST001-MNBCP513010-v01-1-16mo; do
#for SUB in 20180724-ST001-MNBCP477045-v03-1-16mo 20180725-ST001-MNBCP372377-v03-1-8mo 20180401-ST001-MNBCP981664-v03-1-8mo 20180408-ST001-MNBCP552990-v04-1-12mo 20180419-ST001-MNBCP372377-v02-1-5mo 20180423-ST001-MNBCP726893-v04-1-11mo 20180502-ST001-MNBCP439083-v02-1-4mo 20180504-ST001-MNBCP601017-v02-2-26mo 20180509-ST001-MNBCP933910-v03-1-15mo 20180510-ST001-MNBCP439999-v02-1-14mo 20180515-ST001-MNBCP629130-2-2-14mo 20180531-ST001-MNBCP470431-v06-1-24mo 20180605-ST001-MNBCP277066-v06-1-24mo 20180625-ST001-MNBCP805063-v06-2-24mo 20180711-ST001-MNBCP706050-v01-1-20mo 20180713-ST001-MNBCP380510-v01-1-19mo 20180718-ST001-MNBCP439083-v03-1-7mo 20180723-ST001-MNBCP629130-v03-1-17mo 20180806-ST001-MNBCP933910-v03-1-18mo 20180809-ST001-MNBCP985303-v01-1-15mo 20180810-ST001-MNBCP261266-v01-1-17mo 20180811-ST001-MNBCP938316-v03-1-8mo 20180813-ST001-MNBCP240615-v01-1-16mo 20180908-ST001-MNBCP830201-v02-1-15mo 20180913-ST001-MNBCP684448-v05-2-14mo 20180915-ST001-MNBCP887679-v02-1-4mo 20180921-ST001-MNBCP116056-v05-1-24mo 20180927-ST001-MNBCP458050-v01-1-6mo 20181027-ST001-MNBCP682023-v02-1-4mo 20181029-ST001-MNBCP439999-v04-2-20mo 20181113-ST001-MNBCP469900-v06-1-24mo 20181218-ST001-MNBCP513010-v01-1-16mo; do
for SUB in 20180725-ST001-MNBCP372377-v03-1-8mo;do
	#for PRCTL in dmri-6shell dmri79; do # dmri-6shell-nordic dmri-6shell-offline dmri79-nordic dmri79-offline
	#for PRCTL in dmri79-offline dmri-6shell-offline; do # dmri79-nordic dmri79-offline dmri-6shell dmri79
	for PRCTL in dmri79-nordic dmri-6shell-nordic; do # dmri79-nordic dmri79-offline dmri-6shell dmri79
		RESULTFOLDER=$RSFOLDER/$PRCTL/$SUB
		if ( [ $SUB != "20180531-ST001-MNBCP470431-v06-1-24mo" ] && [ $PRCTL != "dmri-6shell" ] ) || ( [ $SUB != "20180531-ST001-MNBCP470431-v06-1-24mo" ] && [ $PRCTL != "dmri-6shell-offline" ] ) || ( [ $SUB != "20180531-ST001-MNBCP470431-v06-1-24mo" ] && [ $PRCTL != "dmri-6shell-nordic" ] ) ;then
			if [ ! -f $RESULTFOLDER/dsistudio/bedpostX.fib.gz ] && [ -f $RESULTFOLDER.bedpostX/dyads1.nii.gz ]; then
				dt=$(date '+%Y/%m/%d %H:%M:%S');
				echo "$dt $SUB $PRCTL: export bedpostx results into DSI Studio file format started"
				run_matlab "addpath('$NIFTITOOLS'),addpath('$BINDIR/matlab_scripts'),msp_bedpostx2trackvis('$RESULTFOLDER'),exit"
				gzip $RESULTFOLDER/dsistudio/bedpostX.fib
				chmod 660 $RESULTFOLDER/dsistudio/bedpostX.fib.gz
				dt=$(date '+%Y/%m/%d %H:%M:%S');
				echo "$dt $SUB $PRCTL: export bedpostx results into DSI Studio file format done"
			fi
			#if [ ! -f $RESULTFOLDER/dsistudio/Superior_Cerebellar_Peduncle/bedpostX.Superior_Cerebellar_Peduncle.stat.txt ] && [ -f $RESULTFOLDER/dsistudio/bedpostX.fib.gz ]; then
			if [ ! -f $RESULTFOLDER/dsistudio/Reticular_Tract_R/bedpostX.Reticular_Tract_R.stat.txt ] && [ -f $RESULTFOLDER/dsistudio/bedpostX.fib.gz ]; then
				dt=$(date '+%Y/%m/%d %H:%M:%S');
				echo "$dt $SUB $PRCTL: tractography in DSI Studio started"
				echo "$dt $SUB $PRCTL: tractography in DSI Studio started" > $RESULTFOLDER/dsistudio/log_tractography.txt
				cd $RESULTFOLDER/dsistudio
				nice -n19 singularity exec -B /etc/machine-id -B /var,/run -B /home/porto-raid1,/home/porto-raid2,/home/porto-raid3,/home/porto-raid4,/home/porto-raid5 -B /home/range1-raid1,/home/range4-raid1 $DSISTUDIOPATH/dsistudio_latest.sif dsi_studio --action=atk --source=bedpostX.fib.gz --track_id=Fasciculus,Tract --length_ratio=0.60 --tolerance=16 --track_voxel_ratio=4.0 --tip=16 --interpolation=0 --export_stat=1 --export_trk=1 --overwrite=0 --default_mask=0 --thread_count=29 >> $RESULTFOLDER/dsistudio/log_tractography.txt #Cingulum,Capsule,Radiation,Fornix,Lemniscus,Commissure,Callosum,Cerebellum,Peduncle,Vermis
				dt=$(date '+%Y/%m/%d %H:%M:%S');
				echo "$dt $SUB $PRCTL: tractography in DSI Studio done"
				echo "$dt $SUB $PRCTL: tractography in DSI Studio done" >> $RESULTFOLDER/dsistudio/log_tractography.txt
			fi
		fi
	done
done

#  A deterministic fiber tracking algorithm (Yeh et al., PLoS ONE 8(11): e80713, 2013) was used with augmented tracking strategies (Yeh, Neuroimage, 2020) to improve reproducibility. The anatomy prior of a tractography atlas (Yeh et al., Neuroimage 178, 57-68, 2018) was used to map Arcuate_Fasciculus_L, Arcuate_Fasciculus_R  with a distance tolerance of 16 (mm). A seeding region was placed at the track region indicates by tractography atlas. An ROA was placed at track tolerance region (78,74,42) with a volume size of 9.3e+05 mm cubic. The track-to-voxel ratio was set to 5. The anisotropy threshold was randomly selected. The angular threshold was randomly selected from 15 degrees to 90 degrees. The step size was randomly selected from 0.5 voxel to 1.5 voxels. Tracks with length shorter than 30 or longer than 300 mm were discarded. Topology-informed pruning (Yeh et al. Neurotherapeutics, 16(1), 52-58, 2019) was applied to the tractography with 32 iteration(s) to remove false connections. parameter_id=c9A99193Fb803FdbF041b964352EEb90B12E1201a01c2d0  Shape analysis (Yeh, Neuroimage, 2020) was conducted to derive shape metrics for tractography.

# rm -r A* C* Dentatorubrothalamic_Tract_* Extreme_Capsule_* F* Inferior_* M* Optic_Radiation_* Parietal_Aslant_Tract_* Reticular_Tract_* Superior_* Thalamic_Radiation_* Uncinate_Fasciculus_* Ver*
