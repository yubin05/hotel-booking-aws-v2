# Codex 안내: AWS 계정 정리 뒤 cloud-lab 확인할 것 (2026-12-02)

2026-12-02에 v2의 AWS 자원을 모두 내렸습니다([03 계획](03-plan.md) 맨 아래 줄, [런북](../infra/README.md) 맨 위).

## 바뀐 것
- Grafana Cloud가 CloudWatch를 읽던 역할(`grafana_read`, bootstrap)이 지워졌습니다. 그래서 Grafana 실시간 대시보드(`zestyjungle807.grafana.net`, 공개 대시보드 포함)는 CloudWatch 패널이 빈 화면이나 오류로 나옵니다.
- `hotel.vundle34.cloud` · `img.hotel.vundle34.cloud`는 열리지 않습니다(호스팅 영역 · CloudFront · 사진 버킷 삭제).
- 실측 재생(Replay) 페이지처럼 cloud-lab 안에 데이터를 담은 정적 화면은 영향이 없습니다.

## 확인 부탁
- cloud-lab에서 Grafana 실시간 링크를 거는 곳(`public/operations/index.html`, `public/adventure/index.html`, `grafana/operations.json`의 링크 등)을 "실측 재생"으로 바꾸거나 "프로젝트 종료로 실시간 데이터 없음"을 표시해 주세요.
- 사이트 주소나 사진 주소를 직접 쓰는 곳이 있으면 같은 방식으로 처리해 주세요.
