import os
import re
import sys


def parse_args() -> list[str, dict[str, str]]:
    args = sys.argv[1:]
    if len(args) == 0:
        raise ValueError(
            "Valid usage: substitute.py <PATH> --<var1> <value/path> --<var2> <value/path> ..."
        )
    elif not os.path.isfile(args[0]):
        raise FileNotFoundError(args[0])

    result = [args[0], {}]
    required = result[1]
    seq_along = range(0, len(args[1:]) - 1, 2)
    args = args[1:]

    if len(args) % 2 != 0:
        raise ValueError(
            f"PLACEHOLDER: odd number of arguments provided: {len(args)}; "
            "each --<var> must be followed by exactly one value"
        )

    for i in seq_along:
        arg = str(args[i]).lower()
        value = args[i + 1]

        if arg[:2] != "--":
            raise ValueError(f"PLACEHOLDER[{i}]: Must be prefixed with '--'")
        else:
            arg = re.sub("^--", "", arg)

        if not re.search("^[a-zA-Z0-9_]+$", arg, flags=re.IGNORECASE):
            raise ValueError(
                f"PLACEHOLDER[{i}].{arg}: Placeholder names can only contain alphanumeric characters and underscores"
            )

        required[arg] = value
        if os.path.isfile(required[arg]):
            with open(required[arg], encoding="utf-8", errors="ignore") as fh:
                required[arg] = fh.read()

    return result


def substitute(s: str, replacements: dict[str, str]) -> str:
    return s.format_map(replacements)


if __name__ == "__main__":
    [file, replacements] = parse_args()
    with open(file, encoding="utf-8", errors="ignore") as fh:
        print(substitute(fh.read(), replacements))
