# 2026-12-02 계정 정리: 월 예산은 bootstrap destroy 전에 state에서 빼서(terraform state rm) 계정에 남김
# 남긴 설정: 이름 hotel-booking-aws-v2, COST · MONTHLY · 한도 $1,
#           실제(ACTUAL) 청구액이 $0.01을 넘으면 budget_alert_email로 이메일
# 크레딧은 기본 포함(IncludeCredit 기본 true)이라 크레딧으로 덮인 사용은 알리지 않고 실제로 부과되는 돈만 알림
# 원래 설정(월 $50, 실제 50 · 80 · 100%, 예측 100%)과 import 블록은 git 기록(이 커밋 이전)에 있음
