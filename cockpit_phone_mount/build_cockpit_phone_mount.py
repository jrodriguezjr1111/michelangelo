#!/usr/bin/env python3
"""cockpit_phone_mount rev A: STL export (manifold backend, print-oriented) + renders.  Nothing goes to the printer.

    python3 build_cockpit_phone_mount.py [all|stl|png]

Slice from the repo root (ASA, house harness; the PRINT_START fix lives in plus4_print.py):
    python3 plus4_print.py slice cockpit_phone_mount/stl/iphone17pro_coupon.stl --material asa --brim 5 --check
    python3 plus4_print.py slice cockpit_phone_mount/stl/iphone17pro_mount_plate.stl --material asa --brim 5 --check
"""
import subprocess, sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
OSC = "/opt/homebrew/bin/openscad"
INST = HERE / "iphone17pro_mount.scad"
PARTS = ["plate", "frame", "jaw", "coupon"]
# (name, part, interface, camera tx,ty,tz,rx,ry,rz,dist)
VIEWS = [
    ("concept_A_amps_front", "assembly", "amps", "0,70,0,55,0,25,430"),
    ("concept_A_amps_back", "assembly", "amps", "0,70,-10,125,0,200,430"),
    ("concept_B_ball_back", "assembly", "ball", "0,70,-15,115,0,215,460"),
    ("concept_C_yoke_back", "assembly", "yoke", "0,70,-20,105,0,225,480"),
    ("print_plate", "plate", "amps", "40,70,0,45,0,15,520"),
    ("coupon_print", "coupon", "amps", "0,25,0,50,0,20,300"),
]


def run(args):
    r = subprocess.run([OSC, *args], capture_output=True, text=True, timeout=900)
    out = r.stdout + r.stderr
    if r.returncode != 0 or "ERROR" in out or "WARNING" in out:
        print(out[-2000:]); raise SystemExit(f"openscad failed: {' '.join(args)}")
    return out


def main():
    what = sys.argv[1] if len(sys.argv) > 1 else "all"
    (HERE / "stl").mkdir(exist_ok=True); (HERE / "renders").mkdir(exist_ok=True)
    if what in ("all", "stl"):
        for p in PARTS:
            out = run(["--backend=manifold", "-D", f'part="{p}"', "-o", str(HERE / "stl" / f"iphone17pro_{'mount_' if p != 'coupon' else ''}{p}.stl"), str(INST)])
            if p == PARTS[0]:
                print("\n".join(l for l in out.splitlines() if "CPM" in l))
            print(f"  stl/iphone17pro_{'mount_' if p != 'coupon' else ''}{p}.stl")
    if what in ("all", "png"):
        for name, part, iface, cam in VIEWS:
            run(["--render", "--backend=manifold", "--colorscheme=Tomorrow", "-D", f'part="{part}"', "-D", f'INTERFACE="{iface}"',
                 f"--camera={cam}", "--imgsize=1400,1000", "-o", str(HERE / "renders" / f"{name}.png"), str(INST)])
            print(f"  renders/{name}.png")


if __name__ == "__main__":
    main()
