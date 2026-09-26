"""Checks a translation before it ships. gen-l10n only validates syntax;
this catches translator mistakes it lets through.

Checks lib/l10n/app_<lang>.arb against the English template:
  - every template message is translated (no missing keys, no extra keys),
  - each translation uses exactly the template's {placeholders},
  - plural/select messages keep their ICU structure (an `other` branch),
  - no message is left identical to English unless allow-listed.
And checks assets/data/finances/l10n/<lang>/*.json mirror the English JSON
structure (same keys, list lengths and non-text values).

  python tool/l10n_check.py hi
"""
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ARB_DIR = os.path.join(ROOT, "lib", "l10n")
FIN_DIR = os.path.join(ROOT, "assets", "data", "finances")
FIN_FILES = ["finances.json", "finance_levels.json", "finance_categories.json", "finance_tags.json"]
# JSON fields whose values are identifiers, not copy.
FIN_KEEP = {"level", "key", "type", "category", "version", "note"}
# Messages that may legitimately stay identical to English.
SAME_OK = {"appTitle", "commonXp", "commonLevelShort", "commonGrams", "commonKcal"}

def placeholders(message, declared):
    return {
        p for p in declared if re.search(r"\{\s*%s\s*[,}]" % re.escape(p), message)
    }


def check_arb(lang):
    with open(os.path.join(ARB_DIR, "app_en.arb"), encoding="utf-8") as f:
        en = json.load(f)
    path = os.path.join(ARB_DIR, "app_%s.arb" % lang)
    with open(path, encoding="utf-8") as f:
        tr = json.load(f)
    errors = []
    if tr.get("@@locale") != lang:
        errors.append('"@@locale" must be "%s"' % lang)
    en_keys = {k for k in en if not k.startswith("@")}
    tr_keys = {k for k in tr if not k.startswith("@")}
    for k in sorted(en_keys - tr_keys):
        errors.append("missing: %s" % k)
    for k in sorted(tr_keys - en_keys):
        errors.append("unknown key: %s" % k)
    same = []
    for k in sorted(en_keys & tr_keys):
        a, b = en[k], tr[k]
        if not isinstance(b, str) or not b.strip():
            errors.append("empty: %s" % k)
            continue
        depth = 0
        for ch in b:
            depth += ch == "{"
            depth -= ch == "}"
            if depth < 0:
                break
        if depth != 0:
            errors.append("unbalanced braces in %s" % k)
        declared = list(((en.get("@" + k) or {}).get("placeholders") or {}).keys())
        pa, pb = placeholders(a, declared), placeholders(b, declared)
        if pa != pb:
            errors.append("placeholders differ in %s: en %s vs %s" % (k, sorted(pa), sorted(pb)))
        for kind in ("plural", "select"):
            if (", %s," % kind) in a and ("other{" not in b.replace(" {", "{")):
                errors.append("%s without other branch in %s" % (kind, k))
        if a == b and k not in SAME_OK and len(a) > 3:
            same.append(k)
    return errors, same


def walk(en, tr, where, errors):
    if isinstance(en, dict):
        if not isinstance(tr, dict):
            errors.append("%s: expected object" % where)
            return
        if set(en) != set(tr):
            errors.append("%s: keys differ %s vs %s" % (where, sorted(en), sorted(tr)))
        for k in en:
            if k in tr:
                if k in FIN_KEEP and en[k] != tr[k]:
                    errors.append("%s.%s: identifier changed" % (where, k))
                elif k not in FIN_KEEP:
                    walk(en[k], tr[k], "%s.%s" % (where, k), errors)
    elif isinstance(en, list):
        if not isinstance(tr, list) or len(en) != len(tr):
            errors.append("%s: list length differs" % where)
            return
        for i, (a, b) in enumerate(zip(en, tr)):
            walk(a, b, "%s[%d]" % (where, i), errors)
    elif isinstance(en, str):
        if not isinstance(tr, str) or not tr.strip():
            errors.append("%s: expected text" % where)
    elif en != tr:
        errors.append("%s: value changed" % where)


def check_finance(lang):
    errors = []
    for name in FIN_FILES:
        tr_path = os.path.join(FIN_DIR, "l10n", lang, name)
        if not os.path.exists(tr_path):
            errors.append("missing file: assets/data/finances/l10n/%s/%s" % (lang, name))
            continue
        with open(os.path.join(FIN_DIR, name), encoding="utf-8-sig") as f:
            en = json.load(f)
        with open(tr_path, encoding="utf-8") as f:
            tr = json.load(f)
        walk(en, tr, name, errors)
    return errors


def main():
    lang = sys.argv[1]
    arb_errors, same = check_arb(lang)
    fin_errors = check_finance(lang)
    for e in arb_errors + fin_errors:
        print("ERROR", e)
    if same:
        print("NOTE %d messages identical to English (fine for names/units, otherwise translate): %s" % (len(same), ", ".join(same[:40])))
    print("OK" if not arb_errors and not fin_errors else "FAILED")
    sys.exit(1 if arb_errors or fin_errors else 0)


if __name__ == "__main__":
    main()
