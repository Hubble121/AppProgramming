# 웹자바프로그래밍입문 14장 내용 정리

## 1. 페이지네이션(Pagination)
- **페이지네이션** : 게시글 목록을 일정한 개수로 나누어 페이지별로 보여주는 기능
- 전체 게시글을 매번 출력하지 않고 **현재 페이지에 해당하는 게시글**만 조회
- 강의 예제에서는 **한 페이지당 게시글 5개**를 표시
- **GET 요청**으로 페이지 번호 전달 : `/list?page=2`
- 페이지 번호를 전달하지 않으면 **1페이지**로 처리

## 2. DAO에서 일부 게시글 조회
- `BoardDao.selectList(int start, int listSize)` : 시작 위치부터 지정한 개수의 게시글 조회
- SQL의 **LIMIT**을 이용해 조회할 행의 범위를 제한
- 글 번호가 큰 순서로 정렬하고 필요한 만큼만 가져옴

```sql
SELECT * FROM board ORDER BY num DESC LIMIT 5, 5;
```

- `LIMIT 5, 5` : 0부터 세었을 때 **5번째 인덱스부터 5개** 조회
- 첫 번째 페이지에서는 `LIMIT 0, 5` 사용

## 3. Service에서 시작 위치 계산
- **listSize** : 페이지당 보여줄 게시글 수
- 현재 페이지 번호를 이용해 시작 레코드 위치를 계산
- **시작 위치 = (페이지 번호 - 1) × 페이지 크기**

```java
private static final int listSize = 5;

public ArrayList<BoardDto> getMsgList(int pageNo) {
    return new BoardDao().selectList((pageNo - 1) * listSize, listSize);
}
```

- 예 : 1페이지 → 0, 2페이지 → 5, 3페이지 → 10부터 조회

## 4. Controller에서 페이지 번호 전달
- `request.getParameter("page")` : URL로 전달된 페이지 번호 확인
- 값이 없으면 기본값 **1** 사용
- Service로 목록 조회를 요청한 뒤 `msgList`를 request 속성에 저장
- `list.jsp`로 Forward하여 결과 출력

```java
String tmp = request.getParameter("page");
int pageNo = (tmp != null && tmp.length() > 0)
        ? Integer.parseInt(tmp) : 1;

request.setAttribute("msgList",
        new BoardService().getMsgList(pageNo));
```

## 5. Pagination DTO
- **Pagination 클래스** : 각 페이지 링크를 표시하기 위한 데이터 저장
- **display** : 화면에 표시할 글자(페이지 번호, 이전, 다음)
- **pageNo** : 클릭했을 때 이동할 페이지 번호
- **curPage** : 현재 페이지인지 구분하는 boolean 값
- 일반 게시글 DTO와 별도로 **페이지 이동 정보**를 관리

## 6. 전체 게시글 수와 페이지 수
- **BoardDao.getNumRecords()** : 게시판의 전체 게시글 개수 조회
- `COUNT(*)`로 게시글 수를 계산

```sql
SELECT COUNT(*) FROM board;
```

- **전체 페이지 수** : 전체 게시글 수 ÷ 페이지당 글 수를 올림 처리
- `Math.ceil()`을 이용해 마지막 페이지의 게시글 수가 적어도 페이지로 계산

```java
int numRecords = dao.getNumRecords();
int numPages = (int) Math.ceil((double) numRecords / listSize);
```

## 7. 페이지 링크 구간 계산
- 강의 예제에서는 한 번에 **페이지 링크 3개**를 표시
- **paginationSize = 3** : 1~3 / 4~6 / 7~9와 같은 묶음
- `firstLink` : 현재 묶음에서 처음 표시할 페이지
- `lastLink` : 마지막으로 표시할 페이지. 전체 페이지 수를 초과하지 않도록 조정

```java
private static final int paginationSize = 3;

int firstLink = ((pageNo - 1) / paginationSize)
        * paginationSize + 1;
int lastLink = Math.min(firstLink + paginationSize - 1, numPages);
```

- **이전** : 앞쪽 페이지 묶음이 있으면 `firstLink - 1`로 이동
- **다음** : 뒤쪽 페이지 묶음이 있으면 `lastLink + 1`로 이동

## 8. JSTL과 EL로 페이지네이션 출력
- Controller가 `BoardService.getPagination(pageNo)`를 호출해 링크 목록을 가져옴
- `request.setAttribute("pgnList", ...)` : 페이지 이동 정보 전달
- `list.jsp`에서 **JSTL `<c:forEach>`**로 링크 반복 출력
- **EL**의 `${pgn.display}`, `${pgn.pageNo}`, `${pgn.curPage}`를 사용
- 현재 페이지는 밑줄 등으로 구별하고, 링크를 클릭하면 `list?page=번호`로 이동

## 9. 게시판의 화면 이동
- **list → view** : 글 제목 클릭 시 상세 페이지
- **list → write → insert** : 새 글 작성
- **view → write → update** : 기존 글 수정
- **view → delete** : 게시글 삭제
- 목록 화면으로 돌아올 때 페이지 번호를 유지할 필요가 있는지 검토
- 사용자가 클릭하는 **URL과 Controller의 처리 경로**를 일치시킴

## 10. 핵심 정리
- **페이지 번호 → 시작 위치 계산 → DAO에서 일부 조회 → JSP 출력**의 흐름
- `LIMIT` : 지정된 범위만 조회 / `COUNT(*)` : 전체 게시글 개수 조회
- **Pagination DTO**는 이전·다음 및 현재 페이지 표시 정보를 관리
- **Service는 페이지 계산**, **DAO는 SQL 조회**, **Controller는 요청·화면 이동** 담당
- `JSTL`과 `EL`로 목록 아래 페이지 링크를 출력
