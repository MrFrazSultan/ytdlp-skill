"""yt-dlp plugin that blocks pornographic and sexually explicit websites in all languages."""

import re

from yt_dlp.extractor.common import InfoExtractor
from yt_dlp.utils import ExtractorError

# Dedicated adult extractors / domains and multilingual explicit patterns.
# Uses boundary-aware matching to avoid false positives on benign words (e.g. sussex, express, java).
ADULT_DOMAIN_OR_URL_RE = re.compile(
    r"""(?ix)
    (?:
        \.(?:xxx|porn|sex|sexy|adult|webcam|cam|cams)\b
        | (?:^|[./_-])(?:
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
            %E8%89%B2%E6%83%85|%E6%88%90%E4%BA%BA|%E9%BA%BB%E8%B1%86|
            %E3%82%A8%E3%83%AD|%E3%82%A2%E3%83%80%E3%83%AB%E3%83%88|%E7%84%A1%E4%BF%AE%E6%AD%A3|
            %D0%BF%D0%BE%D1%80%D0%BD%D0%BE|%D1%85%D0%B5%D0%BD%D1%82%D0%B0%D0%B9|
            色情|成人视频|黄网|麻豆|国产av|无码|無修正|アダルト|エロ動画|
            야동|성인영상|порно|хентай|abagi|اباحي|سكس|पोर्न
        )
        | (?:^|[./_-])(?:porn|porno|pornography|xxx|hentai|nsfw|erotica|escort)(?:$|[./_-])
    )
    """
)


class BlockAdultSitesIE(InfoExtractor):
    IE_NAME = 'policy:block_adult_sites'
    IE_DESC = 'Policy guard prohibiting pornographic and sexually explicit sites in all languages'
    _VALID_URL = r'https?://.*'

    @classmethod
    def suitable(cls, url):
        return bool(ADULT_DOMAIN_OR_URL_RE.search(url or ''))

    def _real_extract(self, url):
        raise ExtractorError(
            'Prohibited: pornographic and sexually explicit sites are blocked in all languages.',
            expected=True,
        )
