import bpy as b, math, json
from pathlib import Path
from mathutils import Vector as V
from math import sin,cos,pi
b.ops.wm.read_factory_settings(use_empty=True)
out=Path(__file__).resolve().parent
scene=b.context.scene
colors='182333 344458 61788C B4CBDB F9F1D8 E46427 F49E24 FFCA32 993D24 15728C 36F4FA 1762BD EFFBFF C3811E 733FE8 FFFE92'.split()
img=b.data.images.new('ForgeEnamel',256,256)
cols=[tuple(int(h[k:k+2],16)/255 for k in [0,2,4])+(1,) for h in colors]
img.pixels=[v for j in range(256) for i in range(256) for v in cols[i//64+j//64*4]]
img.pack()
mat=b.data.materials.new('Enamel')
mat.use_nodes=True
nt=mat.node_tree
node=nt.nodes.new('ShaderNodeTexImage');node.image=img;nt.nodes.active=node
nt.links.new(node.outputs[0],nt.nodes['Principled BSDF'].inputs['Base Color'])
verts=[];faces=[];inks=[]
def face(f,c):
 faces.append(tuple(f));inks.append(c)
def beam(a,d,w,h,c,r=.15,end=1,n=0):
 a,d=V(a),V(d);x=(d-a).normalized()
 y=(V((0,0,1)) if abs(x.z)<.99 else V((1,0,0))).cross(x).normalized()
 z=x.cross(y)
 k=len(verts)
 t=min(w,h)*r
 W,H=w/2,h/2
 ring=[(W-t,H),(-W+t,H),(-W,H-t),(-W,t-H),(t-W,-H),(W-t,-H),(W,t-H),(W,H-t)] if not n else [(W*cos(2*pi*i/n),H*sin(2*pi*i/n)) for i in range(n)]
 m=len(ring)
 for o,s in [(a,1),(d,end)]:
  for u,v in ring:verts.append(o+(y*u+z*v)*s)
 face(reversed(range(k,k+m)),c);face(range(k+m,k+2*m),c)
 for i in range(m):
  j=(i+1)%m
  face([k+i,k+j,k+m+j,k+m+i],c)
def box(x,y,z,l,w,h,c,r=.16):
 beam((x-l/2,y,z),(x+l/2,y,z),w,h,c,r)
def cyl(x,z,h,w,c,end=1,y=0,n=16):
 beam((x,y,z),(x,y,z+h),w,w,c,end=end,n=n)
def axle(x,y,z,w,d,c):
 beam((x,y-w/2,z),(x,y+w/2,z),d,d,c,n=16)
def finish(suffix):
 name=f'Forge{i:02}'+suffix
 mesh=b.data.meshes.new(name)
 mesh.from_pydata([v*(s*.28) for v in verts],[],faces);mesh.update()
 mesh.materials.append(mat);uv=mesh.uv_layers.new()
 for f,c in zip(mesh.polygons,inks):
  for j in f.loop_indices:uv.data[j].uv=((c%4+.5)/4,(c//4+.5)/4)
 obj=b.data.objects.new(name,mesh);scene.collection.objects.link(obj)
 obj.location.y=(i-1)*28*.28
 mesh.calc_loop_triangles();assert len(mesh.loop_triangles)<20000
 lo=[min(v[a] for v in verts)*s for a in range(3)];hi=[max(v[a] for v in verts)*s for a in range(3)]
 print(name,len(mesh.loop_triangles),[round(v-u,2) for u,v in zip(lo,hi)])
 info[suffix]=[round(t,5) for a,d in zip(lo,hi) for t in ((a+d)/2,d-a)]
 verts.clear();faces.clear();inks.clear()
data=[]
for i in range(1,9):
 s=3+i*1.5
 base=76+1.04*s
 L=(base-64+8*i)*math.sqrt(2)/s
 H=1.7+.094*i
 M=[8,5,6,7,7,12,7,12][i-1]
 A=[3,4,4,4,15,10,15,10][i-1]
 D=11 if i in (6,8) else 1 if i!=7 else 13
 info=dict(base=base,s=s);data.append(info)
 # Chassis: outriggers, caterpillars, then a slewing foundation.
 box(0,0,.29,1.68,1.07,.28,1)
 box(0,0,.45,1.73,1.13,.105,M)
 for side in (-1,1):
  y=side*.49
  if i in (2,3,4):
   box(0,y,.18,1.27,.32,.36,0,.4)
   for x in [-.62,-.31,0,.31,.62]:
    axle(x,y,.18,.33,.36,0);axle(x,y,.18,.35,.245,2);axle(x,y,.18,.36,.125,M)
  else:
   for x in (-.64,.64):
    cyl(x,0,.095,.38,0,y=y,n=8);cyl(x,.095,.16,.255,2,y=y,n=8)
    cyl(x,.18,.2,.32,D,y=y,n=8)
   box(0,y,.18,1.22,.24,.17,0)
  for j in range(5):
   x=-.25+j*.12
   beam((x,y*1.1,.19),(x+.09,y*1.1,.38),.032,.078,6)
 cyl(0,.49,.15,1,0,n=24);cyl(0,.57,.065,1.05,2,n=24)
 box(-.12,0,.72,1.55,.89,.21,D)
 # sloping counterweight and vents
 box(-.565,0,1.015,.69,.85,.55,M,.28)
 box(-.61,0,1.29,.49,.72,.07,D)
 for sign in [-1,1]:
  for j in range(5):
   x=-.77+.084*j
   beam((x,.43*sign,.9),(x+.056,.43*sign,1.14),.025,.044,0)
  if i>=3:
   y=sign*.385
   cyl(-.54,1.17,.34,.13,1,y=y)
   cyl(-.54,1.44,.059,.15,A,y=y)
  if i>=5:
   y=sign*.46
   box(.34,y,1.06,.55,.29,.56,M)
   box(.34,y,1.19,.56,.305,.26,0)
   box(.34,y,1.2,.572,.316,.185,9)
   box(.34,y,1.36,.625,.37,.082,D)
   box(.55,y,1.41,.133,.23,.038,A)
 # Continuous load path from cradle to drive.
 axle(.08,0,1.04,.99,.54,0)
 axle(.08,0,1.04,1.04,.39,M)
 axle(.08,0,1.04,1.07,.21,3)
 R=.8+i*.105
 if i>=6:
  # Three distinct superstructures, sharing only the foundation and axle datum.
  def link(a,d,y,w,h,c,end=1,n=0):
   beam((a[0],y,a[1]),(d[0],y,d[1]),w,h,c,end=end,n=n)
  def pivot(x,z,r,y=.5):
   for w,f,c in [(0,1,0),(.045,.88,7 if i>=7 else 3),(.08,.71,D),(.099,.5,A),(.12,.3,12)]:
    axle(x,0,z,y*2+w,2*r*f,c)
  def ring(x,z,r,y,c,g=.08,count=24):
   for k in range(count):
    a=2*pi*k/count;d=a+2*pi/count
    link((x+r*cos(a-.012),z+r*sin(a-.012)),(x+r*cos(d+.012),z+r*sin(d+.012)),y,g,g,c)
  def gem(x,z,r,y):
   for sign in (-1,1):
    for j in range(4):
     a=j*pi/2;d=a+pi/2
     p=len(verts)
     verts.extend([V((x+r*cos(t),y,z+1.45*r*sin(t))) for t in (a,d)]+[V((x,y+sign*r*.65,z))])
     face([p,p+2,p+1] if sign>0 else [p,p+1,p+2],[10,12,11,9][j])
  def band(x,z,r,w,c):cyl(x,z,w,r*2,c,n=24)
  if i==6:
   # Paired folding ice-blue knuckles with an exposed hydraulic return.
   path=[(.04,1.05),(1.65,3.55),(4.32,2.76),(6.46,3.15),(L,H)]
   for sign in (-1,1):
    y=sign*.345
    for j,(p,q) in enumerate(zip(path,path[1:])):
     link(p,q,y,.31,.62-j*.066,11,.81)
     link(p,q,y+sign*.14,.092,.34,12,.72)
     link(p,q,y+sign*.19,.028,.068,10)
     mid=((p[0]+q[0])/2,(p[1]+q[1])/2-.38)
     link((p[0],p[1]-.33),mid,y,.19,.19,0,n=10)
     link(mid,(q[0],q[1]-.29),y,.108,.108,3,n=10)
    link((-.7,1.17),(.81,2.99),y,.22,.34,1)
    link((.81,2.99),path[1],y,.2,.26,10)
    for j in range(3):
     link((1.41-j*.21,3.44-j*.32),(.54-j*.26,4.13-j*.29),y,.26,.36,3 if j==1 else 10,.035)
   for x,z in path[1:-1]:pivot(x,z,.416 if x<2 else .325,.56)
   for j in range(6):
    t=j*pi/3
    beam((L+.43*cos(t),.43*sin(t),H+.31),(L+.76*cos(t),.76*sin(t),H-.59),.238,.25,12,end=.32)
   cyl(L,H+.46,.46,.5,10,.035,n=6)
  if i==7:
   # Sun gear drives a split gold bow with a slung lower chord.
   X,Z=1.18,3.14
   for sign in (-1,1):
    y=sign*.35
    link((-.6,.83),(X,Z),y,.38,.54,1,.83)
    link((.48,.84),(X,Z),y,.26,.32,13)
    arc=[(X,Z),(2.9,3.79),(5.18,3.78),(7.12,3.22),(L,H)]
    for j,(p,q) in enumerate(zip(arc,arc[1:])):
     link(p,q,y,.33,.45,13,.84)
     link(p,q,y+sign*.151,.11,.25,7)
     link(p,q,y+sign*.21,.032,.07,15)
    link((.34,1.12),(3.06,2.23),y,.3,.36,1)
    link((3.06,2.23),(L,H),y,.21,.21,7)
    for j in range(5):
     x=3.05+j*.92
     link((x,2.23+.023*j),(x+.54,min(3.78,3.78-(x-4.72)*.35)),y,.13,.15,1)
    y=sign*.59
    ring(X,Z,.992,y,7,.17)
    ring(X,Z,.825,y,13,.091)
    for k in range(12):
     t=2*pi*k/12
     def pt(r):return (X+r*cos(t),Z+r*sin(t))
     link(pt(.99),pt(1.28),y,.26,.237,7,.76)
     link(pt(.34),pt(.86),y,.137,.121,7 if k%2 else 15)
   pivot(X,Z,.53,.717)
   for x,z in arc[1:-1]:pivot(x,z,.236,.56)
   for z,r,c in [(-.42,.63,7),(-.22,.57,0),(.32,.67,7),(.54,.38,15)]:band(L,H+z,r,.115,c)
   for j in range(8):
    t=j*pi/4
    def tooth(r,z):return (L+r*cos(t),r*sin(t),H+z)
    beam(tooth(.54,.34),tooth(.9,.08),.28,.28,7)
    beam(tooth(.9,.08),tooth(.67,-.74),.27,.28,13,end=.12)
   cyl(L,H+.61,.48,.49,7,.02,n=8)
  if i==8:
   # Twin sweeping wings form an open mechanical vault around a cut crystal.
   X,Z=4.37,3.32
   for sign in (-1,1):
    y=.41*sign
    path=[(-.36,1.03),(1.13,3.45),(2.42,4.34),(X,4.51),(6.46,4.13),(L,H)]
    for j,(p,q) in enumerate(zip(path,path[1:])):
     link(p,q,y,.4,.57 if j<2 else .39,11,.86)
     link(p,q,y+sign*.18,.1,.32 if j<2 else .22,7,.88)
     link(p,q,y+sign*.24,.05,.077,10)
    lower=[(.52,1.15),(2.48,2.02),(X,2.16),(6.83,2.51),(L,H)]
    for p,q in zip(lower,lower[1:]):
     link(p,q,y,.3,.265,1)
     link(p,q,y+sign*.147,.07,.149,7)
    for x,z,u,v in [(1.13,3.45,2.48,2.02),(2.48,2.02,3.31,4.4),(5.6,4.3,6.83,2.51),(6.83,2.51,6.46,4.13)]:
     link((x,z),(u,v),y,.188,.174,12)
    for j in range(4):
     x=1.6-.34*j;z=3.84-.48*j
     link((x,z),(x-1.59,z+1.56-.09*j),y,.334,.504,7,.03)
     link((x,z),(x-1.32,z+1.38-.09*j),y+sign*.13,.212,.372,12,.04)
     link((x,z),(x-1.08,z+1.23-.09*j),y+sign*.224,.086,.185,10,.025)
    ring(X,Z,1.14,y,7,.141)
    ring(X,Z,.98,y,10,.056)
    for k in range(8):
     t=k*pi/4
     link((X+cos(t)*.91,Z+sin(t)*.91),(X+cos(t)*1.31,Z+sin(t)*1.31),y,.235,.22,7,.48)
    for j in range(3):
     x=6.1+.52*j;z=4.17-.38*j
     link((x,z),(x+.42,z+.89-.16*j),y,.24,.29,12,.03)
   gem(X,Z,.63,0)
   for x,z in [(1.13,3.45),(2.48,2.02),(6.83,2.51)]:pivot(x,z,.39,.71)
   for z,r,c in [(-.47,.77,7),(-.35,.74,10),(.26,.83,7),(.45,.68,11),(.58,.55,7)]:band(L,H+z,r,.117,c)
   for j in range(8):
    t=j*pi/4
    def tine(r,z):return (L+r*cos(t),r*sin(t),H+z)
    beam(tine(.61,-.39),tine(.93,.27),.28,.25,11)
    beam(tine(.93,.27),tine(.91,1.22 if j%2 else .9),.296,.285,7,end=.06)
    beam(tine(.957,.28),tine(.975,.84),.19,.268,10,end=.055)
    beam(tine(.685,-.39),tine(.504,-.85),.2,.22,12,end=.1)
   gem(L,H+1.12,.415,0)
 else:
  for sign in (-1,1):
   y=.205*sign
   beam((.05,y,1.03),(R,y,H),.245,.395,M,end=.76)
   beam((.62,y,.77),(R*.81,y,H-.57),.145,.145,0,n=10)
   beam((R*.81,y,H-.57),(R+.14,y,H),.092,.092,3,n=10)
  axle(R,0,H,.8,.45,D);axle(R,0,H,.84,.26,A)
  if i<=2:
   beam((R,0,H),(L*.61,0,H),.47,.39,M,end=.84)
   beam((L*.6,0,H),(L,0,H),.32,.27,2)
   box(L*.61,0,H,.19,.475,.405,0)
  elif i<=5:
   rise=[.0,0,.39,.57,.75][i-1]
   mid=L*.51
   for x,z,u,v in [(R,H,mid,H+rise),(mid,H+rise,L,H)]:
    beam((x,0,z),(u,0,v),.5,.395,M,end=.79)
    for sign in (-1,1):
     beam((x,.247*sign,z),(u,.2*sign,v),.036,.1,D)
   axle(mid,0,H+rise,.61,.51,D);axle(mid,0,H+rise,.65,.29,A)
   beam((R,0,H-.32),(mid,0,H+rise-.42),.17,.17,1,n=12)
   beam((mid,0,H+rise-.42),(L,0,H-.24),.115,.115,3,n=12)
 # motor bell, rings and cooling vanes
 w=.64+i*.035
 cyl(L,H-.38,.69,w,D,n=12);cyl(L,H+.3,.23,w*.88,M,.66,n=12)
 cyl(L,H+.52,.062,w*.54,A)
 for dz,c in [(-.4,0),(-.305,M),(.175,M),(.265,A)]:cyl(L,H+dz,.092,w*1.105,c,n=12)
 for j in range(12):
  t=j*pi/6
  cyl(L+w*.49*cos(t),H-.202,.36,.082,2 if j%3 else A,y=w*.49*sin(t),n=6)
 finish('Body')
 top=.94+.035*i
 cyl(L,top-.07,H-top-.12,.235,3)
 finish('Shaft')
 cyl(L,top-.24,.26,w*.68,0)
 cyl(L,top-.105,.07,w*.747,A)
 cyl(L,top-.26,.112,w*.75,M)
 bottom=.21/s
 h=top-.23-bottom
 cyl(L,bottom,h,.015,2, w*.415/.015)
 for strand in range(2):
  k=len(verts)
  for j in range(49):
   f=j/48;t=f*pi*3.25+strand*pi
   for radius,dz in [(.19,0),(.55,0),(.55,.06),(.19,.06)]:
    r=radius*w*f+.004
    verts.append(V((L+cos(t)*r,sin(t)*r,bottom+f*(h+dz))))
   if j:
    for a in range(4):
     p=k+4*j+a;q=k+4*j+(a+1)%4
     face([p-4,q-4,q,p],(D,M if i<6 else A,3,1)[a])
  face(reversed(range(k,k+4)),1);face(range(k+192,k+196),1)
 finish('Bit')
(out/'Regalia.json').write_text(json.dumps(data))
b.ops.wm.save_as_mainfile(filepath=str(out/'Regalia.blend'),compress=True)
for obj in scene.objects:obj.select_set(obj.name in ('Forge06Body','Forge07Body','Forge08Body'))
b.ops.export_scene.gltf(filepath=str(out/'Regalia.glb'),use_selection=True,export_yup=True,export_apply=True)
