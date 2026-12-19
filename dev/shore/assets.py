"""Request licensed Poly Haven files from their public API at authoring time.
Nothing is fetched by the game. Original glTFs live outside res://.
"""
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor, as_completed
from hashlib import md5
import json, sys, time, requests

ROOT = Path(__file__).resolve().parents[2]
CACHE = ROOT / ".tools/library"
CACHE.mkdir(exist_ok=True, parents=True)
OUT = ROOT / "game/shore"
HEADERS = {"User-Agent":"UndertowFarShore/2.0 (local game art authoring)"}
SCANS = {
    "tide":"damp_beach_sand_02", "shore":"coast_sand_rocks_02",
    "cobbles":"seaworn_stone_tiles", "garden":"mossy_cobblestone",
    "soil":"flower_scattered_dirt", "shale":"rock_pitted_mossy",
    "zinc":"worn_corrugated_iron", "tile":"grey_roof_tiles_02",
    "oak":"wood_planks_grey", "cedar":"wood_peeling_paint_weathered",
    "lacquer":"lacquered_cherry_wood", "clay":"worn_brick_wall",
    "pave":"pavement_03", "plaster":"worn_plaster_wall", "alley":"worn_asphalt",
    "marble":"marble_tiles", "lime":"white_sandstone_blocks_02",
    "fir":"japanese_cedar_bark", "snow":"snow_02", "frost":"snow_field_aerial",
    "mesh":"denim_fabric_03", "hide":"fabric_leather_02", "rust":"rusty_metal_03",
    "grate":"metal_grate_rusty", "petal":"leaf_scattered_gravel",
}
# desired max triangles per object, before the engine generates its LOD chain
PROPS = {
    "coastal_cliff_02":48000, "coastal_cliff_01":26000, "coast_rocks_05":16000,
    "namaqualand_cliff_01":12500, "rock_moss_set_02":3600, "rock_09":2200,
    "jacaranda_tree":47500, "island_tree_02":70000, "dead_tree_trunk":9800,
    "fern_02":1800, "shrub_sorrel_01":750, "shrub_03":1600, "weed_plant_02":500,
    "flower_empodium":380, "flower_gazania":350, "potted_plant_04":1800,
    "wooden_crate_01":1000, "modular_wooden_pier":6500, "wooden_barrels_01":1600,
    "vintage_oil_lamp":3000, "folding_wooden_stool":1800, "wooden_ladder_02":1600,
    "trashbag":500, "barrel_03":600, "portable_generator":5500, "cardboard_box_01":1200,
    "painted_wooden_bench":700, "painted_wooden_chair_01":1100, "small_wooden_table_01":800,
    "planter_pot_clay":740, "chinese_screen_panels":850, "chinese_stool":1100, 
    "chinese_tea_table":2200,"chinese_armchair":2400, "chinese_chandelier":2000,
    "modular_electricity_poles":3400, "modular_urban_apartments_facade":2300,
    "modular_fire_escape":2800, "utility_box_02":1200, "street_lamp_02":2700,
    "street_lamp_01":2400, "power_box_01":1500, "wooden_lantern_01":1300, 
    "binoculars":3100, "vintage_suitcase":2400, "vintage_radio_transceiver":6200,
    "portable_cassette_player":7400, "fishermans_hat":3100, "wall_clock":950, 
    "desk_lamp_arm_01":2600, "metal_toolbox":1700, "hanging_industrial_lamp":1700,
}
def fetch(url, dest, digest=None):
    dest.parent.mkdir(parents=True,exist_ok=True)
    if dest.exists() and (digest is None or md5(dest.read_bytes()).hexdigest()==digest):
        return dest
    assert url.startswith(('https://api.polyhaven.com/','https://dl.polyhaven.org/')), url
    for i in range(4):
        try:
            res=requests.get(url,timeout=100,headers=HEADERS)
            res.raise_for_status()
            if digest: assert md5(res.content).hexdigest()==digest, url
            tmp=dest.with_suffix(dest.suffix+'.part')
            tmp.write_bytes(res.content)
            tmp.replace(dest)
            return dest
        except Exception:
            if i==3:raise
            time.sleep(1+i)
def get(asset):
    name=SCANS.get(asset,asset)
    info=json.loads(fetch("https://api.polyhaven.com/files/"+name,CACHE/(name+'.json')).read_bytes())
    if asset in SCANS:
        for label,kind in [('d','Diffuse'),('n','nor_gl'),('r','Rough')]:
            rec=info[kind]['1k']['jpg']
            fetch(rec['url'],OUT/'matter'/(asset+'_'+label+'.jpg'),rec['md5'])
    else:
        model=info['gltf']['1k']['gltf']
        folder=CACHE/asset
        fetch(model['url'],folder/(asset+'.gltf'),model['md5'])
        for file,rec in model.get('include',{}).items():
            target=(folder/file).resolve()
            assert folder in target.parents
            fetch(rec['url'],target,rec['md5'])
        if asset.startswith(('fern','shrub','flower','weed','island_tree','jacaranda')):
            for channel in ['Alpha','leaves_alpha']:
                if channel in info:
                    rec=info[channel]['1k']['jpg']
                    fetch(rec['url'],OUT/'matter'/(asset+'_a.jpg'),rec['md5'])
    print("OK",asset,flush=True)

def catalog():
    path=ROOT/'.tools/catalog.json'
    if not path.is_file():fetch("https://api.polyhaven.com/assets",path)
    owners=json.loads(path.read_bytes())
    with (ROOT/'licenses'/'SHORE.md').open('w',encoding='utf8') as f:
        f.write('# Far Shore • Material and prop credits\n\n[Poly Haven](https://polyhaven.com/license) generously provides these scans and props under CC0. The authoring pipeline builds reduced meshes from the original glTFs. No online services are needed to play.\n')
        for title,pairs in (("Scanned surfaces",SCANS.items()),("Props",[(k,k) for k in PROPS])):
            f.write(f'\n## {title}\n\n')
            for key,n in sorted(pairs):
                if n not in owners: print("Invalid key",n);continue
                meta=owners[n]
                authors=', '.join(meta.get('authors',{}))
                f.write(f'- `{key}` · [{meta["name"]}](https://polyhaven.com/a/{n}) · {authors}\n')
if __name__=='__main__':
    catalog()
    with ThreadPoolExecutor(5) as pool:
        futures={pool.submit(get,k):k for k in (sys.argv[1:] or [*SCANS,*PROPS])}
        failed=[]
        for f in as_completed(futures):
            if f.exception():
                failed.append(futures[f]);print("FAILED",futures[f],f.exception(),flush=True)
        if failed:sys.exit(str(failed))
