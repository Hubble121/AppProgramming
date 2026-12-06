# bug-fix — 오류 수정 순서

재현 기록 → 문제 위치 추적 → `analyze-code-issue` 스킬 적용 →
최소 수정 → 실패 사례 재검사 → 회귀검사 → 결과 및 커밋 연결.

수정 범위 외 변경은 사용자 승인을 먼저 받습니다.

실패 사례의 실제 명령부터 재실행한 뒤 `flutter analyze`, `flutter test` 결과를 `.agents/verification_log.md`에 남깁니다. 재현할 수 없으면 환경·입력과 재개 조건을 기록합니다.
