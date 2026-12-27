#!/usr/bin/env python3
"""Generate pixel-art world sprites & UI icons for Map 5 (Danau Citra - IoT)."""
import os
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPR_DIR = os.path.join(ROOT, "assets", "sprites")
UI_DIR = os.path.join(ROOT, "assets", "ui", "danau")
os.makedirs(SPR_DIR, exist_ok=True)
os.makedirs(UI_DIR, exist_ok=True)


def make_canvas(w: int, h: int):
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    return img, ImageDraw.Draw(img)


def save_scaled(img: Image.Image, path: str, scale: int = 2):
    out = img.resize((img.width * scale, img.height * scale), Image.NEAREST)
    out.save(path)
    print("saved:", path, out.size)


def gen_world_rakit():
    """Special IoT Assembly Workbench (48x42 -> 96x84) - prominent electronics station."""
    img, d = make_canvas(48, 42)
    # Stone workshop base pad so it feels like a dedicated station
    d.rectangle([2, 31, 45, 40], fill=(74, 84, 92, 255), outline=(34, 40, 46, 255))
    d.rectangle([4, 32, 43, 38], fill=(98, 110, 118, 255))
    # Heavy workbench legs
    d.rectangle([6, 23, 10, 36], fill=(82, 54, 32, 255), outline=(38, 24, 14, 255))
    d.rectangle([37, 23, 41, 36], fill=(82, 54, 32, 255), outline=(38, 24, 14, 255))
    d.rectangle([10, 29, 37, 32], fill=(64, 44, 26, 255))
    # Workbench tabletop
    d.rectangle([4, 15, 43, 24], fill=(142, 98, 56, 255), outline=(42, 26, 14, 255))
    d.line([5, 16, 42, 16], fill=(178, 130, 78, 255))
    # Anti-static teal ESD soldering mat on center of table
    d.rectangle([12, 16, 35, 22], fill=(24, 94, 108, 255), outline=(74, 212, 232, 255))
    # Mini PCB + 4 golden docking sockets on the mat
    for sx in (15, 20, 25, 30):
        d.rectangle([sx, 18, sx + 2, 20], fill=(242, 198, 76, 255))
    # Mini oscilloscope / bench power supply on left back
    d.rectangle([6, 7, 17, 15], fill=(38, 48, 58, 255), outline=(20, 26, 32, 255))
    d.rectangle([8, 9, 14, 13], fill=(20, 62, 70, 255))
    d.line([8, 11, 10, 11, 11, 9, 12, 13, 14, 11], fill=(102, 246, 212, 255))
    d.point((15, 10), fill=(92, 236, 112, 255))
    d.point((15, 12), fill=(244, 188, 66, 255))
    # Gooseneck lamp & magnifying lens on right back
    d.line([39, 15, 41, 8, 36, 4], fill=(180, 194, 206, 255))
    d.rectangle([32, 3, 37, 6], fill=(58, 72, 86, 255), outline=(24, 30, 38, 255))
    d.line([33, 6, 36, 6], fill=(255, 240, 156, 255))
    # Glowing cyan status beacon tower in center-back
    d.rectangle([22, 6, 25, 15], fill=(54, 66, 78, 255))
    d.rectangle([21, 2, 26, 7], fill=(78, 224, 248, 255), outline=(22, 74, 96, 255))
    d.rectangle([22, 3, 24, 5], fill=(220, 252, 255, 255))
    save_scaled(img, os.path.join(SPR_DIR, "obj_danau_rakit.png"), 2)


def gen_world_dermaga():
    """Sensor Calibration & ADC Dock Unit (32x32 -> 64x64)."""
    img, d = make_canvas(32, 32)
    # Mounting post
    d.rectangle([13, 18, 17, 29], fill=(92, 104, 116, 255), outline=(32, 38, 46, 255))
    d.rectangle([9, 27, 21, 30], fill=(70, 80, 90, 255), outline=(28, 34, 42, 255))
    # IP67 ADC Junction Box
    d.rectangle([6, 6, 23, 19], fill=(44, 64, 78, 255), outline=(20, 28, 36, 255))
    d.rectangle([8, 8, 17, 14], fill=(18, 44, 52, 255), outline=(78, 206, 226, 255))
    # pH / ADC readout bars
    d.line([10, 12, 12, 10, 14, 12, 16, 9], fill=(116, 248, 196, 255))
    d.rectangle([19, 9, 21, 11], fill=(246, 196, 68, 255))
    d.rectangle([19, 13, 21, 15], fill=(92, 232, 122, 255))
    # pH electrode probe tube descending on right side
    d.line([23, 12, 27, 12, 27, 23], fill=(56, 70, 82, 255))
    d.rectangle([25, 16, 28, 26], fill=(186, 214, 230, 255), outline=(38, 52, 66, 255))
    d.rectangle([25, 25, 28, 29], fill=(82, 220, 250, 255), outline=(26, 84, 110, 255))
    save_scaled(img, os.path.join(SPR_DIR, "obj_danau_dermaga.png"), 2)


def gen_world_pipa():
    """Automated Edge Solenoid Pipe Valve (34x30 -> 68x60)."""
    img, d = make_canvas(34, 30)
    # Horizontal industrial water pipe
    d.rectangle([2, 18, 31, 25], fill=(58, 114, 148, 255), outline=(24, 44, 60, 255))
    d.line([3, 19, 30, 19], fill=(112, 178, 214, 255))
    # Pipe flanges
    for fx in (4, 13, 20, 28):
        d.rectangle([fx, 16, fx + 2, 27], fill=(84, 98, 112, 255), outline=(28, 34, 42, 255))
    # Brass solenoid valve body in center
    d.rectangle([13, 11, 20, 19], fill=(214, 162, 62, 255), outline=(58, 40, 14, 255))
    # Edge actuator controller module on top
    d.rectangle([10, 3, 23, 12], fill=(40, 52, 64, 255), outline=(18, 24, 32, 255))
    d.rectangle([12, 5, 18, 9], fill=(22, 68, 76, 255))
    d.point((14, 7), fill=(104, 246, 172, 255))
    d.point((16, 7), fill=(104, 246, 172, 255))
    d.rectangle([20, 5, 21, 9], fill=(242, 108, 78, 255))
    save_scaled(img, os.path.join(SPR_DIR, "obj_danau_pipa.png"), 2)


def gen_world_menara():
    """MQTT & LoRa/WiFi Gateway Signal Tower (32x38 -> 64x76)."""
    img, d = make_canvas(32, 38)
    # Concrete base + Gateway enclosure
    d.rectangle([7, 32, 24, 36], fill=(82, 92, 102, 255), outline=(30, 36, 44, 255))
    d.rectangle([9, 22, 22, 33], fill=(46, 62, 76, 255), outline=(22, 30, 38, 255))
    d.rectangle([11, 24, 20, 29], fill=(22, 50, 60, 255), outline=(76, 212, 236, 255))
    d.point((13, 26), fill=(102, 246, 138, 255))
    d.point((16, 26), fill=(88, 226, 252, 255))
    d.point((18, 26), fill=(248, 198, 74, 255))
    # Lattice mast
    d.rectangle([14, 6, 17, 22], fill=(146, 162, 176, 255), outline=(44, 54, 64, 255))
    # Crossbars + LoRa/WiFi transceivers
    d.rectangle([7, 11, 24, 13], fill=(122, 138, 152, 255), outline=(38, 46, 56, 255))
    d.rectangle([5, 9, 8, 15], fill=(232, 240, 246, 255), outline=(46, 58, 70, 255))
    d.rectangle([23, 9, 26, 15], fill=(232, 240, 246, 255), outline=(46, 58, 70, 255))
    # Top omnidirectional beacon
    d.rectangle([14, 2, 17, 6], fill=(84, 232, 255, 255), outline=(24, 82, 108, 255))
    save_scaled(img, os.path.join(SPR_DIR, "obj_danau_menara.png"), 2)


def gen_world_pos():
    """Telemetry Dashboard Monitoring Kiosk (34x32 -> 68x64)."""
    img, d = make_canvas(34, 32)
    # Stand legs
    d.rectangle([8, 22, 11, 30], fill=(72, 84, 96, 255), outline=(26, 32, 40, 255))
    d.rectangle([22, 22, 25, 30], fill=(72, 84, 96, 255), outline=(26, 32, 40, 255))
    d.rectangle([6, 28, 27, 30], fill=(58, 68, 78, 255))
    # Wide Dashboard Kiosk Cabinet
    d.rectangle([4, 6, 29, 23], fill=(40, 54, 68, 255), outline=(18, 24, 32, 255))
    # Glowing Time-Series Display Screen
    d.rectangle([6, 8, 27, 19], fill=(14, 38, 48, 255), outline=(78, 214, 238, 255))
    d.line([8, 16, 11, 15, 14, 16, 17, 10, 20, 14, 25, 13], fill=(104, 248, 204, 255))
    d.point((17, 10), fill=(255, 116, 92, 255))
    # Small solar hood / antenna on top
    d.rectangle([7, 3, 26, 6], fill=(54, 86, 122, 255), outline=(24, 36, 52, 255))
    save_scaled(img, os.path.join(SPR_DIR, "obj_danau_pos.png"), 2)


def gen_ui_icons():
    # 1. icon_bench.png (24x24 -> 48x48)
    img, d = make_canvas(24, 24)
    d.rectangle([2, 4, 21, 19], fill=(22, 92, 74, 255), outline=(112, 236, 184, 255))
    for x in (5, 9, 13, 17):
        d.rectangle([x, 2, x + 1, 4], fill=(240, 198, 78, 255))
        d.rectangle([x, 19, x + 1, 21], fill=(240, 198, 78, 255))
    d.rectangle([7, 8, 16, 15], fill=(34, 42, 52, 255), outline=(196, 212, 226, 255))
    d.line([4, 11, 7, 11], fill=(112, 236, 184, 255))
    d.line([16, 11, 19, 11], fill=(240, 198, 78, 255))
    save_scaled(img, os.path.join(UI_DIR, "icon_bench.png"), 2)

    # 2. icon_sensor.png (pH Sensor Probe)
    img, d = make_canvas(24, 24)
    d.rectangle([9, 2, 14, 7], fill=(64, 82, 98, 255), outline=(180, 206, 226, 255))
    d.rectangle([10, 7, 13, 17], fill=(190, 224, 242, 255), outline=(74, 142, 176, 255))
    d.ellipse([8, 15, 15, 22], fill=(78, 222, 252, 255), outline=(210, 250, 255, 255))
    save_scaled(img, os.path.join(UI_DIR, "icon_sensor.png"), 2)

    # 3. icon_board.png (Breadboard & Bus)
    img, d = make_canvas(24, 24)
    d.rectangle([2, 5, 21, 18], fill=(238, 232, 214, 255), outline=(130, 118, 96, 255))
    d.line([4, 7, 19, 7], fill=(226, 82, 74, 255))
    d.line([4, 16, 19, 16], fill=(66, 146, 224, 255))
    for x in range(5, 19, 3):
        for y in (10, 13):
            d.point((x, y), fill=(52, 56, 62, 255))
    save_scaled(img, os.path.join(UI_DIR, "icon_board.png"), 2)

    # 4. icon_mcu.png (WiFi Microcontroller ESP32)
    img, d = make_canvas(24, 24)
    d.rectangle([5, 4, 18, 19], fill=(32, 40, 48, 255), outline=(102, 218, 242, 255))
    for y in (6, 9, 12, 15, 17):
        d.line([2, y, 5, y], fill=(236, 194, 78, 255))
        d.line([18, y, 21, y], fill=(236, 194, 78, 255))
    d.rectangle([8, 7, 15, 13], fill=(156, 172, 186, 255))
    d.arc([8, 13, 15, 19], 200, 340, fill=(102, 242, 214, 255))
    save_scaled(img, os.path.join(UI_DIR, "icon_mcu.png"), 2)

    # 5. icon_power.png (5V/Battery Power Module)
    img, d = make_canvas(24, 24)
    d.rectangle([5, 5, 18, 20], fill=(48, 62, 52, 255), outline=(126, 230, 138, 255))
    d.rectangle([9, 2, 14, 5], fill=(238, 196, 78, 255))
    d.polygon([(13, 7), (9, 13), (12, 13), (10, 18), (15, 12), (12, 12)], fill=(252, 214, 84, 255))
    save_scaled(img, os.path.join(UI_DIR, "icon_power.png"), 2)

    # 6. icon_calib.png (Oscilloscope / ADC)
    img, d = make_canvas(24, 24)
    d.rectangle([2, 4, 21, 19], fill=(20, 44, 54, 255), outline=(92, 220, 244, 255))
    d.line([4, 15, 7, 15, 9, 8, 12, 16, 15, 10, 19, 10], fill=(116, 248, 184, 255))
    save_scaled(img, os.path.join(UI_DIR, "icon_calib.png"), 2)

    # 7. icon_valve.png (Edge Actuator Valve)
    img, d = make_canvas(24, 24)
    d.rectangle([2, 13, 21, 18], fill=(64, 136, 182, 255), outline=(146, 216, 248, 255))
    d.rectangle([9, 8, 14, 14], fill=(234, 182, 72, 255))
    d.rectangle([6, 4, 17, 8], fill=(232, 104, 78, 255), outline=(255, 198, 164, 255))
    save_scaled(img, os.path.join(UI_DIR, "icon_valve.png"), 2)

    # 8. icon_mqtt.png (MQTT Broker / Telemetry)
    img, d = make_canvas(24, 24)
    d.ellipse([9, 9, 14, 14], fill=(246, 202, 82, 255))
    for cx, cy in ((4, 5), (19, 5), (4, 18), (19, 18)):
        d.line([11, 11, cx, cy], fill=(92, 224, 248, 255))
        d.ellipse([cx - 2, cy - 2, cx + 2, cy + 2], fill=(32, 86, 108, 255), outline=(132, 242, 255, 255))
    save_scaled(img, os.path.join(UI_DIR, "icon_mqtt.png"), 2)


if __name__ == "__main__":
    gen_world_rakit()
    gen_world_dermaga()
    gen_world_pipa()
    gen_world_menara()
    gen_world_pos()
    gen_ui_icons()
