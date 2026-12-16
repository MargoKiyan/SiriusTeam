"""Original 44.1 kHz mono game effects. Run from the project root using NumPy."""
import numpy as np, wave
from pathlib import Path
rng=np.random.default_rng(20261215)
R=44100
def air(center,width):
    f=np.fft.rfftfreq(len(t),1/R)
    y=np.fft.irfft(np.fft.rfft(rng.standard_normal(len(t)))*np.exp(-.5*((f-center)/width)**2)*np.minimum(f/100,1),len(t))
    return y/y.std()
def puff(time,left,right):
    return np.exp(-.5*((t-time)/np.where(t<time,left,right))**2)
def save(name,y,peak):
    y-=y.mean()
    y[:24]*=np.linspace(0,1,24)
    y[-480:]*=np.linspace(1,0,480)
    y*=peak/np.max(abs(y))
    print(name,len(y)/R,round(y.std(),4),round(t[abs(y).argmax()],3))
    with wave.open(str(Path('assets/audio')/(name+'.wav')),'wb') as f:
        f.setparams((1,2,R,0,'NONE','NONE'))
        f.writeframes(np.rint(y*32767).astype('<i2').tobytes())
for i,(center,scale) in enumerate([(0.076,1),(0.088,.84),(.068,1.15)],1):
    t=np.arange(int(R*.295))/R
    # Sleeve, fast turbulent edge, low pressure wake, and soft fabric settling.
    cloth=air(3600,1960)*.09+air(1600,650)*.16
    y=cloth*(puff(.033,.014,.025)+.45*puff(.191,.024,.029))
    for k in range(7):
        y+=cloth*.24*puff(rng.uniform(.016,.16),.001,.004)
    for k,(freq,gain) in enumerate([(1550,.24),(920,.43),(540,.63),(330,.83),(185,.59)]):
        y+=gain*air(freq*scale,freq*.34)*puff(center+(k-2)*.011,.019,.024+k*.004)
    y*=1+.095*air(36,16)
    save('swing_'+str(i),np.tanh(.53*y),.66)
t=np.arange(round(R*.52))/R
def tone(f):
    return np.sin(2*np.pi*np.cumsum(f)/R)
# Fast electronic transient, downward pitch bend and residual coil resonance.
freq=118+1270*np.exp(-t/.033)+430*np.exp(-t/.11)
core=tone(freq)*(1-np.exp(-t/.0025))*np.exp(-t/.095)
edge=tone(freq*1.98+26*np.sin(71*t))*np.exp(-t/.044)
arc=air(3700,1800)*np.exp(-t/.019)+air(950,490)*puff(.027,.011,.036)
body=tone(78+215*np.exp(-t/.018))*np.exp(-t/.072)
y=np.tanh(.92*core+.33*edge+.23*arc+.57*body)
for time,gain in [(.047,.16),(.082,.083),(.143,.045)]:
    delay=round(time*R)
    y[delay:]+=gain*y[:-delay]
y+=.072*tone(527+194*np.exp(-t/.077))*puff(.107,.047,.107)
save('pulse_blaster',y,.75)
