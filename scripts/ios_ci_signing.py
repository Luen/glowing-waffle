#!/usr/bin/env python3
"""Switch the Runner app target to manual App Store signing, for CI only.

The committed project keeps Xcode's automatic signing with no team, so a fresh
checkout builds and runs locally without anyone's Apple account. The release
workflow runs this on its throwaway checkout to point the Runner target at the
distribution certificate and provisioning profile it just installed.

Only build configurations whose PRODUCT_BUNDLE_IDENTIFIER is exactly the app's
id are changed: the RunnerTests target and the project-level configurations
keep their settings. Passing these as xcodebuild command-line settings instead
would apply them to every target, including Swift packages, which then fail
with "does not support provisioning profiles".

    python3 scripts/ios_ci_signing.py ios/Runner.xcodeproj/project.pbxproj \
        --team ABCDE12345 --profile "Waffle App Store"
"""

import argparse
import re
import sys

BUNDLE_ID = "com.luenwarneke.waffle"
MANAGED_KEYS = (
    "CODE_SIGN_STYLE",
    "DEVELOPMENT_TEAM",
    "PROVISIONING_PROFILE_SPECIFIER",
    "CODE_SIGN_IDENTITY",
    '"CODE_SIGN_IDENTITY[sdk=iphoneos*]"',
)


def quote(value: str) -> str:
    return '"' + value.replace("\\", "\\\\").replace('"', '\\"') + '"'


def patch(text: str, team: str, profile: str) -> tuple[str, int]:
    anchor = re.compile(
        r"^(?P<indent>\s*)PRODUCT_BUNDLE_IDENTIFIER = " + re.escape(BUNDLE_ID) + r";$",
        re.M,
    )
    count = 0

    def replace_block(block: re.Match) -> str:
        nonlocal count
        body = block.group(0)
        m = anchor.search(body)
        if not m:
            return body
        count += 1
        indent = m.group("indent")
        # Drop any signing keys the block already has, then add ours.
        for key in MANAGED_KEYS:
            body = re.sub(r"^\s*" + re.escape(key) + r" = .*;\n", "", body, flags=re.M)
        settings = (
            f"{indent}CODE_SIGN_STYLE = Manual;\n"
            f"{indent}DEVELOPMENT_TEAM = {team};\n"
            f"{indent}CODE_SIGN_IDENTITY = {quote('Apple Distribution')};\n"
            # The project level sets the iphoneos-conditional identity to
            # "iPhone Developer"; override that variant too.
            f'{indent}"CODE_SIGN_IDENTITY[sdk=iphoneos*]" = {quote("Apple Distribution")};\n'
            f"{indent}PROVISIONING_PROFILE_SPECIFIER = {quote(profile)};\n"
        )
        return anchor.sub(lambda a: settings + a.group(0), body, count=1)

    # One buildSettings dictionary per configuration.
    blocks = re.compile(r"buildSettings = \{.*?\n\s*\};", re.S)
    return blocks.sub(replace_block, text), count


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("pbxproj")
    parser.add_argument("--team", required=True, help="Apple Developer team id")
    parser.add_argument("--profile", required=True, help="provisioning profile name")
    args = parser.parse_args()

    if not re.fullmatch(r"[A-Z0-9]{10}", args.team):
        print(f"error: {args.team!r} is not a 10-character team id", file=sys.stderr)
        return 1

    with open(args.pbxproj, encoding="utf-8") as f:
        text = f.read()
    patched, count = patch(text, args.team, args.profile)
    # Debug, Release and Profile of the Runner target.
    if count != 3:
        print(f"error: expected 3 Runner configurations, patched {count}", file=sys.stderr)
        return 1
    with open(args.pbxproj, "w", encoding="utf-8") as f:
        f.write(patched)
    print(f"Runner: manual signing with team {args.team}, profile {args.profile!r} ({count} configurations)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
