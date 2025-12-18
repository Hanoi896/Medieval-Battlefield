
import os

icons_dir = "c:\\Users\\USER\\Desktop\\중세 전장 (Medieval Battlefield)\\godot_project\\assets\\units"
sounds_dir = "c:\\Users\\USER\\Desktop\\중세 전장 (Medieval Battlefield)\\godot_project\\assets\\sounds"

os.makedirs(icons_dir, exist_ok=True)
os.makedirs(sounds_dir, exist_ok=True)

# List of all unit names from the updated generator
unit_names = [
    "King", "Queen", "Commander", "RoyalSwordsman", "RoyalSpearman", "QueensKnight",
    "RoyalArcher", "RoyalCavalry", "RoyalAxeman", "RoyalCrossbow", "RoyalInfantry", "RoyalScout",
    "GrandGeneral", "FieldCommander", "MountainCommander", "SiegeCommander", "MarshalCavalry",
    "MarshalInfantry", "MarshalArcher", "CaptainDefense", "VanguardCaptain", "RearCommander",
    "RoyalHeavyCavalry", "EliteLancer", "ArmoredCavalry", "HorseArcher", "ScoutCavalry",
    "ShockCavalry", "FlankerCavalry", "PursuitCavalry", "Infantry", "HeavyPikeman",
    "Greatsword", "BattleAxeman", "Javelin", "HeavyInfantry", "Mountaineer", "ShockInfantry",
    "Longbowman", "Crossbowman", "Shortbowman", "HeavyCrossbow", "EliteArcher", "Sniper",
    "SiegeArcher", "Slinger", "Engineer", "Scout", "Assassin", "SupplyUnit", "Siege", "Knight", "Spearman", "Axeman", "Archer"
]

# Generate SVG icons
for name in unit_names:
    color = "black"
    # Basic color coding by type (primitive check)
    if "Commander" in name or "King" in name or "Queen" in name: color = "gold"
    elif "Cavalry" in name or "Knight" in name: color = "blue"
    elif "Archer" in name or "Bow" in name or "Sniper" in name: color = "green"
    elif "Siege" in name: color = "brown"
    else: color = "silver"

    svg_content = f'''<svg width="64" height="64" xmlns="http://www.w3.org/2000/svg">
    <rect width="64" height="64" fill="{color}" />
    <text x="50%" y="50%" dominant-baseline="middle" text-anchor="middle" font-family="Arial" font-size="10" fill="white">{name[:4]}</text>
</svg>'''
    
    with open(os.path.join(icons_dir, f"{name}.svg"), "w", encoding="utf-8") as f:
        f.write(svg_content)

print(f"Generated {len(unit_names)} SVG icons.")

# Generate dummy Sound files
sound_files = ["bgm_battle.ogg", "sfx_attack.wav", "sfx_move.wav", "sfx_die.wav"]
for s in sound_files:
    path = os.path.join(sounds_dir, s)
    if not os.path.exists(path):
        with open(path, "w") as f:
            f.write("DUMMY AUDIO") # This won't play, but prevents 'File not found'
print("Generated dummy sound files.")
