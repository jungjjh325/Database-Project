"""Build report/05_결과.md from real MySQL execution output."""
import re, subprocess, sys

ROOT = sys.argv[1]

def run(sql):
    r = subprocess.run(["mysql", "kbo", "-B", "-e", sql], capture_output=True, text=True)
    if r.returncode != 0:
        raise SystemExit(r.stderr)
    lines = r.stdout.rstrip("\n").split("\n")
    return [l.split("\t") for l in lines] if lines != [""] else []

def md(rows):
    if not rows:
        raise SystemExit("0 rows")
    head, body = rows[0], rows[1:]
    num = [all(re.fullmatch(r"-?\d+(\.\d+)?", r[i]) for r in body) for i in range(len(head))]
    out = ["| " + " | ".join(head) + " |",
           "|" + "|".join("---:" if n else "---" for n in num) + "|"]
    out += ["| " + " | ".join(r) + " |" for r in body]
    return "\n".join(out) + f"\n\n*({len(body)}행)*"

def queries(path):
    src = open(path, encoding="utf-8").read()
    parts = re.split(r"^-- (Q\d+)\. (.*)$", src, flags=re.M)
    return [(parts[i], parts[i + 1].strip(), parts[i + 2].strip()) for i in range(1, len(parts), 3)]

NOTES = {
 "Q01": "세 시즌 모두 참가팀수 = 팀순위 행 수(8 = 8)이고 총승 = 총패이다. 3장에서 말한 파생 중복(참가팀수)이 데이터와 어긋나지 않음을 확인했다. 사용: 조인, group by(두 열), count, sum.",
 "Q02": "사용: 조인(팀순위–팀), where, order by asc.",
 "Q03": "마지막시즌이 null인 팀이 활동 중인 팀이다. SK 와이번스(마지막시즌 2020), 현대 유니콘스(2007), 쌍방울 레이더스(1999)는 빠진다. 사용: is null, order by.",
 "Q04": "2009년 최다 홈런 값을 서브쿼리로 구한 뒤 그 값과 같은 타자를 찾았다. 사용: 조인, 서브쿼리(= max).",
 "Q05": "float로 저장한 타율은 MySQL이 끝의 0을 빼고 보여 준다(4장 4.2). 사용: group by, max.",
 "Q06": "2008년 시즌 중 KIA에서 한화로 트레이드된 육성민이 나온다. 같은 선수·같은 연도의 기록이 두 행이면 트레이드된 것이다. 사용: 조인, group by(세 열), having count(*).",
 "Q07": "2009년 시즌 중 SK에서 삼성으로 트레이드된 노승현이 나온다. 사용: 조인, group by, having.",
 "Q08": "in 안의 서브쿼리에서 group by / having으로 트레이드된 선수를 먼저 찾고, 그 선수의 모든 기록을 보였다. 2008년에 두 팀 기록이 있다. ERD에 날짜 속성이 없어 한 시즌 안에서 어느 팀이 먼저였는지는 데이터로 알 수 없다. 사용: 조인, in 서브쿼리 안의 group by / having, order by.",
 "Q09": "현대 유니콘스는 2007년을 끝으로 해체되었다. 타자 3명 중 2명은 신생팀 히어로즈로, 1명은 두산으로 옮겼다. 이 질의는 타격기록만 검색하므로 투수(소진혁 → 히어로즈)는 나오지 않는다. 사용: 조인, in 서브쿼리.",
 "Q10": "FA 이적 사례. 사용: 조인, <>, in 서브쿼리.",
 "Q11": "규정타석은 시즌경기수 × 3.1이다. 계산식을 쓰지 않으려고 2009년 값(412.3 → 413타석)을 직접 적었다. 사용: 조인, where, order by desc.",
 "Q12": "사용: 조인, 서브쿼리(> avg), order by.",
 "Q13": "외야수의 최고 타율이 가장 높고, 홈런 합계는 기록 수가 많은 내야수가 가장 많다. 사용: 조인, group by, count, sum, max, order by(집계).",
 "Q14": "히어로즈는 2시즌만 참가했다. having에서 두 집계값(sum(승), sum(패))을 비교했다. 사용: group by, having.",
 "Q15": "규정 이닝 대신 100이닝(아웃카운트 300)을 기준으로 했다. 서브쿼리와 바깥 질의에 같은 조건을 넣어야 한다. 사용: 조인, 서브쿼리(= min).",
 "Q16": "사용: 조인, where, order by desc.",
 "Q17": "3개 테이블 조인. 2008년 1위 KIA에는 시즌 중 한화로 트레이드된 육성민의 KIA 기록도 들어 있다. 사용: 3개 테이블 조인, order by(두 열).",
 "Q18": "다승 1위 투수의 팀이 꼭 1위는 아니다. 사용: 3개 테이블 조인, 서브쿼리(= max).",
 "Q19": "사용: where, group by, count.",
 "Q20": "float 오차를 피하려고 between 대신 >= 와 < 로 범위를 썼다(4장 4.2). 사용: where(and), group by, count.",
 "Q21": "'YYYY-MM-DD' 형식의 문자열은 크기 순서가 날짜 순서와 같으므로 min(생년월일)이 가장 이른 생일이다. 사용: 2단계 중첩 서브쿼리(= min, in).",
 "Q22": "2008년 창단한 히어로즈는 첫해 7위, 다음 해 4위였다. 사용: where, order by.",
 "Q23": "뷰가 선수 조인을 감추고 있어 질의가 단순하다. 사용: 뷰 조회.",
 "Q24": "팀 홈런 1위 삼성은 5위, 1위 SK는 팀 홈런 6위였다. 단, 팀홈런은 이 데이터에 들어 있는 주요 타자들만의 합이다. 사용: 뷰와 테이블의 조인.",
}

out = []
w = out.append
w("# 5. 데이터 입력, SQL 질의, 뷰\n")
w("> 이 장의 모든 결과는 `sql/01_create.sql` → `02_insert.sql` → `03_view.sql` → `04_select.sql` 을 **MySQL 8.0.46에서 실제로 실행한 출력**이다.")
w(">")
w("> SQL은 수업 실습(1~13주차)에서 배운 문법만 사용했다: 쉼표 조인, where, order by, 집계 함수, group by / having, 서브쿼리(=, >, in), create view.")
w(">")
w("> 팀 이름·창단/해체 연도, 시즌별 참가팀수·경기수는 실제 KBO를 참고했다. **선수(이름·생년월일)와 모든 성적(개인 기록, 팀 승·패·무·순위)은 가상 데이터**이며 실제 기록이 아니다.\n")

# ---------------------------------------------------------------- 5.1 data
w("## 5.1 데이터 입력 (`sql/02_insert.sql`)\n")
w("### 입력 순서\n")
w("외래키 때문에 부모 테이블을 먼저 입력한다: **선수, 시즌, 팀 → 타격기록, 투구기록, 팀순위**. 순서를 바꾸면 외래키 오류(ERROR 1452)가 난다.\n")
w("### 입력한 행 수\n")
w(md(run("""SELECT '선수' AS 테이블, COUNT(*) AS 행수 FROM 선수 UNION ALL SELECT '시즌', COUNT(*) FROM 시즌
UNION ALL SELECT '팀', COUNT(*) FROM 팀 UNION ALL SELECT '타격기록', COUNT(*) FROM 타격기록
UNION ALL SELECT '투구기록', COUNT(*) FROM 투구기록 UNION ALL SELECT '팀순위', COUNT(*) FROM 팀순위""")) + "\n")
w("### 시즌과 팀 (실제 KBO 참고)\n")
w(md(run("SELECT * FROM 시즌 ORDER BY 연도")) + "\n")
w(md(run("SELECT 팀명, 첫시즌, IFNULL(마지막시즌, 'NULL') AS 마지막시즌 FROM 팀 ORDER BY 첫시즌, 팀명")) + "\n")
w("- 2007·2008년은 126경기, 2009년은 133경기로 시즌마다 경기 수가 다르다.")
w("- **현대 유니콘스**는 2007년을 끝으로 해체되었고, 2008년 **히어로즈**가 창단되어 8개 팀이 유지되었다. 히어로즈의 스폰서 이름(우리·넥센·키움)은 하나의 팀명으로 통일했다.")
w("- **쌍방울 레이더스**(1999년 해체)는 팀 목록에만 있고 이 데이터의 시즌에는 기록이 없다.")
w("- SK 와이번스의 마지막시즌 2020은 실제로 그 이름을 쓴 마지막 해이다(데이터의 시즌 범위와 무관한 팀 정보).\n")
w("### 선수 이동 시나리오 (가상)\n")
w("PART5의 데이터 조건(이적, 트레이드, 해체 팀, 기록 없는 선수)을 확인할 수 있도록 다음 사건을 넣었다.\n")
w("| 사건 | 선수 | 내용 | 확인 질의 |")
w("|---|---|---|---|")
w("| 해체 팀 | 천우석·방현수·소진혁 | 2007 현대 → 2008 히어로즈 | Q09 (타자) |")
w("| 해체 팀 | 도영준 | 2007 현대 → 2008 두산 | Q09 |")
w("| 해체 후 은퇴 | 연규민 | 2007 현대를 끝으로 기록 없음 | – |")
w("| FA 이적 | 표정민 | 2007 LG → 2008 롯데 | Q10 |")
w("| FA 이적 | 오세진(투수) | 2008 두산 → 2009 LG | – |")
w("| 시즌 중 트레이드 | 육성민 | 2008 시즌 중 KIA → 한화 (2008년 기록 2행) | Q06, Q08, Q17 |")
w("| 시즌 중 트레이드 | 노승현(투수) | 2009 시즌 중 SK → 삼성 (2009년 기록 2행) | Q07 |")
w("| 신인 | 금하늘·원태민(2008), 예준호·진서우(2009) | 데뷔 시즌부터 기록 | – |")
w("| 은퇴 | 배정우 | 2008년을 끝으로 기록 없음 | – |")
w("| 기록 없는 선수 | 계민성(육성선수), 반석준(부상) | 선수 테이블에만 있음 | – |\n")
w("### 데이터 일관성 조건 확인\n")
w("| 조건 | 보장 방법 | 결과 |")
w("|---|---|---|")
w("| 안타 ≤ 타석, 홈런 ≤ 안타 | check 제약 | 입력 75행 모두 통과 (위반 시 입력 자체가 거부됨, 4장 4.5) |")
w("| 시즌별 총승 = 총패 | 검증 질의 Q01 | 3시즌 모두 일치 |")
w("| 팀 경기수(승+패+무) = 시즌경기수 | 데이터 생성 스크립트의 assert | 24개 팀-시즌 모두 통과 |")
w("| 참가팀수 = 팀순위 행 수 | 검증 질의 Q01 | 3시즌 모두 8 = 8 |")
w("| 승률 = 승 ÷ (승+패) | 데이터 생성 스크립트에서 승·패로 계산해 넣음 | 24행 |")
w("| 팀 투수들의 승 합계 ≤ 팀 승수 | 데이터 생성 시 확인 | 만족 (표본 투수만 있으므로 같지는 않음) |\n")
w("데이터 입력 스크립트의 앞부분 (전체는 `sql/02_insert.sql`):\n")
src = open(f"{ROOT}/sql/02_insert.sql", encoding="utf-8").read().split("\n")
idx = next(i for i, l in enumerate(src) if l.startswith("insert into 타격기록"))
snippet = src[:idx + 3]
w("```sql\n" + "\n".join(snippet) + "\n  ...\n```\n")

# ---------------------------------------------------------------- 5.2 views
w("## 5.2 뷰 (`sql/03_view.sql`)\n")
vsrc = open(f"{ROOT}/sql/03_view.sql", encoding="utf-8").read()
blocks = re.split(r"(?=^-- 뷰 \d)", vsrc, flags=re.M)[1:]
vq = {
  "타격상세": ("2009년 히어로즈 타자의 기록을 뷰로 조회", "select *\nfrom 타격상세\nwhere 연도 = 2009 and 팀명 = '히어로즈'"),
  "팀타격합계": ("2008년 팀별 타격 합계를 뷰로 조회", "select *\nfrom 팀타격합계\nwhere 연도 = 2008"),
}
for i, (name, (cap, q)) in enumerate(vq.items(), 1):
    w(f"### 뷰 {i}. {name}\n")
    w("```sql\n" + blocks[i - 1].strip() + "\n```\n")
    w(f"**조회 결과** — {cap}\n")
    w("```sql\n" + q + ";\n```\n")
    w(md(run(q)) + "\n")
w("뷰를 쓰는 질의는 5.3의 Q23, Q24이다.\n")
w("- **타격상세**: 타격 기록을 볼 때마다 반복되는 선수 조인을 감춘다. 사용자는 테이블 구조를 몰라도 이름·포지션과 함께 기록을 볼 수 있다.")
w("- **팀타격합계**: 시즌·팀별로 타자 기록을 group by로 합친다. 팀순위에는 팀홈런 같은 속성이 없으므로(ERD에 없는 속성을 저장하지 않음) 필요할 때 뷰로 계산한다. 팀순위와 조인하면 팀 성적과 함께 볼 수 있다(Q24). 팀홈런은 데이터에 들어 있는 주요 타자들만의 합이다.\n")

# ---------------------------------------------------------------- 5.3 queries
w("## 5.3 SQL 질의 (`sql/04_select.sql`)\n")
qs = queries(f"{ROOT}/sql/04_select.sql")
w("### 질의 목록과 사용한 SQL 기능\n")
w("| 번호 | 질문 | 주요 기능 |")
w("|---|---|---|")
for qid, title, sql in qs:
    feat = NOTES[qid].split("사용: ")[-1].rstrip(".")
    w(f"| {qid} | {title} | {feat} |")
w("")
for qid, title, sql in qs:
    w(f"### {qid}. {title}\n")
    w("```sql\n" + sql + "\n```\n")
    w(md(run(sql)) + "\n")
    w(NOTES[qid].replace("사용: ", "\n\n*사용한 기능: ") + "*\n" if "사용: " in NOTES[qid] else NOTES[qid] + "\n")

open(f"{ROOT}/report/05_결과.md", "w", encoding="utf-8").write("\n".join(out))
print("written", len(qs), "queries")
