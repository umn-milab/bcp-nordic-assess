#!/bin/bash

DATAFOLDER=$1

NIIFOLDER=$DATAFOLDER/nii
RESULTFOLDER=$DATAFOLDER/results
TABLEFOLDER=$DATAFOLDER/tables

cd $NIIFOLDER

for TRACT in Corticospinal_Tract_L; do
    for BASENAME in dmri79 dmri79-offline dmri79-nordic dmri-6shell dmri-6shell-offline dmri-6shell-nordic; do
        echo -e "SUBID\tnumber-of-tracts\tmean-length(mm)\tspan(mm)\tcurl\telongation\tdiameter(mm)\tvolume(mm^3)\ttrunk-volume(mm^3)\tbranch-volume(mm^3)\ttotal-surface-area(mm^2)\ttotal-radius-of-end-regions(mm)\ttotal-area-of-end-regions(mm^2)\tirregularity\tarea-of-end-region-1(mm^2)\tradius-of-end-region-1(mm)\tirregularity-of-end-region-1\tarea-of-end-region-2(mm^2)\tradius-of-end-region-2(mm)\tirregularity-of-end-region-2\tqa\tFA\tfsum\tAD\tMD\tRD\td\tkappa\tficvf\tfiso\todi\tf1dispersion\tf2dispersion\tf3dispersion\tfulldataFA\tfulldataAD\tfulldataMD\tfulldataRD" > $TABLEFOLDER/${BASENAME}_dsistudio_${TRACT}.tsv
    done  
    for SUB in `ls -d 20*mo`; do
	    for PRCTL in 6shell dmri79; do
		    for donordic in 2 0 1;do
			    if [ $donordic -eq 0 ] && [ $PRCTL == "6shell" ];then
				    folder="dmri-$PRCTL"
			    elif [ $donordic -eq 1 ] && [ $PRCTL == "6shell" ];then
				    folder="dmri-$PRCTL-nordic"
			    elif [ $donordic -eq 2 ] && [ $PRCTL == "6shell" ];then
				    folder="dmri-$PRCTL-offline"
			    elif [ $donordic -eq 0 ] && [ $PRCTL == "dmri79" ];then
				    folder="$PRCTL"
			    elif [ $donordic -eq 1 ] && [ $PRCTL == "dmri79" ];then
				    folder="$PRCTL-nordic"
			    elif [ $donordic -eq 2 ] && [ $PRCTL == "dmri79" ];then
				    folder="$PRCTL-offline"
			    fi
			    TRACTFILE=$RESULTFOLDER/$folder/$SUB/dsistudio/${TRACT}/bedpostX.${TRACT}
			    if [ -f $TRACTFILE.stat.txt ]; then
			        NTRACT=$(cat $TRACTFILE.stat.txt | grep "^number of tracts" | cut -d$'\t' -f2)
			        MLENGTH=$(cat $TRACTFILE.stat.txt | grep "^mean length(mm)" | cut -d$'\t' -f2)
			        SPAN=$(cat $TRACTFILE.stat.txt | grep "^span(mm)" | cut -d$'\t' -f2)
			        CURL=$(cat $TRACTFILE.stat.txt | grep "^curl" | cut -d$'\t' -f2)
			        ELONGATION=$(cat $TRACTFILE.stat.txt | grep "^elongation" | cut -d$'\t' -f2)
			        DIAMETER=$(cat $TRACTFILE.stat.txt | grep "^diameter(mm)" | cut -d$'\t' -f2)
			        VOLUME=$(cat $TRACTFILE.stat.txt | grep "^volume(mm^3)" | cut -d$'\t' -f2)
			        
			        
			        echo -e "$SUB\t$NTRACT\t$MLENGTH\t$SPAN\t$CURL\t$ELONGATION\t$DIAMETER\t$VOLUME" >> $TABLEFOLDER/${folder}_dsistudio_${TRACT}.tsv
			        exit
				    #tail -n 1 $RESULTFOLDER/tsnr-$folder/$SUB/tsnrdwibrain.tsv >> $RESULTFOLDER/${folder}_tsnrdwibrain.tsv
				    #tail -n 1 $RESULTFOLDER/tsnr-$folder/$SUB/fwhm.tsv >> $RESULTFOLDER/${folder}_fwhm.tsv
			    #else
				#    if [ $PRCTL == "6shell" ];then
				#	    echo -e "$SUB\tNaN\tNaN\tNaN\tNaN\tNaN\tNaN\tNaN" >> $RESULTFOLDER/${folder}_tsnrdwibrain.tsv
				#	    echo -e "$SUB\tNaN\tNaN\tNaN\tNaN\tNaN\tNaN\tNaN" >> $RESULTFOLDER/${folder}_fwhm.tsv
				#    else
				#	    echo -e "$SUB\tNaN\tNaN\tNaN" >> $RESULTFOLDER/${folder}_tsnrdwibrain.tsv
				#	    echo -e "$SUB\tNaN\tNaN\tNaN" >> $RESULTFOLDER/${folder}_fwhm.tsv
				#    fi
			    fi
		    done
	    done
    done
done
