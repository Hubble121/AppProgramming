# 웹자바프로그래밍입문 15장 내용 정리

## 1. 커넥션 풀(Connection Pool)
- **Connection** : Java 프로그램과 데이터베이스 사이의 연결 객체
- **커넥션 풀(Connection Pool)** : DB 연결 객체를 미리 생성해 보관하고 재사용하는 방식
- DB에 접근할 때마다 연결을 새로 만들고 끊는 방식은 비효율적일 수 있음
- 커넥션 풀을 사용하면 **연결 요청 → 사용 → 풀에 반환** 순서로 처리

## 2. 커넥션 풀의 동작 과정
1. Tomcat이 설정에 따라 DB 연결을 관리
2. 웹 애플리케이션이 풀에 Connection 요청
3. 풀에서 사용할 수 있는 Connection 제공
4. SQL 실행 및 데이터 조회
5. 사용이 끝나면 `close()`를 호출하여 Connection을 **풀에 반환**
- 실제 데이터베이스 연결을 매번 새로 생성하지 않아도 됨

## 3. 커넥션 풀 사용을 위한 구성
- **설정 파일** : Tomcat에 커넥션 풀 자원을 등록
- **JNDI** : 이름으로 서버에 등록된 자원을 찾아 사용하는 Java API
- **DataSource** : DB 연결을 제공하는 객체
- 프로그램은 `DriverManager.getConnection()` 대신 **DataSource.getConnection()**을 사용

## 4. Tomcat의 Resource 설정
- Eclipse의 **Servers → context.xml → Source**에서 설정
- `<Context>` 요소 안에 **`<Resource>`**를 추가
- 주요 속성
  - **name** : `jdbc/mariadb` (JNDI로 조회할 자원 이름)
  - **auth** : `Container`
  - **type** : `javax.sql.DataSource`
  - **driverClassName** : `org.mariadb.jdbc.Driver`
  - **url** : `jdbc:mariadb://localhost:3308/jspdb`
  - **username / password** : DB 접속 계정과 비밀번호
  - **maxTotal** : 풀에서 관리하는 최대 연결 수(강의 예제는 8)
  - **maxWaitMillis** : 연결을 기다리는 최대 시간(강의 예제는 -1)
- 설정 후 **Tomcat을 재시작**하여 변경 사항 적용
- GitHub에 공개하는 실제 프로젝트에는 DB 비밀번호를 직접 기록하지 않도록 주의

## 5. JNDI로 DataSource 조회
- **InitialContext** : JNDI 이름을 이용해 자원을 조회하는 시작 객체
- **lookup()** : 지정한 이름의 등록 자원을 찾는 메서드
- `java:comp/env/jdbc/mariadb` : 강의자료에서 사용하는 JNDI 경로

```java
Context context = new InitialContext();
DataSource dataSource = (DataSource) context.lookup(
        "java:comp/env/jdbc/mariadb");
```

- 주요 import : `javax.naming.*`, `javax.sql.DataSource`, `java.sql.*`
- JNDI 조회에 실패하면 `NamingException` 등이 발생할 수 있음

## 6. DataSource를 이용한 DB 처리
- `dataSource.getConnection()`으로 풀에서 Connection을 가져옴
- `Statement`와 `ResultSet`으로 SQL 실행 및 조회
- **try-with-resources**를 사용해 작업 후 Connection과 관련 자원 자동 정리

```java
try (
    Connection conn = dataSource.getConnection();
    Statement stmt = conn.createStatement();
    ResultSet rs = stmt.executeQuery("select * from board");
) {
    while (rs.next()) {
        System.out.println(rs.getString("title"));
    }
} catch (Exception e) {
    e.printStackTrace();
}
```

- 위 코드는 **연결 조회와 자원 정리 흐름**을 간략화한 예시

## 7. 기존 게시판 DAO에 커넥션 풀 적용
- **BoardDao**의 DB 연결 부분을 커넥션 풀 방식으로 변경
- **생성자**에서 `InitialContext`와 `lookup()`으로 DataSource 준비
- **selectList()** 등 DB 처리 메서드에서 `dataSource.getConnection()`으로 연결 획득
- DAO의 게시글 조회·추가·수정·삭제 목적은 유지하고 **연결 획득 방식만 변경**
- JSP, Controller, Service 등의 기존 역할 분리 구조는 유지

## 8. 핵심 정리
- 커넥션 풀은 **DB 연결을 재사용**하여 불필요한 연결 생성 비용을 줄임
- **Tomcat Resource → JNDI lookup → DataSource → Connection** 순서 이해
- `Connection.close()`는 풀 사용 시 연결을 재사용할 수 있도록 반환하는 동작
- **BoardDao**에서 DataSource를 활용하면 DB 접근 코드의 연결 방식을 공통 관리 가능
