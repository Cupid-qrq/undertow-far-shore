import requests, concurrent.futures as cf, time
from pathlib import Path
root=Path(__file__).resolve().parent.parent
assets=root/'game'/'art'
fonts=root/'game'/'fonts'
licenses=root/'licenses'
licenses.mkdir(exist_ok=True)
BASE="https://raw.githubusercontent.com/google/fonts/main/ofl/"
def get(url,path):
    if path.exists() and path.stat().st_size>100:return
    for _ in range(4):
        try:
            req=requests.get(url,timeout=90,headers={'User-Agent':'Undertow-game/1.0'})
            req.raise_for_status()
            path.write_bytes(req.content)
            print(path, len(req.content),flush=True)
            return
        except Exception as e: print(e,flush=True);time.sleep(1)
    raise ValueError(url)

maps={'concrete_slab_wall':'wall','hangar_concrete_floor':'deck','rock_face_03':'rock','rusty_painted_metal':'wear','metal_plate':'grid','concrete_wall_004':'cement'}
with cf.ThreadPoolExecutor(6) as pool:
    tasks=[]
    for name,short in maps.items():
        for kind in ['diff','nor_gl','rough']:
            res='2k' if short in ['deck','wall','rock'] and kind!='rough' else '1k'
            tasks.append(pool.submit(get,f'https://dl.polyhaven.org/file/ph-assets/Textures/jpg/{res}/{name}/{name}_{kind}_{res}.jpg',assets/f'{short}_{kind}.jpg'))
    for name,files in {'barlowcondensed':['BarlowCondensed-ExtraBold.ttf','BarlowCondensed-SemiBold.ttf'],'notosanssc':['NotoSansSC%5Bwght%5D.ttf'],'spacemono':['SpaceMono-Bold.ttf']}.items():
        tasks.append(pool.submit(get,BASE+name+'/OFL.txt',licenses/(name+'-OFL.txt')))
        for n in files:
            tasks.append(pool.submit(get,BASE+name+'/'+n,fonts/('NotoSansSC.ttf' if '%' in n else n)))
    for n in ['LICENSE.txt','COPYRIGHT.txt']:
        tasks.append(pool.submit(get,'https://raw.githubusercontent.com/godotengine/godot/4.5.1-stable/'+n,licenses/('godot-'+n)))
    for t in tasks:t.result()
