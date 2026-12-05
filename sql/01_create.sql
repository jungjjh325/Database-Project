-- KBO 데이터베이스 : 테이블 생성
-- 생성 순서: 부모 테이블(선수, 시즌, 팀) -> 자식 테이블(타격기록, 투구기록, 팀순위)

create database kbo;

use kbo;

-- 1. 부모 테이블 (외래키 없음)

create table 선수(
           선수ID int not null,
           이름 char(10) not null,
           생년월일 char(10) not null,     -- 'YYYY-MM-DD' 형식
           포지션 char(5) not null check(포지션 in ('투수', '포수', '내야수', '외야수')),
           primary key(선수ID)
);

create table 시즌(
           연도 int not null check(연도 >= 1982),
           참가팀수 int not null check(참가팀수 >= 2),
           시즌경기수 int not null check(시즌경기수 > 0),
           primary key(연도)
);

create table 팀(
           팀명 char(20) not null,
           첫시즌 int not null check(첫시즌 >= 1982),
           마지막시즌 int,                  -- null = 현재도 활동 중인 팀
           primary key(팀명),
           check(마지막시즌 >= 첫시즌)
);

-- 2. 자식 테이블 (1:N 관계의 N쪽, 외래키를 가진다)

create table 타격기록(
           타격ID int not null,
           선수ID int not null,             -- 선수 -치다-> 타격기록
           연도 int not null,               -- 시즌 -타격시즌-> 타격기록
           팀명 char(20) not null,          -- 팀 -타격소속-> 타격기록
           타석 int not null check(타석 >= 0),
           안타 int not null check(안타 >= 0),
           홈런 int not null check(홈런 >= 0),
           타점 int not null check(타점 >= 0),
           타율 float not null check(타율 >= 0 and 타율 <= 1),
           primary key(타격ID),
           unique(선수ID, 연도, 팀명),
           check(안타 <= 타석),
           check(홈런 <= 안타),
           foreign key(선수ID) references 선수(선수ID) on update cascade,
           foreign key(연도) references 시즌(연도) on update cascade,
           foreign key(팀명) references 팀(팀명) on update cascade
);

create table 투구기록(
           투구ID int not null,
           선수ID int not null,             -- 선수 -던지다-> 투구기록
           연도 int not null,               -- 시즌 -투구시즌-> 투구기록
           팀명 char(20) not null,          -- 팀 -투구소속-> 투구기록
           승 int not null check(승 >= 0),
           패 int not null check(패 >= 0),
           삼진 int not null check(삼진 >= 0),
           ERA float check(ERA >= 0),       -- 아웃카운트가 0이면 계산할 수 없으므로 null
           아웃카운트 int not null check(아웃카운트 >= 0),   -- 이닝 x 3 (150과 1/3이닝 = 451)
           primary key(투구ID),
           unique(선수ID, 연도, 팀명),
           foreign key(선수ID) references 선수(선수ID) on update cascade,
           foreign key(연도) references 시즌(연도) on update cascade,
           foreign key(팀명) references 팀(팀명) on update cascade
);

create table 팀순위(
           순위ID int not null,
           연도 int not null,               -- 시즌 -집계-> 팀순위
           팀명 char(20) not null,          -- 팀 -기록-> 팀순위
           순위 int not null check(순위 >= 1),
           승 int not null check(승 >= 0),
           패 int not null check(패 >= 0),
           무 int not null check(무 >= 0),
           승률 float not null check(승률 >= 0 and 승률 <= 1),
           primary key(순위ID),
           unique(연도, 팀명),
           foreign key(연도) references 시즌(연도) on update cascade,
           foreign key(팀명) references 팀(팀명) on update cascade
);
