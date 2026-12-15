"""Offline procedural texture, icon and PCM asset compiler. Run from the repository root."""
from PIL import Image, ImageDraw
import math, random, wave, array, pathlib
from math import sin, cos, pi, exp, tau, sqrt
random.seed(4208)
out=pathlib.Path("assets")
(out/"audio").mkdir(exist_ok=True,parents=True)

def noise(w,h,n):
    field=Image.new('L',(n+4,n+4))
    v=random.randbytes(n*n)
    field.putdata([v[x%n+n*(y%n)] for y in range(n+4) for x in range(n+4)])
    return field.resize((w,h),Image.Resampling.BICUBIC,box=(2,2,n+2,n+2)).tobytes()

def byte(x):
    return max(0,min(255,int(x)))

def tile():
    n=512
    bands=[noise(n,n,2**i) for i in range(2,10)]
    field=[sum((b[i]-128)*(.76**j) for j,b in enumerate(bands)) for i in range(n*n)]
    norm=Image.new('RGB',(n,n))
    data=[]
    for i,g in enumerate(field):
        x,y=i%n,i//n
        dx=(field[y*n+(x-1)%n]-field[y*n+(x+1)%n])*.011
        dy=(field[((y-1)%n)*n+x]-field[((y+1)%n)*n+x])*.011
        inv=127/sqrt(1+dx*dx+dy*dy)
        data.append((byte(128+dx*inv),byte(128+dy*inv),byte(128+inv)))
    norm.putdata(data)
    norm.save(out/"basalt_normal.png")
    tex=Image.new('RGB',(n,n))
    tex.putdata([(byte(136+g*.31),byte(151+g*.34),byte(168+g*.32)) for g in field])
    tex.save(out/"basalt.png")

def galaxy():
    w,h=4096,1024
    bands=[noise(w,h,2**i) for i in range(3,12)]
    data=bytearray()
    for y in range(h):
        a=y/h
        for x in range(w):
            i=x+y*w
            d=a-.645-.12*sin(tau*x/w*4+.8)-.037*sin(tau*x/w*8)
            b=(bands[0][i]-128)*.3+(bands[1][i]-128)*.24+(bands[2][i]-128)*.23
            g=sum((buf[i]-128)*(.81**j) for j,buf in enumerate(bands))*.006
            haze=exp(-abs(d+b*.00084)*9)*max(0,1+g*.65)
            glow=exp(-abs(d+b*.00078)*44)*max(0,.8+g*.9)
            dusk=a**4
            data.extend((byte(6+32*dusk+haze*(48+b*.61)+glow*75),byte(9+83*dusk+haze*46+glow*93),byte(28+110*dusk+haze*110+glow*105)))
    sky=Image.frombytes('RGB',(w,h),bytes(data))
    draw=ImageDraw.Draw(sky,"RGBA")
    for _ in range(37000):
        x=random.randrange(w)
        y=random.randrange(h)
        if _>19000:
            y=int(h*(.645+.12*sin(tau*x/w*4+.8)+.037*sin(tau*x/w*8)+random.gauss(0,.056)))
        k=random.random()**5
        if k>.97:
            for r,al in [(8,12),(4,32),(2,60)]:
                draw.ellipse((x-r,y-r,x+r,y+r),(145,183,255,al))
            draw.line((x-2,y,x+2,y),(190,240,255,165))
            draw.line((x,y-3,x,y+3),(190,240,255,130))
        draw.point((x,y),(228,244,255,byte(48+207*k)))
    sky.save(out/'nebula.jpg',quality=95,subsampling=0)

def icon():
    im=Image.new("RGBA",(1024,1024))
    p=ImageDraw.Draw(im)
    p.rounded_rectangle((24,24,1000,1000),208,"#07162a","#e8be71",26)
    p.polygon([(512,90),(823,504),(512,931),(201,504)],fill="#124867",outline="#ffdb91",width=22)
    p.polygon([(512,213),(565,431),(866,504),(565,567),(512,823),(459,567),(158,504),(459,431)],"#63f8ff")
    p.polygon([(512,304),(551,474),(739,504),(551,534),(512,706),(473,534),(285,504),(473,474)],"#fff7cd")
    for x in [176,848]:
        p.ellipse((x-30,211,x+30,271),"#ffdb91")
    im.resize((512,512),Image.Resampling.LANCZOS).save(out/"icon.png")
    im.save(out/"crest.ico",sizes=[(s,s) for s in [16,24,32,48,64,128,256]])

def audio():
    rate=22050
    def save(name,frames):
        with wave.open(str(out/'audio'/(name+'.wav')),'wb') as f:
            f.setparams((1,2,rate,0,'NONE',''))
            f.writeframes(array.array('h',(int(max(-1,min(1,s))*28500) for s in frames)).tobytes())
    song=[0.0]*(rate*32)
    def note(start,secs,freq,amp,soft=False):
        for i in range(int(secs*rate)):
            t=i/rate
            a=amp*sin(pi*t/secs)**1.6 if soft else amp*min(1,t*55)*exp(-4.8*t/secs)*min(1,(secs-t)*8)
            song[(int(start*rate)+i)%len(song)]+=a*(sin(tau*freq*t)+.31*sin(tau*freq*2.003*t)+.12*sin(tau*freq*3*t))
    for k,chord in enumerate([(0,7,14,15),(-4,3,10,12),(-9,-2,7,10),(-2,5,12,14),(0,7,14,19),(3,10,17,19),(-4,3,10,15),(-2,5,12,14)]):
        for a in chord:
            note(k*4-1,6,146.832*2**(a/12),.089,True)
        for j,n in enumerate([0,1,3,2,1,3,2,1]):
            freq=293.664*2**(chord[n]/12)
            note(k*4+j*.5,1.9,freq,.086)
            note(k*4+j*.5+.375,1.8,freq,.032)
        for j in [0,2,3.5]:
            note(k*4+j,1.5,73.416*2**(chord[0]/12),.25)
    save('music',song)
    for name,coeff in [('jungle',.028),('water',.25)]:
        frames=[]
        v=u=0
        for i in range(rate*12):
            t=i/rate
            v+=(random.uniform(-1,1)-v)*coeff
            u+=(v-u)*.008
            frames.append((v+u)*.72*(.76+.24*sin(tau*t/6))*min(1,t*8,(12-t)*8))
        if name=='jungle':
            for _ in range(46):
                pos=random.randrange(len(frames)-6000)
                f=random.choice([1150,2250,3480,4040])
                for j in range(4800):
                    t=j/rate
                    frames[pos+j]+=.036*sin(tau*(f*t-900*t*t))*sin(j*pi/4800)**3*(.6+.4*sin(95*t))
        save(name,frames)
    for name,f,df,dur in [('menu',700,310,.13),('gem',1150,650,.33),('end',247,-99,2.6),('jump',195,590,.37),('land',100,-45,.23),('foot',140,-52,.105),('hit',165,-122,.55),('guard',530,490,.47),('deny',160,-25,.16),('unlock',740,700,.95)]+[('power'+str(j),260+80*j,510-140*j,1.1) for j in range(5)]:
        frames=[]
        for i in range(int(dur*rate)):
            t=i/rate
            p=t/dur
            q=tau*(f*t+df*t*p*.5)
            tone=sin(q)+.35*sin(q*2.005)+.28*sin(q*1.5)
            if name in ('hit','foot','land'):
                tone=.65*tone+random.uniform(-1,1)*.52
            frames.append(tone*.54*min(1,t*190)*(1-p)**2)
        save(name,frames)

if __name__=='__main__':
    icon()
    tile()
    audio()
    galaxy()
