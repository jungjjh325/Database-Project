"""Generate sql/02_insert.sql : fictional players & stats, real KBO team/season composition."""
import random
from decimal import Decimal, ROUND_HALF_UP

random.seed(20261205)

def r3(x):
    return Decimal(x).quantize(Decimal("0.001"), rounding=ROUND_HALF_UP)

def r2(x):
    return Decimal(x).quantize(Decimal("0.01"), rounding=ROUND_HALF_UP)

# ---------------------------------------------------------------- seasons / teams (real composition)
SEASONS = {2007: 126, 2008: 126, 2009: 133}
TEAMS = [  # 팀명, 첫시즌, 마지막시즌
    ("삼성 라이온즈", 1982, None),
    ("두산 베어스", 1999, None),
    ("한화 이글스", 1994, None),
    ("SK 와이번스", 2000, 2020),
    ("LG 트윈스", 1990, None),
    ("롯데 자이언츠", 1982, None),
    ("KIA 타이거즈", 2001, None),
    ("현대 유니콘스", 1996, 2007),
    ("히어로즈", 2008, None),
    ("쌍방울 레이더스", 1991, 1999),
]
SS, DS, HH, SK, LG, LT, KIA, HD, HR = [t[0] for t in TEAMS[:9]]
PARTICIPANTS = {
    2007: [SS, DS, HH, SK, LG, LT, KIA, HD],
    2008: [SS, DS, HH, SK, LG, LT, KIA, HR],
    2009: [SS, DS, HH, SK, LG, LT, KIA, HR],
}

# ---------------------------------------------------------------- players (fictional)
PLAYERS = [  # id, 이름, 생년월일, 포지션
    (1, "강도윤", "1980-03-14", "내야수"), (2, "서지훈", "1984-07-02", "외야수"), (3, "문태호", "1979-11-23", "포수"),
    (4, "백승우", "1982-05-30", "투수"), (5, "하준영", "1986-01-09", "투수"),
    (6, "윤재석", "1981-09-17", "외야수"), (7, "임찬호", "1985-04-25", "내야수"), (8, "조현민", "1983-12-06", "내야수"),
    (9, "오세진", "1980-02-11", "투수"), (10, "남궁연", "1987-08-19", "투수"),
    (11, "류민혁", "1978-06-03", "내야수"), (12, "신동건", "1984-10-28", "외야수"), (13, "배정우", "1974-03-21", "포수"),
    (14, "홍기태", "1981-07-15", "투수"), (15, "권오성", "1985-11-02", "투수"),
    (16, "장우진", "1982-01-27", "내야수"), (17, "송하람", "1986-05-08", "외야수"), (18, "차민석", "1980-08-30", "포수"),
    (19, "엄태경", "1983-04-12", "투수"), (20, "노승현", "1979-09-24", "투수"),
    (21, "표정민", "1981-12-19", "외야수"), (22, "안재훈", "1985-02-14", "내야수"), (23, "길태윤", "1983-06-07", "내야수"),
    (24, "마동훈", "1984-03-03", "투수"), (25, "석진우", "1988-10-10", "투수"),
    (26, "탁현우", "1982-08-08", "내야수"), (27, "국민재", "1987-01-31", "외야수"), (28, "피승환", "1981-05-16", "포수"),
    (29, "변재민", "1980-11-11", "투수"), (30, "염도현", "1986-07-22", "투수"),
    (31, "여태준", "1983-09-05", "외야수"), (32, "육성민", "1984-12-12", "내야수"), (33, "함지성", "1986-03-29", "내야수"),
    (34, "봉수혁", "1982-06-18", "투수"), (35, "제갈윤", "1985-10-01", "투수"),
    (36, "천우석", "1980-04-04", "내야수"), (37, "방현수", "1983-02-20", "외야수"), (38, "도영준", "1981-07-07", "포수"),
    (39, "소진혁", "1984-09-09", "투수"), (40, "연규민", "1973-12-25", "투수"),
    (41, "금하늘", "1989-05-05", "내야수"), (42, "원태민", "1988-08-15", "투수"),
    (43, "예준호", "1990-02-02", "외야수"), (44, "진서우", "1990-06-26", "투수"),
    (45, "계민성", "1990-11-30", "내야수"), (46, "반석준", "1989-04-17", "투수"),
]
POS = {p[0]: p[3] for p in PLAYERS}

# ---------------------------------------------------------------- rosters
# batting: (season, team) -> list of (player, share)  share=1.0 full season, <1 partial (trade)
base_b = {SS: [1, 2, 3], DS: [6, 7, 8], HH: [11, 12, 13], SK: [16, 17, 18],
          LG: [21, 22, 23], LT: [26, 27, 28], KIA: [31, 32, 33], HD: [36, 37, 38]}
base_p = {SS: [4, 5], DS: [9, 10], HH: [14, 15], SK: [19, 20],
          LG: [24, 25], LT: [29, 30], KIA: [34, 35], HD: [39, 40]}

BAT, PIT = {}, {}
for t in PARTICIPANTS[2007]:
    BAT[(2007, t)] = [(p, 1.0) for p in base_b[t]]
    PIT[(2007, t)] = [(p, 1.0) for p in base_p[t]]

# 2008: 현대 해체 -> 히어로즈 창단, 표정민 LG->롯데 FA, 도영준 현대->두산, 연규민 은퇴,
#       육성민 KIA->한화 시즌 중 트레이드
BAT[(2008, SS)] = [(1, 1), (2, 1), (3, 1)]
BAT[(2008, DS)] = [(6, 1), (7, 1), (8, 1), (38, 1)]
BAT[(2008, HH)] = [(11, 1), (12, 1), (13, 1), (32, 0.55)]
BAT[(2008, SK)] = [(16, 1), (17, 1), (18, 1)]
BAT[(2008, LG)] = [(22, 1), (23, 1)]
BAT[(2008, LT)] = [(26, 1), (27, 1), (28, 1), (21, 1)]
BAT[(2008, KIA)] = [(31, 1), (32, 0.45), (33, 1)]
BAT[(2008, HR)] = [(36, 1), (37, 1), (41, 1)]
PIT[(2008, SS)] = [(4, 1), (5, 1)]
PIT[(2008, DS)] = [(9, 1), (10, 1)]
PIT[(2008, HH)] = [(14, 1), (15, 1)]
PIT[(2008, SK)] = [(19, 1), (20, 1)]
PIT[(2008, LG)] = [(24, 1), (25, 1)]
PIT[(2008, LT)] = [(29, 1), (30, 1)]
PIT[(2008, KIA)] = [(34, 1), (35, 1)]
PIT[(2008, HR)] = [(39, 1), (42, 1)]

# 2009: 배정우 은퇴, 오세진 두산->LG FA, 노승현 SK->삼성 시즌 중 트레이드, 신인 예준호(삼성)·진서우(롯데)
BAT[(2009, SS)] = [(1, 1), (2, 1), (3, 1), (43, 1)]
BAT[(2009, DS)] = [(6, 1), (7, 1), (8, 1), (38, 1)]
BAT[(2009, HH)] = [(11, 1), (12, 1), (32, 1)]
BAT[(2009, SK)] = [(16, 1), (17, 1), (18, 1)]
BAT[(2009, LG)] = [(22, 1), (23, 1)]
BAT[(2009, LT)] = [(26, 1), (27, 1), (28, 1), (21, 1)]
BAT[(2009, KIA)] = [(31, 1), (33, 1)]
BAT[(2009, HR)] = [(36, 1), (37, 1), (41, 1)]
PIT[(2009, SS)] = [(4, 1), (5, 1), (20, 0.5)]
PIT[(2009, DS)] = [(10, 1)]
PIT[(2009, HH)] = [(14, 1), (15, 1)]
PIT[(2009, SK)] = [(19, 1), (20, 0.5)]
PIT[(2009, LG)] = [(24, 1), (25, 1), (9, 1)]
PIT[(2009, LT)] = [(29, 1), (30, 1), (44, 1)]
PIT[(2009, KIA)] = [(34, 1), (35, 1)]
PIT[(2009, HR)] = [(39, 1), (42, 1)]

# player "talent" so that a player's seasons are correlated
talent_avg = {p: random.uniform(0.245, 0.320) for p in POS}
talent_pow = {p: random.uniform(0.01, 0.055) for p in POS}   # HR per PA
talent_era = {p: random.uniform(2.6, 5.0) for p in POS}
starter = {4, 9, 14, 19, 24, 29, 34, 39, 20, 42}  # the rest are relievers

def batting(pid, year, share):
    g = SEASONS[year]
    full = random.randint(430, 600) if POS[pid] != "포수" else random.randint(360, 480)
    pa = max(40, round(full * g / 126 * share))
    ab = round(pa * random.uniform(0.86, 0.90))
    avg = min(0.360, max(0.200, random.gauss(talent_avg[pid], 0.015)))
    h = round(ab * avg)
    hr = min(h, max(0, round(pa * max(0.0, random.gauss(talent_pow[pid], 0.006)))))
    rbi = round(hr * 2.3 + h * random.uniform(0.25, 0.35))
    return pa, h, hr, rbi, r3(Decimal(h) / Decimal(ab))

def pitching(pid, year, share):
    g = SEASONS[year]
    if pid in starter:
        outs = round(random.randint(420, 560) * g / 126 * share)
        w = round(random.randint(8, 16) * share); l = round(random.randint(5, 12) * share)
    else:
        outs = round(random.randint(170, 240) * g / 126 * share)
        w = random.randint(1, 6); l = random.randint(1, 5)
    era = r2(max(1.8, random.gauss(talent_era[pid], 0.35)))
    k = round(outs / 3 * random.uniform(0.55, 1.0))
    return w, l, k, era, outs

# ---------------------------------------------------------------- team standings (fictional, consistent)
def standings(year):
    teams = PARTICIPANTS[year]
    G = SEASONS[year]
    while True:
        draws = [random.randint(0, 6) for _ in teams]
        if sum(draws) % 2:
            draws[0] += 1
        # wins proportional to random strength, then fix the total so that sum(W) == sum(L)
        target = (len(teams) * G - sum(draws)) // 2
        strength = [random.uniform(0.38, 0.62) for _ in teams]
        wins = [round(s * (G - d)) for s, d in zip(strength, draws)]
        while sum(wins) != target:
            i = random.randrange(len(teams))
            wins[i] += 1 if sum(wins) < target else -1
        losses = [G - d - w for d, w in zip(draws, wins)]
        pct = [r3(Decimal(w) / Decimal(w + l)) for w, l in zip(wins, losses)]
        if len(set(pct)) == len(pct) and min(losses) > 0:
            break
    rows = sorted(zip(teams, wins, losses, draws, pct), key=lambda r: -r[4])
    return [(rank + 1, *r) for rank, r in enumerate(rows)]

# ---------------------------------------------------------------- emit SQL
out = []
w = out.append
w("-- =====================================================================")
w("-- KBO 데이터베이스 : 데이터 입력")
w("-- 팀 이름·창단/해체 연도, 시즌별 참가팀수·경기수는 실제 KBO를 참고했다.")
w("-- 선수(이름·생년월일)와 모든 성적(개인 기록, 팀 승·패·무·순위)은 수업용 가상 데이터이다.")
w("-- 입력 순서(외래키): 선수, 시즌, 팀 -> 타격기록, 투구기록, 팀순위")
w("-- =====================================================================")
w("SET NAMES utf8mb4;")
w("USE kbo;")
w("")
w("-- ---------------------------------------------------------------------")
w("-- 1. 선수 (가상 인물)")
w("--    41 금하늘·42 원태민: 2008년 신생팀 히어로즈 입단 / 43 예준호·44 진서우: 2009년 신인")
w("--    45 계민성(육성선수)·46 반석준(부상): 등록만 되어 있고 기록이 없는 선수")
w("-- ---------------------------------------------------------------------")
w("INSERT INTO 선수 (선수ID, 이름, 생년월일, 포지션) VALUES")
w(",\n".join(f"  ({i}, '{n}', '{b}', '{p}')" for i, n, b, p in PLAYERS) + ";")
w("")
w("-- ---------------------------------------------------------------------")
w("-- 2. 시즌 (실제 KBO: 2007·2008년 126경기, 2009년 133경기, 각 8개 팀)")
w("-- ---------------------------------------------------------------------")
w("INSERT INTO 시즌 (연도, 참가팀수, 시즌경기수) VALUES")
w(",\n".join(f"  ({y}, {len(PARTICIPANTS[y])}, {g})" for y, g in SEASONS.items()) + ";")
w("")
w("-- ---------------------------------------------------------------------")
w("-- 3. 팀 (실제 KBO 팀명과 그 이름으로 활동한 기간, 마지막시즌 NULL = 활동 중)")
w("--    현대 유니콘스: 2007년 시즌 후 해체 / 히어로즈: 2008년 창단(스폰서명 우리·넥센·키움은 하나로 통일)")
w("--    쌍방울 레이더스: 1999년 해체, 이 데이터의 시즌(2007~2009)에는 기록 없음")
w("-- ---------------------------------------------------------------------")
w("INSERT INTO 팀 (팀명, 첫시즌, 마지막시즌) VALUES")
w(",\n".join(f"  ('{t}', {a}, {'NULL' if b is None else b})" for t, a, b in TEAMS) + ";")
w("")

notes = {
    (2008, HH, 32): "시즌 중 트레이드(KIA -> 한화)", (2008, KIA, 32): "시즌 중 트레이드(KIA -> 한화)",
    (2008, DS, 38): "현대 해체 후 두산으로 이적", (2008, LT, 21): "FA 이적(LG -> 롯데)",
    (2008, HR, 36): "현대 해체 -> 히어로즈", (2008, HR, 37): "현대 해체 -> 히어로즈", (2008, HR, 41): "신인",
    (2008, HR, 39): "현대 해체 -> 히어로즈", (2008, HR, 42): "신인",
    (2009, SS, 43): "신인", (2009, LT, 44): "신인", (2009, LG, 9): "FA 이적(두산 -> LG)",
    (2009, SK, 20): "시즌 중 트레이드(SK -> 삼성)", (2009, SS, 20): "시즌 중 트레이드(SK -> 삼성)",
}
name = {p[0]: p[1] for p in PLAYERS}

w("-- ---------------------------------------------------------------------")
w("-- 4. 타격기록 (가상 성적)  타율 = 안타 / 타수, 타수는 저장하지 않는다")
w("-- ---------------------------------------------------------------------")
w("INSERT INTO 타격기록 (타격ID, 선수ID, 연도, 팀명, 타석, 안타, 홈런, 타점, 타율) VALUES")
rows, bid = [], 0
for y in SEASONS:
    for t in PARTICIPANTS[y]:
        for pid, share in BAT[(y, t)]:
            bid += 1
            pa, h, hr, rbi, avg = batting(pid, y, share)
            assert h <= pa and hr <= h
            note = notes.get((y, t, pid))
            c = f"  -- {name[pid]}" + (f": {note}" if note else "")
            rows.append((f"  ({bid}, {pid}, {y}, '{t}', {pa}, {h}, {hr}, {rbi}, {avg})", c))
w("\n".join(r + ("," if i < len(rows) - 1 else ";") + c for i, (r, c) in enumerate(rows)))
w("")

w("-- ---------------------------------------------------------------------")
w("-- 5. 투구기록 (가상 성적)  아웃카운트 = 이닝 x 3")
w("--    40 연규민: 2007년(현대)을 끝으로 은퇴 / 09 오세진: 2009년 LG로 FA 이적")
w("-- ---------------------------------------------------------------------")
w("INSERT INTO 투구기록 (투구ID, 선수ID, 연도, 팀명, 승, 패, 삼진, ERA, 아웃카운트) VALUES")
rows, pid_ = [], 0
team_w = {}
for y in SEASONS:
    for t in PARTICIPANTS[y]:
        for pid, share in PIT[(y, t)]:
            pid_ += 1
            wv, lv, k, era, outs = pitching(pid, y, share)
            team_w[(y, t)] = team_w.get((y, t), 0) + wv
            note = notes.get((y, t, pid))
            c = f"  -- {name[pid]}" + (f": {note}" if note else "")
            rows.append((f"  ({pid_}, {pid}, {y}, '{t}', {wv}, {lv}, {k}, {era}, {outs})", c))
w("\n".join(r + ("," if i < len(rows) - 1 else ";") + c for i, (r, c) in enumerate(rows)))
w("")

w("-- ---------------------------------------------------------------------")
w("-- 6. 팀순위 (가상 성적)  시즌별 총승 = 총패, 승+패+무 = 시즌경기수, 승률 = 승/(승+패)")
w("-- ---------------------------------------------------------------------")
w("INSERT INTO 팀순위 (순위ID, 연도, 팀명, 순위, 승, 패, 무, 승률) VALUES")
rows, rid = [], 0
for y in SEASONS:
    for rank, t, wv, lv, dv, pct in standings(y):
        rid += 1
        assert team_w[(y, t)] <= wv
        rows.append(f"  ({rid}, {y}, '{t}', {rank}, {wv}, {lv}, {dv}, {pct})")
w(",\n".join(rows) + ";")

import sys
open(sys.argv[1], "w", encoding="utf-8").write("\n".join(out) + "\n")
print("ok", bid, pid_, rid)
