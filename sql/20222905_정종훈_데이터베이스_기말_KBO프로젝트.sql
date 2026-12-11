-- 20222905/정종훈/데이터베이스 이론 및 실습/기말프로젝트
create database bassball_８;

use bassball_８;

create table 선수(
           선수ID int not null,
           이름 char(10),
           생년월일 char(10),   -- yyyy.mm.dd 느낌
           포지션 char(5) check(포지션 in ('투수', '포수', '1B', '2B', 'SS', '3B', 'LF', 'CF', 'RF')),
           primary key(선수ID)
);
-- 20222905 정종훈
insert into 선수 values (1, '구자욱', '1993.02.12', 'RF')
insert into 선수 values (2, '강백호', '1999.07.29', '포수')
insert into 선수 values (3, '김도영', '2003.10.02', '3B')
insert into 선수 values (4, '오스틴', '1993.10.14', '1B')
insert into 선수 values (5, '양의지', '1987.06.05', '포수')
insert into 선수 values (6, '최정', '1987.02.28', '3B')
insert into 선수 values (7, '레이예스', '1994.10.05', 'RF')
insert into 선수 values (8, '박민우', '1993.02.06', '2B')
insert into 선수 values (9, '노시환', '2000.12.03', '3B')
insert into 선수 values (10, '임병욱', '1995.09.30', 'CF')
insert into 선수 values (11, '원태인', '2000.04.06', '투수')
insert into 선수 values (12, '고영표', '1991.09.16', '투수')
insert into 선수 values (13, '양현종', '1988.03.01', '투수')
insert into 선수 values (14, '임찬규', '1992.11.20', '투수')
insert into 선수 values (15, '곽빈', '1999.05.28', '투수')
insert into 선수 values (16, '김광현', '1988.07.22', '투수')
insert into 선수 values (17, '박세웅', '1995.11.30', '투수')
insert into 선수 values (18, '구창모', '1997.02.17', '투수')
insert into 선수 values (19, '류현진', '1987.03.25', '투수')
insert into 선수 values (20, '하영민', '1995.05.07', '투수')

select *
from 선수

create table 시즌(
           연도 int not null,
           참가팀수 int,
           시즌경기수 int,
           primary key(연도)
);
-- 20222905 정종훈
insert into 시즌 values (2025, 10, 144)
insert into 시즌 values (2026, 10, 144)

select *
from 시즌

create table 팀(
           팀명 char(20) not null,
           첫시즌 int,
           마지막시즌 int,
           변경팀 char(30),
           primary key(팀명)
);
-- 20222905 정종훈
-- 현재 KBO 구단
insert into 팀 values ('두산', 1999, null, 'OB')
insert into 팀 values ('LG', 1990, null, 'MBC')
insert into 팀 values ('KIA', 2001, null, '해태')
insert into 팀 values ('삼성', 1982, null, null)
insert into 팀 values ('롯데', 1982, null, null)
insert into 팀 values ('한화', 1994, null, '빙그레')
insert into 팀 values ('SSG', 2021, null, 'SK')
insert into 팀 values ('키움', 2019, null, '넥센')
insert into 팀 values ('NC', 2013, null, null)
insert into 팀 values ('KT', 2015, null, null)

-- 과거 KBO 구단
insert into 팀 values ('OB', 1982, 1998, null)
insert into 팀 values ('MBC', 1982, 1989, null)
insert into 팀 values ('해태', 1982, 2001, null)
insert into 팀 values ('삼미', 1982, 1985, null)
insert into 팀 values ('청보', 1985, 1987, '삼미')
insert into 팀 values ('태평양', 1988, 1995, '청보')
insert into 팀 values ('현대', 1996, 2007, '태평양')
insert into 팀 values ('빙그레', 1986, 1993, null)
insert into 팀 values ('쌍방울', 1991, 1999, null)
insert into 팀 values ('SK', 2000, 2020, null)
insert into 팀 values ('우리', 2008, 2008, null)
insert into 팀 values ('히어로즈', 2008, 2009, '우리')
insert into 팀 values ('넥센', 2010, 2018, '히어로즈')

select *
from 팀

create table 타격기록(
           타격ID int not null,
           선수ID int not null,
           연도 int not null,
           팀명 char(20) not null,
           타석 int check(타석 >= 0) default 0,
           안타 int check(안타 >= 0) default 0,
           홈런 int check(홈런 >= 0) default 0,
           타점 int check(타점 >= 0) default 0,
           타율 float check(타율 >= 0 and 타율 <= 1) default 0,
           primary key(타격ID),
           unique(선수ID, 연도, 팀명),
           foreign key(선수ID) references 선수(선수ID) on update cascade,
           foreign key(연도) references 시즌(연도) on update cascade,
           foreign key(팀명) references 팀(팀명) on update cascade
);
-- 20222905 정종훈
insert into 타격기록 values (1, 1, 2026, '삼성', 497, 156, 15, 102, 0.371)
insert into 타격기록 values (2, 2, 2026, '한화', 570, 145, 34, 118, 0.285)
insert into 타격기록 values (3, 3, 2026, 'KIA', 593, 153, 45, 118, 0.308)
insert into 타격기록 values (4, 4, 2026, 'LG', 640, 180, 41, 127, 0.331)
insert into 타격기록 values (5, 5, 2026, '두산', 537, 112, 23, 79, 0.249)
insert into 타격기록 values (6, 6, 2026, 'SSG', 305, 78, 20, 57, 0.306)
insert into 타격기록 values (7, 7, 2026, '롯데', 636, 211, 18, 109, 0.363)
insert into 타격기록 values (8, 8, 2026, 'NC', 561, 155, 7, 72, 0.32)
insert into 타격기록 values (9, 9, 2026, '한화', 571, 143, 29, 96, 0.283)
insert into 타격기록 values (10, 10, 2026, '키움', 289, 65, 11, 34, 0.246)

select *
from 타격기록

create table 투구기록(
           투구ID int not null,
           선수ID int not null,
           연도 int not null,
           팀명 char(20) not null,
           승 int check(승 >= 0) default 0,
           패 int check(패 >= 0) default 0,
           홀드 int check(홀드 >= 0) default 0,
           세이브 int check(세이브 >= 0) default 0,
           삼진 int check(삼진 >= 0) default 0,
           ERA float check(ERA >= 0) default 0,
           primary key(투구ID),
           unique(선수ID, 연도, 팀명),
           foreign key(선수ID) references 선수(선수ID) on update cascade,
           foreign key(연도) references 시즌(연도) on update cascade,
           foreign key(팀명) references 팀(팀명) on update cascade
);
-- 20222905 정종훈
insert into 투구기록 values (1, 11, 2026, '삼성', 7, 9, 0, 0, 117, 4.55)
insert into 투구기록 values (2, 12, 2026, 'KT', 15, 7, 0, 0, 183, 3.38)
insert into 투구기록 values (3, 13, 2026, 'KIA', 12, 6, 0, 0, 85, 4.24)
insert into 투구기록 values (4, 14, 2026, 'LG', 15, 7, 0, 0, 102, 4.3)
insert into 투구기록 values (5, 15, 2026, '두산', 11, 7, 0, 0, 197, 2.26)
insert into 투구기록 values (6, 16, 2025, 'SSG', 10, 10, 0, 0, 138, 5.0)
insert into 투구기록 values (7, 17, 2026, '롯데', 3, 9, 0, 0, 127, 4.92)
insert into 투구기록 values (8, 18, 2026, 'NC', 12, 8, 0, 0, 133, 4.01)
insert into 투구기록 values (9, 19, 2026, '한화', 9, 6, 0, 0, 115, 3.88)
insert into 투구기록 values (10, 20, 2026, '키움', 8, 9, 0, 0, 115, 4.37)

select *
from 투구기록

create table 팀순위(
           순위ID int not null,
           순위 int,
           연도 int not null,
           팀명 char(20) not null,
           승 int check(승 >= 0) default 0,
           패 int check(패 >= 0) default 0,
           무 int check(무 >= 0) default 0,
           승률 float check(승률 >= 0 and 승률 <= 1),
           primary key(순위ID),
           unique(연도, 팀명),
           foreign key(연도) references 시즌(연도) on update cascade,
           foreign key(팀명) references 팀(팀명) on update cascade
);
-- 20222905 정종훈
insert into 팀순위 values (1, 1, 2025, 'LG', 85, 56, 3, 0.603)
insert into 팀순위 values (2, 2, 2025, '한화', 83, 57, 4, 0.593)
insert into 팀순위 values (3, 3, 2025, 'SSG', 75, 65, 4, 0.536)
insert into 팀순위 values (4, 4, 2025, '삼성', 74, 68, 2, 0.521)
insert into 팀순위 values (5, 5, 2025, 'NC', 71, 66, 7, 0.518)
insert into 팀순위 values (6, 6, 2025, 'KT', 71, 68, 5, 0.511)
insert into 팀순위 values (7, 7, 2025, '롯데', 66, 72, 6, 0.478)
insert into 팀순위 values (8, 8, 2025, 'KIA', 65, 76, 3, 0.461)
insert into 팀순위 values (9, 9, 2025, '두산', 61, 77, 6, 0.442)
insert into 팀순위 values (10, 10, 2025, '키움', 47, 93, 4, 0.336)
insert into 팀순위 values (11, 1, 2026, 'KT', 90, 49, 5, 0.647)
insert into 팀순위 values (12, 2, 2026, '삼성', 83, 58, 3, 0.589)
insert into 팀순위 values (13, 3, 2026, 'KIA', 79, 63, 2, 0.556)
insert into 팀순위 values (14, 4, 2026, 'LG', 78, 65, 1, 0.545)
insert into 팀순위 values (15, 5, 2026, '두산', 73, 66, 5, 0.525)
insert into 팀순위 values (16, 6, 2026, 'SSG', 65, 74, 5, 0.468)
insert into 팀순위 values (17, 7, 2026, '롯데', 64, 77, 3, 0.454)
insert into 팀순위 values (18, 8, 2026, 'NC', 64, 78, 2, 0.451)
insert into 팀순위 values (19, 9, 2026, '한화', 57, 83, 4, 0.407)
insert into 팀순위 values (20, 10, 2026, '키움', 50, 90, 4, 0.357)

select *
from 팀순위

create table 소속(
           선수ID int not null,
           팀명 char(20) not null,
           입단연도 int not null check(입단연도 >= 1982),
           퇴단연도 int,
           등번호 int check(등번호 >= 0 and 등번호 <= 99),
           primary key(선수ID, 팀명, 입단연도),
           foreign key(선수ID) references 선수(선수ID) on update cascade,
           foreign key(팀명) references 팀(팀명) on update cascade
);
-- 20222905 정종훈
insert into 소속 values (1, '삼성', 2015, null, 5)
insert into 소속 values (2, 'KT', 2018, 2025, 50)
insert into 소속 values (2, '한화', 2026, null, 50)
insert into 소속 values (3, 'KIA', 2022, null, null)
insert into 소속 values (4, 'LG', 2023, null, null)
insert into 소속 values (5, '두산', 2023, null, 25)
insert into 소속 values (6, 'SSG', 2005, null, 14)
insert into 소속 values (7, '롯데', 2024, null, null)
insert into 소속 values (8, 'NC', 2013, null, 2)
insert into 소속 values (9, '한화', 2019, null, 8)
insert into 소속 values (10, '키움', 2015, null, 17)
insert into 소속 values (11, '삼성', 2019, null, 18)
insert into 소속 values (12, 'KT', 2015, null, 1)
insert into 소속 values (13, 'KIA', 2007, null, 54)
insert into 소속 values (14, 'LG', 2011, null, 1)
insert into 소속 values (15, '두산', 2018, null, 47)
insert into 소속 values (16, 'SSG', 2007, null, null)
insert into 소속 values (17, '롯데', 2015, null, 21)
insert into 소속 values (18, 'NC', 2016, null, 59)
insert into 소속 values (19, '한화', 2006, null, 99)
insert into 소속 values (20, '키움', 2014, null, 50)

select *
from 소속

-- 뷰1. 현역선수명부 : 지금 뛰는 선수와 팀, 등번호를 자주 찾기 때문에
create view 현역선수명부
as select 선수.선수ID, 이름, 생년월일, 포지션, 팀명, 입단연도, 등번호
    from 선수, 소속
    where 선수.선수ID = 소속.선수ID and 퇴단연도 is null

select *
from 현역선수명부

-- 뷰2. 타자성적 : 타자 기록을 볼 때마다 조인하기 번거롭기 때문에
create view 타자성적
as select 이름, 팀명, 타석, 안타, 홈런, 타점, 타율
    from 선수, 타격기록
    where 선수.선수ID = 타격기록.선수ID and 연도 = 2026

select *
from 타자성적

-- 1. 446타석 이상 타석에 선 선수들 중 타율왕을 찾아본다
select 이름, 팀명, 타석, 타율
from 선수, 타격기록
where 선수.선수ID = 타격기록.선수ID and 연도 = 2026 and 타석 >= 446
order by 타율 desc

-- 2. 100타점 넘긴 타자에게 구단이 보너스를 준다
select 이름, 팀명, 타점
from 선수, 타격기록
where 선수.선수ID = 타격기록.선수ID and 연도 = 2026 and 타점 >= 100
order by 타점 desc

-- 3. 홈런은 많은데 타율이 3할이 안 되는 타자를 타격 코치에게 알린다
select 이름, 팀명, 홈런, 타율
from 선수, 타격기록
where 선수.선수ID = 타격기록.선수ID and
    연도 = 2026 and 
    홈런 >= 20 and 
    타율 < 0.3

-- 4. 평균보다 타율이 낮은 타자를 특별 훈련 대상으로 뽑는다
select 이름, 팀명, 타율
from 선수, 타격기록
where 선수.선수ID = 타격기록.선수ID and 연도 = 2026 and 타율 < (
    select avg(타율) 
    from 타격기록 
    where 연도 = 2026
    )

-- 5. 안타 150개 이상 친 꾸준한 타자에게 상을 준다
select 이름, 팀명, 안타
from 선수, 타격기록
where 선수.선수ID = 타격기록.선수ID and 연도 = 2026 and 안타 >= 150
order by 안타 desc

-- 6. 5강 팀 타자들의 기록을 중계 자료로 준비한다
select 순위, 팀순위.팀명, 이름, 홈런, 타율
from 선수, 타격기록, 팀순위
where 선수.선수ID = 타격기록.선수ID and 타격기록.팀명 = 팀순위.팀명
  and 타격기록.연도 = 팀순위.연도 and 팀순위.연도 = 2026 and 순위 <= 5
order by 순위

-- 7. 6위 이하 팀 타자들의 기록을 보고 타선 보강을 검토한다
select 순위, 팀순위.팀명, 이름, 홈런, 타율
from 선수, 타격기록, 팀순위
where 선수.선수ID = 타격기록.선수ID and 
    타격기록.팀명 = 팀순위.팀명 and 
    타격기록.연도 = 팀순위.연도 and 
    팀순위.연도 = 2026 and 순위 >= 6
order by 순위

-- 8. 10승 이상 투수를 다승왕 후보로 발표한다
select 이름, 팀명, 승
from 선수, 투구기록
where 선수.선수ID = 투구기록.선수ID and 연도 = 2026 and 승 >= 10
order by 승 desc

-- 9. 승보다 패가 많은 투수의 부진 원인을 점검한다
select 이름, 팀명, 승, 패
from 선수, 투구기록
where 선수.선수ID = 투구기록.선수ID and 연도 = 2026 and 패 > 승

-- 10. 평균자책점이 평균보다 높은 투수를 투수 코치에게 알린다
select 이름, 팀명, ERA
from 선수, 투구기록
where 선수.선수ID = 투구기록.선수ID and 연도 = 2026 and ERA > (
    select avg(ERA) 
    from 투구기록 
    where 연도 = 2026
)
order by ERA desc

-- 11. 삼진 120개 이상 투수를 삼진왕을 준다
select 이름, 팀명, 삼진
from 선수, 투구기록
where 선수.선수ID = 투구기록.선수ID and 연도 = 2026 and 삼진 >= 120
order by 삼진 desc

-- 12. 5강 팀 투수들의 기록을 보고 포스트시즌 선발 투수를 정한다
select 순위, 팀순위.팀명, 이름, 투구기록.승, ERA
from 선수, 투구기록, 팀순위
where 선수.선수ID = 투구기록.선수ID and 
    투구기록.팀명 = 팀순위.팀명 and 
    투구기록.연도 = 팀순위.연도 and 
    팀순위.연도 = 2026 and 순위 <= 5
order by 순위

-- 13. 포스트시즌 안내 책자에 1~5위 팀과 각 팀의 첫 시즌을 싣는다
select 순위, 팀순위.팀명, 승률, 첫시즌
from 팀순위, 팀
where 팀순위.팀명 = 팀.팀명 and 연도 = 2026 and 순위 <= 5
order by 순위

-- 14. 작년보다 순위가 오른 팀을 시즌 결산 기사에 싣는다
select b.팀명, a.순위 as 작년순위, b.순위 as 올해순위
from 팀순위 a, 팀순위 b
where a.팀명 = b.팀명 and a.연도 = 2025 and b.연도 = 2026 and b.순위 < a.순위
order by b.순위

-- 15. 구단 역사 특집 : 지금 구단이 예전에 어떤 이름이었는지 보여준다
select n.팀명 as 현재팀, o.팀명 as 이전팀, o.첫시즌, o.마지막시즌
from 팀 n, 팀 o
where n.변경팀 = o.팀명 and n.마지막시즌 is null
order by o.첫시즌

-- 16. 전광판에 띄울 등번호가 입력 안 된 선수를 찾는다
select 이름, 팀명
from 선수, 소속
where 선수.선수ID = 소속.선수ID and 퇴단연도 is null and 등번호 is null

-- 17. 한 팀에서 10년 넘게 뛴 선수에게 공로패를 준다
select 이름, 팀명, 입단연도
from 선수, 소속
where 선수.선수ID = 소속.선수ID and 퇴단연도 is null and 입단연도 <= 2016
order by 입단연도

-- 18. 세대교체를 위해 1991년 이전에 태어난 선수를 파악한다
select 이름, 팀명, 포지션, 생년월일
from 선수, 소속
where 선수.선수ID = 소속.선수ID and 퇴단연도 is null and 생년월일 < '1992'
order by 생년월일

-- 19. 기념 유니폼 행사를 위해 등번호가 한 자리(10번 이하)인 선수를 찾는다
select 이름, 팀명, 등번호
from 선수, 소속
where 선수.선수ID = 소속.선수ID and 퇴단연도 is null and 등번호 <= 10
order by 등번호

-- 20. 신인을 찾기 위해 1997년 이후에 태어난 선수를 찾는다
select 이름, 팀명, 생년월일
from 선수, 소속
where 선수.선수ID = 소속.선수ID and 퇴단연도 is null and 생년월일 >= '1997'
order by 생년월일

-- 21. 팀별로 등록된 선수가 몇 명인지 확인한다
select 팀명, count(*) as 선수수
from 선수, 소속
where 선수.선수ID = 소속.선수ID and 퇴단연도 is null
group by 팀명

-- 22. 팀이 생기기도 전에 입단한 것으로 입력된 선수를 찾는다
select 이름, 소속.팀명, 입단연도, 첫시즌
from 선수, 소속, 팀
where 선수.선수ID = 소속.선수ID and 소속.팀명 = 팀.팀명 and 입단연도 < 첫시즌