#!/bin/bash
# 20180408-ST001-MNBCP552990-v04-1-12mo 20180419-ST001-MNBCP372377-v02-1-5mo
# 20180423-ST001-MNBCP726893-v04-1-11mo 20180502-ST001-MNBCP439083-v02-1-4mo
# 20180401-ST001-MNBCP981664-v03-1-8mo 20180408-ST001-MNBCP552990-v04-1-12mo 20180419-ST001-MNBCP372377-v02-1-5mo 20180504-ST001-MNBCP601017-v02-2-26mo 20180515-ST001-MNBCP629130-2-2-14mo 20180713-ST001-MNBCP380510-v01-1-19mo
# 20180509-ST001-MNBCP933910-v03-1-15mo 20180711-ST001-MNBCP706050-v01-1-20mo 20180723-ST001-MNBCP629130-v03-1-17mo 20180724-ST001-MNBCP477045-v03-1-16mo 20180806-ST001-MNBCP933910-v03-1-18mo 20180718-ST001-MNBCP439083-v03-1-7mo 20180725-ST001-MNBCP372377-v03-1-8mo
#for SUB in 20180605-ST001-MNBCP277066-v06-1-24mo 20180625-ST001-MNBCP805063-v06-2-24mo 20180809-ST001-MNBCP985303-v01-1-15mo;do
PROJECTFOLDER=$1
MAXCPUS=24
DSICPUS=128
RESULTFOLDER=$PROJECTFOLDER/results
cd $RESULTFOLDER/dmri79

red=`tput setaf 1`
green=`tput setaf 2`
yellow=`tput setaf 3`
cyan=`tput setaf 6`
magneta=`tput setaf 5`
bold=$(tput bold)
normal=$(tput sgr0)

#for SUB in `ls -d 2*o`;do
for SUB in 20180725-ST001-MNBCP372377-v03-1-8mo;do 
	for NRD in 1 2;do
		for PRT in 6shell;do #  dmri79
			if [[ $SUB == "20180531-ST001-MNBCP470431-v06-1-24mo" && $PRT == "6shell" ]] || [[ $SUB == "20180423-ST001-MNBCP726893-v04-1-11mo" && $NRD -eq 2 && $PRT == "dmri79" ]] || [[ $SUB == "20180510-ST001-MNBCP439999-v02-1-14mo" && $NRD -eq 1 && $PRT == "dmri79" ]] || [[ $SUB == "20181027-ST001-MNBCP682023-v02-1-4mo" && $NRD -eq 1 && $PRT == "dmri79" ]]; then
				echo "$SUB-$PRT-$NRD: dMRI data of poor quality or non-preprocessed"
			else
			    if [ $PRT == "6shell" ];then
			        PRTFOLDER=dmri-$PRT
			    else
			        PRTFOLDER=$PRT
		        fi
			    if [ $NRD -eq 1 ];then
	                JOBFOLDER=$RESULTFOLDER/$PRTFOLDER-nordic
                elif [ $NRD -eq 2 ];then
	                JOBFOLDER=$RESULTFOLDER/$PRTFOLDER-offline
                else
	                JOBFOLDER=$RESULTFOLDER/$PRTFOLDER
                fi
                if [ ! -d $JOBFOLDER ];then
                    mkdir $JOBFOLDER
                    chmod 770 $JOBFOLDER
                fi
                if [ ! -d $JOBFOLDER/$SUB ];then
                    mkdir $JOBFOLDER/$SUB
                    chmod 770 $JOBFOLDER/$SUB
                fi
                if [ ! -d $JOBFOLDER/$SUB/log-msi ];then
                    mkdir $JOBFOLDER/$SUB/log-msi
                    chmod 770 $JOBFOLDER/$SUB/log-msi
                fi
                if [ ! -f $JOBFOLDER/$SUB/dsistudio/Superior_Cerebellar_Peduncle/bedpostX.Superior_Cerebellar_Peduncle.stat.txt ];then
                    STAGE=1
                    for STAGE in `seq 1 6`;do
                        if [ $STAGE -eq 1 ];then
                            TIME="23:45:00"
                            NTASKS=1
                            MEM=8g
                            TMP=5g
                            QUEUE=msismall #agsmall
                        elif [ $STAGE -eq 2 ];then
                            TIME="23:45:00"
                            NTASKS=$MAXCPUS
                            MEM=24g
                            TMP=5g
                            QUEUE=msismall #agsmall
                        elif [ $STAGE -eq 3 ];then
                            TIME="00:30:00"
                            NTASKS=1
                            MEM=8g
                            TMP=5g
                            QUEUE=k40 #,v100 #a100-4
                        elif [ $STAGE -eq 4 ];then
                            TIME="00:10:00"
                            NTASKS=16
                            MEM=8g
                            TMP=5g
                            QUEUE=msismall #agsmall
                        elif [ $STAGE -eq 5 ] || [ $STAGE -eq 6 ];then
                            TIME="05:55:00"
                            NTASKS=$DSICPUS
                            MEM=8g
                            TMP=5g
                            QUEUE=msismall #agsmall
                        fi
			            PBSFILE=$JOBFOLDER/$SUB/log-msi/msi_bcp_pipeline_stage$STAGE			    
			            echo "#!/bin/bash -l" > $PBSFILE.sh
                        echo "#SBATCH --time=$TIME" >> $PBSFILE.sh
                        echo "#SBATCH --ntasks=$NTASKS" >> $PBSFILE.sh
                        echo "#SBATCH --mem=$MEM" >> $PBSFILE.sh
                        echo "#SBATCH --tmp=$TMP" >> $PBSFILE.sh
                        #echo "#SBATCH -p small" >> $PBSFILE.sh
                        echo "#SBATCH --mail-type=ALL" >> $PBSFILE.sh
                        echo "#SBATCH --mail-user=$USER@umn.edu" >> $PBSFILE.sh
                        if [ $STAGE -gt 1 ];then
                            echo "#SBATCH --dependency=afterok:$JOBID" >> $PBSFILE.sh
                        fi
                        if [ $STAGE -eq 3 ];then
                            echo "#SBATCH --gres=gpu:1" >> $PBSFILE.sh
                            echo "module load cuda/9.1 cuda-sdk/9.1" >> $PBSFILE.sh
                        fi
                        if [ $STAGE -eq 5 ] || [ $STAGE -eq 6 ];then
                            echo "module load singularity" >> $PBSFILE.sh
                        fi
				        echo "bcp_pipeline.sh $NRD $PRT $SUB $PROJECTFOLDER $STAGE $MAXCPUS $DSICPUS > $PBSFILE.stdout" >> $PBSFILE.sh		
				        chmod 775 $PBSFILE.sh
				        dt=$(date '+%Y/%m/%d %H:%M:%S');
				        if	[ $STAGE -le 4 ];then			
			                JOBID=$(sbatch -p $QUEUE $PBSFILE.sh | sed 's/.* //') > /dev/null
				            echo "${yellow}$dt $SUB: Job ID $JOBID has been submitted for dataset $JOBFOLDER/$SUB${normal}"
			            else
			                TRACTID=$(sbatch -p $QUEUE $PBSFILE.sh | sed 's/.* //') > /dev/null
			                echo "${yellow}$dt $SUB: Job ID $TRACTID has been submitted for dataset $JOBFOLDER/$SUB${normal}" 
			            fi
				    done
			    else
			        dt=$(date '+%Y/%m/%d %H:%M:%S');
			        echo "${green}$dt $SUB: dMRI analysis appears to be completed for dataset $JOBFOLDER/$SUB${normal}"
		        fi
			fi
		done
	done
done
#  20180510-ST001-MNBCP439999-v02-1-14mo 20180605-ST001-MNBCP277066-v06-1-24mo 20180625-ST001-MNBCP805063-v06-2-24mo
