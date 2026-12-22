"""Cinco efeitos originais mono PCM, sem amostras externas."""
import math, random, struct, wave
from pathlib import Path
RATE=44100
rng=random.Random(414)
for key,duration in [('gelo',.48),('dano',.28),('areia',.71),('chakra',.67),('cura',.54)]:
    frames=bytearray()
    low=0
    for i in range(int(RATE*duration)):
        t=i/RATE
        white=rng.uniform(-1,1)
        low=low*.945+white*.055
        def tone(freq,decay,delay=0,sweep=0):
            dt=t-delay
            if dt<0:return 0
            return math.sin(math.tau*dt*(freq+dt*sweep))*math.exp(-decay*dt)*min(1,dt*1900)
        if key=='dano':v=tone(130,17,0,-270)*.56+white*.62*math.exp(-42*t)
        elif key=='gelo':v=sum(tone(f,15,i*.039) for i,f in enumerate([1613,2741,2240,3509]))*.29+white*.19*math.exp(-17*t)
        elif key=='areia':v=(low*1.8+white*.11)*math.sin(math.pi*t/duration)**1.5
        elif key=='chakra':v=(tone(240,2,0,330)+tone(246,2,0,324)+low)*.38*math.sin(math.pi*t/duration)
        else:v=sum(tone(freq,8,i*.075) for i,freq in enumerate([523.25,659.25,783.99,1046.5]))*.32
        v*=min(1,(duration-t)*42,t*1100)
        frames.extend(struct.pack('<h',round(max(-1,min(1,v))*24576)))
    p=Path(__file__).with_name(key+'.wav')
    with wave.open(str(p),'wb') as w:
        w.setparams((1,2,RATE,0,'NONE','not compressed'))
        w.writeframes(frames)
    with wave.open(str(p),'rb') as w:assert w.getnframes()==len(frames)//2 and w.getframerate()==RATE
