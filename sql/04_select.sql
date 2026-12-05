-- KBO 데이터베이스 : SQL 질의 24개
-- 선수와 성적은 가상 데이터이다.
-- 실행 순서: 01_create.sql -> 02_insert.sql -> 03_view.sql -> 04_select.sql

use kbo;

-- Q01. 시즌마다 저장된 참가팀수가 팀순위의 행 수와 같고, 총승과 총패가 같은가?
select 시즌.연도, 참가팀수, count(*) as '팀순위 행 수', sum(승) as '총승', sum(패) as '총패'
from 시즌, 팀순위
where 시즌.연도 = 팀순위.연도
group by 시즌.연도, 참가팀수;

-- Q02. 2009 시즌의 최종 순위표는? (팀의 창단 연도도 함께)
select 순위, 팀순위.팀명, 승, 패, 무, 승률, 첫시즌
from 팀순위, 팀
where 팀순위.팀명 = 팀.팀명 and 연도 = 2009
order by 순위 asc;

-- Q03. 현재도 활동 중인 팀(마지막시즌이 없는 팀)은? 오래된 팀부터
select 팀명, 첫시즌
from 팀
where 마지막시즌 is null
order by 첫시즌 asc;

-- Q04. 2009 시즌 홈런 1위 타자는?
select 이름, 팀명, 홈런, 타점
from 타격기록 b, 선수 p
where b.선수ID = p.선수ID and 연도 = 2009
and 홈런 = (
           select max(홈런)
           from 타격기록
           where 연도 = 2009
           );

-- Q05. 시즌별 최다 홈런, 최다 타점, 최고 타율은 얼마인가?
select 연도, max(홈런) as '최다 홈런', max(타점) as '최다 타점', max(타율) as '최고 타율'
from 타격기록
group by 연도;

-- Q06. 시즌 도중 트레이드되어 한 시즌에 두 팀에서 타격 기록을 남긴 선수는?
select p.선수ID, 이름, 연도, count(*) as '소속팀 수'
from 타격기록 b, 선수 p
where b.선수ID = p.선수ID
group by p.선수ID, 이름, 연도
having count(*) >= 2;

-- Q07. 시즌 도중 트레이드되어 한 시즌에 두 팀에서 투구 기록을 남긴 선수는?
select p.선수ID, 이름, 연도, count(*) as '소속팀 수'
from 투구기록 q, 선수 p
where q.선수ID = p.선수ID
group by p.선수ID, 이름, 연도
having count(*) >= 2;

-- Q08. 시즌 중 트레이드된 타자의 시즌별·팀별 기록은?
select 이름, 연도, 팀명, 타석, 안타, 홈런, 타율
from 타격기록 b, 선수 p
where b.선수ID = p.선수ID
and b.선수ID in (
           select 선수ID
           from 타격기록
           group by 선수ID, 연도
           having count(*) >= 2
           )
order by 연도 asc;

-- Q09. 해체된 현대 유니콘스에서 뛰었던 타자들은 2008년에 어느 팀에서 뛰었는가?
select 이름, 포지션, 팀명 as '2008년 소속팀'
from 타격기록 b, 선수 p
where b.선수ID = p.선수ID and 연도 = 2008
and b.선수ID in (
           select 선수ID
           from 타격기록
           where 팀명 = '현대 유니콘스'
           );

-- Q10. 2007년 LG 트윈스 타자 중 2008년에 다른 팀으로 옮긴 선수는?
select 이름, 팀명 as '2008년 소속팀', 타율, 홈런
from 타격기록 b, 선수 p
where b.선수ID = p.선수ID and 연도 = 2008 and 팀명 <> 'LG 트윈스'
and b.선수ID in (
           select 선수ID
           from 타격기록
           where 연도 = 2007 and 팀명 = 'LG 트윈스'
           );

-- Q11. 2009 시즌 규정타석(133경기 x 3.1 = 412.3, 즉 413타석)을 채운 타자의 타율 순위는?
select 이름, 팀명, 타석, 타율
from 타격기록 b, 선수 p
where b.선수ID = p.선수ID and 연도 = 2009 and 타석 >= 413
order by 타율 desc;

-- Q12. 2009 시즌 타자들의 평균 타율보다 타율이 높은 타자는?
select 이름, 팀명, 타율
from 타격기록 b, 선수 p
where b.선수ID = p.선수ID and 연도 = 2009
and 타율 > (
           select avg(타율)
           from 타격기록
           where 연도 = 2009
           )
order by 타율 desc;

-- Q13. 포지션별 타격 기록 수, 홈런 합계, 최고 타율은?
select 포지션, count(*) as '기록 수', sum(홈런) as '홈런 합계', max(타율) as '최고 타율'
from 타격기록 b, 선수 p
where b.선수ID = p.선수ID
group by 포지션
order by sum(홈런) desc;

-- Q14. 3시즌 통산 승이 패보다 많은 팀은?
select 팀명, count(*) as '시즌 수', sum(승) as '통산 승', sum(패) as '통산 패', sum(무) as '통산 무'
from 팀순위
group by 팀명
having sum(승) > sum(패)
order by sum(승) desc;

-- Q15. 2009 시즌 100이닝(300아웃) 이상 던진 투수 중 ERA가 가장 낮은 투수는?
select 이름, 팀명, ERA, 아웃카운트
from 투구기록 q, 선수 p
where q.선수ID = p.선수ID and 연도 = 2009 and 아웃카운트 >= 300
and ERA = (
           select min(ERA)
           from 투구기록
           where 연도 = 2009 and 아웃카운트 >= 300
           );

-- Q16. 2009 시즌 탈삼진 150개 이상인 투수는?
select 이름, 팀명, 삼진, 승, 패
from 투구기록 q, 선수 p
where q.선수ID = p.선수ID and 연도 = 2009 and 삼진 >= 150
order by 삼진 desc;

-- Q17. 각 시즌 1위 팀의 타자들은 누구이고 성적은 어떠했는가?
select b.연도, b.팀명, 이름, 홈런, 타점, 타율
from 타격기록 b, 선수 p, 팀순위 r
where b.선수ID = p.선수ID and b.연도 = r.연도 and b.팀명 = r.팀명 and 순위 = 1
order by b.연도 asc, 타점 desc;

-- Q18. 2009 시즌 다승 1위 투수는 누구이고, 그 팀은 몇 위였는가?
select 이름, q.팀명, q.승 as '투수 승', 순위 as '팀 순위'
from 투구기록 q, 선수 p, 팀순위 r
where q.선수ID = p.선수ID and q.연도 = r.연도 and q.팀명 = r.팀명 and q.연도 = 2009
and q.승 = (
           select max(승)
           from 투구기록
           where 연도 = 2009
           );

-- Q19. 시즌별 3할 타자는 몇 명인가?
select 연도, count(*) as '3할 타자 수'
from 타격기록
where 타율 >= 0.3
group by 연도;

-- Q20. ERA가 3점대(3.00 이상 4.00 미만)인 투수는 시즌별로 몇 명인가?
select 연도, count(*) as 'ERA 3점대 투수 수'
from 투구기록
where ERA >= 3 and ERA < 4
group by 연도;

-- Q21. 2009 시즌 기록이 있는 타자 중 가장 나이가 많은 선수는?
select 이름, 생년월일, 포지션
from 선수
where 생년월일 = (
           select min(생년월일)
           from 선수
           where 선수ID in (
                      select 선수ID
                      from 타격기록
                      where 연도 = 2009
                      )
           );

-- Q22. 신생팀 히어로즈의 시즌별 성적과 순위는?
select 연도, 순위, 승, 패, 무, 승률
from 팀순위
where 팀명 = '히어로즈'
order by 연도 asc;

-- Q23. [뷰 타격상세] 한 시즌 20홈런 이상이면서 타율 3할 이상인 타자는?
select 연도, 이름, 포지션, 팀명, 홈런, 타점, 타율
from 타격상세
where 홈런 >= 20 and 타율 >= 0.3
order by 홈런 desc;

-- Q24. [뷰 팀타격합계] 2009 시즌 팀별 홈런 합계와 실제 순위를 비교하면?
select h.팀명, 팀홈런, 팀타점, 순위, 승률
from 팀타격합계 h, 팀순위 r
where h.연도 = r.연도 and h.팀명 = r.팀명 and h.연도 = 2009
order by 팀홈런 desc;
