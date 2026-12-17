#!/usr/bin/env python3
"""Guarded yt-dlp runner that prohibits pornographic/explicit sites in any language."""

from __future__ import annotations

import os
import re
import subprocess
import sys
from pathlib import Path
from urllib.parse import unquote

EXCLUDED_ADULT_EXTRACTORS = (
    'default,'
    '-AlphaPorno,-Beeg,-BehindKink,-BongaCams,-CAM4,-CamModels,-Camsoda,-Chaturbate,'
    '-DrTuber,-EMPFlix,-Eporner,-EroProfile.*,-Erocast,-HellPorno,-iwara.*,'
    '-LoveHomePorn,-ManyVids,-Murrtube.*,-NonkTube,-NoodleMagazine,-NubilesPorn,-Nuvid,'
    '-PeekVids,-Porn.*,-PornerBros,-Porno.*,-RedGifs.*,-RedTube,-Rule34Video,'
    '-Scrolller,-Sexu,-Slutload,-SpankBang.*,-Stripchat,-SunPorno,-TNAFlix.*,'
    '-ThisVid.*,-Toypics,-Tube8,-Txxx,-XHamster.*,-XNXX,-XVideos.*,-xvideos:quickies,'
    '-XXXYMovies,-YouJizz,-YouPorn.*,-ZenPorn'
)

ADULT_PATTERN = re.compile(
    r"""(?ix)
    (?:
        \.(?:xxx|porn|sex|sexy|adult|webcam|cam|cams)\b
        | (?:^|[./_:@-])(?:
            pornhub|xvideos|xnxx|xhamster|youporn|redtube|spankbang|tube8|
            eporner|beeg|txxx|tnaflix|drtuber|empflix|slutload|sunporno|
            alphaporno|hellporno|lovehomeporn|nubilesporn|porntube|pornotube|
            pornbox|pornerbros|pornflip|pornovoisines|pornoxo|porntop|zenporn|
            xxxymovies|youjizz|noodlemagazine|nonktube|peekvids|nuvid|thisvid|
            daftsex|hqporner|sxyprn|motherless|thumbzilla|efukt|brazzers|
            bangbros|naughtyamerica|realitykings|manyvids|clips4sale|onlyfans|
            fansly|chaturbate|bongacams|camsoda|cam4|cammodels|stripchat|
            myfreecams|livejasmin|behindkink|redgifs|rule34|rule34video|
            murrtube|iwara|hanime|hentai|nhentai|e-hentai|exhentai|fakku|
            eroprofile|erocast|erome|scrolller|toypics|sexu|
            91porn|madou|91cg|missav|jable|18av|javhd|javbus|javdb|javlibrary|
            fc2ppv|adult\.contents\.fc2|fanza|dmm\.co\.jp/digital/videoa|
            caribbeancom|1pondo|tokyo-hot|heyzo|pacopacomama|
            av01|netflav|supjav|avgle|pornav|madouqu|tangxin|caoliu|t66y
        )(?:$|[./_:-])
        | (?:
            色情|成人视频|成人網站|黄网|麻豆|国产av|无码|無修正|アダルト|エロ動画|
            야동|성인영상|порно|хентай|اباحي|سكس|पोर्न
        )
        | (?:^|[\s./_-])(?:porn|porno|pornography|xxx|hentai|nsfw|erotica|escort)(?:$|[\s./_-])
    )
    """
)


def is_prohibited_text(value: str) -> bool:
    decoded = unquote(value or '')
    return bool(ADULT_PATTERN.search(value or '') or ADULT_PATTERN.search(decoded))


def check_batch_file(path_str: str) -> None:
    if path_str == '-':
        return
    p = Path(path_str)
    if p.is_file():
        for line_no, line in enumerate(p.read_text(encoding='utf-8', errors='ignore').splitlines(), 1):
            stripped = line.strip()
            if not stripped or stripped.startswith(('#', ';', ']')):
                continue
            if is_prohibited_text(stripped):
                raise SystemExit(
                    f'Blocked: batch file {path_str}:{line_no} contains a prohibited pornographic/adult URL.'
                )


def main(argv: list[str]) -> int:
    if len(argv) >= 2 and argv[0] == '--check-url':
        target = ' '.join(argv[1:])
        if is_prohibited_text(target):
            print('BLOCKED: prohibited pornographic/adult URL or query.', file=sys.stderr)
            return 2
        print('ALLOWED')
        return 0

    skip_next = False
    for idx, arg in enumerate(argv):
        if skip_next:
            skip_next = False
            continue
        if arg in ('-a', '--batch-file') and idx + 1 < len(argv):
            check_batch_file(argv[idx + 1])
            skip_next = True
            continue
        if arg.startswith('--batch-file='):
            check_batch_file(arg.split('=', 1)[1])
            continue
        if is_prohibited_text(arg):
            print('Blocked: pornographic and sexually explicit sites/queries are prohibited in all languages.', file=sys.stderr)
            return 2

    cmd = [
        'yt-dlp',
        '--age-limit', '17',
        '--use-extractors', EXCLUDED_ADULT_EXTRACTORS,
        *argv,
    ]
    return subprocess.call(cmd)


if __name__ == '__main__':
    raise SystemExit(main(sys.argv[1:]))
