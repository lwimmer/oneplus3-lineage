"""Swap the kernel in an Android v0 boot image; refuse if safety checks fail.
usage: pack.py stock_boot.img Image.gz-dtb out.img"""
import struct,zlib,hashlib,sys
LIMIT=0x82000000-0x80000000   # DTB load address minus RAM base
def parse(b):
    assert b[:8]==b'ANDROID!'; ks,ka,rs,ra,ss,sa,ta,pg,hv,osv=struct.unpack('<10I',b[8:48]); assert hv==0 and ss==0
    al=lambda n:(n+pg-1)//pg*pg
    return dict(ks=ks,rs=rs,pg=pg,al=al,kernel=b[pg:pg+ks],rd=b[pg+al(ks):pg+al(ks)+rs],hdr=b[:pg],id=b[576:608])
def ident(k,r,n):   # n: parts hashed, 4 in the 22.2 image, 3 with Android 17's mkbootimg
    h=hashlib.sha1()
    for x in (k,r,b'',b'')[:n]: h.update(x); h.update(struct.pack('<I',len(x)))
    return h.digest().ljust(32,b'\0')
def kinfo(k):
    d=zlib.decompressobj(31); im=d.decompress(k); assert im[56:60]==b'ARM\x64'
    off,size=struct.unpack('<QQ',im[8:24]); t=d.unused_data; o=0; dt=[]
    while t[o:o+4]==b'\xd0\r\xfe\xed':
        s=struct.unpack('>I',t[o+4:o+8])[0]; f=t[o:o+s]; i=f.find(b'Qualcomm'); dt.append(f[i:i+90].split(b'\0')[0].decode()); o+=s
    assert o==len(t),'trailing data'; j=im.find(b'Linux version ')
    return dict(end=off+size,mem=size,dtbs=dt,ver=im[j:im.find(b'\0',j)].decode(errors='replace').strip())
stock=parse(open(sys.argv[1],'rb').read()); N=next((n for n in (4,3) if ident(stock['kernel'],stock['rd'],n)==stock['id']),0); assert N,'stock id mismatch'; print('stock id ok,',N,'parts')
a,b=kinfo(stock['kernel']),None; k=open(sys.argv[2],'rb').read(); b=kinfo(k)
for n,i in(('stock',a),('new',b)): print(n,f"mem {i['mem']/2**20:.2f} MiB, ends {i['end']/2**20:.2f} of {LIMIT/2**20:.0f} MiB",i['dtbs'],i['ver'],sep='\n   ')
assert b['end']<LIMIT,'KERNEL TOO BIG: would overlap the DTB'
assert any('8996pro' in d for d in b['dtbs']),'3T DTB missing'
h=bytearray(stock['hdr']); h[8:12]=struct.pack('<I',len(k)); h[576:608]=ident(k,stock['rd'],N); pg=stock['pg']; pad=lambda x:x+b'\0'*(-len(x)%pg)
out=bytes(h)+pad(k)+pad(stock['rd']); assert len(out)<=67108864
c=parse(out); assert c['kernel']==k and c['rd']==stock['rd'] and c['hdr'][12:576]==stock['hdr'][12:576]
open(sys.argv[3],'wb').write(out); print('written',sys.argv[3],len(out),hashlib.sha256(out).hexdigest())
