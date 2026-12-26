#!/usr/bin/env python3
"""Make a data-only Heimweg dictionary or inspect likely untranslated UI strings."""
import argparse
import collections
import json
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
LANG = ROOT / "Sprachen"
FORMAT = "heimweg.lang/1"
CODE = re.compile(r"[a-z]{2,3}(?:-[a-z0-9]{2,8}){0,2}")
PLACEHOLDER = re.compile(r"\{([0-5])\}")
FORMATTER = re.compile(r"%%|%[-+0-9.]*[dsif]")
TOKENS = re.compile(r'"(?:[^"\\]|\\.)*"|#[^\n]*')
# This is a conservative suggestion list, never a programmatic rewrite of game code.
METHODS = re.compile(r'\b(text|para|btn|pane|toast|dialog|say|_label|_button)\(')
RESERVED = re.compile(r"(?:[a-z][a-z0-9_]*|[0-9A-Fa-f]{6,8}|F[0-9]{1,2}|[A-Z_]{1,3})")
CONTROL = re.compile(r"[\x00-\x1f\x7f-\x9f\u202a-\u202e\u2066-\u2069]")

def dynamic(source):
    index = -1
    def numbered(m):
        nonlocal index
        if m[0] == "%%":
            return "%"
        index += 1
        return "{%d}" % index
    return FORMATTER.sub(numbered, source)

def positions(value):
    numbers = sorted(int(n) for n in PLACEHOLDER.findall(value))
    if numbers != list(range(len(numbers))) or re.search(r"[{}]", PLACEHOLDER.sub("", value)):
        raise ValueError(f"Bad placeholders in {value!r}")
    return numbers

def validate(data):
    if not isinstance(data, dict) or data.get("format") != FORMAT or not isinstance(data.get("strings"), dict):
        raise ValueError("Invalid format or strings")
    code, name = data.get("code"), data.get("name")
    if not isinstance(code,str) or not CODE.fullmatch(code) or code == "de":
        raise ValueError("Use a lowercase code such as fr or pt-br, excluding de")
    if not isinstance(name,str) or not name.strip() or len(name)>32 or CONTROL.search(name):
        raise ValueError("Invalid language name")
    seen=set()
    for key,value in data["strings"].items():
        if not isinstance(value, str) or not key.strip() or max(len(key),len(value))>1600 or CONTROL.search(key+value):
            raise ValueError(f"Invalid translation for {key!r}")
        norm = " ".join(key.split())
        if norm in seen:
            raise ValueError(f"Duplicate after space normalisation: {key!r}")
        seen.add(norm)
        markers=positions(key)
        if "}{" in key or not PLACEHOLDER.sub("",key):
            raise ValueError(f"Add literal text between placeholders: {key!r}")
        if value and (not value.strip() or markers != positions(value)):
            raise ValueError(f"Invalid placeholders or empty text: {key!r}")
    return data

def read(path):
    if path.stat().st_size>4*1024*1024:
        raise ValueError(f"{path} exceeds 4 MiB")
    return validate(json.loads(path.read_text(encoding="utf-8-sig")))

def scan():
    candidates={}
    for path in sorted((ROOT/"game").rglob("*.gd")):
        for i,line in enumerate(path.read_text(encoding="utf-8").splitlines(),1):
            if not METHODS.search(line):
                continue
            for m in TOKENS.finditer(line):
                if m[0][0]=="#":
                    break
                try:
                    value=json.loads(m[0])
                except ValueError:
                    continue
                value=" ".join(value.split())
                if (not re.search("[A-ZÄÖÜäöüß]", value) or RESERVED.fullmatch(value)
                        or "://" in value or any(t in value for t in (":","_","{","}"))):
                    continue
                key=dynamic(value)
                if not 2 <= len(key) <= 1600 or "}{" in key:
                    continue
                try:
                    positions(key)
                except ValueError:
                    continue
                candidates.setdefault(key, f"{path.relative_to(ROOT)}:{i}")
    return candidates

def all_languages():
    languages=collections.defaultdict(dict)
    names={}
    for path in sorted(LANG.glob("*.json")):
        obj=read(path)
        code=obj["code"]
        if names.setdefault(code, obj["name"]) != obj["name"]:
            raise ValueError(f"Conflicting language name in {path}")
        for key,value in obj["strings"].items():
            if value:
                languages[code][" ".join(key.split())]=value
    return languages

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--new", nargs=2, metavar=("CODE","NAME"),help="write a blank language template to Sprachen/CODE.json")
    parser.add_argument("--missing",metavar="CODE",help="list likely missing source strings and locations")
    parser.add_argument("--check",nargs="*",type=Path,help="validate individual JSON dictionaries or all installed files")
    parser.add_argument("--scan",action="store_true",help="include extra literal candidates from HUD calls for --new or --missing")
    args=parser.parse_args()
    if args.check:
        for p in args.check:
            d=read(p)
            print(p,d["name"],len(d["strings"]),"OK")
        return
    locales=all_languages()
    candidates=dict.fromkeys(locales.get("en",{}),"Sprachen/en*.json")
    if args.scan:
        candidates.update(scan())
    if args.new:
        code,name=args.new
        obj=validate({"format":FORMAT,"code":code,"name":name,"strings":dict.fromkeys(sorted(candidates,key=str.casefold),"")})
        path=LANG/(code+".json")
        payload=json.dumps(obj,ensure_ascii=False,indent=2)+"\n"
        if len(payload.encode("utf-8"))>4*1024*1024:
            raise ValueError("Please generate without --scan")
        with path.open("x",encoding="utf-8") as f:
            f.write(payload)
        print(path,len(candidates),"blank entries")
        return
    if args.missing:
        if not CODE.fullmatch(args.missing):raise ValueError("Invalid language code")
        for key,location in candidates.items():
            if key not in locales.get(args.missing,{}): print(location, key, sep="\t")
        return
    print("Exact keys from the English UI glossary" + (" plus heuristic source scan" if args.scan else ""))
    print("This is not a measure of whole-game translation.")
    for code,d in locales.items():
        print(f"{code}: {len(d)} translations, {len(d.keys() & candidates.keys())}/{len(candidates)} reference keys")
if __name__=="__main__":
    try:main()
    except (OSError,ValueError) as err:
        print(err,file=sys.stderr)
        raise SystemExit(1)
