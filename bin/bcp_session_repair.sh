#!/bin/bash

DATAFOLDER=/home/porto-raid2/nestrasil-data/baby-infant
SESSIONFILE=$DATAFOLDER/session_repair_list.txt

dmri=dmri-nordic-preproc
while IFS='	' read -r sess sub; do
	#mv $DATAFOLDER/nii/$sub/* $DATAFOLDER/nii/$sess
	#rm -r $DATAFOLDER/nii/$sub

	#mkdir $DATAFOLDER/results/$dmri/$sess
	#mkdir $DATAFOLDER/results/$dmri/${sess}.bedpostX
	#chmod 770 $DATAFOLDER/results/$dmri/$sess
	#chmod 770 $DATAFOLDER/results/$dmri/${sess}.bedpostX
	#mv $DATAFOLDER/results/$dmri/$sub/* $DATAFOLDER/results/$dmri/$sess
	#mv $DATAFOLDER/results/$dmri/${sub}.bedpostX/* $DATAFOLDER/results/$dmri/${sess}.bedpostX
	#rm -r $DATAFOLDER/results/$dmri/$sub
	#rm -r $DATAFOLDER/results/$dmri/${sub}.bedpostX

	#ls -d $DATAFOLDER/results/$dmri/$sub*
done < $SESSIONFILE
