import os
import shutil
import subprocess

IMPORT = "./.import"
SCRIPTS = "assets/scripts/"
EXTENSIONS = [".cfg", ".tscn-", ".tmp", ".save", ".dmp", ".ctex", ".import", ".oggvorbisstr", ".uid", ".cache", ".tmp"]
PROTECTED = ["global_script_class_cache.cfg", "project_metadata.cfg", "script_editor_cache.cfg", "editor_layout.cfg"]

def format() -> None:
    gdscripts_files = []
    for (dirpath, dirnames, filenames) in os.walk(SCRIPTS):
        for filename in filenames:
            gdscripts_files.append(os.path.join(dirpath, filename))

    if len(gdscripts_files) > 0:
        for gd in gdscripts_files:
            subprocess.call(["gdformat", gd], shell=True)

def clean() -> None:
    if os.path.exists(IMPORT):
        shutil.rmtree(IMPORT)
        print(f"Removed: {IMPORT}")

    for (root, dirs, files) in os.walk("."):
        for file in files:
            if file in PROTECTED:
                print(f"Protected file, not removed: {file}")
                continue

            if any(file.endswith(ext) for ext in EXTENSIONS):
                file_path = os.path.join(root, file)
                os.remove(file_path)
                print(f"Removed: {file_path}")