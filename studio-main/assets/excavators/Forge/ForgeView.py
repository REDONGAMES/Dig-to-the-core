import bpy as b
from mathutils import Vector as V
from pathlib import Path
out=Path(__file__).resolve().parent
b.ops.wm.open_mainfile(filepath=str(out/'Forge.blend'))
s=b.context.scene
rot=V((-0.32,1,-.315)).to_track_quat('-Z','Y')
for o in list(s.objects):
 i=int(o.name[5:7])-1
 o.location=rot@V((-41+44*(i//4),[29,11,-7,-26,25,9,-9,-30][i],0))
for i in range(8):
 b.ops.object.text_add()
 a=b.context.object;a.rotation_euler=rot.to_euler();a.location=rot@V((-42 if i<4 else 29,[24,6,-12,-32,32,19,2,-18][i],35))
 a.data.body=f'0{i+1}   /   {16+i*8} x {16+i*8}';a.data.size=1.38
b.ops.object.camera_add()
cam=b.context.object;s.camera=cam;cam.rotation_euler=rot.to_euler();cam.location=rot@V((0,0,110));cam.data.type='ORTHO';cam.data.ortho_scale=92;cam.data.clip_end=500
s.render.engine='BLENDER_WORKBENCH';sh=s.display.shading;sh.color_type='TEXTURE';sh.show_cavity=True;sh.cavity_type='BOTH'
s.world=b.data.worlds.new('Slate');s.world.color=(.039,.05,.075)
s.view_settings.view_transform='Standard'
s.render.resolution_x=1480;s.render.resolution_y=1280;s.render.resolution_percentage=100
s.render.filepath=str(out/'Forge.png');b.ops.render.render(write_still=True)
