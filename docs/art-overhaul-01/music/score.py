"""Render the two original campaign loops from the project root (NumPy)."""
import numpy as np, wave
from pathlib import Path
out=Path('assets/audio')
rate=22050
rng=np.random.default_rng(116)
with wave.open(str(out/'flywheel.wav')) as src:
    rhythm=np.frombuffer(src.readframes(src.getnframes()),'<i2')/32768.
def render(epic):
    beat=.44 if epic else .5
    n=round(rate*beat*128)
    audio=np.zeros(n)
    def mix(b,y):
        i=round(rate*b*beat)%n
        end=min(len(y),n-i)
        audio[i:i+end]+=y[:end]
        if end<len(y): audio[:len(y)-end]+=y[end:]
    def note(b,key,beats,gain,kind):
        dur=beats*beat
        a,r,harm={
            'bell':(.006,.37,[1,.32,.12,.02,.08]),
            'bass':(.012,.085,[1,.38,.23,.09]),
            'bow':(.043,.16,[1,.48,.21,.16,.10,.08,.08,.04]),
            'brass':(.064,.27,[1,.82,.61,.38,.19,.09,.06,.025]),
            'pad':(.19,.42,[1,.36,.15,.07])}[kind]
        t=np.arange(int((dur+r)*rate))/rate
        f=440*2**((key-69)/12)
        phase=2*np.pi*f*t
        if kind in ('brass','bow','pad'):
            phase+=.05*np.sin(t*31)*np.minimum(1,t*3)
        env=np.minimum(1,t/a)*np.clip(1-(t-dur)/r,0,1)**2
        if kind=='bell':env*=np.exp(-5*t)
        if kind=='bow':env*=.58+.42*np.exp(-10*t)
        y=sum(v*np.sin(k*phase) for k,v in enumerate(harm,1))
        if kind in ('pad','brass','bow'):
            y=.68*y+.32*np.sin(phase*1.004)
        mix(b,y*gain*env)
    def drum(b,f,g):
        t=np.arange(int(rate*.8))/rate
        y=np.sin(2*np.pi*(f*t+1.6*(1-np.exp(-35*t))))
        y+=.38*np.sin(2*np.pi*f*1.51*t)
        mix(b,g*(y*np.exp(-7*t)+rng.normal(size=t.size)*.19*np.exp(-65*t)))
    def hiss(b,g,d):
        t=np.arange(round(rate*d))/rate
        z=rng.normal(size=len(t))
        mix(b,g*np.diff(z,prepend=0)*np.exp(-6*t/d))
    chords=[(33,48,52,57),(29,48,53,57),(36,48,52,55),(31,47,50,55),
            (33,48,52,57),(26,45,50,53),(29,48,53,57),(28,47,52,56)]
    motif=[[64,69,71,72],[69,67,65],[67,72,76],[74,71,67],
           [69,72,76,79],[77,76,74],[72,69,65],[71,68,64,68]]
    if not epic: audio[:]=np.tile(rhythm,4)*.84
    for bar in range(32):
        pos=bar*4
        block,j=divmod(bar,8)
        root,*ch=chords[j]
        if epic:
            for i in ([0,1.5,2,3.5] if j%2==0 else [0,2,2.75,3.5]):
                drum(pos+i,54 if i in (0,2) else 83,.34 if i==0 else .19)
            for i in (1,3):
                drum(pos+i,153,.11)
                hiss(pos+i,.055,.22)
            if j in (0,4):hiss(pos,.045,1.7)
            if j==7:
                for i in range(4):drum(pos+3+i/4,128-17*i,.12+i*.045)
        for k in ch:note(pos,k,3.7,.056 if epic else .061,'pad')
        for i in ([0,1.5,2,3] if epic else [0,.75,1.5,2.5,3.5]):
            note(pos+i,root+(12 if i in (3,3.5) else 0),.44 if i else .68,.175,'bass')
        pattern=[0,1,2,1,0,2,1,2] if block%2==0 else [2,1,0,1,2,0,2,1]
        for i,k in enumerate(pattern):
            if block==2 and j<4 and i%2:continue
            note(pos+i/2,ch[k]+(0 if epic else 12),.29,.095 if i%3==0 else .061,'bow' if epic else 'bell')
        if epic or block in (1,3):
            line=motif[j]
            if block==2:line=line[:2]
            starts={2:[0,2.5,4],3:[0,1.5,2.5,4],4:[0,1.5,2,3,4]}[len(line)]
            for i,k in enumerate(line):
                length=starts[i+1]-starts[i]-.16
                note(pos+starts[i],k-(12 if epic else 0),length,.144 if epic else .081,'brass' if epic else 'bow')
                if epic and block in (1,3):note(pos+starts[i],k,length,.064,'bow')
        if bar%4==3:
            for i,k in enumerate(reversed(ch)):note(pos+3+i*.25,k+12,.21,.064,'bell')
    # Circular early reflections keep the tail intact through the loop point.
    audio+=sum(np.roll(audio,round(rate*d))*g for d,g in [(.053,.085),(.084,.065),(beat*.75,.115),(beat*1.5,.052)])
    audio=np.tanh(audio*1.32)
    audio*=.124/audio.std()
    ramp=np.sin(np.linspace(0,np.pi/2,88))**2
    audio[:88]*=ramp
    audio[-88:]*=ramp[::-1]
    name='last_order' if epic else 'drive'
    assert max(abs(audio))<.97
    print(name,len(audio)/rate,np.max(abs(audio)),audio[0]-audio[-1])
    with wave.open(str(out/(name+'.wav')),'wb') as dst:
        dst.setparams((1,2,rate,0,'NONE','NONE'))
        dst.writeframes(np.rint(audio*32767).astype('<i2').tobytes())
render(False)
## The final battle now uses ../finale/orchestra.py.
