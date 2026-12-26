; ============================================================================
; Shared AudioLevel Parent + 32 Frequency Bands + Peak Hold Measures
; ============================================================================

[MeasureAudio]
Measure=Plugin
Plugin=AudioLevel
Port=Output
FFTSize=#FFTSize#
FFTOverlap=#FFTOverlap#
FFTAttack=#FFTAttack#
FFTDecay=#FFTDecay#
RMSAttack=18
RMSDecay=240
PeakAttack=10
PeakDecay=320
Bands=32
FreqMin=#FreqMin#
FreqMax=#FreqMax#
Sensitivity=#Sensitivity#

[MeasureRMS]
Measure=Plugin
Plugin=AudioLevel
Parent=MeasureAudio
Type=RMS

[MeasureAudioPeak]
Measure=Plugin
Plugin=AudioLevel
Parent=MeasureAudio
Type=Peak

[MeasureCardToggle]
Measure=Calc
Formula=1-#ShowCard#

[MeasureCardLabel]
Measure=String
String=#ShowCard#
Substitute="1":"CARD","0":"FLOAT"

[MeasureIdlePulse]
Measure=Calc
Formula=(Sin(Counter * 0.08) + 1) * 0.5

[MeasureBand0]
Measure=Plugin
Plugin=AudioLevel
Parent=MeasureAudio
Type=Band
BandIdx=0

[MeasureBand1]
Measure=Plugin
Plugin=AudioLevel
Parent=MeasureAudio
Type=Band
BandIdx=1

[MeasureBand2]
Measure=Plugin
Plugin=AudioLevel
Parent=MeasureAudio
Type=Band
BandIdx=2

[MeasureBand3]
Measure=Plugin
Plugin=AudioLevel
Parent=MeasureAudio
Type=Band
BandIdx=3

[MeasureBand4]
Measure=Plugin
Plugin=AudioLevel
Parent=MeasureAudio
Type=Band
BandIdx=4

[MeasureBand5]
Measure=Plugin
Plugin=AudioLevel
Parent=MeasureAudio
Type=Band
BandIdx=5

[MeasureBand6]
Measure=Plugin
Plugin=AudioLevel
Parent=MeasureAudio
Type=Band
BandIdx=6

[MeasureBand7]
Measure=Plugin
Plugin=AudioLevel
Parent=MeasureAudio
Type=Band
BandIdx=7

[MeasureBand8]
Measure=Plugin
Plugin=AudioLevel
Parent=MeasureAudio
Type=Band
BandIdx=8

[MeasureBand9]
Measure=Plugin
Plugin=AudioLevel
Parent=MeasureAudio
Type=Band
BandIdx=9

[MeasureBand10]
Measure=Plugin
Plugin=AudioLevel
Parent=MeasureAudio
Type=Band
BandIdx=10

[MeasureBand11]
Measure=Plugin
Plugin=AudioLevel
Parent=MeasureAudio
Type=Band
BandIdx=11

[MeasureBand12]
Measure=Plugin
Plugin=AudioLevel
Parent=MeasureAudio
Type=Band
BandIdx=12

[MeasureBand13]
Measure=Plugin
Plugin=AudioLevel
Parent=MeasureAudio
Type=Band
BandIdx=13

[MeasureBand14]
Measure=Plugin
Plugin=AudioLevel
Parent=MeasureAudio
Type=Band
BandIdx=14

[MeasureBand15]
Measure=Plugin
Plugin=AudioLevel
Parent=MeasureAudio
Type=Band
BandIdx=15

[MeasureBand16]
Measure=Plugin
Plugin=AudioLevel
Parent=MeasureAudio
Type=Band
BandIdx=16

[MeasureBand17]
Measure=Plugin
Plugin=AudioLevel
Parent=MeasureAudio
Type=Band
BandIdx=17

[MeasureBand18]
Measure=Plugin
Plugin=AudioLevel
Parent=MeasureAudio
Type=Band
BandIdx=18

[MeasureBand19]
Measure=Plugin
Plugin=AudioLevel
Parent=MeasureAudio
Type=Band
BandIdx=19

[MeasureBand20]
Measure=Plugin
Plugin=AudioLevel
Parent=MeasureAudio
Type=Band
BandIdx=20

[MeasureBand21]
Measure=Plugin
Plugin=AudioLevel
Parent=MeasureAudio
Type=Band
BandIdx=21

[MeasureBand22]
Measure=Plugin
Plugin=AudioLevel
Parent=MeasureAudio
Type=Band
BandIdx=22

[MeasureBand23]
Measure=Plugin
Plugin=AudioLevel
Parent=MeasureAudio
Type=Band
BandIdx=23

[MeasureBand24]
Measure=Plugin
Plugin=AudioLevel
Parent=MeasureAudio
Type=Band
BandIdx=24

[MeasureBand25]
Measure=Plugin
Plugin=AudioLevel
Parent=MeasureAudio
Type=Band
BandIdx=25

[MeasureBand26]
Measure=Plugin
Plugin=AudioLevel
Parent=MeasureAudio
Type=Band
BandIdx=26

[MeasureBand27]
Measure=Plugin
Plugin=AudioLevel
Parent=MeasureAudio
Type=Band
BandIdx=27

[MeasureBand28]
Measure=Plugin
Plugin=AudioLevel
Parent=MeasureAudio
Type=Band
BandIdx=28

[MeasureBand29]
Measure=Plugin
Plugin=AudioLevel
Parent=MeasureAudio
Type=Band
BandIdx=29

[MeasureBand30]
Measure=Plugin
Plugin=AudioLevel
Parent=MeasureAudio
Type=Band
BandIdx=30

[MeasureBand31]
Measure=Plugin
Plugin=AudioLevel
Parent=MeasureAudio
Type=Band
BandIdx=31

[MeasureLvl0]
Measure=Calc
Formula=((MeasureBand0 * #BarScale#) > 1) ? 1 : (MeasureBand0 * #BarScale#)
MinValue=0
MaxValue=1

[MeasurePeak0]
Measure=Calc
Formula=(MeasureLvl0 > (MeasurePeak0 - #PeakDecay#)) ? MeasureLvl0 : (((MeasurePeak0 - #PeakDecay#) > 0) ? (MeasurePeak0 - #PeakDecay#) : 0)
MinValue=0
MaxValue=1

[MeasureLvl1]
Measure=Calc
Formula=((MeasureBand1 * #BarScale#) > 1) ? 1 : (MeasureBand1 * #BarScale#)
MinValue=0
MaxValue=1

[MeasurePeak1]
Measure=Calc
Formula=(MeasureLvl1 > (MeasurePeak1 - #PeakDecay#)) ? MeasureLvl1 : (((MeasurePeak1 - #PeakDecay#) > 0) ? (MeasurePeak1 - #PeakDecay#) : 0)
MinValue=0
MaxValue=1

[MeasureLvl2]
Measure=Calc
Formula=((MeasureBand2 * #BarScale#) > 1) ? 1 : (MeasureBand2 * #BarScale#)
MinValue=0
MaxValue=1

[MeasurePeak2]
Measure=Calc
Formula=(MeasureLvl2 > (MeasurePeak2 - #PeakDecay#)) ? MeasureLvl2 : (((MeasurePeak2 - #PeakDecay#) > 0) ? (MeasurePeak2 - #PeakDecay#) : 0)
MinValue=0
MaxValue=1

[MeasureLvl3]
Measure=Calc
Formula=((MeasureBand3 * #BarScale#) > 1) ? 1 : (MeasureBand3 * #BarScale#)
MinValue=0
MaxValue=1

[MeasurePeak3]
Measure=Calc
Formula=(MeasureLvl3 > (MeasurePeak3 - #PeakDecay#)) ? MeasureLvl3 : (((MeasurePeak3 - #PeakDecay#) > 0) ? (MeasurePeak3 - #PeakDecay#) : 0)
MinValue=0
MaxValue=1

[MeasureLvl4]
Measure=Calc
Formula=((MeasureBand4 * #BarScale#) > 1) ? 1 : (MeasureBand4 * #BarScale#)
MinValue=0
MaxValue=1

[MeasurePeak4]
Measure=Calc
Formula=(MeasureLvl4 > (MeasurePeak4 - #PeakDecay#)) ? MeasureLvl4 : (((MeasurePeak4 - #PeakDecay#) > 0) ? (MeasurePeak4 - #PeakDecay#) : 0)
MinValue=0
MaxValue=1

[MeasureLvl5]
Measure=Calc
Formula=((MeasureBand5 * #BarScale#) > 1) ? 1 : (MeasureBand5 * #BarScale#)
MinValue=0
MaxValue=1

[MeasurePeak5]
Measure=Calc
Formula=(MeasureLvl5 > (MeasurePeak5 - #PeakDecay#)) ? MeasureLvl5 : (((MeasurePeak5 - #PeakDecay#) > 0) ? (MeasurePeak5 - #PeakDecay#) : 0)
MinValue=0
MaxValue=1

[MeasureLvl6]
Measure=Calc
Formula=((MeasureBand6 * #BarScale#) > 1) ? 1 : (MeasureBand6 * #BarScale#)
MinValue=0
MaxValue=1

[MeasurePeak6]
Measure=Calc
Formula=(MeasureLvl6 > (MeasurePeak6 - #PeakDecay#)) ? MeasureLvl6 : (((MeasurePeak6 - #PeakDecay#) > 0) ? (MeasurePeak6 - #PeakDecay#) : 0)
MinValue=0
MaxValue=1

[MeasureLvl7]
Measure=Calc
Formula=((MeasureBand7 * #BarScale#) > 1) ? 1 : (MeasureBand7 * #BarScale#)
MinValue=0
MaxValue=1

[MeasurePeak7]
Measure=Calc
Formula=(MeasureLvl7 > (MeasurePeak7 - #PeakDecay#)) ? MeasureLvl7 : (((MeasurePeak7 - #PeakDecay#) > 0) ? (MeasurePeak7 - #PeakDecay#) : 0)
MinValue=0
MaxValue=1

[MeasureLvl8]
Measure=Calc
Formula=((MeasureBand8 * #BarScale#) > 1) ? 1 : (MeasureBand8 * #BarScale#)
MinValue=0
MaxValue=1

[MeasurePeak8]
Measure=Calc
Formula=(MeasureLvl8 > (MeasurePeak8 - #PeakDecay#)) ? MeasureLvl8 : (((MeasurePeak8 - #PeakDecay#) > 0) ? (MeasurePeak8 - #PeakDecay#) : 0)
MinValue=0
MaxValue=1

[MeasureLvl9]
Measure=Calc
Formula=((MeasureBand9 * #BarScale#) > 1) ? 1 : (MeasureBand9 * #BarScale#)
MinValue=0
MaxValue=1

[MeasurePeak9]
Measure=Calc
Formula=(MeasureLvl9 > (MeasurePeak9 - #PeakDecay#)) ? MeasureLvl9 : (((MeasurePeak9 - #PeakDecay#) > 0) ? (MeasurePeak9 - #PeakDecay#) : 0)
MinValue=0
MaxValue=1

[MeasureLvl10]
Measure=Calc
Formula=((MeasureBand10 * #BarScale#) > 1) ? 1 : (MeasureBand10 * #BarScale#)
MinValue=0
MaxValue=1

[MeasurePeak10]
Measure=Calc
Formula=(MeasureLvl10 > (MeasurePeak10 - #PeakDecay#)) ? MeasureLvl10 : (((MeasurePeak10 - #PeakDecay#) > 0) ? (MeasurePeak10 - #PeakDecay#) : 0)
MinValue=0
MaxValue=1

[MeasureLvl11]
Measure=Calc
Formula=((MeasureBand11 * #BarScale#) > 1) ? 1 : (MeasureBand11 * #BarScale#)
MinValue=0
MaxValue=1

[MeasurePeak11]
Measure=Calc
Formula=(MeasureLvl11 > (MeasurePeak11 - #PeakDecay#)) ? MeasureLvl11 : (((MeasurePeak11 - #PeakDecay#) > 0) ? (MeasurePeak11 - #PeakDecay#) : 0)
MinValue=0
MaxValue=1

[MeasureLvl12]
Measure=Calc
Formula=((MeasureBand12 * #BarScale#) > 1) ? 1 : (MeasureBand12 * #BarScale#)
MinValue=0
MaxValue=1

[MeasurePeak12]
Measure=Calc
Formula=(MeasureLvl12 > (MeasurePeak12 - #PeakDecay#)) ? MeasureLvl12 : (((MeasurePeak12 - #PeakDecay#) > 0) ? (MeasurePeak12 - #PeakDecay#) : 0)
MinValue=0
MaxValue=1

[MeasureLvl13]
Measure=Calc
Formula=((MeasureBand13 * #BarScale#) > 1) ? 1 : (MeasureBand13 * #BarScale#)
MinValue=0
MaxValue=1

[MeasurePeak13]
Measure=Calc
Formula=(MeasureLvl13 > (MeasurePeak13 - #PeakDecay#)) ? MeasureLvl13 : (((MeasurePeak13 - #PeakDecay#) > 0) ? (MeasurePeak13 - #PeakDecay#) : 0)
MinValue=0
MaxValue=1

[MeasureLvl14]
Measure=Calc
Formula=((MeasureBand14 * #BarScale#) > 1) ? 1 : (MeasureBand14 * #BarScale#)
MinValue=0
MaxValue=1

[MeasurePeak14]
Measure=Calc
Formula=(MeasureLvl14 > (MeasurePeak14 - #PeakDecay#)) ? MeasureLvl14 : (((MeasurePeak14 - #PeakDecay#) > 0) ? (MeasurePeak14 - #PeakDecay#) : 0)
MinValue=0
MaxValue=1

[MeasureLvl15]
Measure=Calc
Formula=((MeasureBand15 * #BarScale#) > 1) ? 1 : (MeasureBand15 * #BarScale#)
MinValue=0
MaxValue=1

[MeasurePeak15]
Measure=Calc
Formula=(MeasureLvl15 > (MeasurePeak15 - #PeakDecay#)) ? MeasureLvl15 : (((MeasurePeak15 - #PeakDecay#) > 0) ? (MeasurePeak15 - #PeakDecay#) : 0)
MinValue=0
MaxValue=1

[MeasureLvl16]
Measure=Calc
Formula=((MeasureBand16 * #BarScale#) > 1) ? 1 : (MeasureBand16 * #BarScale#)
MinValue=0
MaxValue=1

[MeasurePeak16]
Measure=Calc
Formula=(MeasureLvl16 > (MeasurePeak16 - #PeakDecay#)) ? MeasureLvl16 : (((MeasurePeak16 - #PeakDecay#) > 0) ? (MeasurePeak16 - #PeakDecay#) : 0)
MinValue=0
MaxValue=1

[MeasureLvl17]
Measure=Calc
Formula=((MeasureBand17 * #BarScale#) > 1) ? 1 : (MeasureBand17 * #BarScale#)
MinValue=0
MaxValue=1

[MeasurePeak17]
Measure=Calc
Formula=(MeasureLvl17 > (MeasurePeak17 - #PeakDecay#)) ? MeasureLvl17 : (((MeasurePeak17 - #PeakDecay#) > 0) ? (MeasurePeak17 - #PeakDecay#) : 0)
MinValue=0
MaxValue=1

[MeasureLvl18]
Measure=Calc
Formula=((MeasureBand18 * #BarScale#) > 1) ? 1 : (MeasureBand18 * #BarScale#)
MinValue=0
MaxValue=1

[MeasurePeak18]
Measure=Calc
Formula=(MeasureLvl18 > (MeasurePeak18 - #PeakDecay#)) ? MeasureLvl18 : (((MeasurePeak18 - #PeakDecay#) > 0) ? (MeasurePeak18 - #PeakDecay#) : 0)
MinValue=0
MaxValue=1

[MeasureLvl19]
Measure=Calc
Formula=((MeasureBand19 * #BarScale#) > 1) ? 1 : (MeasureBand19 * #BarScale#)
MinValue=0
MaxValue=1

[MeasurePeak19]
Measure=Calc
Formula=(MeasureLvl19 > (MeasurePeak19 - #PeakDecay#)) ? MeasureLvl19 : (((MeasurePeak19 - #PeakDecay#) > 0) ? (MeasurePeak19 - #PeakDecay#) : 0)
MinValue=0
MaxValue=1

[MeasureLvl20]
Measure=Calc
Formula=((MeasureBand20 * #BarScale#) > 1) ? 1 : (MeasureBand20 * #BarScale#)
MinValue=0
MaxValue=1

[MeasurePeak20]
Measure=Calc
Formula=(MeasureLvl20 > (MeasurePeak20 - #PeakDecay#)) ? MeasureLvl20 : (((MeasurePeak20 - #PeakDecay#) > 0) ? (MeasurePeak20 - #PeakDecay#) : 0)
MinValue=0
MaxValue=1

[MeasureLvl21]
Measure=Calc
Formula=((MeasureBand21 * #BarScale#) > 1) ? 1 : (MeasureBand21 * #BarScale#)
MinValue=0
MaxValue=1

[MeasurePeak21]
Measure=Calc
Formula=(MeasureLvl21 > (MeasurePeak21 - #PeakDecay#)) ? MeasureLvl21 : (((MeasurePeak21 - #PeakDecay#) > 0) ? (MeasurePeak21 - #PeakDecay#) : 0)
MinValue=0
MaxValue=1

[MeasureLvl22]
Measure=Calc
Formula=((MeasureBand22 * #BarScale#) > 1) ? 1 : (MeasureBand22 * #BarScale#)
MinValue=0
MaxValue=1

[MeasurePeak22]
Measure=Calc
Formula=(MeasureLvl22 > (MeasurePeak22 - #PeakDecay#)) ? MeasureLvl22 : (((MeasurePeak22 - #PeakDecay#) > 0) ? (MeasurePeak22 - #PeakDecay#) : 0)
MinValue=0
MaxValue=1

[MeasureLvl23]
Measure=Calc
Formula=((MeasureBand23 * #BarScale#) > 1) ? 1 : (MeasureBand23 * #BarScale#)
MinValue=0
MaxValue=1

[MeasurePeak23]
Measure=Calc
Formula=(MeasureLvl23 > (MeasurePeak23 - #PeakDecay#)) ? MeasureLvl23 : (((MeasurePeak23 - #PeakDecay#) > 0) ? (MeasurePeak23 - #PeakDecay#) : 0)
MinValue=0
MaxValue=1

[MeasureLvl24]
Measure=Calc
Formula=((MeasureBand24 * #BarScale#) > 1) ? 1 : (MeasureBand24 * #BarScale#)
MinValue=0
MaxValue=1

[MeasurePeak24]
Measure=Calc
Formula=(MeasureLvl24 > (MeasurePeak24 - #PeakDecay#)) ? MeasureLvl24 : (((MeasurePeak24 - #PeakDecay#) > 0) ? (MeasurePeak24 - #PeakDecay#) : 0)
MinValue=0
MaxValue=1

[MeasureLvl25]
Measure=Calc
Formula=((MeasureBand25 * #BarScale#) > 1) ? 1 : (MeasureBand25 * #BarScale#)
MinValue=0
MaxValue=1

[MeasurePeak25]
Measure=Calc
Formula=(MeasureLvl25 > (MeasurePeak25 - #PeakDecay#)) ? MeasureLvl25 : (((MeasurePeak25 - #PeakDecay#) > 0) ? (MeasurePeak25 - #PeakDecay#) : 0)
MinValue=0
MaxValue=1

[MeasureLvl26]
Measure=Calc
Formula=((MeasureBand26 * #BarScale#) > 1) ? 1 : (MeasureBand26 * #BarScale#)
MinValue=0
MaxValue=1

[MeasurePeak26]
Measure=Calc
Formula=(MeasureLvl26 > (MeasurePeak26 - #PeakDecay#)) ? MeasureLvl26 : (((MeasurePeak26 - #PeakDecay#) > 0) ? (MeasurePeak26 - #PeakDecay#) : 0)
MinValue=0
MaxValue=1

[MeasureLvl27]
Measure=Calc
Formula=((MeasureBand27 * #BarScale#) > 1) ? 1 : (MeasureBand27 * #BarScale#)
MinValue=0
MaxValue=1

[MeasurePeak27]
Measure=Calc
Formula=(MeasureLvl27 > (MeasurePeak27 - #PeakDecay#)) ? MeasureLvl27 : (((MeasurePeak27 - #PeakDecay#) > 0) ? (MeasurePeak27 - #PeakDecay#) : 0)
MinValue=0
MaxValue=1

[MeasureLvl28]
Measure=Calc
Formula=((MeasureBand28 * #BarScale#) > 1) ? 1 : (MeasureBand28 * #BarScale#)
MinValue=0
MaxValue=1

[MeasurePeak28]
Measure=Calc
Formula=(MeasureLvl28 > (MeasurePeak28 - #PeakDecay#)) ? MeasureLvl28 : (((MeasurePeak28 - #PeakDecay#) > 0) ? (MeasurePeak28 - #PeakDecay#) : 0)
MinValue=0
MaxValue=1

[MeasureLvl29]
Measure=Calc
Formula=((MeasureBand29 * #BarScale#) > 1) ? 1 : (MeasureBand29 * #BarScale#)
MinValue=0
MaxValue=1

[MeasurePeak29]
Measure=Calc
Formula=(MeasureLvl29 > (MeasurePeak29 - #PeakDecay#)) ? MeasureLvl29 : (((MeasurePeak29 - #PeakDecay#) > 0) ? (MeasurePeak29 - #PeakDecay#) : 0)
MinValue=0
MaxValue=1

[MeasureLvl30]
Measure=Calc
Formula=((MeasureBand30 * #BarScale#) > 1) ? 1 : (MeasureBand30 * #BarScale#)
MinValue=0
MaxValue=1

[MeasurePeak30]
Measure=Calc
Formula=(MeasureLvl30 > (MeasurePeak30 - #PeakDecay#)) ? MeasureLvl30 : (((MeasurePeak30 - #PeakDecay#) > 0) ? (MeasurePeak30 - #PeakDecay#) : 0)
MinValue=0
MaxValue=1

[MeasureLvl31]
Measure=Calc
Formula=((MeasureBand31 * #BarScale#) > 1) ? 1 : (MeasureBand31 * #BarScale#)
MinValue=0
MaxValue=1

[MeasurePeak31]
Measure=Calc
Formula=(MeasureLvl31 > (MeasurePeak31 - #PeakDecay#)) ? MeasureLvl31 : (((MeasurePeak31 - #PeakDecay#) > 0) ? (MeasurePeak31 - #PeakDecay#) : 0)
MinValue=0
MaxValue=1
