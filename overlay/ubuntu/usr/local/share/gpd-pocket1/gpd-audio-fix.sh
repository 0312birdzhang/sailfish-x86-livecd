#!/bin/sh
# GPD Pocket 1 (chtrt5645) audio path fix - kmyers HiFi.conf EnableSequence port (v4)
# 92 csets: media mixer + codec_out0 + OUTPUT CONFIGURATION + input + Speaker device
dev=${1:-chtrt5645}
log=/tmp/gpd-audio-fix.log
echo "=== $(date) start ===" >> $log
n=0
while [ ! -d "/proc/asound/card$dev" ] && [ $n -lt 90 ]; do
    sleep 1
    n=$((n+1))
done

cset() { amixer -c $dev cset "$@" >> $log 2>&1; }

apply() {
    cset 'name=media0_in Gain 0 Switch' on
    cset 'name=media0_in Gain 0 Volume' 0%
    cset 'name=media1_in Gain 0 Switch' on
    cset 'name=media1_in Gain 0 Volume' 0%
    cset 'name=media2_in Gain 0 Switch' off
    cset 'name=media2_in Gain 0 Volume' 0
    cset 'name=media3_in Gain 0 Switch' on
    cset 'name=media3_in Gain 0 Volume' 0
    cset 'name=media0_out mix 0 media0_in Switch' off
    cset 'name=media0_out mix 0 media1_in Switch' on
    cset 'name=media0_out mix 0 media2_in Switch' off
    cset 'name=media0_out mix 0 media3_in Switch' off
    cset 'name=media1_out mix 0 media0_in Switch' off
    cset 'name=media1_out mix 0 media1_in Switch' off
    cset 'name=media1_out mix 0 media2_in Switch' off
    cset 'name=media1_out mix 0 media3_in Switch' off
    cset 'name=pcm0_in Gain 0 Switch' on
    cset 'name=pcm0_in Gain 0 Volume' 0%
    cset 'name=pcm1_in Gain 0 Switch' off
    cset 'name=pcm1_in Gain 0 Volume' 0
    cset 'name=codec_out0 mix 0 codec_in0 Switch' off
    cset 'name=codec_out0 mix 0 codec_in1 Switch' off
    cset 'name=codec_out0 mix 0 media_loop1_in Switch' off
    cset 'name=codec_out0 mix 0 media_loop2_in Switch' off
    cset 'name=codec_out0 mix 0 pcm0_in Switch' on
    cset 'name=codec_out0 mix 0 pcm1_in Switch' off
    cset 'name=codec_out0 mix 0 sprot_loop_in Switch' off
    cset 'name=codec_out0 Gain 0 Switch' on
    cset 'name=codec_out0 Gain 0 Volume' 0%
    cset 'name=codec_out1 mix 0 codec_in0 Switch' off
    cset 'name=codec_out1 mix 0 codec_in1 Switch' off
    cset 'name=codec_out1 mix 0 media_loop1_in Switch' off
    cset 'name=codec_out1 mix 0 media_loop2_in Switch' off
    cset 'name=codec_out1 mix 0 pcm0_in Switch' off
    cset 'name=codec_out1 mix 0 pcm1_in Switch' off
    cset 'name=pcm1_out mix 0 codec_in0 Switch' on
    cset 'name=pcm1_out mix 0 codec_in1 Switch' off
    cset 'name=pcm1_out mix 0 media_loop1_in Switch' off
    cset 'name=pcm1_out mix 0 media_loop2_in Switch' off
    cset 'name=pcm1_out mix 0 pcm0_in Switch' off
    cset 'name=pcm1_out mix 0 pcm1_in Switch' off
    cset 'name=DAC1 L Mux' IF1 DAC
    cset 'name=DAC1 R Mux' IF1 DAC
    cset 'name=DAC1 MIXL DAC1 Switch' on
    cset 'name=DAC1 MIXR DAC1 Switch' on
    cset 'name=Stereo DAC MIXL DAC L1 Switch' on
    cset 'name=Stereo DAC MIXR DAC R1 Switch' on
    cset 'name=DAC L2 Mux' IF2 DAC
    cset 'name=DAC R2 Mux' IF2 DAC
    cset 'name=Mono DAC MIXL DAC L2 Switch' on
    cset 'name=Mono DAC MIXR DAC R2 Switch' on
    cset 'name=DAC2 Playback Switch' on
    cset 'name=HPOVOL MIXL DAC1 Switch' on
    cset 'name=HPOVOL MIXR DAC1 Switch' on
    cset 'name=HPOVOL MIXL DAC2 Switch' on
    cset 'name=HPOVOL MIXR DAC2 Switch' on
    cset 'name=HPO MIX HPVOL Switch' on
    cset 'name=HPOVOL L Switch' on
    cset 'name=HPOVOL R Switch' on
    cset 'name=SPK MIXL DAC L1 Switch' on
    cset 'name=SPK MIXR DAC R1 Switch' on
    cset 'name=SPK MIXL DAC L2 Switch' on
    cset 'name=SPK MIXR DAC R2 Switch' on
    cset 'name=SPOL MIX SPKVOL L Switch' on
    cset 'name=SPOR MIX SPKVOL R Switch' on
    cset 'name=SPKVOL L Switch' on
    cset 'name=SPKVOL R Switch' on
    cset 'name=Stereo1 DMIC Mux' 0
    cset 'name=Stereo1 ADC1 Mux' 1
    cset 'name=Stereo1 ADC2 Mux' 1
    cset 'name=ADC Capture Switch' on
    cset 'name=ADC Capture Volume' 55
    cset 'name=ADC Boost Capture Volume' 0
    cset 'name=Mono ADC Capture Volume' 55
    cset 'name=Mono ADC Boost Capture Volume' 0
    cset 'name=IN Capture Volume' 27
    cset 'name=IN1 Boost' 3
    cset 'name=IN2 Boost' 8
    cset 'name=Int Analog Mic Switch' on
    cset 'name=Sto1 ADC MIXL ADC1 Switch' on
    cset 'name=Sto1 ADC MIXR ADC1 Switch' on
    cset 'name=Mono ADC MIXL ADC1 Switch' on
    cset 'name=Mono ADC MIXR ADC1 Switch' on
    cset 'name=RECMIXL BST2 Switch' on
    cset 'name=RECMIXR BST2 Switch' on
    cset 'name=Headphone Switch' off
    cset 'name=Headphone Channel Switch' off
    cset 'name=Stereo DAC MIXL DAC R1 Switch' on
    cset 'name=Stereo DAC MIXR DAC R1 Switch' off
    cset 'name=Ext Spk Switch' on
    cset 'name=Speaker Channel Switch' on
    cset 'name=Speaker Playback Volume' 31,31
}

check() {
    for n in 'media1_in Gain 0 Switch' 'pcm0_in Gain 0 Switch' 'codec_out0 mix 0 pcm0_in Switch' \
             'Stereo DAC MIXL DAC L1 Switch' 'SPK MIXL DAC L1 Switch' 'SPKVOL L Switch' \
             'Ext Spk Switch' 'Speaker Channel Switch'; do
        v=$(amixer -c $dev cget name="$n" 2>/dev/null | grep ': values')
        case "$v" in
            *on*) ;;
            *) echo "FAIL: $n" >> $log; return 1;;
        esac
    done
    return 0
}

try=0
while [ $try -lt 6 ]; do
    apply
    sleep 2
    if check; then
        echo "OK try=$try" >> $log
        exit 0
    fi
    echo "retry try=$try" >> $log
    try=$((try+1))
    sleep 3
done
echo "GIVE UP after 6 tries" >> $log
exit 1
