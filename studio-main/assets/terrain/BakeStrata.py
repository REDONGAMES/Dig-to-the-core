import bpy,os,sys,math,numpy as np
from pathlib import Path
dest=Path(sys.argv[-1])
sc=bpy.context.scene
sc.render.engine='CYCLES';sc.cycles.samples=1;sc.cycles.device='CPU';sc.render.bake.margin=0
src=sorted(bpy.data.materials,key=lambda m:m.name)
for o in list(bpy.data.objects):bpy.data.objects.remove(o,do_unlink=True)
bpy.ops.mesh.primitive_plane_add()
plane=bpy.context.object
N=1024
def image(key,arr,color=False):
 im=bpy.data.images.new(key,N,N,alpha=False,float_buffer=False)
 im.colorspace_settings.name='sRGB' if color else 'Non-Color'
 pixels=np.ones((N,N,4),dtype='f')
 pixels[:,:,:3]=arr
 im.pixels.foreach_set(pixels.ravel());im.update();im.pack()
 return im
def srgb(a):return np.where(a<.0031308,a*12.92,1.055*a**(1/2.4)-.055)
def bake(m,key):
 nodes=m.node_tree.nodes;link=m.node_tree.links.new
 noise=next(n for n in nodes if n.type=='TEX_NOISE')
 ramp=next(n for n in nodes if n.type=='VALTORGB').color_ramp
 bs=next(n for n in nodes if n.type=='BSDF_PRINCIPLED')
 out=next(n for n in nodes if n.type=='OUTPUT_MATERIAL')
 colors=np.array([e.color[:3] for e in ramp.elements])
 def hexcolor(v):return ''.join('%02X'%int(round(255*c)) for c in srgb(v))
 print("DTC",key,hexcolor(colors.mean(0)),flush=True)
 if key=='Liquid':return
 bump=next(n for n in nodes if n.type=='BUMP')
 strength=bump.inputs['Strength'].default_value*bump.inputs['Distance'].default_value
 metal=bs.inputs['Metallic'].default_value;rough=bs.inputs['Roughness'].default_value
 # A 4D torus wraps both texture axes while preserving the noise frequency.
 noise.noise_dimensions='4D'
 sep=nodes.new('ShaderNodeSeparateXYZ');link(nodes.new('ShaderNodeTexCoord').outputs['UV'],sep.inputs[0])
 def op(kind,x,v=1):
  n=nodes.new('ShaderNodeMath');n.operation=kind;link(x,n.inputs[0]);n.inputs[1].default_value=v;return n.outputs[0]
 coords=[]
 for i,scale in enumerate([.65,17] if key=='Iron' else [1,1]):
  a=op('MULTIPLY',sep.outputs[i],math.tau)
  coords.extend([op('MULTIPLY',op(k,a),scale/math.tau) for k in ['SINE','COSINE']])
 xyz=nodes.new('ShaderNodeCombineXYZ')
 for j in range(3):link(coords[j],xyz.inputs[j])
 link(xyz.outputs[0],noise.inputs['Vector']);link(coords[3],noise.inputs['W'])
 emit=nodes.new('ShaderNodeEmission');link(noise.outputs['Fac'],emit.inputs[0]);link(emit.outputs[0],out.inputs[0])
 target=bpy.data.images.new(key+'Height',N,N,float_buffer=True)
 tex=nodes.new('ShaderNodeTexImage');tex.image=target;nodes.active=tex
 plane.data.materials.clear();plane.data.materials.append(m)
 bpy.ops.object.bake(type='EMIT',margin=0)
 a=np.empty(N*N*4,dtype='f');target.pixels.foreach_get(a);a=a.reshape(N,N,4)[:,:,0]
 assert a.std()>.01 and a.min()>0,(a.min(),a.max())
 t=np.clip((a-ramp.elements[0].position)/(ramp.elements[1].position-ramp.elements[0].position),0,1)
 col=srgb(colors[0]+(colors[1]-colors[0])*t[:,:,None])
 vec=np.stack([(np.roll(a,1,j)-np.roll(a,-1,j))*strength*N*.5 for j in [1,0]]+[np.ones_like(a)],axis=2)
 vec=vec/np.linalg.norm(vec,axis=2,keepdims=True)
 orm=np.empty_like(vec);orm[:]=[1,rough,metal]
 mat=bpy.data.materials.new('DTC_'+key);mat.use_nodes=True
 ns=mat.node_tree.nodes;ln=mat.node_tree.links.new;p=ns.get('Principled BSDF')
 def tx(s,img):
  n=ns.new('ShaderNodeTexImage');n.image=img;return n.outputs[0]
 ln(tx('C',image(key+'Color',col,True)),p.inputs['Base Color'])
 nm=ns.new('ShaderNodeNormalMap');ln(tx('N',image(key+'Normal',vec*.5+.5)),nm.inputs[1]);ln(nm.outputs[0],p.inputs['Normal'])
 rgb=ns.new('ShaderNodeSeparateColor');ln(tx('R',image(key+'ORM',orm)),rgb.inputs[0])
 ln(rgb.outputs[1],p.inputs['Roughness']);ln(rgb.outputs[2],p.inputs['Metallic'])
 return mat
samples=[]
for m,key in zip(src,['Soil','Stone','Upper','Lower','Liquid','Iron']):
 mat=bake(m,key)
 if mat:samples.append((key,mat))
bpy.data.objects.remove(plane,do_unlink=True)
for i,(key,mat) in enumerate(samples):
 bpy.ops.mesh.primitive_cube_add(location=(i*2.5,0,0))
 o=bpy.context.object;o.name=key;o.data.name=key;o.data.materials.append(mat)
sc.name='DTC_Strata'
bpy.ops.export_scene.gltf(filepath=str(dest/'DTC_Strata.glb'),export_format='GLB',export_animations=False,export_image_format='AUTO')
