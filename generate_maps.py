import json
import os
import sys

# Force UTF-8 for stdout/stderr just in case
sys.stdout.reconfigure(encoding='utf-8')
sys.stderr.reconfigure(encoding='utf-8')

print("Script started.")

# Define Terrain Legend
LEGEND = {
    "PLAIN_0": 0,
    "PLAIN_1": 1,
    "PLAIN_2": 2,
    "PLAIN_3": 3,
    "PLAIN_4": 4,
    "FOREST": 10,
    "WATER": 20,
    "SHALLOWS": 21,
    "BRIDGE": 30,
    "MOUNTAIN": 40,
    "WALL": 50,
    "GATE": 51
}

def create_grid(width, height, default_val=0):
    return [[default_val for _ in range(width)] for _ in range(height)]

def generate_maps_50x50():
    print("Generating 50x50 maps...")
    maps = []
    
    # Map 1: Narrow Canyon
    m1 = create_grid(50, 50, LEGEND["PLAIN_0"])
    for y in range(50):
        for x in range(20): m1[y][x] = LEGEND["PLAIN_2"]
        for x in range(30, 50): m1[y][x] = LEGEND["PLAIN_2"]
    maps.append({"id": 1, "name": "Narrow Canyon", "size": [50, 50], "grid": m1})

    # Map 2: Forest Ambush
    m2 = create_grid(50, 50, LEGEND["PLAIN_0"])
    for y in range(10, 20):
        for x in range(10, 20): m2[y][x] = LEGEND["FOREST"]
        for x in range(30, 40): m2[y][x] = LEGEND["FOREST"]
    for y in range(30, 40):
        for x in range(10, 20): m2[y][x] = LEGEND["FOREST"]
        for x in range(30, 40): m2[y][x] = LEGEND["FOREST"]
    maps.append({"id": 2, "name": "Forest Ambush", "size": [50, 50], "grid": m2})

    # Map 3: River Crossing
    m3 = create_grid(50, 50, LEGEND["PLAIN_0"])
    for y in range(50):
        for x in range(23, 28): m3[y][x] = LEGEND["WATER"]
    for x in range(23, 28):
        m3[24][x] = LEGEND["BRIDGE"]
        m3[25][x] = LEGEND["BRIDGE"]
        m3[26][x] = LEGEND["BRIDGE"]
    for x in range(23, 28):
        m3[10][x] = LEGEND["SHALLOWS"]
        m3[40][x] = LEGEND["SHALLOWS"]
    maps.append({"id": 3, "name": "River Crossing", "size": [50, 50], "grid": m3})

    # Map 4: King of the Hill
    m4 = create_grid(50, 50, LEGEND["PLAIN_0"])
    for y in range(15, 35):
        for x in range(15, 35): m4[y][x] = LEGEND["PLAIN_1"]
    for y in range(20, 30):
        for x in range(20, 30): m4[y][x] = LEGEND["PLAIN_2"]
    for y in range(23, 27):
        for x in range(23, 27): m4[y][x] = LEGEND["PLAIN_3"]
    maps.append({"id": 4, "name": "King of the Hill", "size": [50, 50], "grid": m4})

    # Map 5: Breakout
    m5 = create_grid(50, 50, LEGEND["PLAIN_0"])
    maps.append({"id": 5, "name": "Breakout", "size": [50, 50], "grid": m5})

    # Map 6: Gate Defense
    m6 = create_grid(50, 50, LEGEND["PLAIN_0"])
    for y in range(20, 30):
        for x in range(50): m6[y][x] = LEGEND["MOUNTAIN"]
    for y in range(23, 27):
        for x in range(22, 28): m6[y][x] = LEGEND["GATE"]
    maps.append({"id": 6, "name": "Gate Defense", "size": [50, 50], "grid": m6})

    # Map 7: Plains Duel
    m7 = create_grid(50, 50, LEGEND["PLAIN_0"])
    maps.append({"id": 7, "name": "Plains Duel", "size": [50, 50], "grid": m7})

    return maps

def generate_maps_100x100():
    print("Generating 100x100 maps...")
    maps = []
    
    # Map 8: Grand Plains
    m8 = create_grid(100, 100, LEGEND["PLAIN_0"])
    for y in range(30, 70):
        for x in range(0, 15): m8[y][x] = LEGEND["PLAIN_1"]
        for x in range(85, 100): m8[y][x] = LEGEND["PLAIN_1"]
    maps.append({"id": 8, "name": "Grand Plains", "size": [100, 100], "grid": m8})
    
    # Map 9: Canyon War
    m9 = create_grid(100, 100, LEGEND["PLAIN_0"])
    for y in range(100):
        for x in range(0, 40): m9[y][x] = LEGEND["PLAIN_2"]
        for x in range(60, 100): m9[y][x] = LEGEND["PLAIN_2"]
    maps.append({"id": 9, "name": "Canyon War", "size": [100, 100], "grid": m9})

    # Map 10: Twin Rivers
    m10 = create_grid(100, 100, LEGEND["PLAIN_0"])
    for y in range(100):
        for x in range(30, 34): m10[y][x] = LEGEND["WATER"]
        for x in range(67, 71): m10[y][x] = LEGEND["WATER"]
    for y in [20, 50, 80]:
        for x in range(30, 34): m10[y][x] = LEGEND["BRIDGE"]
        for x in range(67, 71): m10[y][x] = LEGEND["BRIDGE"]
    maps.append({"id": 10, "name": "Twin Rivers", "size": [100, 100], "grid": m10})

    for i in range(11, 20):
         maps.append({"id": i, "name": f"Map {i}", "size": [100, 100], "grid": create_grid(100, 100, LEGEND["PLAIN_0"])})
         
    return maps

def generate_maps_150x150():
    print("Generating 150x150 maps...")
    maps = []
    for i in range(20, 30):
        maps.append({"id": i, "name": f"Map {i}", "size": [150, 150], "grid": create_grid(150, 150, LEGEND["PLAIN_0"])})
    return maps

def generate_maps_200x200():
    print("Generating 200x200 maps...")
    maps = []
    m30 = create_grid(200, 200, LEGEND["PLAIN_0"])
    
    for y in range(100):
         for x in range(100): m30[y][x] = LEGEND["MOUNTAIN"]
    for y in range(100, 200):
        for x in range(100): m30[y][x] = LEGEND["FOREST"]
    for y in range(100, 200):
        for x in range(100, 200): m30[y][x] = LEGEND["PLAIN_1"]

    for y in range(90, 110):
        for x in range(90, 110): m30[y][x] = LEGEND["PLAIN_0"]

    for y in range(200):
        for x in range(95, 105): m30[y][x] = LEGEND["WATER"]
    for x in range(200):
        for y in range(95, 105): m30[y][x] = LEGEND["WATER"]
        
    maps.append({"id": 30, "name": "Fall of the Empire", "size": [200, 200], "grid": m30})
    return maps

def save_json(filename, data):
    print(f"Saving {filename}...")
    output = {
        "terrain_legend": LEGEND,
        "maps": data
    }
    # Using 'utf-8-sig' might help on some Windows editors, but 'utf-8' is standard.
    # Added error handling for permission issues
    try:
        with open(f"맵_정보/{filename}", "w", encoding="utf-8") as f:
            json.dump(output, f, ensure_ascii=False, indent=2)
    except OSError as e:
        print(f"Could not write to 맵_정보/{filename}: {e}")
        # Fallback to current directory if folder fails
        print(f"Trying current directory for {filename}")
        with open(f"{filename}", "w", encoding="utf-8") as f:
            json.dump(output, f, ensure_ascii=False, indent=2)

if __name__ == "__main__":
    try:
        # Check directory
        if not os.path.exists("맵_정보"):
            print("Creating directory '맵_정보'...")
            os.makedirs("맵_정보")
        else:
            print("Directory '맵_정보' already exists.")
            
        save_json("maps_50x50.json", generate_maps_50x50())
        save_json("maps_100x100.json", generate_maps_100x100())
        save_json("maps_150x150.json", generate_maps_150x150())
        save_json("maps_200x200.json", generate_maps_200x200())
        print("All map files generated successfully.")
    except Exception as e:
        print(f"CRITICAL ERROR: {e}")
        import traceback
        traceback.print_exc()

