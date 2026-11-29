# 인수인계: Cloud Lab `/dr/` · 운영 관제 Replay — 도쿄 DR 실측 데이터 (2026-11-29, Claude → Codex)

대상 페이지: https://cloud-lab-theta.vercel.app/dr/ (Cloud Lab 저장소는 Codex 담당). 숫자 · 표현 규칙은 [handoff-2026-11-29-portfolio.md](handoff-2026-11-29-portfolio.md) 1 · 2절과 같다(이 문서는 데이터 파일과 장면 중심).

## 1. 만들 장면 (추천)

| 장면 | 회차 (폴더) | 보여 줄 것 |
|---|---|---|
| **A. 최종 조건 DR 전환** (대표) | 11-28 3회차 `region-20261128-172907` (RTO 756.9초 = 3회 중앙) | 서울 앱 0대(t0) → 손님 실패 → 도쿄 승격 · 인프라(VPC origin이 가장 긴 길) → 주소 전환 → 도쿄 첫 예약 → Multi-AZ 보강(실패 0) → 서울 복귀 |
| **B. 서울 통째 장애 · 실제 유실** | 11-29 `region-20261129-200402` | 도쿄 복제 멈춤(DB가 죽은 순간) → 서울 서브넷 6개 차단 → 부하 1,000명 중 전환 → 차단 해제 후 "서울 140,120 − 도쿄 140,119 = 유실 1건" |
| C. 3회 비교 (선택) | 11-28 1 · 2 · 3회차 | RTO 801.9 · 746.6 · 756.9초, 차이는 VPC origin 생성 9분 12초 · 8분 17초 · 8분 27초 |

## 2. 파일 (PC `C:/dev/hotel-booking-aws-v2/drill/results/<폴더>/`, git 제외 · Drive `hotel-booking-results/<날짜>/drill-results/`에 복사본)

| 파일 | 형식 | 쓰임 |
|---|---|---|
| `marks.log` | 한 줄 = `이름 시각(ms, epoch) [값]`. 주요 이름: `start` `t0` `replica_lag_s` `tokyo_apply` `tokyo_db_writable` `tokyo_done` `global_to_tokyo_apply` `global_to_tokyo_done` `rto_end` `tokyo_multi_az_apply/_done` `failback_start` `tokyo_stopped` `checksum_ok` `seoul_healthy` `global_to_seoul_done` `failback_end` `end`. 11-29만: `replication_stopped`(값 = 멈춘 시각 DB 시계 UTC) `fis_cut` `fis_stop` `tokyo_before_t0` `seoul_before_t0` | 타임라인 단계 |
| `writer.log` | 첫 줄 `# run=...`, 이후 TSV `시각ms  write|read  순번  HTTP상태(0=무응답)  응답ms  응답한곳(리전/AZ/태스크)  예약ID` | 손님 성공 · 실패 점 그래프, 서울 → 도쿄 → 서울 응답 리전 변화 |
| `db-state.log` | `시각ms 상태 원본ARN|None` (10초마다) | 도쿄 DB: 복제본(available + ARN) → modifying → 승격(available None) |
| `dr-alert-history.json` | CloudWatch 경보 이력(`AlarmHistoryItems[].Timestamp/HistorySummary`) | Slack 알림 시점(ALARM · OK) |
| `report.md` | 사람이 읽는 요약(RTO · 손님 오류 표 · 단계 오프셋) | 숫자 대조용 |
| `grafana/replay-rows.json` | `id, label, unit, source, duration, measuredAt, points` 시계열(서울 · 도쿄 ECS · ALB · RDS · Standby) | 관제 Replay |
| `grafana/manifest.json` | 패널별 `observed / no_data / error` + 조회 구간(UTC) | No Data 구간 표시 |

- 11-28 Grafana 구간: 1회차 14:50 ~ 15:45, 2회차 16:08 ~ 16:44, 3회차 17:10 ~ 18:00 (KST). 11-29: 19:50 ~ 20:39
- 관측 41 / 44 (11-29는 39 / 44). **No Data를 0이나 직선으로 메우지 않는다**(장애 · 리소스 없음 구간 그대로)

## 3. 공개 전 지울 것 (익명화)

- 계정 ID(`248563009287`), ARN, ECS TaskId · 대상 그룹 이름(`replay-rows.json`), `writer.log`의 예약 ID · 태스크 ID 끝자리, FIS 실험 ID
- 화면에는 리전 · AZ · 단계 이름 · 시각 오프셋(t0 기준 초)만

## 4. 장면별 핵심 숫자 (대조용)

- **A (11-28 3회차):** t0 17:30:19 → DB 쓰기 가능 +143초 → 도쿄 apply 끝 +665초(VPC origin 8분 27초) → **첫 도쿄 예약 +756.9초**(측정기 기준, 주소 전환 apply가 끝나기 전 +781초보다 먼저 성공) → Multi-AZ 593초 · 실패 0 → 되돌리기 366초. Slack ALARM +5분 37초, OK 전환 뒤 +4분 36초
- **B (11-29):** 복제 멈춤 20:05:52 → 차단 t0 20:06:24(적용 20:06:46) → DB 쓰기 가능 +148초 → 도쿄 apply 691초(VPC origin 9분 13초) → **첫 도쿄 예약 +816.2초** → Multi-AZ 604초 · 실패 0/581 → 차단 해제 20:31:18 → **유실 집계 1건** → 되돌리기 477초. Slack ALARM t0 + 4분 42초. 부하 k6 1,000명(평균 898 요청/초)
- B의 `report.md` "잃은 쓰기 30건"은 t0 기준이라 멈춤 → 차단 사이 32초의 쓰기를 셈. **장면에는 "유실 1건"(멈춘 시각 기준)만**, 30건은 "실제 장애면 실패로 끝났을 요청"으로 설명하거나 생략

## 5. Grafana 대시보드에서 고칠 것

- **도쿄 · RDS ReplicaLag 패널 4회 모두 No Data** — CLI(`get-metric-statistics` 60초 Maximum)로는 0.0 · 1.0 · -1을 읽음. 패널 쿼리의 리전 · 차원 · 통계 확인. 복제를 멈추면 **-1**이 찍히니 장면 B에서 보여 주기 좋음
- 도쿄 ALB 요청 수 · 5xx · 응답 p95, 도쿄 앱(EMF) 패널이 없음. CloudWatch 1분 지표는 15일 보관이라 지금 추가하고 `node scripts/collect-grafana-operations.cjs --from <ISO> --to <ISO> --out <폴더>`로 같은 구간을 다시 뽑을 수 있음(11-28 · 29 구간은 12-13 · 14까지)
- 서울 앱 5xx 패널 No Data 2개는 정상(앱 0대 · 차단이라 ALB가 직접 503)
