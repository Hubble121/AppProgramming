# feature-development — 기능 구현 순서

요구사항 R-ID 선택 → PRD 인수 조건과 현재 코드 확인 → 작업 범위 기록 →
`implement-prd-feature` 및 `effective-dart` 적용 →
`dart format` → `flutter analyze` → `flutter test` →
화면 직접 확인 → 결과와 변경 파일을 `.agents/verification_log.md`, `IMPLEMENTATION.md`에 반영.

사용자가 커밋/푸시를 별도 요청하기 전에는 로컬 파일만 수정합니다.

실패한 검사는 bug-fix.md 절차로 원인을 확인하고 같은 검사 및 전체 회귀 검사를 재실행합니다.
