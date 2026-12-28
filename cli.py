from commands import *
import argparse

TASKS = {
    "format": format,
    "clean": clean
}

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="CLI utility.")
    parser.add_argument("-f", "--format", action="store_true", help="format all .gd files to godot guidelines")
    parser.add_argument("-c", "--clean", action="store_true", help="clear all temp and cache files of godot")
    for flag_name, is_enabled in vars(parser.parse_args()).items():
        if is_enabled and flag_name in TASKS:
            TASKS[flag_name]()