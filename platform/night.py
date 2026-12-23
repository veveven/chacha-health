"""Quiet detuned strings, breath, scraping and a failing pulse, without impact cues."""
import math, wave, random
from array import array
from pathlib import Path
dest=Path('android/app/src/main/res/raw')
dest.mkdir(parents=True,exist_ok=True)
rate=22050
samples=array('h')
rng=random.Random(27)
wind=0.
phase=0.
for i in range(24*rate):
    t=i/rate
    def tone(hz):
        return math.sin(math.tau*t*hz)
    def swell(center,width):
        return math.exp(-((t-center)/width)**2)
    wind=.91*wind+.09*rng.uniform(-1,1)
    x=.043*(tone(89)+tone(90.1))+.024*tone(133.1)
    x+=.027*math.sin(math.tau*(180*t+.35*tone(.33)))*swell(7,4)
    x+=wind*(.15*swell(4,1.4)+.26*swell(12,2)+.19*swell(18,1.6))
    x+=.016*(tone(648)+tone(653.8))*swell(12,2.1)
    if 2.1<t<6.35:
        u=(t-2.1)/4.25
        friction=.62+.26*tone(3.3)+.12*tone(11)
        hz=321+202*math.sin(u*math.pi)-85*u+14*tone(4)+6*tone(13)+wind*30
        phase+=math.tau*hz/rate
        hinge=math.sin(phase)+.54*math.sin(2.018*phase)+.22*math.sin(3.03*phase)
        x+=math.sin(math.pi*u)**.65*friction*(.045*hinge+.035*wind)
    for beat in [2,4,5.8,7.35,8.7,9.95,11.1,12.1,13,13.82,14.6]:
        if abs(t-beat)<.7:
            x+=.068*tone(69)*(swell(beat,.105)+.55*swell(beat+.25,.1))
    x*=min(1,t/2,(24-t)/4)*(1-.9*swell(16,1.2))
    samples.append(int(30000*x))
with wave.open(str(dest/'night.wav'),'wb') as out:
    out.setparams((1,2,rate,0,'NONE','NONE'))
    out.writeframes(samples.tobytes())
