-- =====================================================================
-- KBO 데이터베이스 : 테이블 생성 (MySQL 8.0.16 이상, CHECK 제약 사용)
-- 생성 순서: 부모 테이블(선수, 시즌, 팀) -> 자식 테이블(타격기록, 투구기록, 팀순위)
-- =====================================================================
SET NAMES utf8mb4;

DROP DATABASE IF EXISTS kbo;
CREATE DATABASE kbo
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_0900_ai_ci;
USE kbo;

-- ---------------------------------------------------------------------
-- 1. 부모 테이블 (외래키 없음)
-- ---------------------------------------------------------------------

CREATE TABLE 선수 (
  선수ID     INT          NOT NULL AUTO_INCREMENT,
  이름       VARCHAR(30)  NOT NULL,
  생년월일   DATE         NOT NULL,
  포지션     VARCHAR(10)  NOT NULL,
  CONSTRAINT pk_선수 PRIMARY KEY (선수ID),
  CONSTRAINT ck_선수_포지션 CHECK (포지션 IN ('투수', '포수', '내야수', '외야수'))
);

CREATE TABLE 시즌 (
  연도         SMALLINT  NOT NULL,
  참가팀수     TINYINT   NOT NULL,
  시즌경기수   SMALLINT  NOT NULL,
  CONSTRAINT pk_시즌 PRIMARY KEY (연도),
  CONSTRAINT ck_시즌_연도     CHECK (연도 >= 1982),
  CONSTRAINT ck_시즌_참가팀수 CHECK (참가팀수 >= 2),
  CONSTRAINT ck_시즌_경기수   CHECK (시즌경기수 > 0)
);

CREATE TABLE 팀 (
  팀명         VARCHAR(30)  NOT NULL,
  첫시즌       SMALLINT     NOT NULL,
  마지막시즌   SMALLINT     NULL,          -- NULL = 현재도 활동 중인 팀
  CONSTRAINT pk_팀 PRIMARY KEY (팀명),
  CONSTRAINT ck_팀_첫시즌 CHECK (첫시즌 >= 1982),
  CONSTRAINT ck_팀_기간   CHECK (마지막시즌 IS NULL OR 마지막시즌 >= 첫시즌)
);

-- ---------------------------------------------------------------------
-- 2. 자식 테이블 (1:N 관계의 N쪽, 외래키 보유)
-- ---------------------------------------------------------------------

CREATE TABLE 타격기록 (
  타격ID   INT           NOT NULL AUTO_INCREMENT,
  선수ID   INT           NOT NULL,      -- 선수 -치다-> 타격기록
  연도     SMALLINT      NOT NULL,      -- 시즌 -타격시즌-> 타격기록
  팀명     VARCHAR(30)   NOT NULL,      -- 팀 -타격소속-> 타격기록
  타석     SMALLINT      NOT NULL,
  안타     SMALLINT      NOT NULL,
  홈런     SMALLINT      NOT NULL,
  타점     SMALLINT      NOT NULL,
  타율     DECIMAL(4,3)  NOT NULL,
  CONSTRAINT pk_타격기록 PRIMARY KEY (타격ID),
  CONSTRAINT uq_타격기록 UNIQUE (선수ID, 연도, 팀명),
  CONSTRAINT fk_타격기록_선수 FOREIGN KEY (선수ID) REFERENCES 선수 (선수ID)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_타격기록_시즌 FOREIGN KEY (연도) REFERENCES 시즌 (연도)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_타격기록_팀 FOREIGN KEY (팀명) REFERENCES 팀 (팀명)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT ck_타격_음수없음 CHECK (타석 >= 0 AND 안타 >= 0 AND 홈런 >= 0 AND 타점 >= 0),
  CONSTRAINT ck_타격_안타     CHECK (안타 <= 타석),
  CONSTRAINT ck_타격_홈런     CHECK (홈런 <= 안타),
  CONSTRAINT ck_타격_타율     CHECK (타율 BETWEEN 0 AND 1)
);

CREATE TABLE 투구기록 (
  투구ID       INT           NOT NULL AUTO_INCREMENT,
  선수ID       INT           NOT NULL,  -- 선수 -던지다-> 투구기록
  연도         SMALLINT      NOT NULL,  -- 시즌 -투구시즌-> 투구기록
  팀명         VARCHAR(30)   NOT NULL,  -- 팀 -투구소속-> 투구기록
  승           SMALLINT      NOT NULL,
  패           SMALLINT      NOT NULL,
  삼진         SMALLINT      NOT NULL,
  ERA          DECIMAL(5,2)  NULL,      -- 아웃카운트가 0이면 계산할 수 없으므로 NULL
  아웃카운트   SMALLINT      NOT NULL,  -- 이닝 x 3 (예: 150.1이닝 = 451)
  CONSTRAINT pk_투구기록 PRIMARY KEY (투구ID),
  CONSTRAINT uq_투구기록 UNIQUE (선수ID, 연도, 팀명),
  CONSTRAINT fk_투구기록_선수 FOREIGN KEY (선수ID) REFERENCES 선수 (선수ID)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_투구기록_시즌 FOREIGN KEY (연도) REFERENCES 시즌 (연도)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_투구기록_팀 FOREIGN KEY (팀명) REFERENCES 팀 (팀명)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT ck_투구_음수없음 CHECK (승 >= 0 AND 패 >= 0 AND 삼진 >= 0 AND 아웃카운트 >= 0),
  CONSTRAINT ck_투구_ERA      CHECK ((아웃카운트 = 0 AND ERA IS NULL)
                                  OR (아웃카운트 > 0 AND ERA IS NOT NULL AND ERA >= 0))
);

CREATE TABLE 팀순위 (
  순위ID   INT           NOT NULL AUTO_INCREMENT,
  연도     SMALLINT      NOT NULL,      -- 시즌 -집계-> 팀순위
  팀명     VARCHAR(30)   NOT NULL,      -- 팀 -기록-> 팀순위
  순위     TINYINT       NOT NULL,
  승       SMALLINT      NOT NULL,
  패       SMALLINT      NOT NULL,
  무       SMALLINT      NOT NULL,
  승률     DECIMAL(4,3)  NOT NULL,
  CONSTRAINT pk_팀순위 PRIMARY KEY (순위ID),
  CONSTRAINT uq_팀순위 UNIQUE (연도, 팀명),
  CONSTRAINT fk_팀순위_시즌 FOREIGN KEY (연도) REFERENCES 시즌 (연도)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_팀순위_팀 FOREIGN KEY (팀명) REFERENCES 팀 (팀명)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT ck_팀순위_순위     CHECK (순위 >= 1),
  CONSTRAINT ck_팀순위_음수없음 CHECK (승 >= 0 AND 패 >= 0 AND 무 >= 0),
  CONSTRAINT ck_팀순위_승률     CHECK (승률 BETWEEN 0 AND 1),
  -- 승률은 승/(승+패)에서 계산되는 파생 속성: 저장값이 계산값과 반올림 오차(0.0005) 안에 있어야 한다.
  -- 나눗셈 대신 곱셈으로 비교해 승+패 = 0 일 때도 오류가 나지 않는다.
  CONSTRAINT ck_팀순위_승률계산 CHECK (ABS(승률 * (승 + 패) - 승) <= 0.0005 * (승 + 패))
);
