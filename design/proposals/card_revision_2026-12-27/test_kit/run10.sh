#!/bin/bash
# run10.sh out N < lines "label draft|- job from"
S=/tmp/claude-0/s/720573873230/scratchpad; D=$S/cardt; cd $S/copy
export DT_STAGES=$(cat $D/stages.txt) COP_NO_RANDOM_EVENTS=1 CT_N=$2 D S OUT=$D/$1
xargs -P 4 -L1 bash -c 'H=$D/h10_$(echo "$0$1$2$3" | md5sum | cut -c1-8); mkdir -p $H; [ $1 != - ] && export CT_DRAFT=$S/s70/$1.json; CT_FROM=$3 CT_JOBS=$2 XDG_DATA_HOME=$H .tools/godot --headless --path . $D/card_trial10.tscn 2>$H/err | grep -a "^CT " | sed "s/^CT/$0/" >> $OUT; grep -a -m1 "SCRIPT ERROR" $H/err'
