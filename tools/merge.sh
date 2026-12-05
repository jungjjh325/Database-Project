#!/bin/bash
cd "$1"
{
cat <<'H'
# KBO 데이터베이스 설계 및 구현

데이터베이스 기말 프로젝트 보고서

> 팀·시즌 구성은 실제 KBO를 참고했고, **선수와 모든 성적은 가상 데이터**이다.
> SQL은 수업 실습(1~13주차)에서 배운 문법만으로 작성했으며, 모든 실행 결과는 MySQL 8.0.46에서 직접 실행한 출력이다.

## 목차

1. 요구사항 분석
2. 개념적 설계
3. 논리적 설계
4. 물리적 설계
5. 데이터 입력, SQL 질의, 뷰
6. 알게 된 점과 느낀점

| 파일 | 내용 |
|---|---|
| `sql/01_create.sql` | 데이터베이스·테이블 생성 |
| `sql/02_insert.sql` | 데이터 입력 |
| `sql/03_view.sql` | 뷰 2개 |
| `sql/04_select.sql` | 질의 24개 |

---

H
for f in report/01_요구사항분석.md report/02_개념설계.md report/03_논리설계.md report/04_물리설계.md report/05_결과.md; do
  cat "$f"; printf '\n\n---\n\n'
done
printf '# 6. 알게 된 점과 느낀점\n\n'
} > report/보고서.md
