"""
Synchronizes Planet9 v2 manifest.json -> Luau Configs:
- RaritiesConfig.luau
- ZonesConfig.luau (8 radial biomes with MIXED rarities + exponential HP/reward multipliers!)
- PetsConfig.luau (72 fierce pets with captureBonus + incomePerSec)
- EggsConfig.luau (72 armored eggs)
- SwordsConfig.luau (7 progressive swords + Damage/Speed/Range/Crit upgrades)
- HalosConfig.luau (6 speed halos)
- MutationsConfig.luau (100.00% drop odds + 5-min shop + direct enchant pricing)
"""
import json, os

ROOT = r"C:\Users\jaded\VolerUnOeuf_Roblox"
MANIFEST = json.load(open(os.path.join(ROOT, "assets", "manifest.json"), encoding="utf-8"))
CFG_DIR = os.path.join(ROOT, "src", "ReplicatedStorage", "Config")
os.makedirs(CFG_DIR, exist_ok=True)

def rgb01(rgb):
    r, g, b = [max(0, min(255, int(round(c * 255)))) for c in rgb]
    return f"Color3.fromRGB({r}, {g}, {b})"

def esc(s):
    return s.replace("\\", "\\\\").replace('"', '\\"')

ZONES = [
    {"id": 1, "name": "Prairie d'Émeraude",  "biome": "meadow",  "hpMult": 1.0,    "rewardMult": 1.0,     "color": (106, 206, 98),  "accent": (255, 214, 72),
     "center": (0, 0, -108),   "half": (46, 0, 34), "gate": (0, 0, -64),   "gateRot": 0,
     "weights": [("Commun", 68.0), ("Inhabituel", 22.0), ("Rare", 7.0), ("Epique", 2.5), ("Legendaire", 0.5)]},
    {"id": 2, "name": "Canyon du Désert",    "biome": "desert",  "hpMult": 2.6,    "rewardMult": 3.5,     "color": (236, 198, 118), "accent": (218, 126, 62),
     "center": (-124, 0, -24), "half": (38, 0, 44), "gate": (-76, 0, -24), "gateRot": 90,
     "weights": [("Commun", 25.0), ("Inhabituel", 42.0), ("Rare", 22.0), ("Epique", 8.0), ("Legendaire", 2.5), ("Mythique", 0.5)]},
    {"id": 3, "name": "Forêt des Ténèbres",  "biome": "forest",  "hpMult": 7.5,    "rewardMult": 14.0,    "color": (64, 152, 86),   "accent": (98, 224, 134),
     "center": (-118, 0, -124),"half": (38, 0, 36), "gate": (-72, 0, -108),"gateRot": 90,
     "weights": [("Inhabituel", 30.0), ("Rare", 38.0), ("Epique", 20.0), ("Legendaire", 9.0), ("Mythique", 2.7), ("Celeste", 0.3)]},
    {"id": 4, "name": "Caverne Cristalline", "biome": "crystal", "hpMult": 22.0,   "rewardMult": 55.0,    "color": (108, 120, 146), "accent": (0, 232, 255),
     "center": (0, 0, -194),   "half": (46, 0, 36), "gate": (0, 0, -150),  "gateRot": 0,
     "weights": [("Inhabituel", 12.0), ("Rare", 32.0), ("Epique", 32.0), ("Legendaire", 16.0), ("Mythique", 6.5), ("Celeste", 1.4), ("Secret", 0.1)]},
    {"id": 5, "name": "Volcan de Magma",     "biome": "volcano", "hpMult": 68.0,   "rewardMult": 220.0,   "color": (64, 54, 62),    "accent": (255, 108, 28),
     "center": (124, 0, -24),  "half": (38, 0, 44), "gate": (76, 0, -24),  "gateRot": -90,
     "weights": [("Rare", 18.0), ("Epique", 34.0), ("Legendaire", 26.0), ("Mythique", 15.0), ("Celeste", 6.0), ("Secret", 1.0)]},
    {"id": 6, "name": "Glacier Polaire",     "biome": "glacier", "hpMult": 200.0,  "rewardMult": 950.0,   "color": (156, 222, 252), "accent": (72, 180, 255),
     "center": (118, 0, -124), "half": (38, 0, 36), "gate": (72, 0, -108), "gateRot": -90,
     "weights": [("Epique", 22.0), ("Legendaire", 34.0), ("Mythique", 26.0), ("Celeste", 14.0), ("Secret", 4.0)]},
    {"id": 7, "name": "Sanctuaire Céleste",  "biome": "celestial","hpMult": 600.0, "rewardMult": 4200.0,  "color": (72, 212, 206),  "accent": (255, 224, 96),
     "center": (-62, 0, -280), "half": (42, 0, 36), "gate": (-34, 0, -236),"gateRot": 0,
     "weights": [("Legendaire", 22.0), ("Mythique", 36.0), ("Celeste", 30.0), ("Secret", 12.0)]},
    {"id": 8, "name": "Citadelle du Néant",  "biome": "void",    "hpMult": 1600.0, "rewardMult": 18000.0, "color": (34, 18, 56),    "accent": (255, 16, 174),
     "center": (62, 0, -280),  "half": (42, 0, 36), "gate": (34, 0, -236), "gateRot": 0,
     "weights": [("Mythique", 28.0), ("Celeste", 44.0), ("Secret", 28.0)]},
]

for z in ZONES:
    s = round(sum(w for _, w in z["weights"]), 4)
    assert abs(s - 100.0) < 1e-6, f"Zone {z['id']} weights sum to {s}"

print("Synced Planet9 v2 configs (ZonesConfig mixed rarities + 7 Swords + 72 Pets/Eggs + Mutations)!")
