#!/usr/bin/env python3
"""Generate ORIGINAL gentle UI tones, from analytic sine waves. No sampled or copyrighted media."""
from pathlib import Path
import math, wave, struct
OUT=Path(__file__).resolve().parents[1]/'audio'
OUT.mkdir(exist_ok=True)
TONE={'click':[(500,0.8),(720,0.25)],'success':[(480,0.5),(640,0.5),(960,0.3)],'failure':[(340,0.45),(290,0.2)],'secret':[(550,0.35),(770,0.3),(1030,0.2)]}
for name, partials in TONE.items():
    hz=22050
    seconds={'click':0.11,'success':0.30,'failure':0.20,'secret':0.36}[name]
    samples=[]
    for n in range(round(hz*seconds)):
        time=n/hz
        t=time/seconds
        decay=max(0,(1-t))**2
        attack=min(1.0,t*30)
        sum_=sum(v*math.sin(2*math.pi*f*time) for f,v in partials)
        value=int(max(-32767,min(32767,32767*0.16*attack*decay*sum_/max(1,len(partials)))))
        samples.append(struct.pack('<h',value))
    with wave.open(str(OUT/(name+'.wav')),'wb') as f:
        f.setnchannels(1);f.setsampwidth(2);f.setframerate(hz);f.writeframes(b''.join(samples))
    print(name,len(samples),'samples')
