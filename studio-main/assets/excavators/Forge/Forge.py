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
 else:
  peak=H+[1,1.36,1.82][i-6]
  for sign in (-1,1):
   y=.25*sign
   beam((-.24,y,.8),(.45,y,peak),.21,.31,M,end=.57)
   beam((R,y,H),(.45,y,peak),.14,.18,D)
   for x,z in [(-.85,1.18),(L*.55,H+.33),(L-.35,H+.22)]:
    beam((.45,y,peak),(x,y,z),.061,.061,0,n=8)
   beam((R,y,H-.12),(L,y,H-.12),.165,.23,D)
   k=6+i-6
   for j in range(k):
    x=R+(L-R)*j/k;u=x+(L-R)/k
    beam((x,y,H+(-.11 if j%2==0 else .33)),(u,y,H+(.33 if j%2==0 else -.11)),.13,.125,M)
   beam((R,y,H+.33),(L,y,H+.25),.18,.18,M)
  axle(.45,0,peak,.8,.32,D);axle(.45,0,peak,.84,.177,A)
  for j in range(4):box(R+(L-R)*j/4,0,H+.08,.145,.73,.61,D)
  box(L*.6,0,H-.26,L*.71,.21,.06,A)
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
(out/'Forge.json').write_text(json.dumps(data))
b.ops.wm.save_as_mainfile(filepath=str(out/'Forge.blend'),compress=True)
b.ops.export_scene.gltf(filepath=str(out/'Forge.glb'),export_yup=True,export_apply=True)
