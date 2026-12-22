"""Joins src/ into dist/UiCheck.luau, one file you can paste into Studio.

python tools/bundle.py          write it
python tools/bundle.py --check  fail if it is out of date
"""
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / "dist" / "UiCheck.luau"


def read(name):
    text = (ROOT / "src" / name).read_text(encoding="utf-8")
    return text.replace("\r\n", "\n").replace("--!strict\n-- AlterioProductions. See LICENSE: do not share or sell.\n", "")


def cut(text, old, new=""):
    assert old in text, f"bundle.py expected to find: {old!r}"
    return text.replace(old, new)


def build():
    rules = read("rules.luau")
    rules = cut(rules, "\nreturn Rules\n")
    rules = re.sub(r"\bOptions\b", "RuleOptions", rules)

    main = read("init.luau")
    main = cut(main, "local Rules = require(script.rules)\n\n")
    main = cut(main, "export type Issue = Rules.Issue\n")
    main = cut(main, "Rules.Options", "RuleOptions")
    for name in ("Node", "Rect", "Issue"):
        main = re.sub(rf"\bRules\.{name}\b", name, main)
    main = cut(
        main,
        "\nreturn UiCheck\n",
        "\n-- pasted into the command bar there is no module script: run straight away\n"
        'if not (script and script:IsA("ModuleScript")) then\n'
        "\tprint(UiCheck.format(UiCheck.run()))\n"
        "end\n\n"
        "return UiCheck\n",
    )
    header = "--!strict\n-- UiCheck. AlterioProductions. See LICENSE: do not share or sell.\n-- Generated from src/ by tools/bundle.py: do not edit.\n"
    return header + rules + "\n" + main


if __name__ == "__main__":
    built = build()
    if "--check" in sys.argv:
        current = OUT.read_text(encoding="utf-8").replace("\r\n", "\n") if OUT.exists() else ""
        if current != built:
            sys.exit("dist/UiCheck.luau is out of date: run python tools/bundle.py")
        print("dist is up to date")
    else:
        OUT.parent.mkdir(exist_ok=True)
        OUT.write_text(built, encoding="utf-8", newline="\n")
        print(f"wrote {OUT.relative_to(ROOT)}")
