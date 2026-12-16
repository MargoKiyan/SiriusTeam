"""The Broken Seal / No Surrender. Render from project root, VSCO 2 CE (CC0), NumPy."""
import numpy as np, wave,json
from pathlib import Path
from functools import lru_cache
rate=32000
folder=Path('inputs/orch')
def read(stem):
    with wave.open(str(folder/(stem+'.wav'))) as f:
        b=f.readframes(f.getnframes())
        if f.getsampwidth()==3:
            raw=np.frombuffer(b,'u1').reshape(-1,3).astype('i4')
            x=(raw[:,0]<<8)+(raw[:,1]<<16)+(raw[:,2]<<24)
        else:x=np.frombuffer(b,'<i2')
        x=x.reshape(-1,f.getnchannels()).mean(1)
        sr=f.getframerate()
    x-=x.mean()
    onset=np.argmax(abs(x)>.037*max(abs(x)))
    x=x[max(0,onset-int(sr*.008)):]
    if stem.startswith(('sn','kick','tim','crash','rise')):
        x/=max(abs(x))
    else:
        chunk=sr//12
        rms=np.std(x[:len(x)//chunk*chunk].reshape(-1,chunk),axis=1)
        x/=max(rms)*3
    return x,sr
bank={k:read(k) for k in json.loads((folder/'sources.json').read_text()) if k!='LICENSE'}
roots={'vl':[62,69,76],'vc':[43,60],'hn':[50,57,60],'tb':[41,50],'tp':[70],'sp':[40,47,53,60,67]}
pans={'vl':-.44,'vc':.33,'hn':-.24,'tb':.22,'tp':.12,'sp':.35,'sn':-.21,'crash':-.35,'rise':.32}
@lru_cache(None)
def source(tag,key,rr):
    if tag in roots:
        keys=roots[tag]
        i=min(range(len(keys)),key=lambda i:abs(keys[i]-key))
        stem={'sp':f'sp{i}{rr}','tp':'tp'}.get(tag,tag+str(i+1))
        shift=key-keys[i]
    else:stem=tag;shift=key
    x,sr=bank[stem]
    return np.interp(np.arange(0,len(x)-1,sr/rate*2**(shift/12)),np.arange(len(x)),x)
# Roots, open fifths, inner lines. A dominant with a sharpened leading note.
chords={'d':(38,45,53,57,62),'b':(34,41,50,53,58),'g':(31,38,46,50,55),
        'a':(33,40,49,52,57),'c':(36,43,52,55,60),'f':(29,36,45,48,53),
        'e':(39,46,55,58,63),'s':(33,40,50,52,57)}
# Each line spans six eighths. The answering phrase inverts the first ascent.
theme=[[(62,3),(65,2),(64,1)],[(62,4),(57,2)],[(58,2),(60,1),(62,2),(65,1)],
       [(64,3),(61,2),(57,1)],[(62,2),(65,1),(69,3)],[(70,3),(69,1),(65,2)],
       [(67,2),(65,1),(64,2),(60,1)],[(61,4),(57,1),(61,1)]]
answer=[[(69,3),(67,2),(65,1)],[(64,4),(60,2)],[(62,2),(65,1),(70,3)],[(69,4),(65,2)],
        [(67,3),(70,2),(69,1)],[(67,2),(65,1),(62,3)],[(64,3),(62,3)],[(61,5),(0,1)]]
lament=[[(65,5),(64,1)],[(62,6)],[(58,3),(62,3)],[(64,4),(61,2)],[(62,3),(65,3)],
        [(67,4),(63,2)],[(64,3),(62,2),(64,1)],[(61,4),(0,2)]]
def render(boss):
    rng=np.random.default_rng(411)
    step=.265 if boss else .30
    sections=[('dbgadbca',theme),('fcbdgbsa',answer),('dbgadesa',lament),('dbgadbca',theme)]
    if boss: sections+=[('fcbdgbsa',answer),('dbgadesa',lament)]
    n=round(len(sections)*48*step*rate)
    bus=np.zeros((n,2))
    def add(t,tag,key,length,vol,pan=None,rr=1):
        x=source(tag,key,rr)
        cut={'sp':.14,'sn':.15,'tim':.4,'kick':.48,'rise':1,'crash':1}.get(tag,.115)
        frames=min(len(x),round((step*length+cut)*rate))
        y=x[:frames].copy()
        rel=min(frames//2,round(rate*cut))
        y[-rel:]*=np.cos(np.linspace(0,np.pi/2,rel))**2
        y[:48]*=np.linspace(0,1,48)
        if tag in ('vl','vc','hn','tb','tp'):
            y*=np.interp(np.arange(frames),[0,frames*.5,frames],[.93,1.10,.88])
        offset={'vl':.09,'vc':.07,'hn':.045,'tb':.035,'tp':.045,'sp':.028}.get(tag,0)
        start=round((t*step-offset+rng.uniform(-.009,.009))*rate)%n
        pan=pans.get(tag,0) if pan is None else pan
        z=y[:,None]*np.sqrt([1-pan,1+pan])*vol*rng.uniform(.94,1.06)
        m=min(n-start,frames)
        bus[start:start+m]+=z[:m]
        if m<frames:bus[:frames-m]+=z[m:]
    for s,(progression,melody) in enumerate(sections):
        for j,sym in enumerate(progression):
            t=(s*8+j)*6
            root,fifth,third,mid,high=chords[sym]
            hush=s==2 and j<4
            peak=boss and s>=3
            force=[.98,1.06,.64,1.18,1.14,1.12][s] if boss else [.68,.86,.54,.97][s]
            if s==2:force+=.06*j
            if s==5 and j>=6:force+=.16
            # Quiet bars expose the solo line before the tutti returns.
            add(t,'vc',root,5.9,.45*force)
            add(t,'vc',third,5.85,.19*force,-.12)
            if not hush:
                add(t,'tb',root,2.4 if j%2==0 else 4.8,.4*force)
                if boss or s==3:add(t,'hn',mid,5.8,.23*force,.44)
                if peak or j in (0,4):add(t,'tb',fifth,1.6,.24*force)
                if j%2==0 or boss:add(t,'kick',0,4,.79*force)
                if j in (0,4) and (boss or s>0):add(t,'crash',-2,8,.27*force)
                for k in ([0,2,3,5] if j%2==0 else [0,3,4.5]):
                    add(t+k,'tim',root-49.5+(12 if root<36 else 0),1.45,(.52 if k==0 else .30)*force)
                if boss or s in (1,3):
                    add(t+3,'sn',-2,1.1,.35*force)
                    if j%2: add(t+5.5,'sn',0,.55,.18*force)
                if boss and j in (1,5,7):add(t+3,'kick',-2,2,.56*force)
            if j==7 or (j==3 and peak):
                add(t+6-2.88/step,'rise',0,3.8/step,.27*force)
                for k in range(6):
                    add(t+3+k*.5,'sn',-1+k%2,.45,(.07+.045*k)*force)
            arp=[root+12,fifth+12,third+12,mid+12,third+12,fifth+12]
            if not hush:
                for k,key in enumerate(arp):
                    if s==5 and j==7 and k>=4:break
                    add(t+k,'sp',key,.84,(.43 if k%3==0 else .29)*force,-.42,1+k%2)
                    if boss or s>0:
                        add(t+k,'sp',root if k%3==0 else fifth,.79,.34*force,.38,2-k%2)
                    if peak or (boss and j>=5):
                        add(t+k+.5,'sp',root+12,.37,.19*force,.18,2-k%2)
            else:
                add(t,'sp',root,1,.46)
                add(t+3,'sp',fifth,1,.32)
            pos=t
            for key,dur in melody[j]:
                if key:
                    if boss or s>0 or j>=4:
                        add(pos,'vl',key+(12 if peak or s==1 else 0),dur-.06,.46*force)
                    if not hush:
                        add(pos,'hn',key-12,dur-.12,.51*force)
                        if peak and (s==4 or j>=4):add(pos,'tp',key,dur-.15,.27*force)
                    else:add(pos,'vc',key-12,dur-.05,.45)
                pos+=dur
            if j in (3,7) and not hush:
                for k in [3,4.5,5]:add(t+k,'tb',root+12,.45,.29*force)
            if (s==1 or peak) and j in (0,1,4,5):
                add(t+3,'vl',high,2.93,.27*force,.22)
    # Early reflections and stereo hall tail, wrapped around the downbeat.
    for i in range(2):
        dry=bus[:,i].copy()
        ir=rng.normal(size=int(rate*1.95))*np.exp(-np.arange(int(rate*1.95))/(rate*.36))
        ir[:int(rate*.033)]=0
        ir*=.26/np.linalg.norm(ir)
        bus[:,i]+=np.fft.irfft(np.fft.rfft(dry)*np.fft.rfft(ir,n),n)
        bus[:,i]+=.12*np.roll(dry,round(rate*(.049+.010*i)))
    bus=np.tanh(bus/std(bus)*.275)
    bus*=(.147 if boss else .132)/std(bus)
    ramp=np.sin(np.linspace(0,np.pi/2,96))**2
    bus[:96]*=ramp[:,None];bus[-96:]*=ramp[::-1,None]
    title='last_order' if boss else 'broken_seal'
    print(title,n/rate,abs(bus).max(),[round(float(std(v)),3) for v in np.split(bus,len(sections))])
    assert abs(bus).max()<.98
    with wave.open('assets/audio/'+title+'.wav','wb') as f:
        f.setparams((2,2,rate,0,'NONE','NONE'))
        f.writeframes(np.rint(bus*32767).astype('<i2').tobytes())
std=np.std
render(False)
render(True)
