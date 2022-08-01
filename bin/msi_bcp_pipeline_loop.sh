#!/bin/bash
# 20180408-ST001-MNBCP552990-v04-1-12mo 20180419-ST001-MNBCP372377-v02-1-5mo
# 20180423-ST001-MNBCP726893-v04-1-11mo 20180502-ST001-MNBCP439083-v02-1-4mo
# 20180401-ST001-MNBCP981664-v03-1-8mo 20180408-ST001-MNBCP552990-v04-1-12mo 20180419-ST001-MNBCP372377-v02-1-5mo 20180504-ST001-MNBCP601017-v02-2-26mo 20180515-ST001-MNBCP629130-2-2-14mo 20180713-ST001-MNBCP380510-v01-1-19mo
# 20180509-ST001-MNBCP933910-v03-1-15mo 20180711-ST001-MNBCP706050-v01-1-20mo 20180723-ST001-MNBCP629130-v03-1-17mo 20180724-ST001-MNBCP477045-v03-1-16mo 20180806-ST001-MNBCP933910-v03-1-18mo 20180718-ST001-MNBCP439083-v03-1-7mo 20180725-ST001-MNBCP372377-v03-1-8mo
#for SUB in 20180605-ST001-MNBCP277066-v06-1-24mo 20180625-ST001-MNBCP805063-v06-2-24mo 20180809-ST001-MNBCP985303-v01-1-15mo;do
PROJECTFOLDER=$1
MAXCPUS=16
DSICPUS=128
RESULTFOLDER=$PROJECTFOLDER/results
cd $PROJECTFOLDER/nii

red=`tput setaf 1`
green=`tput setaf 2`
yellow=`tput setaf 3`
cyan=`tput setaf 6`
magneta=`tput setaf 5`
bold=$(tput bold)
normal=$(tput sgr0)

batch_init()
{
    PBSFILE=$1
    echo "#!/bin/bash -l" > $PBSFILE.sh
    echo "#SBATCH --time=$2" >> $PBSFILE.sh
    echo "#SBATCH --ntasks=$3" >> $PBSFILE.sh
    echo "#SBATCH --mem=$4" >> $PBSFILE.sh
    echo "#SBATCH --tmp=$5" >> $PBSFILE.sh
    #echo "#SBATCH -p small" >> $PBSFILE.sh
    echo "#SBATCH --mail-type=FAIL" >> $PBSFILE.sh
    echo "#SBATCH --mail-user=$6@umn.edu" >> $PBSFILE.sh
}

create_folders()
{
    ROOTFOLDER=$1
    SUB=$2
    if [ ! -d $ROOTFOLDER ];then
        mkdir $ROOTFOLDER
        chmod 770 $ROOTFOLDER
    fi
    if [ ! -d $ROOTFOLDER/$SUB ];then
        mkdir $ROOTFOLDER/$SUB
        chmod 770 $ROOTFOLDER/$SUB
    fi
    if [ ! -d $ROOTFOLDER/$SUB/log-msi ];then
        mkdir $ROOTFOLDER/$SUB/log-msi
        chmod 770 $ROOTFOLDER/$SUB/log-msi
    fi
}

for SUB in `ls -d 2*o`;do
#for SUB in 20180810-ST001-MNBCP261266-v01-1-17mo;do # 20181029-ST001-MNBCP439999-v04-2-20mo
#for SUB in 20180725-ST001-MNBCP372377-v03-1-8mo 20180724-ST001-MNBCP477045-v03-1-16mo 20180401-ST001-MNBCP981664-v03-1-8mo 20180408-ST001-MNBCP552990-v04-1-12mo 20180419-ST001-MNBCP372377-v02-1-5mo 20180423-ST001-MNBCP726893-v04-1-11mo 20180502-ST001-MNBCP439083-v02-1-4mo 20180504-ST001-MNBCP601017-v02-2-26mo 20180509-ST001-MNBCP933910-v03-1-15mo 20180510-ST001-MNBCP439999-v02-1-14mo 20180515-ST001-MNBCP629130-2-2-14mo 20180531-ST001-MNBCP470431-v06-1-24mo 20180605-ST001-MNBCP277066-v06-1-24mo 20180625-ST001-MNBCP805063-v06-2-24mo;do 
	for NRD in 0 1 2;do # 0 1 2
		for PRT in dmri79 6shell;do #  dmri79 6shell
			if [[ $SUB == "20180531-ST001-MNBCP470431-v06-1-24mo" && $PRT == "6shell" ]]; then # || [[ $SUB == "20180423-ST001-MNBCP726893-v04-1-11mo" && $NRD -eq 2 && $PRT == "dmri79" ]] || [[ $SUB == "20180510-ST001-MNBCP439999-v02-1-14mo" && $NRD -eq 1 && $PRT == "dmri79" ]] || [[ $SUB == "20181027-ST001-MNBCP682023-v02-1-4mo" && $NRD -eq 1 && $PRT == "dmri79" ]]
				echo "$SUB-$PRT-$NRD: dMRI data of poor quality or non-preprocessed"
			else
			    tSNROK=0
			    if [ $PRT == "6shell" ];then
			        PRTFOLDER=dmri-$PRT
			    else
			        PRTFOLDER=$PRT
		        fi
			    if [ $NRD -eq 1 ];then
	                JOBFOLDER=$RESULTFOLDER/$PRTFOLDER-nordic
	                tSNRJOBFOLDER=$RESULTFOLDER/tsnr-$PRTFOLDER-nordic
	                SNRJOBFOLDER=$RESULTFOLDER/snr-$PRTFOLDER-nordic
                elif [ $NRD -eq 2 ];then
	                JOBFOLDER=$RESULTFOLDER/$PRTFOLDER-offline
	                tSNRJOBFOLDER=$RESULTFOLDER/tsnr-$PRTFOLDER-offline
	                SNRJOBFOLDER=$RESULTFOLDER/snr-$PRTFOLDER-offline
                else
	                JOBFOLDER=$RESULTFOLDER/$PRTFOLDER
	                tSNRJOBFOLDER=$RESULTFOLDER/tsnr-$PRTFOLDER
	                SNRJOBFOLDER=$RESULTFOLDER/snr-$PRTFOLDER
                fi
                create_folders $JOBFOLDER $SUB
                create_folders $tSNRJOBFOLDER $SUB
                create_folders $SNRJOBFOLDER $SUB
                if [ ! -f $JOBFOLDER/$SUB/dsistudio/Superior_Cerebellar_Peduncle/bedpostX.Superior_Cerebellar_Peduncle.stat.txt ] || [ ! -f $JOBFOLDER/$SUB/dsistudio/Reticular_Tract_R/bedpostX.Reticular_Tract_R.stat.txt ] || [ ! -f $JOBFOLDER/$SUB/dsistudio-tract_voxel_ratio-16/Superior_Cerebellar_Peduncle/bedpostX.Superior_Cerebellar_Peduncle.stat.txt ] || [ ! -f $JOBFOLDER/$SUB/dsistudio-tract_voxel_ratio-16/Reticular_Tract_R/bedpostX.Reticular_Tract_R.stat.txt ];then
                    STAGE=1
                    for STAGE in `seq 1 9`;do
                        if [ $STAGE -eq 1 ];then
                            TIME="48:45:00"
                            NTASKS=1
                            MEM=2g
                            TMP=2g
                            QUEUE=msismall
                        elif [ $STAGE -eq 2 ];then
                            TIME="06:15:00"
                            NTASKS=1
                            MEM=15g
                            TMP=5g
                            QUEUE=v100,k40 #,k40 #a100-4
                        elif [ $STAGE -eq 3 ];then
                            TIME="44:45:00"
                            NTASKS=$MAXCPUS
                            MEM=24g
                            TMP=5g
                            QUEUE=msismall
                        elif [ $STAGE -eq 4 ];then
                            TIME="03:15:00"
                            NTASKS=1
                            MEM=5g
                            TMP=5g
                            QUEUE=v100,k40 #,k40 #a100-4
                        elif [ $STAGE -eq 5 ];then
                            TIME="00:10:00"
                            NTASKS=16
                            MEM=8g
                            TMP=5g
                            QUEUE=msismall
                        elif [ $STAGE -eq 6 ] || [ $STAGE -eq 7 ];then
                            TIME="19:55:00"
                            NTASKS=$DSICPUS
                            MEM=4g
                            TMP=5g
                            QUEUE=msismall
						elif [ $STAGE -eq 8 ] || [ $STAGE -eq 9 ];then
                            TIME="89:55:00"
                            NTASKS=$DSICPUS
                            MEM=8g
                            TMP=5g
                            QUEUE=msismall
                        fi
			            PBSFILE=$JOBFOLDER/$SUB/log-msi/msi_bcp_pipeline_stage$STAGE
	                    batch_init $PBSFILE $TIME $NTASKS $MEM $TMP $USER
                        if [ $STAGE -gt 1 ];then
                            echo "#SBATCH --dependency=afterok:$JOBID" >> $PBSFILE.sh
                        fi
                        if [ $STAGE -eq 2 ] || [ $STAGE -eq 4 ];then
                            echo "#SBATCH --gres=gpu:1" >> $PBSFILE.sh
                            echo "module load cuda/9.1 cuda-sdk/9.1" >> $PBSFILE.sh
                        fi
                        if [ $STAGE -ge 6 ];then
                            echo "module load singularity" >> $PBSFILE.sh
                        fi
				        echo "bcp_pipeline.sh $NRD $PRT $SUB $PROJECTFOLDER $STAGE $MAXCPUS $DSICPUS > $PBSFILE.stdout" >> $PBSFILE.sh		
				        chmod 775 $PBSFILE.sh
				        dt=$(date '+%Y/%m/%d %H:%M:%S');
				        if	[ $STAGE -le 5 ];then			
			                JOBID=$(sbatch -p $QUEUE $PBSFILE.sh | sed 's/.* //') > /dev/null
				            echo "${yellow}$dt $SUB: Job ID $JOBID has been submitted for dataset $JOBFOLDER/$SUB${normal}"
				            if [ $STAGE -eq 3 ];then
				                tSNROK=$JOBID
			                fi
			                echo $JOBID > $PBSFILE.$JOBID
			            else
			                TRACTID=$(sbatch -p $QUEUE $PBSFILE.sh | sed 's/.* //') > /dev/null
			                echo "${yellow}$dt $SUB: Job ID $TRACTID has been submitted for dataset $JOBFOLDER/$SUB${normal}" 
			                echo $TRACTID > $PBSFILE.$TRACTID
			            fi
				    done
			    else
			        dt=$(date '+%Y/%m/%d %H:%M:%S');
			        echo "${green}$dt $SUB: dMRI analysis appears to be completed for dataset $JOBFOLDER/$SUB${normal}"
		        fi
		        if [ ! -f $tSNRJOBFOLDER/$SUB/tsnrdwibrain.tsv ];then
		            TIME="00:45:00"
                    NTASKS=1
                    MEM=6g
                    TMP=5g
                    QUEUE=msismall
		            PBSFILE=$tSNRJOBFOLDER/$SUB/log-msi/msi_bcp_pipeline_tsnr
		            batch_init $PBSFILE $TIME $NTASKS $MEM $TMP $USER
		            if [ $tSNROK -gt 0 ];then
                        echo "#SBATCH --dependency=afterok:$tSNROK" >> $PBSFILE.sh
                    fi
		            echo "module load freesurfer/7.1.1" >> $PBSFILE.sh
	                echo "bcp_tsnr_pipeline.sh $NRD $PRT $SUB $PROJECTFOLDER > $PBSFILE.stdout" >> $PBSFILE.sh
	                chmod 775 $PBSFILE.sh
			        dt=$(date '+%Y/%m/%d %H:%M:%S');
			        tSNRID=$(sbatch -p $QUEUE $PBSFILE.sh | sed 's/.* //')
			        echo $tSNRID > $PBSFILE.$tSNRID
		            echo "${yellow}$dt $SUB: Job ID $tSNRID has been submitted for dataset $tSNRJOBFOLDER/$SUB${normal}"
		        else
		            dt=$(date '+%Y/%m/%d %H:%M:%S');
			        echo "${green}$dt $SUB: tSNR/FWHM analysis appears to be completed for dataset $tSNRJOBFOLDER/$SUB${normal}"
		        fi
		        if [ ! -f $SNRJOBFOLDER/$SUB/ap_snrdwibrain.tsv ];then
		            TIME="04:45:00"
                    NTASKS=16
                    MEM=8g
                    TMP=5g
                    QUEUE=msismall
		            PBSFILE=$SNRJOBFOLDER/$SUB/log-msi/msi_bcp_pipeline_snr
		            batch_init $PBSFILE $TIME $NTASKS $MEM $TMP $USER
	                echo "bcp_snr_pipeline.sh $NRD $PRT $SUB $PROJECTFOLDER $NTASKS > $PBSFILE.stdout" >> $PBSFILE.sh
	                chmod 775 $PBSFILE.sh
			        dt=$(date '+%Y/%m/%d %H:%M:%S');
			        SNRID=$(sbatch -p $QUEUE $PBSFILE.sh | sed 's/.* //')
			        echo $SNRID > $PBSFILE.$SNRID
		            echo "${yellow}$dt $SUB: Job ID $SNRID has been submitted for dataset $SNRJOBFOLDER/$SUB${normal}"
		        else
		            dt=$(date '+%Y/%m/%d %H:%M:%S');
			        echo "${green}$dt $SUB: SNR analysis appears to be completed for dataset $SNRJOBFOLDER/$SUB${normal}"
		        fi
			fi
		done
	done
done
#  20180510-ST001-MNBCP439999-v02-1-14mo 20180605-ST001-MNBCP277066-v06-1-24mo 20180625-ST001-MNBCP805063-v06-2-24mo
