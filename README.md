# KBO 데이터베이스 기말 프로젝트

보고서: [`report/보고서.md`](report/보고서.md) (1~5번 합본, 6번은 직접 작성)

## 실행 (MySQL 8.0.16 이상)

```bash
mysql -u root -p --default-character-set=utf8mb4 < sql/01_create.sql
mysql -u root -p --default-character-set=utf8mb4 < sql/02_insert.sql
mysql -u root -p --default-character-set=utf8mb4 < sql/03_view.sql
mysql -u root -p --default-character-set=utf8mb4 kbo < sql/04_select.sql
```

`01_create.sql`은 `kbo` 데이터베이스를 새로 만든다. 다시 실행하려면 먼저 `drop database kbo;`로 지운다. 테이블·열 이름이 한글이므로 명령줄에서는 `--default-character-set=utf8mb4`를 붙인다(MySQL Workbench에서는 파일을 열어 실행하면 된다).

SQL 파일은 수업 실습(1~13주차)에서 배운 문법만 사용한다.

## 다시 만들기 (`tools/`)

- `gen_insert.py OUT.sql` : 가상 데이터로 `sql/02_insert.sql` 생성 (시드 고정, 실행할 때마다 같은 결과)
- `build05.py ROOT` : DB에서 질의를 실제로 실행해 `report/05_결과.md` 생성
- `merge.sh ROOT` : `report/01~05`를 `report/보고서.md`로 합침
