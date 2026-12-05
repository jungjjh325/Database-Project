-- =====================================================================
-- KBO 데이터베이스 : SQL 질의 24개
-- 선수와 성적은 가상 데이터이다.
-- 실행 전: 01_create.sql -> 02_insert.sql -> 03_view.sql
-- =====================================================================
SET NAMES utf8mb4;
USE kbo;

-- Q01. 시즌마다 저장된 참가팀수·시즌경기수가 실제 팀순위 데이터(행 수, 팀별 경기 수, 총승·총패)와 맞는가?
SELECT s.연도,
       s.참가팀수,
       COUNT(r.순위ID)              AS 팀순위행수,
       s.시즌경기수,
       MIN(r.승 + r.패 + r.무)      AS 최소팀경기수,
       MAX(r.승 + r.패 + r.무)      AS 최대팀경기수,
       SUM(r.승)                    AS 총승,
       SUM(r.패)                    AS 총패,
       CASE WHEN s.참가팀수 = COUNT(r.순위ID)
             AND MIN(r.승 + r.패 + r.무) = s.시즌경기수
             AND MAX(r.승 + r.패 + r.무) = s.시즌경기수
             AND SUM(r.승) = SUM(r.패)
            THEN '일치' ELSE '불일치' END AS 검증
FROM 시즌 s
LEFT JOIN 팀순위 r ON r.연도 = s.연도
GROUP BY s.연도, s.참가팀수, s.시즌경기수
ORDER BY s.연도;

-- Q02. 2009 시즌 최종 순위표는? (해당 팀의 창단 연도도 함께)
SELECT r.순위, r.팀명, r.승, r.패, r.무, r.승률, t.첫시즌 AS 창단
FROM 팀순위 r
JOIN 팀 t ON t.팀명 = r.팀명
WHERE r.연도 = 2009
ORDER BY r.순위;

-- Q03. 시즌별 홈런 1위는 누구인가? (트레이드된 선수는 팀별 기록을 합산)
SELECT 연도, 이름, 홈런
FROM (SELECT b.연도, p.이름, SUM(b.홈런) AS 홈런,
             RANK() OVER (PARTITION BY b.연도 ORDER BY SUM(b.홈런) DESC) AS 홈런순위
      FROM 타격기록 b
      JOIN 선수 p ON p.선수ID = b.선수ID
      GROUP BY b.연도, p.선수ID, p.이름) t
WHERE 홈런순위 = 1
ORDER BY 연도;

-- Q04. 시즌 도중 트레이드되어 한 시즌에 두 팀 이상에서 뛴 선수는? (타격·투구 기록 모두 확인)
SELECT p.이름, p.포지션, x.연도,
       COUNT(DISTINCT x.팀명)                               AS 팀수,
       GROUP_CONCAT(DISTINCT x.팀명 ORDER BY x.팀명 SEPARATOR ', ') AS 소속팀
FROM (SELECT 선수ID, 연도, 팀명 FROM 타격기록
      UNION ALL
      SELECT 선수ID, 연도, 팀명 FROM 투구기록) x
JOIN 선수 p ON p.선수ID = x.선수ID
GROUP BY p.선수ID, p.이름, p.포지션, x.연도
HAVING COUNT(DISTINCT x.팀명) >= 2;

-- Q05. 시즌이 바뀌면서 팀을 옮긴(이적한) 선수는? (전 시즌 소속팀과 다음 시즌 소속팀이 하나도 겹치지 않는 경우)
WITH 소속 AS (
  SELECT 선수ID, 연도, 팀명 FROM 타격기록
  UNION
  SELECT 선수ID, 연도, 팀명 FROM 투구기록
)
SELECT p.이름, p.포지션, a.연도 AS 이전시즌, a.팀명 AS 이전팀, b.연도 AS 다음시즌, b.팀명 AS 새팀
FROM 소속 a
JOIN 소속 b ON b.선수ID = a.선수ID AND b.연도 = a.연도 + 1
JOIN 선수 p ON p.선수ID = a.선수ID
WHERE NOT EXISTS (SELECT 1                      -- 두 시즌 연속 같은 팀에 있었던 적이 없어야 한다
                  FROM 소속 x
                  JOIN 소속 y ON y.선수ID = x.선수ID AND y.팀명 = x.팀명 AND y.연도 = x.연도 + 1
                  WHERE x.선수ID = a.선수ID AND x.연도 = a.연도)
ORDER BY a.연도, p.이름;

-- Q06. 해체된 팀의 마지막 시즌 선수들은 다음 시즌에 어디서 뛰었는가? (은퇴 등으로 기록이 없으면 '기록 없음')
SELECT p.이름, p.포지션, t.팀명 AS 해체팀, t.마지막시즌,
       COALESCE((SELECT GROUP_CONCAT(n.팀명)
                 FROM (SELECT 선수ID, 연도, 팀명 FROM 타격기록
                       UNION
                       SELECT 선수ID, 연도, 팀명 FROM 투구기록) n
                 WHERE n.선수ID = p.선수ID AND n.연도 = t.마지막시즌 + 1), '기록 없음') AS 다음시즌소속
FROM 팀 t
JOIN 선수 p
  ON EXISTS (SELECT 1 FROM 타격기록 b WHERE b.선수ID = p.선수ID AND b.팀명 = t.팀명 AND b.연도 = t.마지막시즌)
  OR EXISTS (SELECT 1 FROM 투구기록 q WHERE q.선수ID = p.선수ID AND q.팀명 = t.팀명 AND q.연도 = t.마지막시즌)
WHERE t.마지막시즌 IS NOT NULL
ORDER BY p.선수ID;

-- Q07. 등록은 되어 있지만 타격·투구 기록이 하나도 없는 선수는?
SELECT p.선수ID, p.이름, p.생년월일, p.포지션
FROM 선수 p
WHERE NOT EXISTS (SELECT 1 FROM 타격기록 b WHERE b.선수ID = p.선수ID)
  AND NOT EXISTS (SELECT 1 FROM 투구기록 q WHERE q.선수ID = p.선수ID);

-- Q08. 시즌별로 규정타석(시즌경기수 x 3.1)을 채운 타자 중 타율 상위 3명은?
SELECT 연도, 순위, 이름, 팀명, 타석, 타율
FROM (SELECT b.연도, p.이름, b.팀명, b.타석, b.타율,
             RANK() OVER (PARTITION BY b.연도 ORDER BY b.타율 DESC) AS 순위
      FROM 타격기록 b
      JOIN 선수 p ON p.선수ID = b.선수ID
      JOIN 시즌 s ON s.연도 = b.연도
      WHERE b.타석 >= s.시즌경기수 * 3.1) t
WHERE 순위 <= 3
ORDER BY 연도, 순위;

-- Q09. 각 팀의 시즌별 투수진 합계(승, 탈삼진)와 이닝당 탈삼진은? 합계 탈삼진이 300개 이상인 경우만
SELECT q.연도, q.팀명,
       COUNT(*)                                AS 투수수,
       SUM(q.승)                               AS 투수승합계,
       SUM(q.삼진)                             AS 탈삼진합계,
       ROUND(SUM(q.삼진) / (SUM(q.아웃카운트) / 3), 2) AS 이닝당탈삼진
FROM 투구기록 q
GROUP BY q.연도, q.팀명
HAVING SUM(q.삼진) >= 300
ORDER BY 탈삼진합계 DESC;

-- Q10. 조사한 모든 시즌(3시즌)에 빠짐없이 뛰면서 그동안 두 팀 이상을 거친 선수는?
SELECT p.이름, p.포지션,
       COUNT(DISTINCT x.연도) AS 시즌수,
       COUNT(DISTINCT x.팀명) AS 거친팀수,
       GROUP_CONCAT(DISTINCT x.팀명 ORDER BY x.팀명 SEPARATOR ', ') AS 팀목록
FROM (SELECT 선수ID, 연도, 팀명 FROM 타격기록
      UNION
      SELECT 선수ID, 연도, 팀명 FROM 투구기록) x
JOIN 선수 p ON p.선수ID = x.선수ID
GROUP BY p.선수ID, p.이름, p.포지션
HAVING COUNT(DISTINCT x.연도) = (SELECT COUNT(*) FROM 시즌)
   AND COUNT(DISTINCT x.팀명) >= 2
ORDER BY p.선수ID;

-- Q11. 전 시즌 대비 승수와 순위가 어떻게 변했는가? 승수 변화가 큰 순서로
SELECT 연도, 팀명, 전시즌승, 승, 승 - 전시즌승 AS 승수변화, 전시즌순위, 순위
FROM (SELECT 연도, 팀명, 승, 순위,
             LAG(승)   OVER (PARTITION BY 팀명 ORDER BY 연도) AS 전시즌승,
             LAG(순위) OVER (PARTITION BY 팀명 ORDER BY 연도) AS 전시즌순위,
             LAG(연도) OVER (PARTITION BY 팀명 ORDER BY 연도) AS 전시즌
      FROM 팀순위) t
WHERE 전시즌 = 연도 - 1
ORDER BY ABS(승 - 전시즌승) DESC, 연도
LIMIT 5;

-- Q12. 같은 시즌 투수들의 평균 ERA보다 ERA가 낮고, 100이닝(300아웃) 이상 던진 투수는?
SELECT q.연도, p.이름, q.팀명, q.ERA,
       CONCAT(q.아웃카운트 DIV 3, '.', q.아웃카운트 MOD 3) AS 이닝,
       (SELECT ROUND(AVG(q2.ERA), 2) FROM 투구기록 q2 WHERE q2.연도 = q.연도) AS 시즌평균ERA
FROM 투구기록 q
JOIN 선수 p ON p.선수ID = q.선수ID
WHERE q.아웃카운트 >= 300
  AND q.ERA < (SELECT AVG(q2.ERA) FROM 투구기록 q2 WHERE q2.연도 = q.연도)
ORDER BY q.연도, q.ERA;

-- Q13. 시즌별 다승왕과 탈삼진왕은? (트레이드된 투수는 팀별 기록 합산)
WITH 투수시즌 AS (
  SELECT q.연도, q.선수ID, SUM(q.승) AS 승, SUM(q.삼진) AS 삼진
  FROM 투구기록 q
  GROUP BY q.연도, q.선수ID
)
SELECT ts.연도, '다승' AS 부문, p.이름, ts.승 AS 기록
FROM 투수시즌 ts JOIN 선수 p ON p.선수ID = ts.선수ID
WHERE ts.승 = (SELECT MAX(승) FROM 투수시즌 x WHERE x.연도 = ts.연도)
UNION
SELECT ts.연도, '탈삼진', p.이름, ts.삼진
FROM 투수시즌 ts JOIN 선수 p ON p.선수ID = ts.선수ID
WHERE ts.삼진 = (SELECT MAX(삼진) FROM 투수시즌 x WHERE x.연도 = ts.연도)
ORDER BY 연도, 부문;

-- Q14. 3시즌 통산 승률이 5할 이상인 팀은? (통산 승률 = 총승 / (총승 + 총패))
SELECT 팀명, COUNT(*) AS 시즌수, SUM(승) AS 총승, SUM(패) AS 총패, SUM(무) AS 총무,
       ROUND(SUM(승) / (SUM(승) + SUM(패)), 3) AS 통산승률
FROM 팀순위
GROUP BY 팀명
HAVING SUM(승) / (SUM(승) + SUM(패)) >= 0.5
ORDER BY 통산승률 DESC;

-- Q15. 포지션별로 타자들의 평균 타율과 타석당 홈런은 어떻게 다른가?
SELECT p.포지션,
       COUNT(*)                              AS 기록수,
       ROUND(AVG(b.타율), 3)                 AS 평균타율,
       SUM(b.홈런)                           AS 홈런합계,
       ROUND(SUM(b.홈런) / SUM(b.타석), 4)   AS 타석당홈런
FROM 타격기록 b
JOIN 선수 p ON p.선수ID = b.선수ID
GROUP BY p.포지션
ORDER BY 타석당홈런 DESC;

-- Q16. 각 시즌 1위 팀에서 타점이 가장 많은 타자는?
SELECT b.연도, b.팀명 AS 우승팀, p.이름, b.타점, b.홈런, b.타율
FROM 타격기록 b
JOIN 선수 p ON p.선수ID = b.선수ID
WHERE (b.연도, b.팀명) IN (SELECT 연도, 팀명 FROM 팀순위 WHERE 순위 = 1)
  AND b.타점 = (SELECT MAX(b2.타점) FROM 타격기록 b2
                WHERE b2.연도 = b.연도 AND b2.팀명 = b.팀명)
ORDER BY b.연도;

-- Q17. 3시즌 연속 뛴 타자들의 시즌별 홈런과 누적 홈런은? (3시즌 합계 70개 이상인 선수만)
SELECT 이름, 연도, 시즌홈런, 누적홈런
FROM (SELECT p.이름, b.연도, SUM(b.홈런) AS 시즌홈런,
             SUM(SUM(b.홈런)) OVER (PARTITION BY p.선수ID ORDER BY b.연도) AS 누적홈런,
             COUNT(*) OVER (PARTITION BY p.선수ID)                         AS 시즌수,
             SUM(SUM(b.홈런)) OVER (PARTITION BY p.선수ID)                 AS 총홈런
      FROM 타격기록 b
      JOIN 선수 p ON p.선수ID = b.선수ID
      GROUP BY p.선수ID, p.이름, b.연도) t
WHERE 시즌수 = 3 AND 총홈런 >= 70
ORDER BY 총홈런 DESC, 이름, 연도;

-- Q18. 시즌별 최고령 선수는? (타자·투수 통합, 해당 연도 12월 31일 기준 만 나이)
SELECT x.연도, p.이름, p.포지션, x.팀명, p.생년월일,
       TIMESTAMPDIFF(YEAR, p.생년월일, CONCAT(x.연도, '-12-31')) AS 만나이
FROM (SELECT 선수ID, 연도, 팀명 FROM 타격기록
      UNION
      SELECT 선수ID, 연도, 팀명 FROM 투구기록) x
JOIN 선수 p ON p.선수ID = x.선수ID
WHERE p.생년월일 = (SELECT MIN(p2.생년월일)
                   FROM 선수 p2
                   WHERE EXISTS (SELECT 1 FROM 타격기록 b WHERE b.선수ID = p2.선수ID AND b.연도 = x.연도)
                      OR EXISTS (SELECT 1 FROM 투구기록 q WHERE q.선수ID = p2.선수ID AND q.연도 = x.연도))
ORDER BY x.연도;

-- Q19. 2009 시즌 각 팀에서 타율이 가장 높은 타자는?
SELECT 팀명, 이름, 타율, 타석
FROM (SELECT b.팀명, p.이름, b.타율, b.타석,
             RANK() OVER (PARTITION BY b.팀명 ORDER BY b.타율 DESC) AS 팀내순위
      FROM 타격기록 b
      JOIN 선수 p ON p.선수ID = b.선수ID
      WHERE b.연도 = 2009) t
WHERE 팀내순위 = 1
ORDER BY 타율 DESC;

-- Q20. 조사한 모든 시즌에 참가한 팀은? (참가하지 않은 시즌이 하나도 없는 팀 = 관계 나눗셈)
SELECT t.팀명, t.첫시즌
FROM 팀 t
WHERE NOT EXISTS (SELECT 1 FROM 시즌 s
                  WHERE NOT EXISTS (SELECT 1 FROM 팀순위 r
                                    WHERE r.팀명 = t.팀명 AND r.연도 = s.연도))
ORDER BY t.첫시즌, t.팀명;

-- Q21. [뷰 v_타격상세] 규정타석을 채우고 한 시즌 20홈런 이상을 친 타자는?
SELECT 연도, 이름, 포지션, 팀명, 홈런, 타점, 타율
FROM v_타격상세
WHERE 규정타석충족 = 'Y' AND 홈런 >= 20
ORDER BY 홈런 DESC, 연도;

-- Q22. [뷰 v_팀시즌요약] 시즌마다 팀홈런 순위와 실제 순위를 나란히 놓으면?
SELECT 연도, 팀명, 순위,
       팀홈런,
       RANK() OVER (PARTITION BY 연도 ORDER BY 팀홈런 DESC) AS 팀홈런순위,
       팀탈삼진
FROM v_팀시즌요약
ORDER BY 연도, 순위;

-- Q23. 100이닝 이상 던진 투수 중 9이닝당 탈삼진(K/9 = 삼진 x 27 / 아웃카운트)이 가장 높은 5명은?
SELECT p.이름, q.연도, q.팀명,
       CONCAT(q.아웃카운트 DIV 3, '.', q.아웃카운트 MOD 3) AS 이닝,
       q.삼진,
       ROUND(q.삼진 * 27 / q.아웃카운트, 2) AS K9
FROM 투구기록 q
JOIN 선수 p ON p.선수ID = q.선수ID
WHERE q.아웃카운트 >= 300
ORDER BY K9 DESC
LIMIT 5;

-- Q24. 저장된 승률이 승·패로 계산한 승률과 같은가? (파생 속성 검증)
SELECT 연도,
       COUNT(*)                                                         AS 팀수,
       SUM(승률 = ROUND(승 / (승 + 패), 3))                             AS 일치,
       SUM(승률 <> ROUND(승 / (승 + 패), 3))                            AS 불일치
FROM 팀순위
GROUP BY 연도
ORDER BY 연도;
