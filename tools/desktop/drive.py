"""Touches the virtual screen as a finger would, through KWin's fake input, and takes pictures. Used by type.py."""
import os,socket,struct,sys,time,subprocess
class W:
    def __init__(s):
        s.k=socket.socket(socket.AF_UNIX); s.k.connect(os.environ['XDG_RUNTIME_DIR']+'/'+os.environ.get('WAYLAND_DISPLAY','wayland-0')); s.n=3
        s.m(1,1,struct.pack('<I',2)); s.m(1,0,struct.pack('<I',3)); b=b''; s.f=None
        while True:
            c=s.k.recv(65536); done=False; assert c,"kwin is gone"; b+=c
            while len(b)>=8:
                o,h=struct.unpack('<II',b[:8]); z=h>>16
                if len(b)<z: break
                p=b[8:z]; b=b[z:]
                if o==3: done=True
                if o==2 and h&0xffff==0:
                    name,l=struct.unpack('<II',p[:8]); t=p[8:8+l-1].decode(); q=8+(l+3)//4*4; v,=struct.unpack('<I',p[q:q+4])
                    if t=='org_kde_kwin_fake_input': s.f=(name,v)
            if done: break
        t=b'org_kde_kwin_fake_input\0'; s.m(2,0,struct.pack('<I',s.f[0])+struct.pack('<I',len(t))+t.ljust((len(t)+3)//4*4,b'\0')+struct.pack('<II',s.f[1],4))
        a=b'test\0\0\0\0'; s.m(4,0,(struct.pack('<I',5)+a)*2)
    def m(s,o,c,p): s.k.sendall(struct.pack('<II',o,(len(p)+8)<<16|c)+p)
    def down(s,x,y,i=0): s.m(4,4,struct.pack('<Iii',i,int(x*256),int(y*256))); s.m(4,8,b'')
    def move(s,x,y,i=0): s.m(4,5,struct.pack('<Iii',i,int(x*256),int(y*256))); s.m(4,8,b'')
    def up(s,i=0): s.m(4,6,struct.pack('<I',i)); s.m(4,8,b'')
    def tap(s,x,y,i=0,t=.04): s.down(x,y,i); time.sleep(t); s.up(i); time.sleep(.04)
def shot(name):
    time.sleep(.25)
    if os.environ['SCREEN']=='--virtual':
        subprocess.run(['spectacle','-b','-n','-f','-o',name],env={**os.environ,'QT_QPA_PLATFORM':'wayland'},stderr=subprocess.DEVNULL,timeout=15)
    else: subprocess.run(['import','-display',':9','-window','root',name])
# key places, the same as in keys.blood
def rows(big=False,sym=False):
    K={}
    def add(r,x,w,n): K.setdefault(n,((x+w/2),r+.5)); return x+w
    if not big:
        x=add(0,0,4,'Esc')
        for i in range(1,13): x=add(0,x,4,f'F{i}')
        for n in('PrtSc','Del'): x=add(0,x,4,n)
        def line(r,a,s,b):
            x=0
            if a: x=add(r,0,a[1],a[0])
            for c in s: x=add(r,x,4,c)
            for n,w in b: x=add(r,x,w,n)
        line(1,None,'`1234567890-=',[('Bksp',8)]); line(2,('Tab',6),'qwertyuiop[]',[('\\',6)]); line(3,('Caps',7),"asdfghjkl;'",[('Enter',9)])
        line(4,('Shift',8),'zxcvbnm,./',[('Shift2',4),('up',4),('Big',4)])
        line(5,None,'',[('Ctrl',6),('Super',5),('Alt',5),(' ',19),('AltGr',5),('Fn',4),('Hide',4),('left',4),('dn',4),('right',4)])
        return K,60,6
    x=0
    for n in('Esc','Tab','Ctrl','Alt','Super','left','dn','up','right','PC'): x=add(0,x,4,n)
    a,b,c=('1234567890','@#$%&-+()/','*"\':;!?') if sym else ('qwertyuiop','asdfghjkl','zxcvbnm')
    x=0
    for k in a: x=add(1,x,4,k)
    x=0 if sym else 2
    for k in b: x=add(2,x,4,k)
    x=add(3,0,6,'Del' if sym else 'Shift')
    for k in c: x=add(3,x,4,k)
    add(3,x,6,'Bksp'); x=add(4,0,6,'123')
    for n,w in((',',4),(' ',14),('.',4),('Hide',5),('Enter',7)): x=add(4,x,w,n)
    return K,40,5
class KB:
    def __init__(s,w,W,H,tall,big=False,sym=False): s.w=w;s.W=W;s.H=H;s.tall=tall; s.K,s.u,s.r=rows(big,sym)
    def at(s,n): x,y=s.K[n]; return x/s.u*s.W, s.H-s.tall+y/s.r*s.tall
    def tap(s,n,**k): s.w.tap(*s.at(n),**k)
    def type(s,t):
        for c in t: s.tap(c)
