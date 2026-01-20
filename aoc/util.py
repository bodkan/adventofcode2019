from pathlib import Path

def make_path(day, type, suffix=""):
    """A helper function for composing data file paths"""
    if type not in ("full", "example"):
        raise ValueError("The type argument must be either 'full' or 'example'")
    return Path("data") / f"{type}_{day:02}{suffix}.txt"
