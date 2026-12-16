"""Blender 5.3, run with -b --factory-startup -P BuildRigSeries.py.
Local axes: +X along the boom, +Z vertical. One unit per stud.
"""
import bpy, math, json
from mathutils import Vector, Matrix
from pathlib import Path

root=Path(__file__).resolve().parent
fits=json.loads((root/'RigFit.json').read_text())
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
palette={}
for name,col in dict(frame='314456',dark='192736',edge='91A5AF',rod='CDDCE0',
                     iron='B56335',gold='EBA330',ice='28BED9',porcelain='E3E6DA').items():
    mat=bpy.data.materials.new(name)
    mat.diffuse_color=tuple((c/255)**2.2 for c in bytes.fromhex(col))+(1,)
    mat.metallic=.58
    mat.roughness=.31
    palette[name]=mat

def move(obj):
    for c in list(obj.users_collection): c.objects.unlink(obj)
    group.objects.link(obj)
    obj.parent=base

def member(name,material,a,b,w,h=0):
    a,b=Vector(a),Vector(b)
    delta=b-a
    if h:
        bpy.ops.mesh.primitive_cube_add(size=1)
    else:
        bpy.ops.mesh.primitive_cylinder_add(vertices=24,radius=.5,depth=1)
    obj=bpy.context.object
    obj.name=name
    obj.location=(a+b)/2
    # Local X is the lateral dimension on swept members.
    obj.rotation_mode='QUATERNION'
    obj.rotation_quaternion=delta.to_track_quat('Z','Y')
    obj.scale=(w,h or w,delta.length)
    obj.data.materials.append(palette[material])
    move(obj)
    if name!='Plinth':
        # Read the fitted ends from Blender. Round to 0.001 st for Roblox.
        m=obj.matrix_basis
        lo=m@Vector((0,0,-.5))
        hi=m@Vector((0,0,.5))
        records.append([material,*[round(v,3) for v in (*lo,*hi,w,h)]])
    return obj

def vertical(name,mat,x,y,z,length,diam):
    return member(name,mat,(x,y,z-length/2),(x,y,z+length/2),diam)

export=[]
for idx,d in enumerate(fits,1):
    records=[]
    key=d['name']
    group=bpy.data.collections.new(f'{idx:02}  {key}')
    scene.collection.children.link(group)
    base=bpy.data.objects.new(key+' assembly',None)
    group.objects.link(base)
    base.location=(0,(idx-1)*45,0)
    base['Upgrade']=idx
    base['Width']=8+idx*8
    base['CentreOffset']=64-idx*8
    bpy.ops.import_scene.gltf(filepath=str(root/(key+'.glb')))
    src=[o for o in bpy.context.selected_objects if o.type=='MESH']
    assert len(src)>=9
    x0,y0,z=d['root']
    x=d['Chuck'][0]
    length=x-x0
    u=.76+idx*.062
    # Shorter cutting cone leaves room for a bearing, spindle and lock rings.
    d['Auger'][5]*=.79
    d['Auger'][2]=d['Auger'][5]/2-.08
    spindle=z-d['Auger'][5]+.58
    d['Chuck'][5]=spindle
    d['Chuck'][2]=z-spindle/2
    for i in range(1,6):
        d[f'Ring{i}0'][2]=z-spindle*i/6
    for obj in src:
        part=obj.name.split('_')[-1].split('.')[0]
        k={'Bit0':'Auger','Shaft0':'Chuck'}.get(part,part)
        dims=d[k]
        move(obj)
        obj.matrix_basis=Matrix.Identity(4)
        obj.dimensions=dims[3:]
        # Imported meshes have distinct local origins.
        obj.location=Vector(dims[:3])-obj.matrix_basis.to_3x3()@(sum(map(Vector,obj.bound_box),Vector())/8)
    foot=d['skid']
    bpy.ops.import_scene.gltf(filepath=str(root/'Basic_Iron.glb'))
    for obj in list(bpy.context.selected_objects):
        if obj.name.split('.')[0]!='Skid':
            bpy.data.objects.remove(obj,do_unlink=True)
            continue
        move(obj)
        obj.matrix_basis=Matrix.Identity(4)
        obj.dimensions=foot
        obj.location=Vector((0,0,foot[2]/2))-obj.matrix_basis.to_3x3()@(sum(map(Vector,obj.bound_box),Vector())/8)
    accent='ice' if 'Diamond' in key else 'gold' if 'Gold' in key else 'iron'
    belt='porcelain' if idx>=7 else 'gold' if idx>=4 else 'edge'
    # A deep, tapering Warren truss with a slight camber and parallel side chords.
    n=4+2*((idx-1)//2)
    def node(t,side,up):
        arch=math.sin(t*math.pi)
        return Vector((x0+length*t,y0*(1-t)+side*(2.85-.94*t)*u,
                       z+(1.6*arch+up*(3.05-1.68*t+.46*arch))*u))
    for side in (-1,1):
        for j in range(n):
            t=j/n
            v=(j+1)/n
            edge=1 if j%2 else -1
            member('Web','edge' if idx>=5 else 'frame',node(t,side,edge),node(v,side,-edge),.48*u,.54*u)
            if j%2==0:
                member('Tie','frame',node(t,-1,-1),node(t,1,-1),.58*u,.58*u)
        for a,b in [(0,.5),(.5,1)]:
            # Chords follow the web exactly, with continuous cover strips.
            for j in range(int(a*n),int(b*n)):
                for up in (-1,1):
                    p=node(j/n,side,up)
                    q=node((j+1)/n,side,up)
                    v=(q-p).normalized()*.09
                    member('Chord',belt if up==1 else 'frame',p-v,q+v,.84*u,.88*u)
        # Telescopic boom lift and polished rod.
        p=Vector((12.8,side*4.25,9.5+idx*.81))
        member('Saddle','frame',(9.5,p.y,5.12),p,1.7*u,1.7*u)
        member('Saddle','frame',(16,p.y,5.12),p,1.7*u,1.7*u)
        member('Jaw',belt,p,(x0,y0+side*2.55*u,z),1.05*u,1.05*u)
        member('Clevis',accent,p-Vector((0,1.16,0)),p+Vector((0,1.16,0)),2.4*u)
        member('Lock','rod',p-Vector((0,1.31,0)),p+Vector((0,1.31,0)),1.26*u)
        q=node(.5,side,-1)
        pivot=p.lerp(q,.6)
        member('Lift','dark',p,pivot,1.34*u)
        member('Ram','rod',pivot,q,.76*u)
        member('Seal',accent,p.lerp(q,.54),pivot,1.53*u)
        for t in (0,.5,1):
            p=node(t,side,-1)
            q=node(t,side,1)
            member('Post','frame',p,q,.85*u,.86*u)
            pin=Vector((0,side,0))*u
            member('Pivot',accent,p-pin*.45,p+pin*.75,1.44*u)
        if idx>=5:
            # Tension stays carry the distal half of the longer booms.
            high=node(.25,side,1)+Vector((0,0,6*u))
            member('Stay joint',accent,high-Vector((0,.6,0)),high+Vector((0,.6,0)),1.36*u)
            for t in (0,.5):
                member('Yoke',belt,node(t,side,1),high,.65*u,.67*u)
            member('Stay','dark',high,node(1,side,1),.39*u)
            member('Sleeve',accent,high,high.lerp(node(1,side,1),.14),.73*u)
    member('Trunnion','frame',(x0,y0-3.45*u,z),(x0,y0+3.45*u,z),5.75*u)
    for side in (-1,1):
        member('Hub',accent,(x0,y0+side*3.4*u,z),(x0,y0+side*3.83*u,z),4.28*u)
        member('Pin','dark',(x0,y0+side*3.8*u,z),(x0,y0+side*4.1*u,z),2.08*u)
    for i,(height,thickness,diam,color) in enumerate([
        (-2.25,.95,3.62,'dark'),(-1.62,.42,4.35,accent),
        (0,3,5.45,'frame'),(1.67,.45,5.66,accent),(2.34,.94,4.4,belt),
        (2.99,.45,3.54,'dark')]):
        vertical('Spindle housing',color,x,0,z+height*u,thickness*u,diam*u)
    export.append(records)
    print('FITTED',key,len(records))
# Encode a compact beam list. The original GLB mesh parts are reused as-is.
def num(v):return str(v).removesuffix('.0')
lines=['local blueprints={']
for records in export:
    lines.append(' {')
    for color,*coords in records:
        lines.append('  {"'+color+'",'+','.join(map(num,coords))+'},')
    lines.append(' },')
lines.append('}')
target=root.parent.parent/'ApplyRigUpgrades.luau'
installer=target.read_text(encoding='utf8')
start=installer.index('-- BEGIN BLENDER MEMBERS\n')+len('-- BEGIN BLENDER MEMBERS\n')
end=installer.index('-- END BLENDER MEMBERS',start)
target.write_text(installer[:start]+'\n'.join(lines)+'\n'+installer[end:],encoding='utf8')
for a in bpy.context.screen.areas:
    if a.type=='VIEW_3D':
        a.spaces.active.overlay.show_overlays=False
        a.spaces.active.shading.color_type='TEXTURE'
        a.spaces.active.region_3d.view_distance=220
        a.spaces.active.region_3d.view_location=(48,155,14)
        a.spaces.active.region_3d.view_rotation=Vector((.45,1,-.78)).to_track_quat('-Z','Y')
bpy.ops.object.select_all(action='DESELECT')
scene.render.engine='BLENDER_WORKBENCH'
scene.display.shading.light='STUDIO'
scene.display.shading.color_type='TEXTURE'
scene.display.shading.show_cavity=True
scene.display.shading.cavity_type='BOTH'
scene.display.shading.background_type='WORLD'
scene.world=bpy.data.worlds.new('Graphite')
scene.world.color=(.035,.046,.067)
bpy.ops.object.camera_add()
cam=bpy.context.object
scene.camera=cam
cam.data.type='ORTHO'
scene.render.resolution_x=1100
scene.render.resolution_y=650
scene.render.resolution_percentage=100
def aim(point,vec,width):
    cam.location=Vector(point)+Vector(vec)
    cam.rotation_euler=(-Vector(vec)).to_track_quat('-Z','Y').to_euler()
    cam.data.ortho_scale=width
aim((52,155,17),(-350,-220,310),390)
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(root/'RigSeries.blend'),compress=True)
aim((52,315,20),(58,-200,49),166)
for c in scene.collection.children:
    if not c.name.startswith('08'): c.hide_render=True
scene.render.filepath=str(root/'RigDetail.png')
bpy.ops.render.render(write_still=True)
