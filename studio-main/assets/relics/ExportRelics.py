"""Run with blender -b DTC_Relics10.blend --python ExportRelics.py"""
import bpy, bmesh, json, math, struct
import numpy as np
from collections import defaultdict
from mathutils import Vector

scene = bpy.context.scene
objects = sorted((o for o in scene.objects if o.type == 'MESH'), key=lambda o: o.name)
assert len(objects) == 10
materials = sorted({m for o in objects for m in o.data.materials if m}, key=lambda m: m.name)
assert len(materials) <= 32
# Reproduce the procedural ramps in a shared, padded box-projected atlas.
rng = np.random.default_rng(52)
tile = 128
base = np.zeros((4*tile, 8*tile, 3), dtype='f')
orm = np.zeros_like(base)
for i, mat in enumerate(materials):
    nodes = mat.node_tree.nodes
    bsdf = next(n for n in nodes if n.type == 'BSDF_PRINCIPLED')
    ramp = next((n.color_ramp for n in nodes if n.type == 'VALTORGB'), None)
    y, x = divmod(i, 8)
    sl = np.s_[y*tile:(y+1)*tile, x*tile:(x+1)*tile]
    color = np.array(mat.diffuse_color[:3])
    if ramp:
        lut = np.array([ramp.evaluate(j/255)[:3] for j in range(256)])
        noise = sum(rng.normal(size=(s,s)).repeat(tile//s,0).repeat(tile//s,1)*w
                    for s,w in [(32,6),(64,9),(128,16)])
        color = lut[np.clip(128+noise,0,255).astype(int)]
    base[sl] = np.where(color <= .0031308, color*12.92, 1.055*color**(1/2.4)-.055)
    orm[sl] = [1, bsdf.inputs['Roughness'].default_value, bsdf.inputs['Metallic'].default_value]

atlas = bpy.data.materials.new('RelicAtlas')
atlas.use_nodes = True
nodes = atlas.node_tree.nodes
link = atlas.node_tree.links.new
shader = nodes.get('Principled BSDF')
for name, data in [('RelicColors',base),('RelicORM',orm)]:
    im = bpy.data.images.new(name, tile*8, tile*4, alpha=False)
    im.colorspace_settings.name = 'sRGB' if data is base else 'Non-Color'
    pixels = np.ones((*data.shape[:2],4),dtype='f')
    pixels[:,:,:3] = data
    im.pixels.foreach_set(pixels.ravel())
    im.update()
    im.pack()
    tex = nodes.new('ShaderNodeTexImage')
    tex.image = im
    if data is base:
        link(tex.outputs[0],shader.inputs['Base Color'])
    else:
        split = nodes.new('ShaderNodeSeparateColor')
        link(tex.outputs[0],split.inputs[0])
        link(split.outputs[1],shader.inputs['Roughness'])
        link(split.outputs[2],shader.inputs['Metallic'])

bpy.ops.object.select_all(action='DESELECT')
total = 0
for idx, obj in enumerate(objects):
    assert obj.name.startswith(f'{idx+1:02}')
    mesh = obj.data.copy()
    mesh.transform(obj.matrix_world.to_3x3().to_4x4())
    mesh.update()
    coords = np.array([v.co[:] for v in mesh.vertices])
    low = coords.min(axis=0)
    extent = coords.max(axis=0)-low
    norm = (coords-low)/extent
    coords = (coords-low-extent*[.5,.5,0])*10/extent.max()
    coords += [(idx%5-2)*15, (1-idx//5)*16, 0]
    uv = mesh.uv_layers.new().data
    indices = [materials.index(m) if m else 0 for m in mesh.materials]
    for f in mesh.polygons:
        row,col = divmod(indices[f.material_index],8)
        axis = max(range(3),key=lambda k: abs(f.normal[k]))
        for li in f.loop_indices:
            v = norm[mesh.loops[li].vertex_index]
            uv[li].uv = ((col+.04+.92*v[(axis+1)%3])/8,(row+.04+.92*v[(axis+2)%3])/4)
    mesh.materials.clear()
    mesh.materials.append(atlas)
    mesh.vertices.foreach_set('co',coords.astype('f').ravel())
    mesh.update()
    # Keep connected components together whenever possible.
    parent = list(range(len(coords)))
    def root(i):
        while parent[i]!=i:
            parent[i] = parent[parent[i]]
            i = parent[i]
        return i
    for e in mesh.edges:
        a,b = e.vertices
        parent[root(a)] = root(b)
    groups = defaultdict(list)
    for f in mesh.polygons:
        groups[root(f.vertices[0])].append((f.index,len(f.vertices)-2))
    def count(group):
        return sum(n for _,n in group)
    tris = sum(map(count,groups.values()))
    total += tris
    sizes = [0]*math.ceil(tris/19500)
    bins = [set() for _ in sizes]
    for group in sorted(groups.values(),key=count,reverse=True):
        j = sizes.index(min(sizes))
        for face,n in group:
            if sizes[j]+n > 19999:
                j = sizes.index(min(sizes))
            assert sizes[j]+n <= 19999
            bins[j].add(face)
            sizes[j] += n
    for j,keep in enumerate(bins):
        name = f'R{idx+1:02}{chr(65+j)}'
        bm = bmesh.new()
        bm.from_mesh(mesh)
        bm.faces.index_update()
        bmesh.ops.delete(bm,geom=[f for f in bm.faces if f.index not in keep],context='FACES')
        part = bpy.data.meshes.new(name)
        bm.to_mesh(part)
        bm.free()
        part.materials.append(atlas)
        out = bpy.data.objects.new(name,part)
        scene.collection.objects.link(out)
        out.select_set(True)

path = bpy.path.abspath('//DTC_Relics10.glb')
bpy.ops.export_scene.gltf(filepath=path,export_format='GLB',use_selection=True,export_animations=False)
raw = open(path,'rb').read()
g = json.loads(raw[20:20+struct.unpack_from('<I',raw,12)[0]])
counts = {m['name']:sum(g['accessors'][p['indices']]['count']//3 for p in m['primitives']) for m in g['meshes']}
print(counts, total, len(raw), len(g['images']))
assert max(counts.values()) <= 20000 and sum(counts.values()) == total
