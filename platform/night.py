"""Generate a quiet, original bowed drone, off-key chimes and distant knocks."""
import math
import wave
import random
from array import array
from pathlib import Path

dest=Path('android/app/src/main/res/raw')
dest.mkdir(parents=True,exist_ok=True)
rng=random.Random(7)
rate=22050
samples=array('h')
for i in range(rate*14):
    t=i/rate
    def tone(hz):
        return math.sin(math.tau*t*hz)
    x=.075*(tone(98)+tone(99.3))+.032*tone(146.1)
    for start,hz in [(1,440),(3,415),(5.2,277),(8,392),(11,369)]:
        u=t-start
        if u>0:
            x+=.07*(tone(hz)+.6*tone(hz*2.015))*min(1,u*30)*math.exp(-u*1.3)
    for start in [2.2,2.46,5.32,7.1,9.66]:
        u=t-start
        if 0<u<.55:
            x+=.19*(tone(162)+.5*tone(117)+rng.uniform(-.4,.4))*min(1,u*160)*math.exp(-u*12)
    x+=rng.uniform(-.014,.014)*(.5+.5*tone(.23))
    samples.append(int(30000*x*min(1,t, (14-t)/2)))
with wave.open(str(dest/'night.wav'),'wb') as out:
    out.setparams((1,2,rate,0,'NONE','NONE'))
    out.writeframes(samples.tobytes())
