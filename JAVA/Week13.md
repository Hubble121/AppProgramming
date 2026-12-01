# JAVA프로그래밍응용 13주차 배운 내용 정리

## 1. SQLite와 JDBC
- **SQLite** : 별도의 DB 서버 설치 없이 단일 `.db` 파일에 데이터를 저장하는 임베디드 관계형 데이터베이스
- **JDBC(Java Database Connectivity)** : Java에서 데이터베이스에 접속하고 SQL을 실행하기 위한 API
- **sqlite-jdbc** : Java에서 SQLite를 사용하기 위한 JDBC 드라이버
- 기존에 배운 MariaDB처럼 JDBC 인터페이스를 사용하지만, SQLite는 **로컬 파일을 직접 읽고 쓰는 구조**

## 2. 서버형 DB와 임베디드 DB
- **서버형 DB** : MySQL·PostgreSQL 등 별도 DB 서버와 네트워크 연결이 필요한 형태
- **임베디드 DB(SQLite)** : 애플리케이션에서 로컬 DB 파일에 직접 접근하는 형태
- SQLite는 설치·복사·백업이 간단하여 학습, 프로토타입, 데스크톱·모바일 앱 등에 활용 가능
- 강의에서는 **shop.db** 파일을 데이터베이스로 사용

## 3. Eclipse 프로젝트와 JDBC 드라이버 등록
- **Java Project** 생성 (강의 예시 프로젝트 이름 : `SqlitePractice`)
- 프로젝트의 `lib` 폴더에 **sqlite-jdbc JAR** 파일 추가
- **Build Path → Configure Build Path → Libraries → Classpath → Add JARs**에서 라이브러리 등록
- 강의자료 기준 드라이버 예시 : `sqlite-jdbc-3.46.1.3.jar`
- `Referenced Libraries`에서 등록 여부 확인
- 환경 설정과 라이브러리 등록 여부를 먼저 확인해야 DB 접속 실습 가능

## 4. SQLite 연결 코드
- **DriverManager.getConnection()** : JDBC URL을 이용해 DB 연결
- SQLite JDBC URL : `jdbc:sqlite:shop.db`
- 지정된 파일이 없으면 일반적인 SQLite JDBC 연결에서 새 DB 파일이 생성될 수 있음
- **try-with-resources**로 Connection을 자동 정리
- 파일을 어디에 저장할지 작업 디렉터리·경로를 확인

```java
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DbConnectTest {
    public static void main(String[] args) {
        String url = "jdbc:sqlite:shop.db";
        try (Connection conn = DriverManager.getConnection(url)) {
            System.out.println("SQLite 데이터베이스 연결 성공!");
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
}
```

## 5. SQL 분류
- **DDL(Data Definition Language)** : 테이블 등의 구조 정의
  - `CREATE TABLE` : 테이블 생성
- **DML(Data Manipulation Language)** : 데이터 삽입·조회·수정·삭제
  - `INSERT`, `SELECT`, `UPDATE`, `DELETE`
- **CRUD** : Create, Read, Update, Delete
- **DB Browser for SQLite** : SQLite DB 파일의 테이블과 SQL 실행 결과를 확인할 수 있는 도구

## 6. 상품 테이블 생성
- 강의 예제는 **products** 테이블에 상품 이름·카테고리·가격·재고를 저장
- **INTEGER** : 정수 / **TEXT** : 문자열 / **REAL** : 실수
- **PRIMARY KEY AUTOINCREMENT** : 기본 키를 정수형 자동 증가 값으로 관리
- **NOT NULL** : 필수 입력 / **DEFAULT 0** : 기본값 0

```sql
CREATE TABLE IF NOT EXISTS products (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    category TEXT NOT NULL,
    price INTEGER NOT NULL,
    stock INTEGER DEFAULT 0
);
```

## 7. 데이터 추가·조회
- **INSERT INTO** : 테이블에 새 레코드 저장
- **SELECT** : 필요한 열과 행 조회
- **WHERE** : 조건 필터링 / **AND** : 여러 조건 결합
- **LIKE** : 문자열 패턴 검색
- **ORDER BY ASC / DESC** : 오름차순·내림차순 정렬
- **LIMIT** : 조회할 데이터 건수 제한

```sql
SELECT name, price FROM products
WHERE price >= 30000
ORDER BY price DESC
LIMIT 3;
```

## 8. 데이터 수정·삭제
- **UPDATE / SET** : 기존 레코드의 값 변경
- **DELETE FROM** : 조건에 맞는 레코드 삭제
- **WHERE 절**을 생략하면 전체 행이 변경되거나 삭제될 수 있으므로 주의
- 실행 전 **같은 WHERE 조건으로 SELECT 조회**하여 대상을 확인

```sql
UPDATE products SET stock = 20 WHERE id = 1;
DELETE FROM products WHERE id = 2;
```

## 9. 조건 검색과 집계
- **BETWEEN A AND B** : 두 경계값을 포함하는 범위 조건
- **COUNT()** : 데이터 개수
- **MAX()** : 최대값
- **SUM()** : 합계
- **GROUP BY** : 특정 기준으로 데이터를 그룹화

```sql
SELECT name, price FROM products
WHERE price BETWEEN 20000 AND 100000
ORDER BY price ASC;

SELECT category, MAX(price) AS max_price
FROM products GROUP BY category;

SELECT SUM(price * stock) AS total_inventory_value
FROM products;
```

## 10. 실습 미션과 확인
- 가격 20,000~100,000원 상품 검색
- 재고 15개 미만 상품 조회
- 특정 상품 가격을 29,000원으로 수정
- 카테고리별 최고 가격 조회
- 전체 상품의 재고 자산 가치 합산
- 결과가 기대와 다르면 **DB 파일 경로·테이블·WHERE 조건·JDBC 연결**을 확인

## 11. 핵심 정리
- **SQLite = 로컬 파일 기반 DB / JDBC = Java에서 DB를 다루는 API**
- **Eclipse 드라이버 등록 → JDBC 연결 → SQL 실행 → 결과 확인** 흐름 복습
- **CREATE / INSERT / SELECT / UPDATE / DELETE**와 WHERE·정렬·집계 연습
- 특히 UPDATE·DELETE에서는 **WHERE 조건을 확인**하는 습관이 중요
