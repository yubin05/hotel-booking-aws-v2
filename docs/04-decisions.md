# 04. 설계 결정 기록 (ADR)

무엇을 골랐는지보다 **왜 그랬고 무엇을 버렸는지**를 남깁니다. ADR-001~015는 2026-11-03 설계 검토에서, 016부터는 1단계(2026-11-09)에서 내렸으며, [01 시나리오](01-scenario.md)의 가정이 바뀌면 다시 검토합니다.

**여기에는 아키텍처 결정만 남긴다**: 구조 · 비기능 특성 · 의존성 · 인터페이스 · 만드는 기법에 영향을 주는 결정([Nygard](https://www.cognitect.com/blog/2011/11/15/documenting-architecture-decisions)). 실험 조건은 [07 실험](07-experiments.md), 진행 · 범위 · 포트폴리오는 [03 계획](03-plan.md), 앱 기능 세부는 [앱 저장소](https://github.com/yubin05/hotel-booking-app)에 둔다. 번호는 다시 쓰지 않는다.

| ADR | 결정 |
|---|---|
| [001](#adr-001) | 멀티클라우드 DR을 쓰지 않는다 |
| [002](#adr-002) | SaaS·PaaS 조합 대신 AWS로 이관한다 |
| [003](#adr-003) | EKS·EC2 대신 ECS Fargate |
| [004](#adr-004) | 마이크로서비스 대신 모듈러 모놀리스 |
| [005](#adr-005) | Aurora 대신 RDS for MySQL |
| [006](#adr-006) | API Gateway 대신 CloudFront VPC Origin + Internal ALB |
| [007](#adr-007) | Cognito 대신 앱 자체 JWT |
| [008](#adr-008) | DMS CDC 대신 덤프로 이관 |
| [009](#adr-009) | DR 전략: Multi-AZ + 리전 간 Backup & Restore |
| [010](#adr-010) | CI/CD: GitHub Actions + ECS 롤링 + 자동 롤백 |
| [011](#adr-011) | Terraform: 작은 범용 모듈 없이, regional만 모듈 + 리전별 루트 |
| [012](#adr-012) | 리전 전환은 DNS가 아니라 CloudFront 원본 전환 |
| [013](#adr-013) | 정적 프론트를 앱 컨테이너에 포함 |
| [014](#adr-014) | 선착순 쿠폰은 DB 조건부 갱신으로 처리 |
| [015](#adr-015) | 예정된 급증은 예약 스케일링, 예상 못 한 급증은 목표 추적 |
| [018](#adr-018) | 루트는 잠그고, 평소엔 최소 권한 + 관리자는 역할 전환 |
| [020](#adr-020) | 이미지 저장소: Docker Hub 대신 ECR |
| [022](#adr-022) | 이미지 태그는 커밋 SHA |
| [025](#adr-025) | bootstrap은 관리자 역할로 1회 적용, state는 도쿄 버킷 하나에 계정 전용 이름으로 |
| [026](#adr-026) | GitHub OIDC 역할은 main 브랜치만, 권한 정책은 리소스 이름이 정해지는 2-2에서 |
| [027](#adr-027) | 예산 알림은 콘솔 예산을 import, 이메일은 커밋하지 않는 tfvars로 |
| [028](#adr-028) | 평소 사용자의 state 권한은 루트별 허용 목록, bootstrap은 제외 |
| [029](#adr-029) | ECS 실행 역할은 bootstrap에서 관리자가 만들고, 평소 사용자 · CD에는 PassRole만 |
| [030](#adr-030) | 리소스 이름은 `hotel-booking-aws-v2` 접두사, 서울 · 도쿄 같은 이름 |
| [031](#adr-031) | 스키마 변경은 CD가 일회성 ECS 태스크로 먼저 적용, 앱과 DB 계정 분리 |
| [032](#adr-032) | 서비스 연결 역할은 필요한 것 전부를 bootstrap에서 관리한다 |
| [033](#adr-033) | VPC 주소 대역은 리전마다 겹치지 않게 /16으로 (서울 10.0, 도쿄 10.1) |
| [034](#adr-034) | 출구는 AZ마다 NAT Gateway(포트폴리오 평소 1개) + S3 게이트웨이 엔드포인트 |
| [035](#adr-035) | CloudFront는 유지하고 숙소 사진은 전용 도메인 CDN으로 (진입점 재검토) |
| [036](#adr-036) | 장애 종류별 복구 목표 (잠정: AZ 10분, 리전 1시간) |
| [037](#adr-037) | 예약 알림은 이메일(SES) + 카카오톡("나에게 보내기") 두 채널 |
| [038](#adr-038) | 평소 사용자 권한은 고객 관리형 정책 2개(v2 · legacy)로, bootstrap이 관리 |
| [039](#adr-039) | 태스크 정의 설정은 Terraform 모듈, 이미지는 CD (ECS의 최신 리비전을 읽어 교체) |
| [040](#adr-040) | ECR 저장소는 bootstrap(상시), 서울에 push하면 도쿄로 자동 복제 |
| [041](#adr-041) | 비밀값은 쓰기 전용으로 넣어 state에 남기지 않고(금고는 bootstrap · 도쿄 복제), DB 관리자 비밀번호는 RDS가 관리 |
| [042](#adr-042) | RDS는 apply마다 새로 만들고 시드를 다시 넣음, 백업 7일은 켜되 destroy 때 같이 삭제 |
| [044](#adr-044) | 스키마 태스크는 RDS 관리자로 적용하고 앱 계정은 읽기 · 쓰기만, 배포마다 실행해도 같은 결과(IF NOT EXISTS), 시드 · 운영 규모 데이터는 빈 DB에만 |
| [045](#adr-045) | DB 접속은 TLS로 하고 앱이 RDS 인증서 · 주소까지 확인, RDS는 암호화하지 않은 접속을 거부 |
| [046](#adr-046) | CD 2부: CI가 테스트 통과 뒤 CD를 불러내고(재사용 워크플로), 배포 단계는 AWS CLI, 스키마 태스크 로그는 CD 화면에 |
| [047](#adr-047) | 워크플로의 외부 액션은 커밋 해시로 고정하고 Dependabot이 갱신 PR을 만든다 |
| [048](#adr-048) | 도메인 주소록(Route 53 퍼블릭 호스팅 영역)은 bootstrap에 상시로, 레코드는 global에서 CloudFront와 함께 |
| [049](#adr-049) | CloudFront → ALB 구간도 HTTPS로, ALB 입구는 VPC Origin 전용 보안 그룹만 |
| [050](#adr-050) | WAF는 앱의 약점에서 골라 요청 수 제한 2개 + 관리형 4개로, global에서 CloudFront와 함께 만들고 지움 |
| [051](#adr-051) | CloudFront 캐시는 앱이 붙인 Cache-Control을 따르고, `/api/*`는 보관하지 않음 |
| [052](#adr-052) | global 루트는 서울과 함께 매일 만들고 지움 (올릴 때 seoul → global, 내릴 때 global → seoul) |
| [053](#adr-053) | global용 평소 권한은 세 번째 고객 관리형 정책 `operator-edge`로 나눔 |
| [054](#adr-054) | 로그인 실패는 입력한 이메일마다 DB에 세어, 15분 안에 5번 틀리면 15분 잠금 |
| [055](#adr-055) | 숙소 사진은 숙소 · 객실마다 고유 파일을 640 · 1200 WebP로 미리 만들어 S3(상시, 도쿄 복제)에, 사진 CloudFront는 global, DB에는 크기 없는 주소 |
| [057](#adr-057) | 계정 기본 보안: CloudTrail(90일) · GuardDuty(3개 리전)는 상시, Config + Security Hub CSPM은 하루 켜서 잰 뒤 예산 여유 안이면 상시 |
| [061](#adr-061) | 관제 화면은 CloudWatch 고해상도 사용자 지표(앱이 EMF로 1초) + 도쿄(관찰 리전)의 비공개 Grafana, 바깥에는 스냅샷으로 보여 준다 |
| [062](#adr-062) | 리전 복원은 RDS 자동 백업의 리전 간 복제 + 도쿄 apply 한 번에 시점 복원, 되돌리기는 덤프 이관 도구 재사용 |
| [064](#adr-064) | 실험 관제는 Grafana Cloud 무료(k6 → Prometheus 원격 쓰기, CloudWatch는 키 없는 Assume Role), 공개 LIVE는 외부 공유 대시보드, REPLAY는 원본에서 만든 정적 JSON |

---

<a name="adr-001"></a>
## ADR-001 멀티클라우드 DR을 쓰지 않는다

- **상황:** v1은 AWS–Azure Active-Passive DR이었다. 고객은 소규모 회사이고 벤더 종속 탈피나 규제 요구가 없다.
- **검토한 대안:**
  1. Azure 상시 대기 (v1 방식)
  2. GCP Cold DR: 암호화한 백업만 GCS에 보관하고 장애 때 환경을 생성
  3. AWS 멀티리전 Pilot Light 이상
  4. Multi-AZ + 리전 간 백업
- **결정:** 4번.
- **근거:** 장애 종류별로 맞는 대응이 다르다.

  | 장애 | 맞는 대응 |
  |---|---|
  | 서버·AZ 장애 | Multi-AZ |
  | 리전 장애 | 다른 리전 백업 또는 멀티리전 |
  | 계정 사고(탈취·정지) | 별도 계정 백업으로도 대응 가능 |
  | 벤더 리스크·규제 | 멀티클라우드 |

  AWS 전체가 동시에 멈춘 사례는 드물고, 이 고객에게는 마지막 줄의 요구가 없다.
- **결과:** 상시 대기 비용이 사라진다. 벤더 리스크는 다루지 않으며 한계로 명시한다. 2번 안을 검토하며 정리한 방법(공개키로 암호화한 백업을 HTTPS로 내보내기, 장애 중 AWS API에 의존하지 않는 전환)은 요구가 생기면 참고한다. 장애 종류별 목표 수치는 [ADR-036](#adr-036).

<a name="adr-002"></a>
## ADR-002 SaaS·PaaS 조합 대신 AWS로 이관한다

- **상황:** 운영 중인 서비스로 기존 사용자, MySQL 데이터, 백엔드 코드가 있다.
- **검토한 대안:**
  1. Vercel + Supabase: Postgres라서 DB 전환과 백엔드 재개발이 필요
  2. Vercel + 컨테이너 PaaS(Render·Railway 등) + MySQL 호환 DB 서비스(PlanetScale·TiDB Cloud 등): 기존 앱을 거의 그대로 올릴 수 있는 유력한 대안. 단, Render·Railway는 서울 리전이 없음 ([08 실제 사례 조사](08-real-cases.md#3-saaspaas-대안의-서울-리전-adr-002-근거))
  3. AWS
- **결정:** AWS.
- **근거:**
  - 기존 앱과 MySQL을 그대로 옮겨 재개발 위험을 피한다.
  - 백엔드·DB를 사설망에 두고 데이터 위치(국내 리전)를 직접 통제한다.
  - 업체 3~4곳의 계약·장애·보안을 따로 관리하지 않는다.
  - 트래픽 폭증 때 비용 상한을 설계로 통제한다([02 아키텍처 7절](02-architecture.md#7-관측과-비용-통제)).
- **결과:** 초기 구축이 느리고 인프라를 아는 사람이 필요하다. 처음 시작하는 스타트업이었다면 1·2번이 더 나은 선택이었다.

<a name="adr-003"></a>
## ADR-003 EKS·EC2 대신 ECS Fargate

- **검토한 대안:** EC2 리호스팅(실무 이관 1단계에서 흔함), ECS Fargate, EKS.
- **결정:** ECS Fargate.
- **근거:** 앱은 v1에서 이미 컨테이너로 돌아갔다. 서버를 직접 관리할 필요가 없다. 인프라 담당자 1명이라는 가정에서 EKS의 제어 플레인 비용과 운영 부담은 과하다.
- **결과:** 쿠버네티스 경험은 v2를 끝낸 뒤 같은 이미지로 별도 실습한다.

<a name="adr-004"></a>
## ADR-004 마이크로서비스 대신 모듈러 모놀리스

- **상황:** v1의 서비스 5개는 서로 동기 호출로 묶여 있었다(예약 → 인증·호텔, 리뷰 → 예약). 인증 미들웨어는 4개 서비스에 복사돼 있었다. 따로 배포하지만 따로 살 수는 없는 **분산 모놀리스**였다.
- **검토한 대안:** 마이크로서비스 유지, 단순 모놀리스, 모듈러 모놀리스.
- **결정:** 모듈러 모놀리스(인증·호텔·예약 모듈).
- **근거:** 마이크로서비스가 정당해지는 조건(서비스별 담당 팀, 서비스별 독립 확장, 다른 기술 스택)이 없다. v1 팀도 서비스가 아니라 역할(DR·CI/CD·보안·로그)로 나뉘어 있었다.
- **결과:** 배포 단위가 1개로 줄고 서비스 간 호출 실패가 사라진다. 모듈 경계는 유지하므로 필요해지면 분리할 수 있다. 구현은 v1의 인증·호텔·예약 서비스 코드를 합쳐 재사용하고, README에 v1 팀원의 기여를 표기한다.

<a name="adr-005"></a>
## ADR-005 Aurora 대신 RDS for MySQL

- **근거:** 이 규모에서 Aurora의 최소 비용과 리전 간 기능(Global Database)은 필요 이상이다. Multi-AZ와 리전 간 백업으로 요구를 충족한다. 커뮤니티 MySQL이라 덤프 이식성도 좋다.
- **검토한 대안 (2026-11-13 보강):**

  | | RDS for MySQL Multi-AZ (선택) | Aurora MySQL |
  |---|---|---|
  | 저장소 | DB마다 자기 디스크, 다른 AZ의 대기 DB로 동기 복제 | 클러스터가 공유 저장소 하나를 쓰고, 데이터가 AZ 3곳에 복사된다 |
  | 대기 DB | 읽기에 못 쓴다. 장애 때만 넘어간다 | 복제본이 읽기도 처리하고 장애 때 승격된다 |
  | 장애 조치 | 보통 60~120초 | 공유 저장소라 더 빠르다고 알려져 있다(확인 못 함) |
  | 비용 | 대기 DB만큼 약 2배 | 최소 비용이 더 크다 |

- **결과:**
  - 장애 조치 시간이 Aurora보다 길 수 있다. 4단계에서 실측해 AZ 장애 목표 10분([ADR-036](#adr-036)) 안인지 본다.
  - Multi-AZ는 설계상 상시다. DB가 멈추면 예약 전체가 멈추고, AZ 장애는 리전 장애보다 흔하며, 넘어가는 것이 자동이다. 포트폴리오에서는 비용(db.t4g.micro 기준 상시 월 약 $21 → $42)을 아끼려고 장애 테스트 때만 켠다([09 비용](09-cost-estimate.md)).

<details>
<summary>확인한 근거와 메모</summary>

- Multi-AZ는 다른 AZ에 동기 대기 복제본을 두고, 장애 조치는 보통 60~120초다([장애 조치](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/Concepts.MultiAZ.Failover.html)). 대기 DB는 읽기 트래픽에 쓸 수 없다(*"You can't use a standby replica to serve read traffic"*, [Multi-AZ](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/Concepts.MultiAZSingleStandby.html)).
- Aurora 클러스터 볼륨은 한 리전의 AZ 3곳에 데이터 복사본을 둔다([Aurora 저장소](https://docs.aws.amazon.com/AmazonRDS/latest/AuroraUserGuide/Aurora.Overview.StorageReliability.html)).

</details>

<a name="adr-006"></a>
## ADR-006 API Gateway 대신 CloudFront VPC Origin + Internal ALB

- **상황:** 백엔드를 인터넷에 노출하지 않는다는 원칙은 유지해야 한다.
- **검토한 대안:**
  - API Gateway + VPC Link + Internal ALB(v1): 거치는 단계와 설정이 가장 많다.
  - CloudFront + Public ALB(ECS는 프라이빗): 흔한 구성이고 ECS는 노출되지 않는다. 그러나 ALB가 인터넷에 열려 있어 CloudFront(WAF · 캐시)를 거치지 않고 ALB로 바로 들어오는 길이 남는다. 막으려면 CloudFront가 비밀 헤더를 붙이고 ALB가 그 헤더가 있는 요청만 넘기도록 따로 설정해야 한다([ALB 접근 제한](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/restrict-access-to-load-balancer.html)). CloudFront는 화면 캐시([ADR-013](#adr-013)), WAF, 리전 전환([ADR-012](#adr-012)) 때문에 어차피 앞에 둔다.
  - CloudFront VPC Origin + Internal ALB.
- **결정:** CloudFront VPC Origin.
- **근거:** 백엔드는 프라이빗으로 유지하면서 거치는 단계와 설정이 줄어든다. ALB까지 프라이빗 서브넷에 두고 CloudFront를 유일한 입구로 만들어(*"making CloudFront the single point of entry"*, [VPC Origin](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/private-content-vpc-origins.html)) 우회 경로가 구조적으로 없다(2026-11-13 근거 보강). API Gateway의 역할은 CloudFront·ACM(TLS), WAF(요청 제한), 앱 JWT(인증)가 나눠 맡는다.
- **결과:** API 키별 사용량 계획 같은 API Gateway 고유 기능은 없다(현재 요구 없음). 비용 절감보다는 단순화 효과가 크다.

<a name="adr-007"></a>
## ADR-007 Cognito 대신 앱 자체 JWT

- **근거:** 회원가입·로그인 정도의 범위에 비해 외부 의존과 설정이 늘어난다. 사용자 정보가 DB 백업에 함께 들어가 리전 복원 경로가 하나가 된다. Cognito는 비밀번호 해시를 내보낼 수 없어 나중에 옮기기도 어렵다.
- **결과:** 소셜 로그인·MFA는 없다(범위 밖). 비밀번호 해시와 토큰 만료를 직접 관리한다.

<a name="adr-008"></a>
## ADR-008 DMS CDC 대신 덤프로 이관

- **상황:** v1은 VPN + DMS Full Load + CDC로 이관했다. IDC 역할 DB는 `t3.micro` 1대, 시드 데이터는 31KB였다.
- **결정:** 점검 시간 중 `mysqldump`로 이관.
- **근거:** 이관 방식은 데이터 크기와 허용 중단 시간으로 고른다. 작은 DB에 점검 시간이 허용되면 덤프가 가장 단순하고 검증이 쉽다. DMS CDC는 중단을 허용할 수 없을 때 쓴다.
- **결과:** 점검 시간 동안 쓰기가 멈춘다. 그 시간을 실측해 공개한다.
- 2026-11-18 실측: **중단 시간 2분 40초**(손님이 어디서도 예약 못 한 시간 2분 8초), 12개 테이블 · 176,073행 체크섬 일치, 덤프 2.66MB. 대부분은 일회성 태스크 두 번의 시작 · 정리 대기([결과](experiments/migration.md#결과-2026-11-18-사용자-실행))
- 2026-11-18 실행 방식(3단계): 덤프는 S3를 거쳐 일회성 태스크가 RDS에 복원(VPC 피어링은 실제 IDC에 없는 연결이라 버림), 점검 중에는 503 점검 페이지. 근거 · 절차는 [3단계 실행 계획](experiments/migration.md#정한-것-2026-11-18-사용자).

<a name="adr-009"></a>
## ADR-009 DR 전략: Multi-AZ + 리전 간 Backup & Restore

- **검토한 대안:**

  | 전략 | 평소 다른 리전 상태 | 대략적인 RTO |
  |---|---|---|
  | Backup & Restore | 백업만 있음 | 시간 단위 |
  | Pilot Light | DB만 켜서 복제 | 수십 분 |
  | Warm Standby | 전체를 작게 운영 | 분 단위 |
  | Active-Active | 양쪽이 모두 트래픽 처리 | 거의 0 |

- **결정:** AZ 장애는 Multi-AZ, 리전 장애는 Backup & Restore. **→ 2026-11-22 리전 장애는 Pilot Light로 바꿈([ADR-066](#adr-066))**
- **근거:** 소규모 회사이고 리전 장애 시 수 시간 내 복구를 받아들일 수 있다고 가정했다. 평소 비용이 가장 적다.
- **결과:** RTO가 Pilot Light보다 길다. 실측값으로 제시하고, 요구가 강해지면 도쿄 읽기 복제본(Pilot Light)으로 확장한다. 목표 수치(리전 RTO 1시간)와 확장 조건은 [ADR-036](#adr-036). 리전 간 백업은 국외 보관이므로 개인정보 국외 이전 고지가 필요하다는 가정을 둔다.

<a name="adr-010"></a>
## ADR-010 CI/CD: GitHub Actions + ECS 롤링 + 자동 롤백

- **상황:** 고객사 개발팀은 이미 GitHub에서 코드를 관리하고 GitHub Actions로 CI를 돌린다([ADR-043](03-plan.md#adr-043) 시나리오). 우리(인프라팀)가 맡은 이관 범위는 인프라다.
- **검토한 대안:**

  | 대안 | 버린 이유 |
  |---|---|
  | CodePipeline + CodeBuild + CodeDeploy Blue/Green(v1 방식) | 고객사가 쓰던 도구와 일하는 방식을 바꿔야 해서 이관 범위가 개발 프로세스까지 커진다. 파이프라인 · 빌드 시간만큼 추가 과금된다(공개 저장소의 Actions 표준 러너는 무료, [ADR-043](03-plan.md#adr-043)). 아래 "다시 볼 조건"에 해당하지 않는다 |
  | Blue/Green · 카나리 | 앱이 1개이고 실패하면 자동으로 되돌아가므로 롤링으로 충분하다 |

- **결정:** GitHub Actions(CI · CD 모두 고객사 저장소, 배포 권한은 인프라팀 bootstrap이 OIDC 역할로 관리), ECS 롤링 배포, 배포 circuit breaker 자동 롤백.
- **근거:**
  - 고객사가 이미 쓰는 도구를 그대로 둬 이관 범위를 인프라로 한정한다(바꿀 이유가 없으면 고객 프로세스는 바꾸지 않는다).
  - 비용: 공개 저장소 표준 러너는 무료다.
  - 코드 · PR · CI · 배포 기록이 한곳(GitHub)에 있다.
  - v1은 개발 초반에 파이프라인이 없어 배포가 어려웠다. 그래서 처음부터 연결한다.
  - 자동 롤백(circuit breaker)과 장기 키 없는 인증(OIDC)은 Code 시리즈에서도 되므로, 도구를 고른 이유가 아니라 이 결정에 딸린 설정이다.
- **다시 볼 조건(Code 시리즈가 맞는 경우):** 소스 · 빌드 산출물이 AWS 밖으로 나가면 안 되는 규정, GitHub에 AWS 권한(OIDC 신뢰)을 열 수 없는 보안 정책, "배포는 AWS 안에서 · 기록은 CloudTrail 한곳"이 사내 표준인 경우, 트래픽을 나눠 옮기는 Blue/Green · 카나리가 필요해질 때.
- **결과:**
  - 트래픽 일부만 먼저 보내는 카나리나 Blue/Green은 없다.
  - 외부 액션은 공급망 위험이 있어 커밋 해시로 고정하고 Dependabot으로 갱신한다([ADR-047](#adr-047)).
  - 2026-11-14 근거를 고쳐 썼다. 처음에는 "롤백 · OIDC"를 근거로 적었는데 둘 다 도구와 상관없이 되는 것이라, 고객사 기존 도구 유지 · 비용 · 기록 한곳으로 바꿨다.

<a name="adr-011"></a>
## ADR-011 Terraform: 작은 범용 모듈 없이, regional만 모듈 + 리전별 루트

- **상황:** 처음(2026-11-03)에는 `regional` 루트 하나를 region 변수로 서울과 도쿄에 적용하기로 했다. 1단계(2026-11-09)에서 명령어 옵션으로 환경을 바꾸는 방식의 혼동 위험을 다시 검토해 고쳤다.
- **검토한 대안:**
  1. `regional` 루트 하나에 `-var region`과 state 경로 옵션을 바꿔 가며 적용(처음 결정): 리전과 state를 옵션 두 개로 따로 고르므로, 짝이 어긋나면 서울 state가 도쿄 내용으로 덮이고 서울 리소스가 Terraform 관리 밖으로 빠진다(요금은 계속 나간다).
  2. 리소스 1~2개를 감싸는 작은 범용 모듈(vpc, ec2 등): 앱이 1개라 다시 쓸 곳이 없고 읽기만 어려워진다.
  3. 공통 값 모듈로 provider 설정 공유: provider 설정은 루트마다 두는 것이 Terraform 규칙이라(모듈은 불러 준 루트의 설정을 물려받는다) 모듈로 공유할 수 없다.
- **결정:** `bootstrap`·`global`·`legacy`·`seoul`·`tokyo` 루트로 나눈다. 서울과 도쿄에 똑같이 만드는 리소스는 `modules/regional` 하나에 두고, `seoul`·`tokyo` 루트는 리전·state 위치·provider를 파일에 고정한 채 이 모듈을 호출한다. 실행은 각 루트 폴더에서 `terraform apply`·`destroy`만 쓰고, `-var`·`-backend-config` 같은 옵션으로 환경을 바꾸지 않는다. 앱을 바꿀 때 필요한 값(이미지, 포트, 헬스체크 경로, CPU·메모리, 스키마 변경 명령)만 변수로 뺀다.
- **근거:** 환경이 폴더에 고정돼 섞일 수 없다. 리전 복원 드릴이 `cd tokyo && terraform apply`로 단순해진다. 서울과 도쿄의 state가 분리돼 있어 서울 장애 중에도 도쿄만 적용할 수 있다.
- **결과:** 루트마다 provider 설정이 짧게 반복되는 것은 받아들인다. 두 번째 앱이 생기면 그때 공통 부분을 더 모듈로 뽑는다. legacy는 환경이 하나라 모듈 없이 둔다.

<a name="adr-012"></a>
## ADR-012 리전 전환은 DNS가 아니라 CloudFront 원본 전환

- **상황:** 리전 장애 때 도쿄에 복원한 환경으로 사용자 트래픽을 보내야 한다.
- **검토한 대안:** 리전별 CloudFront를 두고 Route 53 레코드 전환, 하나의 CloudFront에서 원본만 전환.
- **결정:** 원본 전환(`active_region` 변수).
- **근거:** CloudFront는 글로벌 서비스라 서울 장애의 영향을 받지 않는다. DNS 캐시 지연이 없고, 같은 도메인을 CloudFront 배포 두 개에 동시에 붙일 수 없는 제약도 피한다.
- **결과:** CloudFront 설정 반영 시간에 의존하므로 실측한다. 다른 리전 VPC Origin으로 전환이 가능한지는 global 루트를 만들 때 PoC로 확인한다([ADR-035](#adr-035)). 글로벌 서비스 자체의 장애는 범위 밖이다.
- **자동이 아니라 사람이 전환하는 이유 (2026-11-13 보강):**
  1. 도쿄는 평소 비어 있어(Backup & Restore) 복원이 끝나기 전에는 넘어갈 곳이 없다.
  2. 복원된 예약 데이터를 검증한 뒤에 손님을 보내야 한다.
  3. 잠깐 흔들린 것을 장애로 오인해 자동으로 넘어가면 서울과 도쿄가 동시에 예약을 받는 데이터 분기가 생겨 같은 객실이 두 번 팔릴 수 있다.
  4. 짧은 장애는 기다리는 편이 빠르다. 서울 리전의 공개된 대형 장애는 84분이었다([08 6절](08-real-cases.md)). 그래서 "몇 분 지나도 회복되지 않으면 도쿄 복원을 시작한다"는 장애 선언 기준을 5단계에서 정한다.

  사진은 읽기만 해서 2·3번 문제가 없으므로 CloudFront 원본 장애 조치로 자동 전환한다([ADR-035](#adr-035)).

<a name="adr-013"></a>
## ADR-013 정적 프론트를 앱 컨테이너에 포함

- **상황:** 화면은 v1의 정적 파일에서 시작해 React(app/web)로 다시 만들었다. 빌드 결과는 정적 파일이다.
- **검토한 대안:** S3 + OAC로 따로 배포, 앱 컨테이너에 포함.
- **결정:** 앱 컨테이너에 포함하고 Express가 API와 함께 내보낸다.
- **근거:** 배포물이 1개라 프론트와 API 버전이 항상 맞는다. 리전 복원 때 S3 버킷·접근 설정·복제를 따로 챙기지 않아도 된다. CloudFront가 화면 파일을 캐시하므로 서버 부담은 작다.
- **결과:** 화면만 따로 배포할 수 없다. 프론트가 커지거나 담당 팀이 따로 생기면 S3 분리를 다시 검토한다. React 빌드 파일은 이름에 해시가 붙어 길게 캐시하고, `index.html`만 짧게 캐시한다.

<a name="adr-014"></a>
## ADR-014 선착순 쿠폰은 DB 조건부 갱신으로 처리

- **상황:** 쿠폰 오픈 시각에 요청이 몰려도 수량을 넘겨 발급하면 안 되고, 한 사람이 여러 장 받아서도 안 된다.
- **검토한 대안:** 앱에서 조회한 뒤 발급(동시 요청에서 초과 발급), Redis 원자적 카운터, 대기열(SQS 등), DB 조건부 갱신.
- **결정:** DB 조건부 갱신. `issued_count < quantity`일 때만 1을 올리고, (쿠폰, 사용자) 유니크로 1인 1매, CHECK 제약으로 한 번 더 막는다.
- **근거:** 구성 요소를 늘리지 않고 정합성을 DB가 보장한다. 예약의 이중 예약 방지와 같은 원리다. 이 규모의 부하는 단일 행 갱신으로 처리할 수 있다고 가정하고 실측한다.
- **결과:** 모든 발급 요청이 쿠폰 한 행을 두고 줄을 서므로 처리량에 상한이 있다. 이 상한을 부하 테스트로 재고, 부족하면 Redis 카운터나 대기열을 다음 단계로 검토한다. 구현 중 잠금 순서가 반대이면 교착이 나는 것을 동시성 테스트로 발견해 "쿠폰 행을 먼저 잠금"으로 고쳤다.

<a name="adr-015"></a>
## ADR-015 예정된 급증은 예약 스케일링, 예상 못 한 급증은 목표 추적

- **상황:** 쿠폰 이벤트는 오픈 시각을 미리 알지만 그 순간에 몰리고, 바이럴 급증은 예고가 없다.
- **결정:** 이벤트는 오픈 전에 최소 태스크 수를 올리는 예약 스케일링으로, 그 밖에는 CPU·요청 수 기반 목표 추적 오토스케일링으로 대응한다.
- **근거:** 목표 추적은 지표가 오른 뒤에 늘리기 시작하므로 반응에 시간이 걸린다. 오픈 순간의 급증에는 늦다.
- **결과:** 이벤트 일정이 바뀌면 예약도 함께 바꿔야 한다. 예약 스케일링 유무에 따른 오픈 순간 응답 시간을 3단계에서 비교한다.
- **구현 · 시험(2026-11-16):** 확장 대상(평소 2 ~ 4개) + CPU 60% 목표 추적 + 이벤트마다 예약 2개(시작에 최소를 올리고, 끝에 평소 최소로 되돌림)를 regional 모듈에 만들었다. 끝에서 최대를 낮추지 않고, 남은 태스크는 목표 추적이 CPU를 보고 줄인다. ECS 서비스의 태스크 수와 확장 대상의 최소 · 최대는 Terraform이 되돌리지 않게 했다(이벤트 중 apply가 2개로 되돌리는 것을 막음).
  - 예약 시각부터 새 태스크가 손님을 받기까지 약 1분 반이고, 예약 실행 자체가 23 ~ 38초 늦어서 **오픈 5분 전쯤** 시작한다(1회 측정, 원본: [experiments/autoscaling](experiments/autoscaling/README.md)).
  - 최대 4는 태스크당 DB 연결 12개(일반 10 + 쿠폰 2) × 4 = 48로 정한 가설값이다. 앱만 늘리면 DB가 먼저 막힐 수 있어([ADR-024](03-plan.md#adr-024)) 3단계 부하에서 ECS · RDS CPU를 같이 재서 최대 · DB 대책을 정한다.
  - 일정(계획)은 서울 루트 `scale_events`로 git에 남기고, 실제로 늘고 줄인 기록은 AWS가 6주 보관한다(대시보드에 오래 보이려면 따로 쌓아야 함).
  - 대기 시간(쿨다운)을 안 적으면 0초로 들어가 1분마다 하나씩 줄었다. 줄이기 300초 · 늘리기 60초로 적었다(가설값).
  - 기능 자체는 추가 요금이 없고, 목표 추적이 만드는 CloudWatch 경보 2개(서울 1개당 월 $0.10, 계정 10개까지 무료)와 늘어난 태스크 시간만 돈이 든다([AWS Auto Scaling 요금](https://aws.amazon.com/autoscaling/pricing/)).

<a name="adr-018"></a>
## ADR-018 루트는 잠그고, 평소엔 최소 권한 + 관리자는 역할 전환

- **상황:** 공용 PC(학원)와 집 PC에서 작업한다. PC에 AWS CLI가 없었다.
- **검토한 대안:**
  - 루트로 직접 작업: 권한을 줄일 수 없고 계정 해지·결제 변경까지 가능하다. AWS도 일상 작업에 쓰지 말라고 권고한다.
  - IAM 사용자를 관리자 그룹에 넣기: 평소에도 관리자라 실수나 세션 유출의 피해 범위가 계정 전체다.
  - 평소용·관리자용 IAM 사용자 2개: 관리자 자격 증명이 항상 살아 있고 비밀번호·MFA가 2벌이다.
  - IAM 액세스 키: 장기 키가 PC에 남아 공용 PC에서 지우지 않으면 계속 유효하다.
  - CloudShell: 키가 남지 않지만 Terraform이 설치돼 있지 않고, 20~30분 입력이 없으면 끊기며, 홈 1GB는 120일 쓰지 않으면 삭제된다.
  - IAM Identity Center: 과거 활성화 후 무료 크레딧이 끝난 경험이 있어 제외했다(원인 미확인).
- **결정:** 루트는 MFA를 걸고 결제·계정 설정과 처음 IAM 구성에만 쓴다. 일상 작업은 MFA를 건 IAM 사용자 1개로 하고, 권한은 그룹으로 최소한만 준다. 관리자 권한(AdministratorAccess)은 MFA로 로그인해야 전환할 수 있는 관리자 역할로 분리해 필요할 때만 쓴다. CLI는 `aws login`(AWS CLI 2.32.0 이상)으로 임시 자격 증명을 받는다.
- **근거:** 장기 액세스 키가 어디에도 없다. 공용 PC에 세션이 남아도 최대 12시간 뒤 만료되고 `aws logout`으로 바로 지울 수 있다. 관리자 권한은 필요할 때 역할 전환으로 받는 임시 자격 증명으로만 존재한다. 사고가 나면 루트로 IAM 사용자만 끄면 된다.
- **결과:** Terraform은 `aws login` 자격 증명을 `credential_process` 없이 바로 읽는다(2026-11-10 1단계 plan에서 확인, Terraform 1.17.0 · AWS provider 6.72.0). 그룹 권한은 그 단계 Terraform이 쓰는 서비스부터 시작해, 권한 거부가 나면 원인을 보고 넓힌다. 1단계는 AWS 관리형 AmazonEC2FullAccess(`ec2:*`에 로드밸런서·CloudWatch·Auto Scaling까지 포함) 대신 필요한 액션만 적은 정책을 직접 써서 평소 그룹에 인라인 정책으로 붙인다. AWS는 관리형 정책으로 시작해 사용 기록(예: 90일)을 보고 줄이라고 권하지만, 이 프로젝트는 최소 권한을 직접 설계해 보는 것이 목적이고 매일 만들고 지워서 그만큼 기록이 쌓이지 않는다. 정책은 읽기 `ec2:Describe*`·`ec2:GetConsoleOutput`, 쓰기는 그 단계 리소스의 만들기·바꾸기·지우기 액션만 서울 리전 조건으로 허용한다([legacy-operator-policy.json](https://github.com/yubin05/hotel-booking-aws-v2/blob/39d08196c7ef0c4bc7ff2370bba035cc3c5e7acd/infra/iam/legacy-operator-policy.json), 2026-11-10 평소 사용자로 apply·destroy 통과). 2단계 루트의 state 권한은 [ADR-028](#adr-028). 콘솔에서 관리자 역할로 전환한 상태로 `aws login`을 하면 CLI 세션도 관리자 역할이 된다(2026-11-10 확인, `login_session`에 역할 ARN). 평소 권한으로 작업하려면 역할에서 돌아온 상태로 로그인하고 `aws sts get-caller-identity`가 `:user/`인지 확인한다. 2단계 GitHub Actions는 사용자 대신 OIDC 역할을 쓴다.
  - 관리자 전환 설정(2026-11-13 관리자 역할로 `get-role` 확인): 평소 그룹 인라인 `AssumeAdminRolePolicy`는 `Administrator-Role` ARN 하나에만 `sts:AssumeRole`을 `aws:MultiFactorAuthPresent: true` 조건으로 허용한다. 역할의 신뢰 정책은 `Principal`이 이 계정(`:root`)이고 같은 MFA 조건이 있으며, 최대 세션은 3600초다. 신뢰 정책에 계정을 적으면 계정 안 누구나 후보가 되고, 실제 전환은 관리자가 `sts:AssumeRole`을 준 그룹·사용자만 할 수 있다([역할 전환 권한](https://docs.aws.amazon.com/IAM/latest/UserGuide/id_roles_use_permissions-to-switch.html)). 그래서 계정 ID와 역할 이름은 비밀이 아니고(*"not considered secret"*, [계정 식별자](https://docs.aws.amazon.com/accounts/latest/reference/manage-acct-identifiers.html)), 관리자를 주지 않을 사용자에게는 이 정책을 붙이지 않고 IAM 쓰기 권한도 주지 않는다. MFA가 양쪽에 있어 비밀번호만 훔쳐서는 전환할 수 없다. 남은 위험은 MFA를 이미 통과한 세션을 가져가는 경우라, 공용 PC에서는 작업 뒤 로그아웃한다.
  - 평소 사용자 권한에 있는 AWS 관리형 정책 2개:
    - `IAMUserChangePassword`: 본인 비밀번호만 바꾸기(`iam:ChangePassword`, 리소스 `user/${aws:username}`)와 비밀번호 규칙 읽기다([정책](https://docs.aws.amazon.com/aws-managed-policy/latest/reference/IAMUserChangePassword.html)). 콘솔에서 사용자를 만들 때 "다음 로그인 때 새 비밀번호"를 고르면 필요한 권한이 생긴다고 문서에 나와 있어([사용자 만들기](https://docs.aws.amazon.com/IAM/latest/UserGuide/id_users_create.html)), 이 정책도 그때 붙은 것으로 추정한다(문서에 정책 이름은 없다).
    - `SignInLocalDevelopmentAccess`: `aws login`용(`signin:AuthorizeOAuth2Access`·`signin:CreateOAuth2Token`). CLI 문서가 이 정책을 붙이라고 안내한다(*"Attach the SignInLocalDevelopmentAccess managed policy to your IAM user, role, or group"*, [aws login](https://docs.aws.amazon.com/cli/latest/userguide/cli-configure-sign-in.html)).
    - 둘 다 다른 사용자나 정책을 바꿀 수 없어 권한 상승 경로가 아니다.

<a name="adr-020"></a>
## ADR-020 이미지 저장소: Docker Hub 대신 ECR

- **상황:** 2단계 CD는 GitHub Actions에서 이미지를 빌드해 올리고, 프라이빗 서브넷의 ECS Fargate 태스크가 받아서 뜬다. 1단계 이전 환경은 Docker Hub를 쓴다([ADR-016](07-experiments.md#adr-016)).
- **검토한 대안:** Docker Hub(무료, 1단계와 같은 저장소), ECR.
- **결정:** ECR. 도쿄로 리전 간 복제하고, 올릴 때 기본 취약점 스캔을 켠다.
- **근거:**
  - 장기 키가 없다. 올릴 때는 GitHub OIDC 역할, 받을 때는 ECS 실행 역할을 쓴다. Docker Hub는 CI에 토큰(장기 비밀값)을 저장해야 한다.
  - 받기 횟수 제한을 걱정하지 않아도 된다. 태스크는 NAT 게이트웨이 1개(공인 IP 1개)로 나가는데, Docker Hub는 로그인하지 않으면 IP당 6시간에 100회(로그인한 무료 계정은 200회)로 제한된다. 오토스케일링·예약 스케일링·장애 테스트처럼 태스크가 한꺼번에 뜰 때 이미지를 못 받으면 확장이 실패한다.
  - 외부 의존이 줄어든다. 리전 간 복제와 취약점 스캔을 AWS 안에서 처리한다.
- **결과:** 저장 용량만큼 비용이 들지만 이미지 몇 개 수준이라 작다. Docker Hub도 AWS 밖에 있어 리전 장애 자체의 영향은 받지 않으므로, ECR을 고른 이유는 리전 장애 대비보다 키와 외부 의존을 줄이는 데 있다.

<a name="adr-022"></a>
## ADR-022 이미지 태그는 커밋 SHA

- **상황:** 1단계 수동 배포([ADR-016](07-experiments.md#adr-016))는 PC에서 빌드한 이미지를 Docker Hub 공개 저장소에 올리고 앱 서버가 받는다. 태그 규칙이 필요하고, 2단계 CD([ADR-010](#adr-010))·ECR([ADR-020](#adr-020))도 같은 규칙을 이어 쓴다.
- **검토한 대안:** `latest`. 명령은 짧지만 태그가 올릴 때마다 다른 이미지로 옮겨 간다. 지금 서버에서 도는 코드가 어느 커밋인지 답할 수 없고, 이전 `latest`가 사라져 되돌릴 이름이 없으며, 서버에 같은 태그가 이미 있으면 `docker run`이 새 이미지를 받지 않는다.
- **결정:** 태그는 짧은 커밋 SHA(`git rev-parse --short HEAD`)로 한다. 빌드 범위인 `app` 폴더에 커밋하지 않은 변경이 없을 때만 빌드한다(`git status --short app`가 비어 있음). [start-app.sh](https://github.com/yubin05/hotel-booking-aws-v2/blob/39d08196c7ef0c4bc7ff2370bba035cc3c5e7acd/infra/legacy/start-app.sh)는 태그를 인자로 받고 `run` 전에 `pull`한다.
- **근거:** 이미지와 커밋이 1:1로 이어져 롤백(이전 SHA로 다시 배포), 원인 추적(두 SHA 사이 `git diff`), 라이브러리 취약점 영향 판단(그 커밋의 `package-lock.json`)이 된다. 2026-11-11 예약 화면 버그를 고친 커밋 `62702e2`를 새 태그로 다시 배포했고, 브라우저가 받는 JS 파일명이 바뀐 것으로 새 이미지가 뜬 것을 확인했다.
- **결과:** 태그 이름은 변조를 막지 못한다. SHA 태그도 쓰기 권한이 있으면 같은 이름으로 덮어쓸 수 있고, 공개 저장소는 태그 목록이 보여 SHA를 숨길 수도 없다. 막는 것은 쓰기 토큰 관리, 태그 불변 설정, 다이제스트(`@sha256:`) 고정이다. Docker Hub 개인 액세스 토큰은 저장소 하나로 범위를 좁힐 수 없어 계정의 모든 저장소에 쓰기 권한을 준다. 2단계 ECR에서는 장기 토큰 없이(OIDC) 올리고, 태그 불변 설정은 그때 정한다.

<a name="adr-025"></a>
## ADR-025 bootstrap은 관리자 역할로 1회 적용, state는 도쿄 버킷 하나에 계정 전용 이름으로

- **상황:** 2단계 시작(2026-11-12). seoul·tokyo·global 루트는 원격 state가 필요하고, CD는 GitHub Actions용 IAM 역할이 필요하다. 이 둘과 Budgets 알림은 다른 루트보다 먼저 있어야 하고 매일 destroy하면 안 되므로 `bootstrap` 루트로 따로 둔다([ADR-011](#adr-011)). bootstrap은 IAM 역할을 만들고, 자기 state를 둘 버킷이 처음에는 없다. 저장소는 Public이고 backend 블록은 변수를 쓸 수 없어([backend](https://developer.hashicorp.com/terraform/language/backend)) 버킷 이름이 각 루트 파일에 그대로 들어간다.
- **검토한 대안:**
  - 평소 사용자 정책에 IAM 권한 추가: `iam:CreateRole`·`iam:AttachRolePolicy`가 있으면 자기를 신뢰하는 역할에 AdministratorAccess를 붙여 사실상 관리자가 된다(권한 상승). 막으려면 권한 경계를 `iam:PermissionsBoundary` 조건으로 강제해야 하는데([IAM 권한 경계](https://docs.aws.amazon.com/IAM/latest/UserGuide/access_policies_boundaries.html)), 가끔 적용하는 루트 하나에 비해 설계가 크다.
  - state 버킷을 서울에: 서울 장애 때 도쿄 루트의 state를 읽지 못해 리전 복원을 못 한다.
  - 리전별 버킷 2개 또는 리전 간 복제: 도쿄 장애 중에도 서울을 바꿀 수 있지만 버킷과 설정이 2벌이다.
  - 전역 이름 공간의 이름: 버킷 이름은 모든 계정에서 하나뿐이고 지운 이름의 재사용은 보장되지 않는다([이름 규칙](https://docs.aws.amazon.com/AmazonS3/latest/userguide/bucketnamingrules.html)). 우리 버킷이 없는 사이 남이 같은 이름을 만들면 이름이 적힌 루트가 남의 버킷을 향한다.
  - DynamoDB 잠금: Terraform 1.11.0부터 deprecated([S3 backend](https://developer.hashicorp.com/terraform/language/backend/s3)).
  - 지난 버전 3일 보관: 주말 한 번이면 지나가고, 드릴 때만 여는 tokyo 루트는 몇 주 뒤에야 문제를 알아챈다.
- **결정:**
  - bootstrap은 관리자 역할로 전환해 적용한다(apply 전 `aws sts get-caller-identity`가 `:assumed-role/`인지 확인). 평소 사용자 정책에는 IAM 권한을 넣지 않는다.
  - state 버킷은 도쿄(ap-northeast-1)에 1개, 계정 전용 이름 공간(`bucket_namespace = "account-regional"`, `<이름>-<계정ID>-ap-northeast-1-an`)으로 만든다.
  - 버전 관리를 켜고, 지난 버전은 30일이 지났고 최근 지난 버전 5개 밖으로 밀려났을 때만 지운다(5는 남기는 개수). 지난 버전이 없는 삭제 마커는 정리한다.
  - 잠금은 S3 네이티브 `use_lockfile`.
  - 버킷에 `prevent_destroy`를 걸고 `force_destroy`는 기본값(false)으로 둔다.
  - 공개 차단은 기본값에 맡기지 않고 코드에 적는다. 암호화는 적지 않는다(새 업로드는 SSE-S3로 암호화되고 끌 수 없다, [FAQ](https://docs.aws.amazon.com/AmazonS3/latest/userguide/default-encryption-faq.html)).
  - bootstrap 자신의 state는 로컬로 apply → backend 블록 추가 → `terraform init -migrate-state` 순서로, 한 PC에서 한 번에 버킷으로 옮긴다.
- **근거:**
  - 관리자 권한은 가끔 쓰는 bootstrap에만, 역할 전환의 임시 자격 증명으로만 존재한다.
  - 서울 장애 중에도 tokyo·global을 적용할 수 있다. 도쿄 장애 때는 서비스가 서울에서 그대로 돌고 인프라 변경만 잠시 못 한다.
  - 계정 전용 이름 공간은 다른 계정의 같은 이름 생성 요청을 거절한다([이름 공간](https://docs.aws.amazon.com/AmazonS3/latest/userguide/gpbucketnamespaces.html)). 대가로 계정 ID가 공개되지만 AWS는 계정 ID를 비밀로 보지 않는다([계정 식별자](https://docs.aws.amazon.com/accounts/latest/reference/manage-acct-identifiers.html)).
  - Terraform은 apply 중에도 원격 state를 최소 20초마다 저장하므로([TF_STATE_PERSIST_INTERVAL](https://developer.hashicorp.com/terraform/cli/config/environment-variables)) 개수 조건만으로는 긴 apply 한 번에 멀쩡한 버전이 밀려난다. 두 조건을 모두 넘어야 지우므로([수명 주기 규칙](https://docs.aws.amazon.com/AmazonS3/latest/userguide/intro-lifecycle-rules.html)) 30일 안의 버전은 개수와 상관없이 남는다. 개수는 파일마다 세므로 `.tflock` 버전이 state 버전을 밀어내지 않는다.
  - plan은 코드에 적은 설정만 실제와 비교해 되돌린다. 기본값은 만들 때 한 번 적용될 뿐이다.
- **결과:**
  - 요금: IAM 역할·OIDC 공급자는 무료([IAM FAQ](https://aws.amazon.com/iam/faqs/)), 알림만 보내는 Budgets도 무료([Budgets 요금](https://aws.amazon.com/aws-cost-management/aws-budgets/pricing/)). state 버킷은 legacy state가 리소스 약 30개에 51.6KB였던 것으로 보아 월 1센트 안팎으로 예상한다(가설, 첫 청구서로 확인).
  - 프로젝트가 30일 안에 끝나면 삭제 규칙은 사실상 돌지 않는다(전부 남김). 프로젝트 중 복구 가능성을 최대로 두려는 의도와 같고, 버킷이 남을 때를 대비한 규칙이다.
  - 도쿄 장애 중에는 어떤 루트도 apply할 수 없다.
  - 2-2에서 ECS가 쓰는 IAM 역할을 어느 루트가 만들지 같은 질문이 다시 나온다. → [ADR-029](#adr-029)
  - 프로젝트를 끝낼 때는 bootstrap state를 먼저 로컬로 되돌린다(backend 블록 삭제 → `terraform init -migrate-state`). state가 지울 버킷 안에 있으면 destroy 도중 state를 저장할 곳이 사라진다. 그다음 `prevent_destroy`를 풀고 버킷을 버전까지 비운 뒤 destroy한다. 콘솔에서 버킷을 바로 지우면 OIDC 역할 · 예산의 state도 함께 사라져 그것들은 손으로 지워야 한다.

<a name="adr-026"></a>
## ADR-026 GitHub OIDC 역할: main 브랜치만, 권한 정책은 리소스 이름이 정해지는 2-2에서

- **상황:** 2단계 CD는 GitHub Actions가 ECR 푸시와 ECS 배포를 한다([ADR-010](#adr-010)). runner가 AWS에 로그인해야 하는데 장기 액세스 키는 저장하지 않는다. AWS도 CI/CD처럼 AWS 밖에서 도는 작업은 JWT로 `AssumeRoleWithWebIdentity`를 불러 임시 자격 증명을 쓰라고 권한다([IAM 모범 사례](https://docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html)). v1은 AWS 배포를 CodePipeline이 GitHub에서 가져가는 방식(CodeConnections)으로 했고, Azure 배포는 GitHub Secrets에 Azure 비밀값을 저장했다.
- **검토한 대안:**
  - 신뢰 조건을 저장소 전체(`repo:...:*`)로: 리뷰 전 PR과 다른 브랜치의 job도 배포 역할을 받는다.
  - GitHub environment(`repo:...:environment:<이름>`)로: 배포 전 승인 같은 단계를 넣을 수 있지만 혼자 작업하는 지금은 과하다.
  - 권한 정책까지 지금 작성: ECR 저장소·ECS 클러스터·서비스·태스크 역할 이름이 2-2에서 정해진다.
- **결정:**
  - OIDC 공급자(`https://token.actions.githubusercontent.com`, 받는 대상 `sts.amazonaws.com`)와 역할 `hotel-booking-aws-v2-github-deploy`를 bootstrap에 둔다([iam.tf](../infra/bootstrap/iam.tf)). 공급자는 계정 안에서 URL마다 하나뿐이라 리전 루트에 둘 수 없다.
  - 신뢰 조건은 `StringEquals`로 `aud`와 `sub`를 고정한다. `sub`는 main 브랜치 하나: `repo:yubin05@87186282/hotel-booking-aws-v2@1443891878:ref:refs/heads/main`. (2026-11-14 [ADR-043](03-plan.md#adr-043)에서 고객사 앱 저장소 `hotel-booking-app`의 main으로 바꿈)
  - `thumbprint_list`는 적지 않는다.
  - 권한 정책은 2-2에서 리소스 이름이 정해질 때 bootstrap에 추가하고 관리자 역할로 다시 적용한다. 그전까지 역할은 권한이 없다.
- **근거:**
  - 2026-07-15 이후 만든 저장소는 `sub` 기본 형식이 `repo:OWNER@OWNER-ID/REPO@REPO-ID:...`다([OIDC 참조](https://docs.github.com/en/actions/reference/security/oidc)의 Immutable subject claims). 이 저장소는 2026-11-03에 만들었으므로 문서 첫 예시(`repo:ORG/REPO:...`)를 그대로 쓰면 맞지 않는다.
  - job이 environment를 참조하면 `sub`가 브랜치 형식 대신 environment 형식이 된다(같은 문서). 배포 job에 `environment:`를 붙이면 신뢰 조건도 같이 바꿔야 한다.
  - IAM은 GitHub 공급자를 믿는 신뢰 정책에 `sub` 조건이 없거나 값이 `*`·`?`뿐이면 만들기·바꾸기를 거부한다([OIDC 역할 만들기](https://docs.aws.amazon.com/IAM/latest/UserGuide/id_roles_create_for-idp_oidc.html)).
  - AWS는 신뢰하는 루트 CA로 GitHub 인증서를 검증하고 thumbprint는 그게 안 될 때만 쓴다. API로 만들 때 thumbprint는 선택이고, 빼면 IAM이 채운다([OIDC 공급자 만들기](https://docs.aws.amazon.com/IAM/latest/UserGuide/id_roles_providers_create_oidc.html)). AWS provider 6.73.0 스키마에서 `thumbprint_list`는 선택 인자다(`terraform providers schema -json`으로 확인).
  - 신뢰 조건은 어디서 왔는지만 본다. main에 push할 수 있으면 워크플로를 고쳐 역할 권한 안의 일은 무엇이든 시킬 수 있으므로, 권한 정책을 최소로 잡는 것이 다음 방어선이다.
- **결과:**
  - GitHub에는 AWS 비밀값을 저장하지 않는다. 워크플로에는 `permissions: id-token: write`와 역할 ARN만 적는다.
  - 권한 없는 역할로 신뢰 조건만 먼저 확인했다. 손으로 실행하는 [oidc-check.yml](https://github.com/yubin05/hotel-booking-aws-v2/blob/d04aad9257eb038e2eb3446131102b9de7aadf5e/.github/workflows/oidc-check.yml)이 역할을 받고 `aws sts get-caller-identity`까지 성공했다(2026-11-12). 이 API는 권한이 필요 없다([GetCallerIdentity](https://docs.aws.amazon.com/STS/latest/APIReference/API_GetCallerIdentity.html)). main이 아닌 브랜치에서 거부되는지는 확인하지 않았다.
  - 저장소 이름을 바꾸거나 옮기면 `sub`가 바뀌므로 신뢰 조건을 고쳐야 한다.
  - 2026-11-12 권한 정책을 추가했다([iam.tf](../infra/bootstrap/iam.tf), statement 7개). ECR 로그인(`*`)·이미지 넣기(저장소), 태스크 정의 등록(앱·스키마 패밀리 `:*`), 스키마 태스크 `RunTask`(스키마 패밀리만, `ecs:cluster` 조건 `ArnEquals`), `DescribeTasks`(`task/<클러스터>/*`), `UpdateService`·`DescribeServices`(서비스 `app`), `iam:PassRole`(실행 역할만, `iam:PassedToService` = `ecs-tasks.amazonaws.com`). 리소스 타입과 조건 키 타입은 [Service Authorization Reference](https://docs.aws.amazon.com/service-authorization/latest/reference/reference.html) 기계 판독용 JSON으로 확인했다([ADR-029](#adr-029)·[ADR-031](#adr-031)).
  - 도쿄 ARN도 지금 넣는다. 장애 중 새 배포는 드물지만, 서울에 같은 권한이 이미 있어 도쿄를 더해도 이 역할이 뚫렸을 때의 피해 범위가 거의 늘지 않고, 장애 중에 IAM을 고치는 절차(관리자 전환 → 코드 수정 → apply)를 피할 수 있다. 서울만 두고 필요할 때 여는 break-glass 안은 버렸다. 실제로 도쿄로 배포하려면 CD 워크플로가 리전을 입력으로 받아야 한다.
  - `RegisterTaskDefinition`을 패밀리로 좁힌 것(ECS 배포 액션 README 예시는 `*`)이 동작하는지는 첫 CD 실행에서 확인한다.

<a name="adr-027"></a>
## ADR-027 예산 알림: 콘솔 예산을 import, 이메일은 커밋하지 않는 tfvars로

- **상황:** 1단계에서 콘솔로 만든 월 $50 예산(실제 50·80·100%, 예측 100%에서 이메일 알림)이 있다. 2단계부터 bootstrap 코드로 관리한다([ADR-025](#adr-025)). 예산 이름은 계정 안에서 하나뿐이라 같은 이름으로 만들면 `DuplicateRecordException`이 난다([CreateBudget](https://docs.aws.amazon.com/aws-cost-management/latest/APIReference/API_budgets_CreateBudget.html)). 저장소는 Public이다.
- **검토한 대안:**
  - 다른 이름으로 새로 만들고 콘솔 예산 삭제: 지우는 순서에 따라 알림이 겹치거나 비는 때가 생긴다.
  - 이메일을 코드에 그대로: 공개 저장소에 개인 이메일이 남는다.
  - 변수에 `sensitive = true`: plan에서 알림 블록 내용 전체가 가려져 무엇이 바뀌는지 볼 수 없다.
- **결정:**
  - `import` 블록(`계정ID:예산이름`)으로 가져온다. `terraform plan -generate-config-out`이 만든 설정에서 콘솔에서 정한 값(이름, 종류, 한도, 주기, 알림 4개)만 남긴다([budgets.tf](../infra/bootstrap/budgets.tf)).
  - 이메일은 변수로 받는다. 값은 `terraform.tfvars`(.gitignore), 형식은 `terraform.tfvars.example`에 둔다.
  - `metrics`는 `ignore_changes`로 Terraform이 건드리지 않게 한다.
  - import 블록은 남긴다.
  - 프로젝트를 끝낼 때 예산은 다른 리소스를 다 지우고 마지막 청구서가 $0인 것을 확인한 뒤 지운다.
- **근거:**
  - 생성된 설정은 `metrics = ["UnblendedCost"]`만 있고 `filter_expression`이 없어 plan이 실패했다(`all of filter_expression,metrics must be specified`). `metrics`를 빼면 plan이 실제 값을 지우려 한다. AWS provider 6.73.0 스키마에서 `metrics`는 선택 인자이고 AWS가 채우는 값(computed)이 아니다. 지웠을 때 AWS 동작은 확인하지 않았다.
  - 생성 설정에서 지운 나머지 줄(`account_id`, 기간, 빈 태그 · SNS 목록)은 plan 차이가 없었다.
  - import 블록은 다시 적용해도 아무 일이 없고, 공식 문서는 출처 기록으로 남기길 권한다([import](https://developer.hashicorp.com/terraform/language/import/single-resource)). apply 뒤 블록을 빼고 plan해도 `No changes`였다.
  - 알림만 쓰는 예산은 무료다([Budgets 요금](https://aws.amazon.com/aws-cost-management/aws-budgets/pricing/)). 다른 리소스를 지운 뒤 남은 요금을 알려 줄 마지막 안전장치다.
- **결과:**
  - 이메일은 state(공개가 차단된 버킷)에는 남는다.
  - 다른 PC에서 bootstrap을 적용하려면 `terraform.tfvars`를 다시 만들어야 한다(GitHub로 옮겨지지 않는다).
  - 콘솔 예산이 없는 새 계정에 처음 적용할 때는 import 블록을 빼야 할 것으로 본다(가설: 없는 리소스를 import하면 plan이 실패한다).

<a name="adr-028"></a>
## ADR-028 평소 사용자의 state 권한: 루트별 허용 목록, bootstrap은 제외

- **상황:** 2-2부터 seoul·global 루트는 평소 사용자로 apply하고, state는 bootstrap과 같은 버킷의 `<루트>/terraform.tfstate`에 둔다([ADR-025](#adr-025)). 평소 그룹 인라인 정책([legacy-operator-policy.json](https://github.com/yubin05/hotel-booking-aws-v2/blob/39d08196c7ef0c4bc7ff2370bba035cc3c5e7acd/infra/iam/legacy-operator-policy.json))에는 S3 권한이 없었다. Terraform S3 backend는 버킷에 `s3:ListBucket`, state 파일에 `GetObject`·`PutObject`, 잠금 파일(`<key>.tflock`)에 `GetObject`·`PutObject`·`DeleteObject`가 필요하다. state 파일은 Terraform이 지우지 않으므로 `DeleteObject`가 필요 없다([S3 backend](https://developer.hashicorp.com/terraform/language/backend/s3#s3-bucket-permissions)).
- **검토한 대안:**
  - `<버킷>/*/terraform.tfstate` 같은 와일드카드: `bootstrap/terraform.tfstate`도 걸려 평소 사용자가 OIDC 역할·예산의 state를 읽고 덮어쓸 수 있다(예산 이메일도 state에 평문으로 있다). IAM ARN 와일드카드에는 "이것만 빼고" 문법이 없다.
  - `<버킷>/*` 허용 + `bootstrap/*` 명시 Deny: 막히긴 하지만 앞으로 버킷에 넣는 파일이 모두 자동으로 열린다. 명시 Deny는 다른 정책이 넓게 허용할 때 쓰는 가드레일이다.
  - ListBucket에 `s3:prefix` 조건: 문서 예시 값은 버킷 이름까지 포함한 `mybucket/path/to/my/key`이고, Terraform이 실제로 보내는 prefix는 확인하지 못했다(가설: 작업 공간 목록용 `env:/`). 어긋나면 init이 실패한다. ListBucket은 객체 이름 목록만 보이고 내용은 못 읽는다.
  - 기존 statement의 `aws:RequestedRegion` 조건 복사: 값(ap-northeast-2)이 버킷 리전(ap-northeast-1)과 다르고, S3 요청에서 이 키에 어떤 값이 들어가는지 확인하지 못했다. Resource가 이미 버킷 하나를 가리켜 조건이 더하는 것이 없다.
  - tokyo는 복원 드릴 때 도쿄 리소스 권한과 함께 추가: 한 묶음으로 리뷰할 수 있다.
- **결정:**
  - ListBucket은 버킷 ARN에 조건 없이 허용한다.
  - state 파일(`GetObject`·`PutObject`)과 잠금 파일 `<루트>/*.tflock`(`GetObject`·`PutObject`·`DeleteObject`)은 seoul·global·tokyo 경로만 나열한다. bootstrap은 적지 않아 기본 거부로 막는다.
  - 리전 조건은 붙이지 않는다. tokyo도 지금 넣는다.
- **근거:**
  - IAM은 명시적으로 허용하지 않은 요청을 기본 거부한다([평가 로직](https://docs.aws.amazon.com/IAM/latest/UserGuide/reference_policies_evaluation-logic_policy-eval-denyallow.html)). bootstrap은 관리자 역할로만 apply하므로 평소 사용자에게 필요 없다.
  - tokyo는 state 권한만으로 도쿄 리소스를 만들 수 없어 미리 넣어도 위험이 거의 없다.
- **결과:**
  - 2026-11-12 평소 사용자로 확인: 목록은 보이고, bootstrap state HeadObject는 403, 아직 없는 seoul state는 404다. GetObject와 ListBucket이 모두 있으면 없는 객체에 404를 준다([HeadObject](https://docs.aws.amazon.com/AmazonS3/latest/API/API_HeadObject.html)). bootstrap이 403이므로 평소 그룹의 다른 정책도 bootstrap state를 허용하지 않는다. 쓰기·잠금은 seoul의 첫 plan에서 확인한다.
  - 루트를 새로 만들면 이 목록에 줄을 추가해야 한다.
  - (2026-11-13 [ADR-038](#adr-038)에서 고객 관리형 2개로 바꿈) 정책은 그룹 인라인이라 관리자 역할로 `put-group-policy`로 반영하고, 덮어쓰면 이전 내용이 남지 않는다. 반영 전에 `get-group-policy`로 백업한다. 파일 이름은 `legacy-`로 시작하지만 2단계 루트도 이 정책을 쓴다.

<a name="adr-029"></a>
## ADR-029 ECS 실행 역할: bootstrap에서 관리자가 만들고, 평소 사용자·CD에는 PassRole만

- **상황:** 2-2의 ECS 태스크는 실행 역할이 필요하다. ECS가 이 역할로 ECR 이미지를 받고, CloudWatch Logs로 로그를 보내고, Secrets Manager 비밀값을 꺼낸다([실행 역할](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/task_execution_IAM_role.html)). 태스크 역할은 앱 코드가 AWS API를 부를 때 쓰는데, 앱에는 AWS SDK 의존성이 없다([태스크 역할](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/task-iam-roles.html)). 역할을 만드는 루트에는 IAM 생성 권한이 있어야 하고, 평소 사용자에게 그 권한을 주면 권한 상승이다([ADR-025](#adr-025)). 태스크 정의를 등록하는 쪽은 그 역할에 대한 `iam:PassRole`이 필요하다.
- **검토한 대안:**
  - global 루트(평소 사용자): `iam:CreateRole`·`AttachRolePolicy`로 자기를 믿는 역할을 만들고 AdministratorAccess를 붙이면, MFA를 거는 관리자 역할을 우회한다.
  - regional 모듈(seoul·tokyo가 각자): 같은 권한 상승에 더해, IAM 이름은 계정 전체에서 하나뿐이라 리전마다 다른 이름이 필요하다.
  - 평소 사용자 + 권한 경계 강제: 경계 정책 수정·삭제, 역할에서 경계 떼기 같은 구멍을 따로 막아야 해서 설계가 크다.
  - 권한을 AWS 관리형 `AmazonECSTaskExecutionRolePolicy`로: ECR·로그 액션 6개가 Resource `*`라 계정의 모든 저장소 이미지를 받고 모든 로그 그룹에 쓸 수 있다. Secrets Manager 권한은 없어 따로 추가해야 한다([관리형 정책](https://docs.aws.amazon.com/aws-managed-policy/latest/reference/AmazonECSTaskExecutionRolePolicy.html)). 실무에서 가장 흔하고 위험도 읽기·로그 쓰기로 작다.
- **결정:**
  - 실행 역할은 bootstrap에서 관리자 역할로 만들어 상시 둔다.
  - 평소 사용자(seoul·tokyo apply)와 GitHub 배포 역할(태스크 정의 새 버전 등록)에는 이 역할 ARN으로 한정한 `iam:PassRole`만 준다.
  - 태스크 역할은 지금 만들지 않는다. 앱이 AWS API를 부를 일이 생기면(예: ECS Exec) 같은 방식으로 추가한다.
  - 권한은 직접 쓴다([iam.tf](../infra/bootstrap/iam.tf)). `ecr:GetAuthorizationToken`은 리소스 타입이 없어 `*`, ECR 받기 3개(`BatchCheckLayerAvailability`·`GetDownloadUrlForLayer`·`BatchGetImage`)는 저장소 ARN, 로그 2개(`CreateLogStream`·`PutLogEvents`)는 리소스 타입이 log-stream이라 `log-group:/ecs/hotel-booking-aws-v2:log-stream:*`. 서울·도쿄 두 리전을 나열한다. 비밀값 권한은 DB 비밀번호 보관 방식을 정한 뒤 추가한다.
- **근거:**
  - 비유하면 AssumeRole은 출입증을 내가 빌려 목에 거는 것, PassRole은 보관함의 정해진 출입증을 업체(ECS)에 맡기는 것, CreateRole은 출입증 발급기를 갖는 것이다. PassRole은 이미 있는 역할을 서비스에 맡길 뿐이라, 역할 권한은 관리자가 정해 둔 범위를 넘지 못한다. 범위를 `*`로 주면 어떤 역할이든 맡길 수 있으므로 ARN으로 한정한다([PassRole](https://docs.aws.amazon.com/IAM/latest/UserGuide/id_roles_use_passrole.html)).
  - IAM은 글로벌이라 역할 하나를 서울·도쿄가 같이 쓴다. 복원 드릴 때 관리자 없이 tokyo를 apply할 수 있다. 역할은 무료다([IAM FAQ](https://aws.amazon.com/iam/faqs/)).
  - 필요한 액션만 직접 쓰는 것은 [ADR-018](#adr-018)과 같은 방침이고, 이 역할은 거의 바뀌지 않아 관리 부담이 작다. 액션별 리소스 타입은 [Service Authorization Reference](https://docs.aws.amazon.com/service-authorization/latest/reference/reference.html)의 기계 판독용 JSON으로 확인했다.
- **결과:**
  - 2026-11-12 관리자 역할로 apply(2개 추가, [ADR-030](#adr-030)의 이름). 실제로 이미지를 받고 로그를 쓰는지는 seoul 첫 apply에서 태스크가 뜰 때 확인한다. 액션이 하나라도 빠지면 태스크가 시작에 실패한다.
  - 역할 권한을 바꿀 때마다 관리자 apply가 필요하다.
  - 평소 사용자는 bootstrap state를 못 읽으므로([ADR-028](#adr-028)) seoul·tokyo는 역할을 이름으로 참조한다.
  - 평소 사용자 정책에 PassRole statement를 추가해야 한다.

<a name="adr-030"></a>
## ADR-030 리소스 이름: `hotel-booking-aws-v2` 접두사, 서울·도쿄 같은 이름

- **상황:** 실행 역할과 GitHub 배포 역할의 정책에 리소스 ARN을 적으려면 이름이 먼저 정해져야 한다([ADR-026](#adr-026), [ADR-029](#adr-029)). 도쿄는 서울과 같은 모듈로 만든다([ADR-011](#adr-011)).
- **검토한 대안:**
  - 리전 표시(`-seoul`·`-tokyo`): 알림이나 대시보드에서 이름만 보고 리전을 알 수 있다. 하지만 ECR은 복제해도 이름이 같고 바꿀 수 없으며([ECR 복제](https://docs.aws.amazon.com/AmazonECR/latest/userguide/replication.html)), IAM 역할은 계정 전체에서 이름이 하나뿐이라([CreateRole](https://docs.aws.amazon.com/IAM/latest/APIReference/API_CreateRole.html)) 리전을 표시할 수 없어 규칙이 섞인다. ALB 이름은 32자까지라 리전과 용도를 붙이면 빠듯하다.
- **결정:** 접두사는 기존 버킷·역할과 같은 `hotel-booking-aws-v2`로 한다. 리전 리소스는 서울과 도쿄에서 같은 이름을 쓰고, 리전은 ARN과 provider로 구분한다.

  | 리소스 | 이름 | 범위 |
  |---|---|---|
  | ECR 저장소 | `hotel-booking-aws-v2` | 리전(복제하면 도쿄도 같은 이름) |
  | ECS 클러스터 | `hotel-booking-aws-v2` | 리전 |
  | ECS 서비스 | `app` | 클러스터 안 |
  | 태스크 정의 패밀리 | `hotel-booking-aws-v2-app` | 리전(클러스터에 속하지 않음) |
  | 스키마 적용 태스크 정의 패밀리 | `hotel-booking-aws-v2-migrate` | 리전([ADR-031](#adr-031)) |
  | 실행 역할 | `hotel-booking-aws-v2-ecs-execution` | 계정 전체 1개 |
  | 로그 그룹 | `/ecs/hotel-booking-aws-v2` | 리전 |
  | ALB · 대상 그룹 | `hotel-booking-aws-v2` · `hotel-booking-aws-v2-app` | 리전 |

- **근거:** ALB와 대상 그룹 이름은 리전·계정마다 하나면 된다([ALB](https://docs.aws.amazon.com/elasticloadbalancing/latest/APIReference/API_CreateLoadBalancer.html), [대상 그룹](https://docs.aws.amazon.com/elasticloadbalancing/latest/APIReference/API_CreateTargetGroup.html)). IAM 정책과 CD 워크플로에서 이름은 고정되고 리전만 바뀐다. 도쿄는 서울의 복사본이라 같은 이름표를 달고 주소(리전)로 구분한다.
- **결과:**
  - 콘솔·CLI에서 리전을 잘못 고르면 이름만으로는 알아채기 어렵다. 작업 전에 리전을 확인한다.
  - 알림에서 서울·도쿄를 구분하는 방법은 모니터링을 만들 때 정한다. 기본 알림 메시지에 리전이 들어가는지는 확인하지 못했다. 알람 이름은 리소스 이름과 따로 정할 수 있어, 필요하면 알람 이름이나 설명에 리전을 넣는다.
  - ECS 클러스터 이름이 리전마다 따로인지는 문서로 확인하지 못했다(가설: 리전마다 따로). 도쿄 첫 apply에서 확인한다.
  - DB 비밀값의 이름은 보관 방식을 정할 때 추가한다.

<a name="adr-031"></a>
## ADR-031 스키마 변경: CD가 일회성 ECS 태스크로 먼저 적용, 앱과 DB 계정 분리

- **상황:** RDS는 프라이빗 서브넷에 있고 GitHub Actions runner는 인터넷에 있어 직접 붙지 못한다. 앱에는 마이그레이션 도구 없이 `app/db/schema.sql`·`seed.sql`만 있다. 롤링 배포라 배포 중 옛 버전과 새 버전이 함께 돌므로, 스키마는 새 앱보다 먼저 바뀌어야 하고 옛 버전과 호환돼야 한다(expand-contract).
- **검토한 대안:**
  - 앱이 시작할 때 적용: CD 단계가 하나 줄어 간단하다. 하지만 새 태스크 수만큼 동시에 실행돼 충돌을 막는 잠금이 따로 필요하고, 앱 DB 계정이 테이블 변경·삭제 권한을 늘 가져 앱이 뚫리면(SQL 인젝션 등) `DROP TABLE`까지 가능하다.
  - 사람이 수동으로: "스키마 먼저, 배포 나중" 순서를 사람이 지켜야 하고, 리전·DB를 잘못 고르는 실수가 생길 수 있으며, 접속 경로 자체가 공격 표면이 된다. 한 번뿐인 작업에만 맞다.
- **결정:**
  - CD가 이미지를 ECR에 넣은 뒤, 같은 이미지로 스키마만 적용하고 끝나는 태스크를 `RunTask`로 1번 실행한다. 종료 코드가 0인 것을 확인한 뒤에 `UpdateService`로 앱을 롤링 교체한다.
  - 스키마 태스크와 앱은 DB 계정을 나눈다. 스키마 계정만 테이블 변경 권한을 갖고, 앱 계정은 데이터 읽기·쓰기만 한다.
  - RunTask의 컨테이너 덮어쓰기로는 비밀값을 바꿀 수 없으므로(`command`·`environment` 등만 가능, [ContainerOverride](https://docs.aws.amazon.com/AmazonECS/latest/APIReference/API_ContainerOverride.html)) 스키마 태스크는 태스크 정의 패밀리를 따로 둔다(`hotel-booking-aws-v2-migrate`, [ADR-030](#adr-030)).
  - RunTask에 필요한 네트워크 설정(서브넷·보안 그룹)은 `describe-services`가 돌려주는 서비스 설정에서 가져온다. CD는 Terraform state를 읽지 않는다.
- **근거:**
  - 스키마 변경이 딱 1번, 새 앱보다 먼저 실행되는 순서를 CD가 강제한다. 실패하면 앱 교체 전에 멈춘다.
  - 테이블을 뜯는 권한은 스키마 태스크만 갖는다. 비유하면 공사 기사 한 명이 공사를 끝내고 나간 뒤에 직원이 교대한다.
  - `awsvpc` 네트워크 모드 태스크는 RunTask에 `networkConfiguration`이 필요하고([RunTask](https://docs.aws.amazon.com/AmazonECS/latest/APIReference/API_RunTask.html)), 서비스 객체가 그 설정을 갖고 있다([Service](https://docs.aws.amazon.com/AmazonECS/latest/APIReference/API_Service.html)). 서브넷·보안 그룹 ID는 매일 apply·destroy로 바뀌지만 이름(ADR-030)만 알면 찾을 수 있다.
- **결과:**
  - GitHub 배포 역할에 `ecs:RunTask`(리소스 타입 task-definition, `ecs:cluster` 조건 가능)와 `ecs:DescribeTasks`(리소스 타입 task)가 추가된다.
  - 배포마다 태스크 정의 두 개(앱, 스키마)의 새 버전을 등록한다.
  - 앱에 스키마 적용 스크립트가 필요하다. DB 계정 2개와 비밀값 2개가 생기고, 실행 역할에는 두 비밀값을 읽는 권한이 필요하다.
  - v1 덤프 이관([ADR-008](#adr-008))은 한 번뿐인 작업이라 따로 정한다.
  - 2026-11-14 변경 메모: 스키마 계정은 따로 만들지 않고 RDS 관리자로 정했다. 비밀값은 RDS 관리 금고와 `db-app-password` 2개다([ADR-044](#adr-044)).

<a name="adr-032"></a>
## ADR-032 서비스 연결 역할은 필요한 것 전부를 bootstrap에서 관리한다

- **상황:** ALB·ECS·RDS·App Auto Scaling·ECR 복제·CloudFront VPC Origin은 우리 계정 안에서 일할 때(서브넷에 네트워크 카드 꽂기 등) AWS가 정해 둔 서비스 연결 역할(SLR)을 쓴다. 계정에서 처음 쓸 때 서비스가 SLR을 자동으로 만드는데, 그 순간 호출한 사람에게 `iam:CreateServiceLinkedRole`이 필요하다([ELB](https://docs.aws.amazon.com/elasticloadbalancing/latest/userguide/elb-service-linked-roles.html) · [ECS](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/using-service-linked-roles-for-clusters.html) · [RDS](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/UsingWithRDS.IAM.ServiceLinkedRoles.html) · [App Auto Scaling](https://docs.aws.amazon.com/autoscaling/application/userguide/application-auto-scaling-service-linked-roles.html) · [ECR 복제](https://docs.aws.amazon.com/AmazonECR/latest/userguide/slr-replication.html) · [CloudFront VPC Origin](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/using-service-linked-roles.html)). 평소 사용자 정책에는 IAM 권한이 없다([ADR-025](#adr-025)). SLR도 IAM 역할이라 계정에 하나이고, 서울·도쿄가 같이 쓰며, 루트를 destroy해도 남는다. 2026-11-12 관리자 역할로 확인하니 ECS·ELB·RDS·App Auto Scaling(ECS) 4개는 이 프로젝트 전부터 있었고, ECR 복제·CloudFront VPC Origin 2개는 없었다.
- **검토한 대안:**
  - 관리자가 CLI(`aws iam create-service-linked-role`)로 직접 만들기: 가장 빠르지만 코드에 남지 않아, 다른 계정에서 재현할 때 기억에 의존한다.
  - 평소 정책에 `iam:CreateServiceLinkedRole`(`iam:AWSServiceName` 조건으로 서비스 한정): SLR은 권한을 AWS가 정하고 그 서비스만 쓸 수 있어 뚫려도 권한 상승은 없다. 하지만 "평소 정책엔 IAM 없음" 규칙에 예외가 생기고, 서비스가 늘 때마다 정책을 고쳐야 한다.
  - 해당 루트의 첫 apply만 관리자로: 관리자는 뭐든 되므로 평소 정책에 빠진 권한을 첫 apply에서 찾지 못한다.
  - 계정에 없는 2개만 코드로: 지금 계정에서는 충분하다. 하지만 다른 계정에서 재현하면 나머지 4개가 없어 평소 사용자의 apply가 중간에 막히고, 코드만 보고는 어떤 SLR이 필요한지 알 수 없다.
- **결정:**
  - 필요한 SLR 6개를 bootstrap에 `aws_iam_service_linked_role`로 두고 관리자 역할로 적용한다.
  - 이미 있는 역할은 만들지 않고 `import` 블록으로 state에 가져온다. import는 있는 것만 가져올 수 있어, 없는 역할을 넣으면 plan이 `Cannot import non-existent remote object`로 멈춘다([Terraform 소스](https://github.com/hashicorp/terraform/blob/main/internal/terraform/node_resource_plan_instance.go)). 그래서 6개 모두 import 블록을 적되, 그 계정에 있는 역할만 주석을 풀어 apply하고 가져온 뒤 다시 주석 처리한다. 이 계정은 4개를 풀고 시작한다. 이 provider의 만들기 코드에는 "이미 있으면 넘어가기" 처리가 없다([소스](https://github.com/hashicorp/terraform-provider-aws/blob/main/internal/service/iam/service_linked_role.go)). 지우지 않고 주석으로 두어 다른 계정에서 다시 쓸 수 있게 한다(HashiCorp도 import 블록을 기록으로 남기기를 권한다, [Import a single resource](https://developer.hashicorp.com/terraform/language/import/single-resource)).
  - 설명(`description`)은 코드에 적지 않고 변경을 무시한다. 이 인자는 Optional이라, 적지 않으면 가져온 역할에 AWS가 붙여 둔 설명을 다음 apply가 지우려 한다.
- **근거:** IAM은 bootstrap에서 관리자가 적용한다는 원칙([ADR-025](#adr-025) · [ADR-029](#adr-029))을 예외 없이 지키고, 평소 정책은 그대로 둔다. 필요한 SLR 목록이 코드에 남아, 어느 계정에서든 bootstrap 한 번이면 seoul·global 첫 apply가 권한 문제로 멈추지 않는다.
- **결과:**
  - 요금 없음(IAM 무료).
  - 프로젝트를 끝낼 때 bootstrap destroy가 이 프로젝트 전부터 있던 4개도 지운다. 그 서비스를 다시 쓰면 SLR이 자동으로 다시 생긴다(ELB·RDS 문서 기준). SLR은 그 서비스 리소스(로드밸런서, 복제 설정, VPC Origin 등)를 먼저 지운 뒤에야 지울 수 있다(각 문서의 삭제 절차).
  - ECR 복제를 쓰지 않기로 하면([03 구현 전 확인](03-plan.md#구현-전에-확인할-것)) 그 SLR은 쓰이지 않은 채 남는다.
  - CloudFront VPC Origin SLR 지원 표에서 도쿄는 AZ `apne1-az3`이 빠져 있다. 도쿄 서브넷을 만들 때 AZ ID로 확인한다.

<a name="adr-033"></a>
## ADR-033 VPC 주소 대역은 리전마다 겹치지 않게 /16으로 (서울 10.0, 도쿄 10.1)

- **상황:** 서울·도쿄가 같은 `modules/regional`을 쓴다. VPC CIDR을 모듈에 하나로 고정할지, 루트마다 다르게 줄지 정해야 한다(2-2, 2026-11-12).
- **검토한 대안:**

  | 대안 | 버린 이유 |
  |---|---|
  | 서울·도쿄 같은 CIDR | 나중에 두 VPC를 이으려면 VPC를 다시 만들어야 한다 |
  | /16보다 작게 | VPC는 무료라 아낄 이유가 없고, 모자라면 넓힐 수 없다 |

- **결정:** CIDR은 모듈 입력 변수, 값은 루트에 고정. seoul `10.0.0.0/16`, tokyo `10.1.0.0/16`.
- **근거:** 비용은 변수 1개. 대역이 안 겹치면 피어링이 필요해져도 VPC를 다시 만들지 않는다.
- **결과:** 사설 대역(10.0.0.0/8)을 빨리 쓰지만 VPC 2개라 문제없다. 대역이 넓다고 더 열리지는 않는다.

<details>
<summary>확인한 근거와 메모</summary>

- 겹치는 CIDR끼리는 VPC 피어링을 만들 수 없다([피어링 기본](https://docs.aws.amazon.com/vpc/latest/peering/vpc-peering-basics.html)).
- 처음 만든 CIDR(primary)은 떼어 내거나 넓힐 수 없다([VPC CIDR 블록](https://docs.aws.amazon.com/vpc/latest/userguide/vpc-cidr-blocks.html)).
- VPC 자체는 요금이 없다([VPC 요금](https://docs.aws.amazon.com/vpc/latest/userguide/what-is-amazon-vpc.html#pricing)).
- ALB는 서브넷마다 /27 이상과 빈 IP 8개가 필요하다([ALB 서브넷](https://docs.aws.amazon.com/elasticloadbalancing/latest/application/application-load-balancers.html)).
- 같은 CIDR도 지금 설계에서는 동작한다. 도쿄는 백업에서 새로 복원할 뿐 서울과 연결하지 않는다.
- 값은 옵션으로 바꾸지 않고 루트에 적는다([ADR-011](#adr-011)). 크기는 VPC 최대치인 /16.
- 10.0.0.0/8은 /16 256개. 실무에서도 리전·계정마다 겹치지 않는 대역을 미리 나눠 둔다.
- 무엇이 통하는지는 라우트 테이블과 보안 그룹이 정한다. 보안 그룹은 CIDR이 아니라 앞 단계 보안 그룹을 참조해 연다([02 네트워크](02-architecture.md)).
- 실제로 쓰는 양은 서브넷 크기가 정한다(2-2 네트워크에서 결정).

</details>

<a name="adr-034"></a>
## ADR-034 출구는 AZ마다 NAT Gateway(포트폴리오 평소 1개) + S3 게이트웨이 엔드포인트

- **상황:** 앱 서브넷의 ECS 태스크는 ECR 이미지 받기, CloudWatch 로그 전송, (RDS·비밀값 덩어리부터) Secrets Manager 조회로 밖에 나가야 한다. 02 설계는 NAT Gateway 1개였지만 비교 기록이 없어 2-2 네트워크에서 다시 검토했다(2026-11-13).
- **검토한 대안:**

  | 대안 | 버린 이유 |
  |---|---|
  | NAT 인스턴스 (1단계 방식) | 가장 싸지만 패치·장애 대응을 직접 한다. v1과 같은 방식이라 목표 구조를 보여 주지 못한다 |
  | VPC 엔드포인트만 (NAT 없음) | 출구를 지정한 AWS 서비스로만 제한하고 AZ 장애에도 출구가 남는다. 그러나 고객사 서비스에는 결제·알림톡·소셜 로그인 같은 외부 연동이 거의 확실히 있고, 업체가 고정 출발 IP 등록을 요구하면 대응할 수 없다 |
  | NAT 앞 Network Firewall (도메인 허용 목록) | 출구 통제가 규제 요구일 때의 방식. 요금이 크고 지금 요구가 없다 |
  | 설계도 NAT 1개 | 비용은 절반이지만 NAT의 AZ가 장애 나면 다른 AZ의 대체 태스크가 ECR 매니페스트를 못 받아 뜨지 못한다. AZ 장애 목표([ADR-036](#adr-036))를 못 지킬 수 있고, "설계는 실운영 기준"(RDS Multi-AZ 상시) 원칙과도 어긋난다(2026-11-13 재검토) |

- **결정:** 설계는 AZ마다 NAT Gateway + EIP를 두고, 앱 라우트 테이블도 AZ마다 두어 자기 AZ의 NAT로 나간다. 포트폴리오는 seoul 루트 파일의 `nat_count`로 평소 1개(두 AZ가 첫 NAT 공유), AZ 장애 테스트 때 2개로 켠다(RDS Multi-AZ와 같은 방식). S3 게이트웨이 엔드포인트를 앱 라우트 테이블들에 연결한다. 도쿄는 장애 때만 생기므로 늘 2개([ADR-073](#adr-073), 2026-11-24).
- **근거:** 외부 연동을 받아들일 수 있는 출구를 두면서, S3에 저장된 ECR 이미지 레이어는 무료 게이트웨이로 받아 NAT 처리 요금을 줄인다.
- **결과:** 상시 추정 비용에 NAT 2개가 들어가 v2가 월 약 $157에서 $204로 오른다([09 비용](09-cost-estimate.md)). 평소 1개로 돌 때는 그 NAT의 AZ가 장애 나면 다른 AZ의 출구도 끊긴다는 점을 알고 쓴다. 장악된 컨테이너가 인터넷 어디로든 나갈 수 있다는 점은 받아들이는 한계이고, 외부 연동이 없고 보안 규제가 강한 고객이면 엔드포인트만 쓰는 안을 다시 본다.

<details>
<summary>확인한 근거와 메모</summary>

- NAT의 AZ가 내려가면 다른 AZ 리소스도 인터넷을 잃는다(*"resources in the other Availability Zones lose internet access"*, [NAT gateway](https://docs.aws.amazon.com/vpc/latest/userguide/nat-gateway-basics.html)).
- 컨테이너는 ECR에서 매니페스트를, S3에서 레이어를 받는다([ECR 엔드포인트](https://docs.aws.amazon.com/AmazonECR/latest/userguide/vpc-endpoints.html)). 게이트웨이 엔드포인트는 요금이 없다([게이트웨이 엔드포인트](https://docs.aws.amazon.com/vpc/latest/privatelink/gateway-endpoints.html)).
- 엔드포인트만 쓰려면 Fargate 기준 ECR api·dkr, 로그, 비밀값 인터페이스 엔드포인트 4개가 AZ마다 필요하다([ECS 엔드포인트](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/vpc-endpoints.html)). 서울 단가 $0.013/엔드포인트·AZ·시간, $0.01/GB(Price List API, 2026-11-13) → 시간당 $0.104. NAT 1개는 $0.064, 2개는 $0.128([09 비용](09-cost-estimate.md)).
- NAT를 거쳐도 AWS 서비스로 가는 트래픽은 AWS 네트워크 안에 머문다([VPC FAQ](https://aws.amazon.com/vpc/faqs/)). 보안상 차이는 경로가 아니라 "어디로 나갈 수 있나"(출구 통제)다. 엔드포인트만 쓸 때도 S3 게이트웨이 정책을 ECR 레이어 버킷(`prod-<리전>-starport-layer-bucket`)으로 좁혀야 남의 버킷으로 빼내는 길이 막힌다.
- 2026-11-13 앱 코드의 외부 호출은 ECS 태스크 메타데이터(`served-by.ts`)뿐이다. 외부 연동은 고객사 서비스 기준의 판단이다.
- 도메인 허용 목록: [Network Firewall](https://docs.aws.amazon.com/network-firewall/latest/developerguide/stateful-rule-groups-domain-names.html).

</details>

<a name="adr-035"></a>
## ADR-035 CloudFront는 유지하고 숙소 사진은 전용 도메인 CDN으로 (진입점 재검토)

- **상황:** 2-2 네트워크를 만들며(2026-11-13) 국내 서비스에 CloudFront가 필요한지 다시 검토했다. 리전 RTO 목표가 1시간([ADR-036](#adr-036))이면 DNS 캐시 지연은 작아서, 한때 CloudFront를 빼고 Public ALB + Route 53 전환으로 바꾸려 했다. 그 뒤 실제 숙박 서비스 구조와 숙소 사진을 근거로 되돌렸다.
- **검토한 대안:**

  | 대안 | 버린 이유 |
  |---|---|
  | CloudFront 제거, Public ALB + ALB의 WAF + Route 53 전환 | 단순하고 VPC Origin 불확실성이 없다. 그러나 국내 플랫폼도 해외 숙소와 외국인 손님을 받고, 숙소 사진이 전송량 대부분이다. 실제 숙박 서비스 5곳 모두 앱 앞에 CDN을 두고 사진은 전용 도메인으로 낸다([08 5절](08-real-cases.md)) |
  | 사진만 CDN, 앱은 Public ALB로 직접 | 해외 손님의 앱 요청이 엣지를 거치지 않고, 실서비스 구조와 다르다 |
  | 한 배포에 경로 규칙(`/images/*` → S3) | 가능하지만 업로드 파일을 앱과 다른 호스트로 격리하기 어렵고(OWASP), 사진 CDN만 따로 바꾸거나 장애 전환을 따로 하기 어렵다 |
  | ALB 잠금을 Public ALB + CloudFront 접두사 목록 + 비밀 헤더로 | VPC Origin 이전(2024-11)의 표준이다. 남이 만든 CloudFront로도 들어올 수 있어 비밀 헤더를 계속 관리해야 하고, AWS가 VPC Origin으로 옮기는 방법을 안내한다 |

- **결정:**
  - 앱: `hotel.vundle34.cloud` → CloudFront(+WAF) → VPC Origin → Internal ALB. [ADR-006](#adr-006)을 유지한다.
  - 사진: `img.hotel.vundle34.cloud` → 별도 CloudFront → S3(미리 여러 크기로 줄인 사진, OAC). 서울 S3를 도쿄 S3로 복제하고 원본 그룹 장애 조치를 건다.
  - 리전 전환은 CloudFront 앱 원본을 도쿄 VPC Origin으로 바꾼다([ADR-012](#adr-012) 유지). global 루트를 만들 때 다른 리전 VPC Origin 전환을 작은 PoC로 먼저 확인하고, 안 되면 Public ALB + 비밀 헤더로 바꾼다.
- **근거:** 실제 서비스 구조와 같고 ALB가 인터넷에 없다. 사진은 GET만 쓰므로 CloudFront가 도쿄 S3로 자동 전환하고, 쓰기가 있는 앱은 검증 뒤 사람이 전환한다(데이터 성격에 따라 전환 방식을 나눔). 사진 주소가 우리 도메인이라 CDN 업체를 DNS 레코드 하나로 바꿀 수 있다.
- **결과:**
  - CloudFront 인증서는 us-east-1에서 받는다(global 루트). Route 53은 늘 CloudFront를 가리켜 리전 전환 때 DNS를 바꾸지 않는다.
  - 사진 준비(리사이징) 스크립트와 앱의 사진 주소 설정이 필요하다. 사진 업로드와 자동 리사이징은 범위 밖이다([01 범위](01-scenario.md)). 지금 시드의 Unsplash 사진을 복사해 쓸 수 있는지는 구현할 때 원문으로 확인한다(→ [ADR-055](#adr-055): 쓸 수 있음, 사람이 찍힌 4장은 교체).
  - VPC Origin 자체는 추가 요금이 없다. 도쿄 리소스는 켜 둔 시간만큼 요금이 나간다.
  - 사진 CloudFront에도 WAF를 붙인다. 사진 요청 폭주는 요청·전송량 요금으로 이어진다. 웹 ACL 하나를 두 배포에 함께 붙일 수 있어 월 요금은 한 번이고([WAF 연결](https://docs.aws.amazon.com/waf/latest/developerguide/web-acl-associating-aws-resource.html)), 한 페이지에 사진이 수십 장이라 요청 수 한도는 앱과 따로 둔다. 쿼리 문자열은 캐시 키에서 빼 캐시를 우회해 S3로 몰리는 요청을 막는다. 네트워크 계층 DDoS는 Shield Standard가 추가 요금 없이 막는다.
  - 해외 손님 체감: 사진은 CloudFront가 손님 가까운 엣지에 복사본을 두어 그 엣지의 첫 요청만 서울 S3까지 간다. 예약(쓰기)은 서울 DB까지 가야 해서 CDN은 엣지의 HTTPS 처리와 AWS 백본 전송까지만 돕고 거리는 못 줄인다. 숙소가 한국에 있고 예약은 몇백 ms 늦어도 체감이 작아 받아들인다. 해외 비중이 커지면 쓰기를 여러 리전에서 받는 리전 확장이 필요하지만, 같은 객실 중복 예약을 막기가 매우 어려워지는 별도의 큰 결정이다.
- **리전 전환 PoC 결과(2026-11-15): 서울 ↔ 도쿄 VPC Origin 전환이 손님 오류 0으로 되고, 최종 구조에서 손님이 넘어가기까지 약 1분 이하.** 원본 기록: [region-switch](experiments/region-switch/README.md), 시각과 숫자: [03 결과 표](03-plan.md) 2-3.

  | 시도 | 구조 | 전환 apply | 손님이 넘어간 시점 | 오류 |
  |---|---|---|---|---|
  | 1차 서울 → 도쿄 | global이 리전을 바꿀 때 통로를 새로 만듦 | 17분 10초 | 시작 후 9분 42초 | 0 / 1,692 |
  | 1차 도쿄 → 서울 | 같음 | 9분 3초(멈춘 뒤 다시 실행) | - | 0 / 1,133 |
  | **2차 서울 → 도쿄** | **통로는 리전 루트에, global은 원본 · 입구만** | **1분 27초** | 시작 후 약 1분 | **0 / 103** |
  | **2차 도쿄 → 서울** | 같음 | **1분 1초** | 시작 후 37초 | **0 / 74** |

  - **처음 plan이 통로를 제자리 수정했다.** 통로의 대상 ALB는 제자리에서 바꿀 수 있어서, 그대로 두면 손님이 먼저 도쿄로 가고 도쿄 입구는 나중에 열려 끊긴다. 도쿄의 CloudFront 보안 그룹은 통로가 도쿄에 생겨야 만들어지기 때문이다. apply 전에 plan을 보고 멈췄고, `terraform_data` + `replace_triggered_by`로 교체를 강제했다. `create_before_destroy` · `depends_on`으로 "새 통로 · 새 입구 → 원본 교체 → 옛 것 삭제" 순서를 만들었다(1차).
  - **CloudFront 보안 그룹은 통로와 따로(비동기로) 생긴다.** 1차 되돌리기에서 Terraform이 통로 "완료"(2분 6초) 직후 보안 그룹을 찾다 실패했다. CloudTrail상 보안 그룹은 **3초 뒤** 생겼다(도쿄 65초, 서울 128초 뒤). 원본 교체 전 단계에서 멈춰 손님 영향은 없었다. 같은 시간차는 매일 하는 global apply에도 있었다.
  - 버린 대안: 5초마다 확인하는 스크립트(provisioner), 무조건 3분 대기(RTO +3분), ALB 입구를 CloudFront IP 목록(`com.amazonaws.global.cloudfront.origin-facing`)으로 열기, 보안 그룹이 생기면 Lambda가 입구 추가. IP 목록은 기다림이 없지만, **가끔 있는 전환 때문에 평소에도 모든 CloudFront 서버 IP를 허용하는 것은 맞지 않다**고 사용자가 판단했다(내부 ALB라 실제로 닿는 건 우리 통로뿐이라는 Claude의 해석이 있었지만, 넓은 허용 규칙은 감사 지적 대상이다). API에는 통로에 보안 그룹을 지정하는 칸이 없고, provider 이슈 [#40683](https://github.com/hashicorp/terraform-provider-aws/issues/40683)도 열려 있다.
  - **최종(2차): 통로를 리전 루트(regional 모듈)에 리전과 같은 수명으로 둔다.** 리전 apply 동안 CloudFront가 보안 그룹을 만들어 두어, global은 plan 단계에서 바로 찾는다. 없으면 아무것도 바뀌기 전 plan에서 멈춘다. global은 `active_region`으로 그 리전 루트의 출력(통로 ID · VPC · ALB 보안 그룹)을 읽어 원본 교체와 입구만 다룬다. 실제 장애 때는 도쿄 통로 준비(이번에 9분 29초)가 도쿄 apply 안에서 RDS 복원과 겹친다(가설).
  - 2차 서울 → 도쿄에서 응답 리전이 4초 동안 오락가락했다(CloudFront 설정이 엣지 서버마다 차례로 퍼지는 중으로 봄, 가설). 서울 입구를 반영이 끝난 뒤에 닫아 그 사이 요청도 정상이었다.
  - 한계: 방식마다 왕복 1회, 한 엣지에서 1초 간격이다. 실제 서울 장애에서는 서울 API가 안 될 수 있어 "서울 입구 닫기"가 실패할 수 있다(원본 교체 뒤라 손님 영향은 없음, 가설). 정식 시간과 이 경우는 5단계 리전 복원 드릴에서 확인한다.
- **재검토(2026-11-15): "국내 서비스인데 앱에도 CDN이 필요한가"** global을 만들기 전 사용자가 "사진만 CloudFront, 앱은 Public ALB면 되지 않나"라고 다시 물었다. 같은 질문이 면접에서 나올 수 있어 비용까지 비교했고, 결정은 유지한다.

  | 상시 기준 월 | 지금 설계 (앱 · 사진 CloudFront, Internal ALB) | 앱은 Public ALB, 사진만 CloudFront |
  |---|---|---|
  | CloudFront | $0 (월 1TB · 1,000만 요청 무료 한도 안) | $0 |
  | WAF | 웹 ACL 1개를 앱 · 사진이 같이 씀, 약 $12 | CloudFront용 웹 ACL은 ALB에 못 붙여 **2개**, 약 $17 |
  | ALB 공인 IPv4 | $0 | 약 $7.3 (2개 × $0.005/시간) |
  | 합계 | **약 $12** | **약 $24** |
  | 대가 | VPC Origin 배포 최대 15분, 보안 그룹 · destroy 순서, HTTPS 원본 이름 · 도쿄 전환 확인 필요 | 더 단순하고 apply가 빠름. 리전 전환은 Route 53 레코드 교체 |

  - 정리: 사진 때문에 CloudFront는 어차피 둔다. 그렇다면 앱도 같은 CloudFront 뒤에 두는 편이 ALB를 인터넷에 두지 않고(공격 표면 축소), WAF 하나로 둘 다 지키고, DNS 없이 리전을 바꿀 수 있으며, 돈도 덜 든다. 대신 설정 순서와 배포 시간이라는 복잡도를 받아들였다. Public ALB + WAF도 실무에서 흔한 정상 구성이라, HTTPS 원본 이름이나 도쿄 전환 PoC가 실패하면 그쪽으로 바꾼다(위 결정과 같음).
  - 사진 CloudFront의 WAF 규칙 수(+1)는 사진 작업 때 정할 값이라 추정이다.
  - **규모가 커지면 달라진다(다시 볼 조건).** 위 비교는 무료 한도 안의 이 프로젝트 규모에서만 맞다. CloudFront는 GB당 전송료가 서울에서 직접 내보내는 것보다 조금 싸지만(첫 10TB $0.120 vs $0.126) 요청 1만 건당 $0.012가 붙는다. 원본(ALB)에서 CloudFront로 가는 전송은 무료다. 그래서 응답이 작고 요청이 많은 API는 규모가 커지면 Public ALB가 더 싸다.
    - 손익분기: 응답 평균 약 200KB(첫 10TB 구간, 10~50TB 구간은 약 55KB). API 응답(수 KB)은 훨씬 작고, 사진(수백 KB)은 크다.
    - 예: 앱 트래픽 월 요청 3억 건 · 2TB면 CloudFront 약 $471(요청 $348 + 전송 $123), Public ALB는 직접 전송 약 $245 + 공인 IP $7. WAF 요청 요금은 어느 쪽이든 같다.
    - 실서비스라면 트래픽을 잰 뒤 ① CloudFront 정액 요금제(Business 월 $200: 요청 1억 2,500만 · 전송 50TB, WAF 포함, VPC Origin 지원, 초과 요금 없음) ② 약정 할인(Security Savings Bundle 1년 약정 최대 30%, 월 10TB 이상 12개월 약정 시 맞춤 가격) ③ API는 Public ALB, 사진과 정적 파일만 CDN 중에서 고른다.

<details>
<summary>확인한 근거와 메모</summary>

- 재검토 비용 근거: 공인 IPv4 $0.005/시간과 로드 밸런서 포함([VPC 요금](https://aws.amazon.com/vpc/pricing/), [공인 IPv4 사용 최적화 블로그](https://aws.amazon.com/blogs/networking-and-content-delivery/identify-and-optimize-public-ipv4-address-usage-on-aws/), 검색 결과로 확인), CloudFront에 연결한 웹 ACL은 ALB에 연결할 수 없음([WAF 연결](https://docs.aws.amazon.com/waf/latest/developerguide/classic-web-acl-associating-cloudfront-distribution.html)), CloudFront 무료 한도([요금](https://aws.amazon.com/cloudfront/pricing/pay-as-you-go/)), WAF 요금은 [ADR-050](#adr-050).
- 규모별 단가는 AWS 공개 가격표 파일로 확인(2026-11-15): 서울 → 인터넷 $0.126 · $0.122 · $0.117 · $0.108/GB(10TB · 40TB · 100TB 구간, [AWSDataTransfer ap-northeast-2](https://pricing.us-east-1.amazonaws.com/offers/v1.0/aws/AWSDataTransfer/current/ap-northeast-2/index.json), 2026-11-11 게시), CloudFront 아시아(한국 포함) $0.120 · $0.100 · $0.095/GB, HTTPS 1만 건당 $0.012([AmazonCloudFront](https://pricing.us-east-1.amazonaws.com/offers/v1.0/aws/AmazonCloudFront/current/index.json), 2026-10-19 게시), 서울 ALB 시간당 $0.0225 · LCU $0.008. 원본 → CloudFront 무료, 정액 요금제 한도와 초과 정책, Security Savings Bundle은 [요금](https://aws.amazon.com/cloudfront/pricing/) · [정액 요금제](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/flat-rate-pricing-plan.html).
- 실제 서비스 관찰(응답 헤더): NOL · 여기어때는 앱 앞 Cloudflare, 사진 CloudFront + S3. Booking.com은 둘 다 CloudFront. Airbnb · Agoda는 Akamai([08 5절](08-real-cases.md)).
- 국내 플랫폼의 해외 손님: 놀유니버스 외국인 전용 '놀 월드' 국내 숙소 약 1만5천 곳([머니투데이](https://www.mt.co.kr/culture/2026/08/04/2026080409140062519)), 여기어때 해외 숙소 거래액 증가([바이라인네트워크](https://byline.network/2025/04/15-438/)). 회사 발표 수치다.
- 이미지 CDN: [web.dev](https://web.dev/learn/images/cdn). 업로드 파일은 다른 호스트에: [OWASP](https://cheatsheetseries.owasp.org/cheatsheets/File_Upload_Cheat_Sheet.html).
- 원본 장애 조치는 GET · HEAD · OPTIONS에서만 동작한다([origin failover](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/high_availability_origin_failover.html)). CloudFront용 ACM 인증서는 us-east-1([요구 사항](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/cnames-and-https-requirements.html)).
- VPC Origin: 2024-11 출시, 추가 요금 없음([발표](https://aws.amazon.com/about-aws/whats-new/2024/11/amazon-cloudfront-vpc-origins/)). CloudFront가 서브넷에 서비스 관리형 ENI를 만들어 들어온다([VPC Origin](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/private-content-vpc-origins.html)). 공개 원본에서 옮기는 방법: [AWS 블로그](https://aws.amazon.com/blogs/networking-and-content-delivery/migrate-amazon-cloudfront-public-origins-to-private-vpc-origins/).
- 비밀 헤더 방식: [ALB 접근 제한](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/restrict-access-to-load-balancer.html). 접두사 목록은 CloudFront 전체의 원본 접속 IP다([접두사 목록](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/LocationsOfEdgeServers.html)).

</details>

<a name="adr-036"></a>
## ADR-036 장애 종류별 복구 목표 (잠정: AZ 10분, 리전 1시간)

- **상황:** 02 9절은 목표 없이 드릴 3회 뒤 확정하기로 했다. 리전 RTO를 10분으로 하자는 의견이 나와 장애 종류별로 나눠 검토했다(2026-11-13).
- **검토한 대안:**

  | 대안 | 버린 이유 |
  |---|---|
  | 리전 RTO 10분 (Warm Standby) | 도쿄에 ALB·ECS·RDS 복제본·출구를 상시로 켜야 한다. v1의 Azure 상시 대기와 비용 구조가 같고, [ADR-001](#adr-001) · [ADR-009](#adr-009)가 같은 이유로 Pilot Light 이상을 버렸다 |
  | 목표 없이 드릴 뒤 확정 | 드릴 결과가 충분한지 판단할 기준이 없다 |

- **결정:**

  | 장애 | 잠정 RTO | 방식 |
  |---|---|---|
  | 태스크·서버 | 1분 안팎 | ECS 자동 교체 |
  | AZ 하나 | 10분 이내 | AZ 2개 분산, RDS Multi-AZ |
  | 리전 전체 | 1시간 | Backup & Restore ([ADR-009](#adr-009) 유지) |

  RPO는 드릴로 잰 뒤 정한다. 리전 RTO가 1시간을 넘으면 가장 느린 단계를 Pilot Light(도쿄 DB 복제본)로 바꾼다.

  **재설정 (2026-11-22):** 리전 B&R 드릴 3회에서 DB 복원이 7분 · 94분 넘게 미완료로 갈리고 RPO 10분 5.6초 → 이 기준대로 Pilot Light로 올리고 **리전 RTO 30분 · RPO 1분**(잠정, 다음 드릴 3회로 확정, [ADR-066](#adr-066)). AZ 10분은 그대로 두고 회색 장애 대응에 zonal shift를 더함([ADR-067](#adr-067))
- **근거:** 실제 사고(4시간 중단)의 원인은 과부하라 R1(오토스케일링)이 막는다. 사용자가 자주 겪을 장애는 서버·AZ 쪽이고 추가 비용 없이 분 단위로 복구된다. 리전 장애는 드물어 상시 대기 비용이 맞지 않는다. 재 보고 필요한 단계만 올리는 것이 실무 방식이다.
- **결과:** 4·5단계 실측을 이 표와 비교해 확정하고 "목표 → 실측 → 판단"으로 보여 준다. 복제본은 실수도 복제하므로 Pilot Light로 올려도 R3용 백업은 유지한다. 리전 장애는 짧게 끝날 수도 있어(서울 84분, [08 6절](08-real-cases.md)) 도쿄 복원을 시작하는 장애 선언 기준을 5단계에서 정하고, RTO의 "판단" 구간에 넣는다.

<details>
<summary>확인한 근거와 메모</summary>

- RTO는 서비스 중단부터 복구까지 허용하는 최대 지연, RPO는 마지막 복구 지점부터 허용하는 최대 시간([AWS DR 백서](https://docs.aws.amazon.com/whitepapers/latest/disaster-recovery-workloads-on-aws/business-continuity-plan-bcp.html)).
- 백서 그림의 방식별 RPO/RTO: Backup & Restore = Hours, Pilot Light = 10s of minutes, Warm Standby = Minutes, Multi-site active/active = Real-time([DR 방식](https://docs.aws.amazon.com/whitepapers/latest/disaster-recovery-workloads-on-aws/disaster-recovery-options-in-the-cloud.html)). Pilot Light는 요청을 받기 전에 추가 조치가 필요하고, Warm Standby는 줄인 용량으로 바로 받는다.
- RDS MySQL은 다른 리전 읽기 복제본을 지원하고([문서](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_ReadRepl.XRgn.html)), 리전 전환 때 승격한다(같은 백서).
- 1단계 측정: 같은 단일 서버 구조가 1,000명에서 실패율 59~69%([03 결과](03-plan.md#결과-기록)). 사건은 가정이지만 과부하로 장시간 중단될 수 있음을 측정으로 뒷받침한다.

</details>

<a name="adr-037"></a>
## ADR-037 예약 알림은 이메일(SES) + 카카오톡("나에게 보내기") 두 채널

- **상황:** 실제 서비스는 예약 확정을 여러 채널로 알린다(대한항공은 앱 푸시·알림톡·문자·이메일). v1은 알림을 SQS로 만들었고 v2는 범위에서 뺐다. 2026-11-13 해외 손님까지 고려해 예약 알림과 외부 로그인(SSO)을 v2에 넣기로 했다.
- **검토한 대안:**

  | 대안 | 버린 이유 |
  |---|---|
  | 알림톡 (국내 실서비스 방식) | 카카오 비즈니스 채널과 사업자 서류, 공식 딜러사 계약, 템플릿 검수가 필요하다고 안내된다(딜러사 자료, 카카오 공식 문서는 못 찾음). 개인 포트폴리오로는 준비가 어렵다 |
  | 카카오 친구에게 보내기 | 별도 권한 심사가 있고 자동 발송은 반려될 수 있다 |
  | 한 채널만 | 이메일만이면 국내 손님의 즉시성이 떨어지고, 카톡만이면 카카오가 없는 해외 손님이 못 받는다 |
  | 문자·앱 푸시 추가 | 채널이 늘 뿐 검증할 인프라가 새로 생기지 않는다 |

- **결정:**
  - **이메일(Amazon SES):** 모든 손님에게 보낸다. 전 세계 공통이고 예약 증빙으로 남는다. 보내는 도메인은 `hotel.vundle34.cloud`로 인증한다.
  - **카카오톡 "나에게 보내기":** 카카오 로그인하고 메시지에 동의한 손님에게 추가로 보낸다. 손님 본인의 "나와의 채팅방"에 온다.
  - 발송은 알림 모듈 한 곳에 모으고 채널을 갈아 끼우는 구조로 만든다.
- **근거:** 이메일은 해외 손님까지 받는 기본 채널이고 AWS 서비스(SES · Route 53 도메인 인증)로 이어진다. 카톡은 국내 즉시성과 SSO(카카오 로그인)를 함께 보여 주고, 외부 연동이라 NAT([ADR-034](#adr-034))를 실제로 쓴다.
- **결과:**
  - 발송이 실패하거나 느려도 예약은 성공해야 한다. 예약을 저장할 때 보낼 알림을 같은 트랜잭션에 기록하고 따로 보내며, 실패하면 다시 시도한다(아웃박스).
  - SES는 처음에 샌드박스라 인증한 주소로만, 하루 200통, 초당 1통 보낸다. 데모는 내 주소를 인증해 쓰고, 실서비스면 해제를 신청한다.
  - 실서비스라면 카톡은 알림톡으로 바꾼다. 카카오 로그인 뒤에도 앱은 자체 JWT를 발급하고([ADR-007](#adr-007)), 카카오 키와 손님의 카카오 토큰은 안전하게 보관한다(키는 Secrets Manager).
  - 앱 기능이라 2단계 인프라 뒤에 구현한다. 구현과 확인이 끝나면 README · 포트폴리오 대문에 "v2에서 추가한 기능"으로 올린다.
  - 2026-11-18 앱 구현(로컬 테스트): 확정 응답 뒤에 보내고 `.local` 주소는 건너뜀. 카카오는 기존 계정에 연결해 "나에게 보내기"로 보낸다. 실제 숙박 서비스는 알림톡(비즈니스 채널 · 템플릿 심사 · 유료)을 쓰지만 사업자가 없어 대신하고, 카카오 로그인(SSO)은 후속. 세부는 [앱 결정 기록](https://github.com/yubin05/hotel-booking-app/blob/main/docs/decisions.md) APP-002 · 003.

<details>
<summary>확인한 근거와 메모</summary>

- 대한항공 안내 채널: [notification services](https://www.koreanair.com/contents/footer/others/notification-services). Airbnb · Booking.com은 업체 자료만 찾음(문자·앱 알림·이메일, 확인 이메일). 야놀자 · 여기어때 채널은 확인 못 함.
- SES 샌드박스: [production access](https://docs.aws.amazon.com/ses/latest/dg/request-production-access.html). 요금은 Essentials 기준 1,000통에 $0.16([SES 요금](https://aws.amazon.com/ses/pricing/), 2026-11-13). 앱 라이브러리로 손님 메일 서버에 직접 보내는 방식은 EC2 기반에서 25번 포트가 공인 주소로 막히고([EC2 제한](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/ec2-resource-limits.html)) 스팸으로 분류되기 쉬워 발송 서비스에 넘긴다. SES SMTP 자격 증명은 IAM 사용자로 만들어지는 장기 자격 증명이라, 구현할 때 API + 태스크 역할을 우선 검토한다.
- "나에게 보내기"와 나와의 채팅방: [메시지 튜토리얼](https://developers.kakao.com/docs/ko/tutorial/message), [메시지 공통](https://developers.kakao.com/docs/latest/ko/kakaotalk-message/common). 친구에게 보내기 심사: [devtalk](https://devtalk.kakao.com/t/api-api/116052).
- 알림톡 조건(비즈니스 채널, 사업자 서류, 딜러사, 템플릿 검수 1~3 영업일): [비즈고 가이드](https://blog.bizgo.io/howto/alim-talk-basic). 딜러사 자료다.

</details>

<a name="adr-038"></a>
## ADR-038 평소 사용자 권한은 고객 관리형 정책 2개(v2 · legacy)로, bootstrap이 관리

- **상황:** 평소 그룹(`normal-user-group`)의 권한은 인라인 정책 `legacy-operator-policy` 하나였는데 2단계 루트도 같이 써서 이름과 실제가 맞지 않았다. 그룹 인라인 정책은 합계 5,120자까지인데 이미 2,113자였고, 2-2에서 ALB · ECS · RDS · CloudFront 등의 액션이 더 붙는다. 반영은 CLI `put-group-policy`(덮어쓰기)라 매번 손으로 백업을 떴다(2026-11-13).
- **검토한 대안:**

  | 대안 | 버린 이유 |
  |---|---|
  | 파일 이름만 바꾸기 | 5,120자 한도가 그대로이고, 1단계가 끝나도 EC2 생성 같은 legacy 권한이 남는다 |
  | 인라인 정책 2개로 나누기 | 한도가 그룹 인라인 합계라 여유가 늘지 않는다 |
  | AWS 관리형 정책(예: AmazonEC2FullAccess) | 리소스가 `*`인 범용 정책이라 최소 권한에 맞지 않는다([ADR-018](#adr-018), [ADR-029](#adr-029)에서 같은 이유로 버림) |
  | 두 정책을 늘 함께 붙이기 | 지금 하지 않는 단계의 권한(1단계의 EC2 생성 등)이 계속 살아 있다 |

- **결정:**
  - 우리가 쓴 **고객 관리형** 정책 2개를 bootstrap Terraform(관리자 역할)이 만들어 평소 그룹에 연결한다([iam.tf](../infra/bootstrap/iam.tf)).
    - `hotel-booking-aws-v2-operator-v2`: 2단계 루트용. `ec2:Describe*`, 서울 조건의 네트워크 액션, seoul · global · tokyo state([v2-operator-policy.json](../infra/iam/v2-operator-policy.json))
    - `hotel-booking-aws-v2-operator-legacy`: 1단계 legacy 루트용. 1단계 때 쓰던 권한 그대로(읽기, 네트워크, EC2 · 키 페어, state는 로컬이라 없음, [legacy-operator-policy.json](https://github.com/yubin05/hotel-booking-aws-v2/blob/39d08196c7ef0c4bc7ff2370bba035cc3c5e7acd/infra/iam/legacy-operator-policy.json)). (2026-11-14 [ADR-043](03-plan.md#adr-043)에서 고객사 저장소의 `legacy/iam`으로 옮김)
    - 두 정책은 각자 완결이고, **작업하는 단계의 정책만 붙인다.** bootstrap의 `attach_operator_v2` · `attach_operator_legacy` 값을 바꿔 관리자 역할로 apply한다. 3단계 덤프 이관처럼 둘 다 쓸 때는 둘 다 붙인다
  - 기존 인라인은 백업한 뒤 지웠다. 관리자 전환 권한(인라인 `AssumeAdminRolePolicy`)은 그대로 둔다.
- **근거:** AWS는 대부분 관리형을 권하고, 최소 권한을 주는 가장 안전한 방법으로 팀에 필요한 권한만 담은 고객 관리형을 든다. 정책마다 6,144자, 그룹에 10개까지라 여유가 크고, 버전(최대 5개)으로 되돌릴 수 있으며, 바꾸기 전에 plan으로 차이를 본다. 인라인의 장점은 1:1 관계(다른 사람에게 실수로 붙지 않음)인데, 평소 사용자는 IAM 권한이 없어 정책을 남에게 붙일 수 없으므로 이 장점이 작다. IAM은 bootstrap에서 관리자가 다룬다는 원칙([ADR-025](#adr-025) · [ADR-029](#adr-029) · [ADR-032](#adr-032))과 같다.
- **결과:**
  - 2026-11-13 관리자 역할로 apply: 4개 추가(정책 2 + 연결 2, 예측과 같음). 정책 생성 13:10:19 KST, state 저장 13:10:21. 기존 인라인 백업은 13:05 · 13:11, 그 뒤 삭제했다.
  - 처음에는 공통 네트워크 액션을 v2에만 두고 둘을 늘 함께 붙였다가(합은 기존 인라인과 같음, 스크립트로 비교), 같은 날 "단계별로 붙였다 떼기"로 바꿨다. legacy 정책을 1단계 때 그대로 완결되게 되돌리고, 평소에는 v2만 붙인다. 두 번째 apply: legacy 정책 교체 + legacy 연결 떼기(1 추가 · 2 삭제, 예측과 같음), legacy 정책 재생성 13:20:31 KST, state 저장 13:20:32. 그 뒤 그룹에는 v2만 붙어 있음을 확인했다.
  - 앞으로 평소 권한은 JSON을 고친 뒤 bootstrap plan · apply(관리자)로 반영한다. 단계를 바꿀 때마다 관리자 apply가 한 번 필요한 것은 받아들인다(떼는 걸 잊지 않게 기본값을 코드에 둠). v2 정책이 커지면 `-edge`(CloudFront · WAF · Route 53)처럼 더 나눈다.
  - 정책 설명(description)은 만든 뒤 바꿀 수 없어(바꾸면 정책 교체) 짧은 영어로 썼다.

<details>
<summary>확인한 근거와 메모</summary>

- 관리형과 인라인 고르기: *"In most cases, we recommend that you use managed policies instead of inline policies"*, 인라인은 *"strict one-to-one relationship"*이 필요할 때([AWS 문서](https://docs.aws.amazon.com/IAM/latest/UserGuide/access_policies-choosing-managed-or-inline.html)).
- 크기 한도: 그룹 인라인 합계 5,120자, 관리형 정책 하나 6,144자, 그룹당 관리형 10개(공백 제외, [IAM 한도](https://docs.aws.amazon.com/IAM/latest/UserGuide/reference_iam-quotas.html)).
- 정책 설명은 바꿀 수 없다(*"The policy description is immutable"*, [CreatePolicy](https://docs.aws.amazon.com/IAM/latest/APIReference/API_CreatePolicy.html)).
- 처음에 그룹 인라인 목록에 `AssumeAdminRolePolicy`만 보여 평소 권한의 위치를 확인했다. 그것은 관리자 전환 권한이었고, 평소 권한 인라인은 이미 지운 뒤였다.

</details>

<a name="adr-039"></a>
## ADR-039 태스크 정의 설정은 Terraform 모듈, 이미지는 CD (ECS의 최신 리비전을 읽어 교체)

- **상황:** 2-2 ALB · ECS 덩어리 전(2026-11-13). CD는 새 이미지로 태스크 정의 리비전을 등록하고 서비스를 교체한다([ADR-026](#adr-026), [ADR-031](#adr-031)). Terraform도 서비스와 태스크 정의를 갖고 있으면, 다음 apply가 서비스를 Terraform의 리비전으로 되돌려 배포가 조용히 롤백된다.
- **검토한 대안:**

  | 대안 | 버린 이유 |
  |---|---|
  | Terraform이 전부 (CD가 `terraform apply`로 이미지 값만 바꿈) | 배포 역할에 인프라 전체 권한과 state 접근이 필요해 뚫리면 피해 범위가 인프라 전체다. 배포마다 인프라 apply라 느리고 위험하다 |
  | CD가 저장소의 태스크 정의 JSON 파일을 원본으로 씀 | 설정이 Terraform 코드와 JSON 파일 두 곳에 생겨, 한쪽만 고치면 다음 배포가 설정을 되돌린다. v1이 이 방식이라 배포 때마다 JSON을 손봐야 했다 |

- **결정:** `modules/regional`(서울 · 도쿄 공용)이 태스크 정의(CPU · 메모리 · 비밀값 · 로그 설정)와 서비스를 만들고, 서비스의 `task_definition`은 `lifecycle { ignore_changes }`로 CD 몫이라고 선언한다. 이후 리비전 등록과 서비스 교체는 CD가 AWS 공식 액션(render → deploy)으로 한다. CD는 원본을 저장소 파일이 아니라 **ECS에 등록된 최신 리비전**에서 패밀리 이름으로 읽어(`task-definition-family`) 이미지만 바꾼다. 스키마 태스크(`-migrate` 패밀리)도 같다.
- **근거:** 배포 역할은 "새 리비전 등록 + 서비스 교체"만 할 수 있고 인프라를 못 건드린다(ADR-026에서 이미 그렇게 좁힘). 설정은 Terraform 한 곳, 이미지는 CD만 바꿔서 원본이 한 벌이다. Terraform에서 설정을 바꾸면 새 리비전이 생기고, 다음 배포가 그 최신 리비전을 읽어 이미지만 바꾸므로 설정이 이어진다. `ignore_changes`는 밖에서 바뀌는 값을 Terraform이 되돌리지 않게 하는 공식 방법이다.
- **결과:**
  - destroy 뒤 다시 apply하면 서비스는 Terraform의 첫 리비전으로 뜬다. 최신 이미지는 CD를 한 번 돌려 맞춘다(재현성 확인 때 절차로 정리).
  - 배포 역할에 읽기 권한 `ecs:DescribeTaskDefinition`을 더해야 한다(CD 덩어리 때 bootstrap에 반영). → 2026-11-14 CD 2부에서 더했다([ADR-046](#adr-046)).
  - 리전마다 다른 값(이미지 주소의 ECR, 로그 리전, 비밀값 ARN)은 모듈이 리전을 읽어 채운다. 도쿄 복원 때 tokyo 루트가 같은 모듈로 도쿄에 태스크 정의를 등록하고, CD는 그것을 읽는다.
  - 2026-11-14 변경 메모: 처음 apply할 이미지를 루트 변수(`image_tag`)로 적지 않고, 모듈이 그 리전 ECR에서 가장 최근에 push된 이미지(`aws_ecr_image`, `most_recent = true`)의 태그를 읽는다. 매일 destroy · apply하는 동안 번호를 손으로 바꾸지 않아도 되고, 옛 번호가 ECR 보관 한도(최근 10개)에서 밀려나 apply가 실패할 일도 없다. 버린 대안: 번호를 손으로 교체(이번 ③-b에서 스키마 태스크 때문에 바로 필요해졌고, 잊으면 옛 이미지로 뜬다). 데이터 소스는 `DescribeImages` · `DescribeRepositories`를 불러 평소 정책에 이 저장소 조회 권한을 더했다. `image_uri`는 지문(digest) 형식이라 쓰지 않고 태그로 주소를 만든다. 태그 없는 이미지가 가장 최근이면 plan이 멈춘다([provider 소스 v6.73.0](https://github.com/hashicorp/terraform-provider-aws/blob/v6.73.0/internal/service/ecr/image_data_source.go)).

<details>
<summary>확인한 근거와 메모</summary>

- `ignore_changes`로 밖에서 바뀌는 값을 무시하는 예: [aws_ecs_service](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ecs_service)(서비스 개수 예시).
- AWS 공식 액션: [render-task-definition](https://github.com/aws-actions/amazon-ecs-render-task-definition)(*"Inserts a container image URI into an Amazon ECS task definition JSON file"*, 파일 대신 `task-definition-family` 등으로 등록된 정의를 읽어 올 수도 있음), [deploy-task-definition](https://github.com/aws-actions/amazon-ecs-deploy-task-definition).

</details>

<a name="adr-040"></a>
## ADR-040 ECR 저장소는 bootstrap(상시), 서울에 push하면 도쿄로 자동 복제

- **상황:** 2-2 ALB · ECS 전(2026-11-13). ECS 서비스는 만들어지자마자 태스크를 띄우며 이미지를 받으려 하고, 리전 장애 때 도쿄에도 이미지가 있어야 복원할 수 있다(02 5절). 저장소를 어느 루트에 둘지 정해야 한다.
- **검토한 대안:**

  | 대안 | 버린 이유 |
  |---|---|
  | seoul 모듈 (매일 destroy) | destroy 때 이미지도 지워지거나(이미지가 있으면 destroy가 막혀 강제 삭제 설정이 필요) apply할 때마다 이미지를 다시 빌드 · push해야 ECS가 뜬다. 도쿄 복제본이 늘 있다는 DR 전제가 흔들린다 |

- **결정:** bootstrap에 서울 · 도쿄 저장소(`hotel-booking-aws-v2`, [ADR-030](#adr-030))와 서울 레지스트리의 도쿄 복제 설정을 둔다([ecr.tf](../infra/bootstrap/ecr.tf)). CD는 서울에만 push하고 복제가 도쿄로 복사한다. 태그는 불변(커밋 SHA, [ADR-022](#adr-022)), 올릴 때 기본 스캔, 최근 N개만 남긴다.
- **근거:** state 버킷처럼 매일 지우면 안 되는 것이라 bootstrap 원칙과 같다. apply 직후 남아 있는 이미지로 바로 뜬다. ECS 실행 역할 · 배포 역할의 ECR 권한이 이미 이 이름으로 서울 · 도쿄에 걸려 있고([ADR-029](#adr-029), [ADR-026](#adr-026)), 복제용 서비스 연결 역할도 있다([ADR-032](#adr-032)).
- **결과:**
  - 복제는 도쿄 저장소를 자동으로 만들지만 저장소 설정은 기본으로 복사하지 않아, 도쿄 저장소도 같은 설정으로 직접 만든다.
  - 저장 요금은 서울 GB당 월 $0.10(Price List API, 2026-11-13)이고 도쿄 복제본도 따로 든다. 최근 N개만 남겨 작게 유지한다.
  - ECS를 처음 띄우기 전에 이미지가 하나 있어야 해서, CD의 빌드 · push 부분을 ECS보다 먼저 만든다.
  - 서울 장애 중 새로 배포할 때는 CD가 도쿄 저장소에 바로 push한다(CD 덩어리에서 배포 리전 선택).

<details>
<summary>확인한 근거와 메모</summary>

- 복제는 대상 레지스트리에 저장소가 없으면 만들고, 저장소 설정(태그 불변 · 암호화 · 권한 · 수명 주기)은 생성 템플릿 없이는 복제되지 않는다([ECR 복제](https://docs.aws.amazon.com/AmazonECR/latest/userguide/replication.html)).
- 수명 주기 규칙 형식(`imageCountMoreThan`): [예시](https://docs.aws.amazon.com/AmazonECR/latest/userguide/lifecycle_policy_examples.html).

</details>

<a name="adr-041"></a>
## ADR-041 비밀값은 쓰기 전용으로 넣어 state에 남기지 않고(금고는 bootstrap · 도쿄 복제), DB 관리자 비밀번호는 RDS가 관리

> **2026-11-22 관리자 비밀번호 부분은 [ADR-069](#adr-069)로 대체:** RDS가 금고를 관리하면 MySQL 읽기 복제본을 만들 수 없어 Pilot Light([ADR-066](#adr-066))와 충돌. 관리자 비밀번호도 앱 비밀값과 같은 bootstrap 금고로 옮김.

- **상황:** 앱은 시작할 때 `DB_PASSWORD`와 `JWT_SECRET` 환경 변수가 없으면 종료한다(`app/src/config.ts`). ECS는 태스크를 띄울 때 Secrets Manager에서 값을 꺼내 환경 변수로 넣고, 태스크 정의에는 값이 아니라 비밀의 주소(ARN)만 적는다. 값을 누가 만들고 Terraform state에 남는지를 정해야 한다(2026-11-13).
- **검토한 대안:**

  | 대안 | 버린 이유 |
  |---|---|
  | Terraform `random_password` 리소스 + `secret_string` | state와 plan 파일에 비밀값이 평문으로 남는다. 평소 사용자는 seoul state를 읽을 수 있어([ADR-028](#adr-028)) 그 세션만 털려도 DB 비밀번호가 나간다 |
  | 금고(비밀)만 Terraform, 값은 사람이 CLI로 넣기 | state에는 안 남지만 destroy 뒤 다시 만들 때와 리전 드릴 때 사람 손이 필요해 재현성과 RTO가 나빠진다 |

- **결정:**
  - 앱 DB 계정 비밀번호와 JWT 서명 키는 임시(ephemeral) `random_password`로 만들어 쓰기 전용 인자 `secret_string_wo`로 금고에 넣는다. 값을 바꿀 때는 `secret_string_wo_version`을 올린다.
  - DB 관리자 비밀번호는 `manage_master_user_password = true`로 RDS가 직접 만들어 Secrets Manager에 넣고 관리한다. 앱은 관리자가 아니라 앱 전용 계정으로 접속한다([ADR-031](#adr-031)).
- **근거:** 쓰기 전용 인자는 값을 plan과 state에 남기지 않는다(Terraform 1.11+, 이 프로젝트는 `>= 1.11.0`). 전부 자동이라 destroy 뒤 다시 만들어도 손이 들지 않는다. state를 보는 사람이 비밀값을 볼 수 없다.
- **결과:**
  - Terraform은 값을 비교하지 않으므로 금고의 값이 바깥에서 바뀌어도 모른다. 바꿀 때는 버전 숫자로만 알린다.
  - ECS 실행 역할에 해당 비밀들의 `secretsmanager:GetSecretValue`를 더해야 한다([ADR-029](#adr-029)에서 미뤄 둔 것).
  - 금고(비밀)는 **bootstrap(상시)**에 두고 도쿄로 복제한다. 비밀값은 데이터와 짝이라(DB를 복원해도 앱 계정 비밀번호는 그대로여야 함) 매일 지우면 안 되고, seoul에 두면 지울 때마다 복구 대기 기간(기본 30일) 때문에 같은 이름으로 바로 다시 만들 수도 없다. 서울 리전 장애 때 도쿄 ECS가 열 금고가 도쿄에 있어야 해서 복제본을 둔다. 복제본 주소는 리전만 달라 모듈이 리전을 바꿔 만든다.
  - 복제본도 별도 비밀로 과금된다(개당 월 $0.40). 비밀 3개(JWT, 앱 DB 계정, 카카오 키) + 복제본 3개.
  - 앱 DB 계정 비밀번호를 교체할 때는 금고와 DB 안의 계정 비밀번호를 함께 바꾸는 절차가 필요하다(RDS 덩어리에서 정함). JWT 서명 키를 교체하면 그 순간 로그인 세션이 모두 풀린다.

<details>
<summary>확인한 근거와 메모</summary>

- 쓰기 전용 인자: *"discards that value without storing it in the plan or state file"*([write-only](https://developer.hashicorp.com/terraform/language/manage-sensitive-data/write-only)). `sensitive`는 화면에서만 가리고 state와 plan에는 평문으로 남는다([민감 데이터](https://developer.hashicorp.com/terraform/language/manage-sensitive-data)).
- `secret_string_wo` · `secret_string_wo_version`: [aws_secretsmanager_secret_version](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret_version). 임시 `random_password`: [random provider](https://registry.terraform.io/providers/hashicorp/random/latest/docs/ephemeral-resources/password).
- `manage_master_user_password`: [aws_db_instance](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/db_instance).
- 복제본 ARN은 리전만 다르고, 기본 비밀의 값 변경이 복제본으로 퍼진다([복제](https://docs.aws.amazon.com/secretsmanager/latest/userguide/replicate-secrets.html)). 복제본은 별도 비밀로 과금([요금](https://aws.amazon.com/secrets-manager/pricing/)). 삭제 복구 대기는 0(즉시) 또는 7~30일, 기본 30일([aws_secretsmanager_secret](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret)).

</details>

<a name="adr-042"></a>
## ADR-042 RDS는 apply마다 새로 만들고 시드를 다시 넣음, 백업 7일은 켜되 destroy 때 같이 삭제

- **상황:** 2-2 RDS 덩어리(2026-11-13). 서울을 매일 destroy하면 RDS도 지워진다. 데이터는 시드(합성)이고, 실험은 그날 안에 처음부터 끝까지 하도록 설계돼 있다.
- **검토한 대안:**

  | 대안 | 버린 이유 |
  |---|---|
  | destroy 때 최종 스냅샷 → 다음 apply에서 복원 | 스냅샷 보관 요금, 복원 시간, 스냅샷 이름 관리로 코드가 복잡해진다. 시드 데이터라 이어 갈 가치가 없다 |
  | 데이터를 버리니 자동 백업도 끔(보존 0일) | 시점 복구(R3), 도쿄로 백업 복제(5단계 드릴의 전제), 읽기 복제본(Pilot Light로 올릴 때)이 같이 꺼진다. 백업은 DB 용량만큼 무료이고 destroy 때 같이 지워져 아낄 비용이 없다 |

- **결정:**
  - 매 apply마다 새 DB를 만들고 스키마 · 시드는 스키마 태스크([ADR-031](#adr-031))가 다시 넣는다. `skip_final_snapshot = true`, `deletion_protection = false`.
  - 자동 백업은 7일 보존, `delete_automated_backups = true`로 destroy 때 같이 지운다.
  - MySQL 8.4(0단계 로컬과 같음), db.t4g.micro · gp3 20GB. 1단계 DB 서버(t3.micro, [ADR-021](07-experiments.md#adr-021))와 같은 급이라 3단계에서 크기가 아니라 구조 효과를 비교하고, 크기는 3단계 뒤 확정한다.
  - Multi-AZ는 설계상 켜고 포트폴리오는 `db_multi_az = false`로 평소 끄며 AZ 장애 테스트 때 켠다(NAT와 같은 방식, [ADR-034](#adr-034)).
  - 도쿄로 백업 복제는 5단계 드릴 때만 켠다(복사 전송 · 도쿄 저장 요금).
- **근거:** 매번 깨끗한 상태에서 시작해 재현성(2단계 완료 기준)도 함께 확인된다. 백업 기능은 켜 두되 남는 것이 없어 비용이 생기지 않는다.
- **결과:**
  - 실운영이라면 최종 스냅샷과 삭제 방지를 켠다(콘솔로 만들면 삭제 방지가 기본으로 켜짐).
  - t 계열은 CPU 크레딧 방식이라 3단계 긴 부하에서 크레딧 소진이나 추가 요금을 함께 본다.
  - 관리자 비밀번호를 RDS가 만들 때 호출자에게 `secretsmanager:CreateSecret` · `TagResource` · `kms:DescribeKey`가 필요해 평소 권한에 넣었다(RDS가 만드는 비밀 이름 `rds!*`으로 좁힘).

<details>
<summary>확인한 근거와 메모</summary>

- 백업 저장은 리전의 DB 저장 용량만큼 무료([RDS 요금](https://aws.amazon.com/rds/mysql/pricing/)). `delete_automated_backups` 기본값 true, `backup_retention_period`는 읽기 복제본의 원본이면 0보다 커야 함([aws_db_instance](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/db_instance)).
- 트랜잭션 로그는 5분마다 S3에 올라가 시점 복구에 쓰인다([시점 복구](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_PIT.html)). MySQL 자동 백업은 서울 → 도쿄로 복제할 수 있다([백업 복제](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_ReplicateBackups.html)).
- 관리 비밀번호에 필요한 호출자 권한: [RDS + Secrets Manager](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/rds-secrets-manager.html). 삭제 방지 기본값: [DB 삭제](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_DeleteInstance.html).

</details>

<a name="adr-044"></a>
## ADR-044 스키마 태스크는 RDS 관리자로 적용하고 앱 계정은 읽기 · 쓰기만, 배포마다 실행해도 같은 결과, 시드 · 운영 규모 데이터는 빈 DB에만

- **상황:** 2-2 ③-b(2026-11-14). [ADR-031](#adr-031)은 스키마 계정과 앱 계정을 나누기로 했지만, 스키마 계정을 무엇으로 할지와 배포마다 실행해도 안전한 방식은 정하지 않았다. `schema.sql`은 `CREATE TABLE`만 있어 두 번째 실행에서 멈추고, 운영 규모 데이터(`db/seed-volume.sql`: 고객사 운영 DB에 쌓여 있다고 가정한 숙소 1,000 · 회원 2만 · 예약 10만 · 리뷰 5만)는 두 번 넣으면 중복 키로 멈춘다. RDS는 apply마다 빈 DB로 새로 생기고([ADR-042](#adr-042)), 스키마는 고객사 개발팀 영역이다([ADR-043](03-plan.md#adr-043)).
- **검토한 대안:**

  | 대안 | 버린 이유 |
  |---|---|
  | 스키마 전용 계정(`migrator`)을 따로 | DB가 매번 새로 생겨 `migrator`를 만드는 관리자 단계가 매번 남는다. 같은 태스크에 관리자 비밀번호가 들어가 권한을 나눈 효과가 거의 없고, 금고(+ 도쿄 복제본)만 는다 |
  | 버전 파일 + 적용 기록 테이블을 직접 | 잠금 · 중간 실패 처리를 직접 짜야 한다. 지금은 기존 테이블을 바꿀 계획이 없다 |
  | 마이그레이션 도구(dbmate · Flyway 등) | 의존성과 이미지가 늘고, 도구 선택은 개발팀 몫이다 |
  | 운영 규모 데이터는 부하 시험 날만 손으로 | 시나리오상 고객사 운영 DB의 데이터라 평소 트래픽 · 비용 · 크기 판단도 이 양이 기준이다. 빠뜨리면 숙소 10개짜리 DB로 판단하게 된다. 1단계 legacy도 매일 넣었다([ADR-021](07-experiments.md#adr-021)) |
  | 스키마 태스크는 apply 직후 1번만(CD에서 빼기) | 개발팀이 테이블을 추가한 배포에서 사람이 실행을 빠뜨리면 새 앱이 실패한다. 알림 아웃박스([ADR-037](#adr-037))처럼 테이블 추가가 예정돼 있다 |

- **결정:**
  - 스키마 태스크(`hotel-booking-aws-v2-migrate`)는 RDS 관리자 계정(`admin`, 비밀번호는 RDS 관리 금고)으로 접속해 스키마 → 시드 → 운영 규모 데이터 → 앱 계정 순서로 맞추고 끝난다. 앱 계정 `app`에는 `SELECT · INSERT · UPDATE · DELETE`만 준다.
  - 몇 번 실행해도 결과가 같게 한다. 테이블은 `CREATE TABLE IF NOT EXISTS`, 시드와 운영 규모 데이터는 숙소가 0개인 빈 DB일 때만 트랜잭션 하나로 넣는다(중간에 실패하면 통째로 취소돼 다음 실행이 다시 넣는다). 시드 파일은 두 번 넣을 수 있게 짜여 있지 않다(아래 결과). 앱 계정은 `CREATE USER IF NOT EXISTS` 뒤 `ALTER USER`로 비밀번호를 금고 값에 맞춘다.
  - CD는 배포마다 스키마 태스크를 실행한다([ADR-031](#adr-031) 유지).
  - 인프라와 개발팀 사이의 약속은 "이미지 안의 `node dist/src/migrate.js`가 스키마를 맞추고 성공 0 · 실패 1로 끝난다" 하나다. 안의 방식(SQL 파일, 도구)은 개발팀이 바꿀 수 있고 태스크 정의 · CD는 그대로다.
  - 운영 규모 데이터는 운영 환경(legacy · v2)에 항상 넣고 트래픽 · 성능 · 비용 판단의 기준으로 쓴다. 개발 PC · CI 테스트는 시드만 쓴다(속도, 운영 데이터를 개발 환경에 두지 않는 관례). 두 파일을 나눈 기준은 "운영 환경이냐 개발 환경이냐"다.
  - `seed-volume.sql`은 고객사 저장소 `scripts/`에서 `db/`로 옮겨 스키마 · 시드와 한곳에 두고, 이미지에는 `db/*.sql`을 복사한다.
- **근거:**
  - 앱이 뚫려도(SQL 인젝션 등) 테이블 변경 · 삭제 · 계정 생성은 못 한다. AWS도 마스터 계정을 애플리케이션에서 직접 쓰지 말라고 권한다.
  - "이번 배포에 스키마 변경이 있나"를 사람이 고르지 않는다. 변경이 없으면 확인만 하고 끝난다.
  - 1단계와 같은 데이터 양이 apply마다 자동으로 들어가 3단계 비교 · 비용 판단 기준이 같다.
- **결과:**
  - 실행 역할에 `rds!db-*` 금고 읽기(서울 · 도쿄)를 추가했다. 이름 뒷부분을 RDS가 무작위로 붙여 더 좁힐 수 없으므로, 이 계정의 다른 RDS 관리 금고도 읽을 수 있다. 실행 역할은 태스크 정의에 적힌 비밀값만 넣고, 앱 태스크 정의에는 이 금고가 없다.
  - 서울 apply 리소스가 37개에서 38개가 된다(태스크 정의 1).
  - 고객사 CI가 빈 DB에 스키마 태스크를 두 번 돌리고, 앱 계정의 `DROP TABLE`이 거부되는지 확인한다.
  - 로컬 확인 2026-11-14(빈 MySQL 8.4 컨테이너, 실제 이미지): 1회차 시드 · 운영 규모 데이터 6.0초(숙소 1,010 · 객실 5,030 · 회원 20,003 · 예약 100,013 · 리뷰 50,013), 2회차는 건너뛰고 행 수 같음, 둘 다 종료 코드 0. 앱 계정은 `DROP TABLE`이 `ERROR 1142`로 거부되고 `FOR UPDATE`는 된다. 같은 이미지의 앱이 앱 계정으로 `/api/health/deep` = ok. 관리자 비밀번호가 틀리면 메시지 한 줄과 종료 코드 1.
  - 처음에는 시드를 "`INSERT IGNORE`라 두 번 넣어도 된다"고 보고 매번 넣었는데, 2회차가 중복 키(시드 회원)로 멈췄고 그 전에 객실이 30개 늘었다(5,030 → 5,060). 시드 객실 id가 `UUID()`라 `INSERT IGNORE`가 거르지 못한다. 그래서 시드도 빈 DB에만 넣게 바꿨다. 또 실패할 때 에러 객체 전체를 찍으면 실행한 SQL이 로그에 남아, 앱 계정 문장에서 실패하면 비밀번호가 CloudWatch에 평문으로 남을 수 있어 메시지만 찍게 했다.
  - 재검토 조건: 기존 테이블의 구조 변경(컬럼 추가 · 이름 변경)이 처음 필요해지면 개발팀이 버전 기록 방식이나 도구로 바꾼다. 롤링 교체 중에는 옛 앱과 새 앱이 같은 DB를 쓰므로 변경은 두 번에 나눈다(expand-contract, [ADR-031](#adr-031)).
  - RDS 확인 2026-11-14(db.t4g.micro, 이미지 `33146c2`): 첫 실행 종료 코드 0, 시드 · 운영 규모 데이터 14.9초, 행 수는 로컬과 같다. 같은 날 앱 태스크 정의로 띄운 확인 태스크가 앱 계정으로 `/api/health/deep` = ok, `/api/hotels` 조회에 성공했다([03-plan](03-plan.md)).
  - 3단계 덤프 이관 날에는 이미 들어간 시드 · 운영 규모 데이터가 덤프와 키가 겹칠 수 있다. 그날 "스키마만" 실행할지는 3단계에서 정한다.
  - 옮기면서 고객사 legacy DB 서버의 user_data가 저장소 분리 전 경로(이 저장소의 `app/db` · `scripts`)에서 SQL을 받던 것을 함께 고쳤다. 그대로였다면 다음 legacy apply에서 404로 DB 준비가 실패했다.

<details>
<summary>확인한 근거와 메모</summary>

- RDS 관리 금고는 *"rotates the secret every seven days by default"*([RDS 비밀번호 관리](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/rds-secrets-manager.html)). ECS는 비밀값을 *"when the container is initially started"* 한 번 넣고 이후 교체는 반영하지 않는다([ECS 비밀값](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html)). 스키마 태스크는 매번 새로 떠서 교체 영향이 없다.
- JSON 키 하나 꺼내기: `arn:aws:secretsmanager:<리전>:<계정>:secret:<이름>:<json-key>:<version-stage>:<version-id>`(같은 문서). `kms:Decrypt`는 고객 관리 키일 때만 필요하다(*"Required only if your secret uses a customer managed key"*, [실행 역할](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/task_execution_IAM_role.html)). 실행 역할은 ECS · Fargate 에이전트가 쓰고, 컨테이너가 AWS를 부를 때 쓰는 건 태스크 역할이다([태스크 역할](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/task-iam-roles.html)). 이 서비스에는 태스크 역할이 없다.
- MySQL 8.4: `CREATE TABLE IF NOT EXISTS`는 *"no verification that the existing table has a structure identical"*([CREATE TABLE](https://dev.mysql.com/doc/refman/8.4/en/create-table.html)). `CREATE USER IF NOT EXISTS`는 있으면 오류 대신 경고([CREATE USER](https://dev.mysql.com/doc/refman/8.4/en/create-user.html)). `SELECT ... FOR UPDATE`는 *"the SELECT privilege and at least one of the DELETE, LOCK TABLES, or UPDATE privileges"*([잠금 읽기](https://dev.mysql.com/doc/refman/8.4/en/innodb-locking-reads.html)).
- RDS for MySQL 8.0.36 이상의 마스터는 `CREATE USER` 권한을 가진다. *"We strongly recommend that you do not use the master user directly in your applications."*([마스터 계정](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/UsingWithRDS.MasterAccounts.html))
- 문서로 확인하지 못해 첫 실행으로 확인한 것(2026-11-14 모두 확인): RDS 관리 금고의 JSON 키 이름 `password`(문서에 키 목록 없음, 틀렸다면 컨테이너 시작 전에 비밀값 오류), 마스터가 다른 계정에 `GRANT`할 수 있는지(문서에 GRANT OPTION 언급 없음). `require_secure_transport` 기본값은 [ADR-045](#adr-045)에서 조회했다.

</details>

<a name="adr-045"></a>
## ADR-045 DB 접속은 TLS로 하고 앱이 RDS 인증서 · 주소까지 확인, RDS는 암호화하지 않은 접속을 거부

- **상황:** 2-2 ③-b(2026-11-14). 앱과 스키마 태스크는 지금 암호화 없이 DB에 붙는다. DB로 오가는 데이터에는 회원 이메일 · 전화번호 · 예약 같은 개인정보가 있다. RDS MySQL 8.4의 AWS 기본 설정표(`default.mysql8.4`)를 조회하니 `require_secure_transport` 값이 비어 있어(`None`) MySQL 기본값 OFF가 적용된다. 즉 지금 그대로 두면 평문 접속이 된다.
- **검토한 대안:**

  | 대안 | 버린 이유 |
  |---|---|
  | 기본값 그대로(평문) | "같은 VPC 안이라 안전하다"에 기댄다. VPC 안의 다른 자원 하나가 뚫리면 평문을 엿볼 수 있고, 보안 점검에서 자주 지적받는다 |
  | 앱만 TLS(서버 강제 없음) | 설정을 빠뜨린 클라이언트가 조용히 평문으로 붙어도 막지 못한다 |
  | 서버만 강제(앱은 인증서 확인 없이 TLS) | 암호화는 되지만 가짜 서버(중간자)를 걸러 내지 못한다 |
  | 계정마다 `REQUIRE SSL` | 계정을 만들 때마다 챙겨야 한다. 서버 설정 하나가 모든 계정에 적용돼 빠뜨릴 일이 없다 |

- **결정:**
  - 서버: 모듈에 우리 설정표(`aws_db_parameter_group`, `hotel-booking-aws-v2`)를 두고 `require_secure_transport = 1`. 동적 파라미터라 재부팅 없이 적용된다.
  - 클라이언트: 앱과 스키마 태스크는 `DB_TLS=rds`일 때 RDS 인증서 묶음(`aws-ssl-profiles`)으로 서버 인증서를 확인하고, `verifyIdentity: true`로 인증서의 주소가 접속한 RDS 주소와 같은지도 확인한다. 태스크 정의 두 개에 `DB_TLS=rds`를 넣는다.
  - 로컬 · CI MySQL은 RDS 인증서가 없어 `DB_TLS`를 넣지 않는다(평문).
- **근거:**
  - 서버 강제와 클라이언트 확인을 둘 다 해야 "암호화"와 "상대가 진짜 우리 DB"를 함께 보장한다.
  - mysql2는 `verifyIdentity`를 주지 않으면 호스트 이름을 확인하지 않는다(아래 소스). 인증서 묶음만 주면 "어느 RDS든 RDS 인증서면 통과"가 된다.
- **결과:**
  - 평소 사용자 정책에 파라미터 그룹 권한 5개(`Create` · `Modify` · `Delete` · `DescribeDBParameterGroups` · `DescribeDBParameters`)를 더했다. 서울 apply 리소스가 1개 늘어난다(파라미터 그룹).
  - 앱 저장소에 `aws-ssl-profiles`(mysql2가 이미 쓰던 1.1.2)를 직접 의존성으로 올렸다.
  - 로컬 확인 2026-11-14(MySQL 8.4 컨테이너, `--require-secure-transport=ON`): 평문 접속은 서버가 `Connections using insecure transport are prohibited while --require_secure_transport=ON.`로 거부, RDS가 아닌 서버에 `DB_TLS=rds`로 붙으면 앱이 `self-signed certificate in certificate chain`으로 거부했다. RDS에서는 2026-11-14 스키마 태스크(관리자)와 앱 확인 태스크(앱 계정)가 모두 TLS로 붙었다. RDS가 평문을 거부하는 상태에서 접속에 성공했으므로 인증서 · 주소 확인을 통과한 것이다.
  - 인증서 묶음에는 서울 루트 인증서 RSA2048 G1(2061년까지) · RSA4096 G1 · ECC384 G1이 들어 있다. RDS가 인증서(CA)를 바꾸면 묶음 패키지를 올려야 한다.

<details>
<summary>확인한 근거와 메모</summary>

- RDS 문서: *"By default, the `require_secure_transport` parameter is set to `OFF`."*([SSL/TLS 필수](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/mysql-ssl-connections.require-ssl.html)). 버전이 적혀 있지 않아 `aws rds describe-engine-default-parameters --db-parameter-group-family mysql8.4`로 직접 조회했다: `require_secure_transport  None  dynamic  True  0,1`(값 없음, 동적, 수정 가능).
- mysql2 3.x 소스 `lib/base/connection.js`: `checkServerIdentity: verifyIdentity ? Tls.checkServerIdentity : function () { return undefined; }`. `rejectUnauthorized`는 `false`로 주지 않으면 켜진다(`lib/connection_config.js`). 문자열 프로필 `'Amazon RDS'`는 deprecated이고 `aws-ssl-profiles`를 쓰라고 한다(`lib/constants/ssl_profiles.js`).

</details>

<a name="adr-046"></a>
## ADR-046 CD 2부: CI가 테스트 통과 뒤 CD를 불러내고(재사용 워크플로), 배포 단계는 AWS CLI, 스키마 태스크 로그는 CD 화면에

- **상황:** 2-2 CD 2부(2026-11-14). CD는 "빌드 → 서울 ECR push"까지만 있고 손으로 실행했다. 스키마 태스크([ADR-031](#adr-031) · [ADR-044](#adr-044))와 앱 교체([ADR-039](#adr-039))를 붙여 main push만으로 배포되게 해야 한다. 서울은 비용 때문에 평소 내려 두고, CD 워크플로는 고객사 저장소에 있지만 인프라팀이 작성한다([ADR-043](03-plan.md#adr-043)).
- **검토한 대안:**

  | 대안 | 버린 이유 |
  |---|---|
  | CI가 끝나면 CD가 따로 시작(`workflow_run`) | CD가 별개 실행이라 앞 CI가 "누구의 어떤 커밋"이었는지 직접 확인해야 하고, GitHub 문서대로 이 이벤트로 시작한 실행은 앞 실행에 없던 비밀값 · 쓰기 권한을 받는다. 공개 저장소라 외부 PR의 CI 뒤에도 시작될 수 있어 조건을 잘못 쓰면 PR 코드가 배포 권한으로 돈다. 배포할 커밋도 직접 지정해야 한다(기본은 main 최신) |
  | 손으로 실행 유지 | 자동 배포가 아니다(2단계 완료 기준 "main 병합 → 자동 배포") |
  | AWS 공식 액션(`amazon-ecs-render-task-definition` · `amazon-ecs-deploy-task-definition`) | 앱 교체는 짧아지지만 "다른 패밀리(스키마 태스크)를 먼저 돌리고 종료 코드 확인"은 어차피 직접 짜야 한다. 손으로 한 순서와 같은 명령이 그대로 보이는 쪽이 읽기 쉽다 |
  | 스키마 태스크 로그는 콘솔에서만 | 실패 원인은 대부분 개발팀 SQL인데 개발팀은 AWS 콘솔 권한이 없어, 매번 인프라팀이 로그를 찾아 줘야 한다 |

- **결정:**
  - 고객사 `ci.yml`에 `deploy` job을 둔다: `needs: test`, `if: push && main`, `uses: ./.github/workflows/cd.yml`, `permissions: id-token: write`. `cd.yml`은 `workflow_call`(+ 손으로 실행용 `workflow_dispatch`)로 받는다. 같은 실행 안에서 이어져 같은 커밋 · 같은 이벤트를 쓰고, PR은 배포되지 않는다. 파일은 그대로 따로 둔다(인프라팀 소유).
  - 배포 단계는 AWS CLI로 적는다: ① 이미지(있으면 건너뜀) → ② `describe-services`로 서울 서비스 확인. 클러스터가 없으면(`ClusterNotFoundException`) "이미지만 올림"으로 성공 종료하고, 권한 오류 같은 다른 실패는 숨기지 않는다 → ③ 앱 · 스키마 패밀리의 최신 레시피를 읽어 이미지만 바꾼 개정판 등록 → ④ 스키마 태스크 실행 · 종료 대기 · 종료 코드 확인(0이 아니면 멈춤) → ⑤ `update-service` · `wait services-stable` 뒤 서비스 레시피가 새 개정판인지 다시 확인(서킷 브레이커가 되돌린 것도 "안정"이라서) → ⑥ 커밋부터 반영까지 초를 요약에 남긴다.
  - 스키마 태스크 로그(성공 때 행 수, 실패 때 메시지)를 CD 요약 화면에 남긴다. 배포 한 번에 하나씩(job `concurrency`).
- **근거:**
  - 검사한 실행이 그대로 배포까지 이어져 "무엇을 배포하나"를 따로 확인할 필요가 없다.
  - 스키마 내용은 개발팀 몫, 파이프라인은 인프라팀 몫이다. 개발팀이 GitHub에서 원인을 바로 보면 서로 일이 준다(셀프서비스).
- **결과:**
  - 배포 역할에 `ecs:DescribeTaskDefinition`(리소스 지정 불가라 `*` + 리전 조건)과 `logs:GetLogEvents`(로그 그룹 `/ecs/hotel-booking-aws-v2`의 `migrate/*` 스트림만)를 더했다. 리소스 지정 가능 여부는 AWS 서비스 권한 목록(기계 판독용 JSON)으로 확인했다.
  - 앱 저장소가 공개라 Actions 로그도 공개다. 스키마 태스크는 비밀번호 · SQL을 찍지 않고([ADR-044](#adr-044)), 에러에 나올 테이블 이름은 이미 공개된 `schema.sql`에 있다.
  - 배포마다 이미지를 CI에서 한 번(확인용), CD에서 한 번 빌드한다. 다른 job이라 빌드 캐시를 나누지 않는다.
  - 첫 실행 2026-11-14 ~ 15([03-plan](03-plan.md)): 인프라 없을 때는 이미지만 올리고 성공, 서울을 올린 뒤에는 레시피 개정 → 스키마 태스크(종료 코드 0, 로그가 GitHub 요약에 찍힘) → 롤링 교체(`COMPLETED` 재확인)까지 4분 51초. 재사용 워크플로에서도 신뢰 조건(`sub` = main)이 통했다.
  - 롤링 교체가 3분 26초로 가장 길었다(새 태스크 띄우기 약 40초, 상태 검사 30초 × 3번 약 45초, 옛 태스크 연결 정리 30초 × 2번 약 70초, ECS 안정 판정 약 35초). 대상 그룹을 상태 검사 10초 간격 × 연속 2번(실패 판정도 2번), 연결 정리 10초로 바꿨다. API는 길어도 3초에서 끊기므로(DB 시간 제한) 10초면 처리 중 요청이 끝난다. 새 태스크 띄우기와 ECS 안정 판정은 설정으로 줄일 수 없어 1분은 어렵고, 다음 배포에서 다시 잰다.
  - CD가 등록한 개정판은 Terraform state에 없어 destroy해도 ACTIVE로 남는다(태스크 정의는 무료). 다음 apply에서 Terraform이 더 높은 번호로 새로 등록하므로 CD가 읽는 "최신"은 Terraform 설정이다.

<details>
<summary>확인한 근거와 메모</summary>

- 재사용 워크플로의 OIDC 토큰: *"the token will include the standard claims that contain information about the calling workflow, and will also include a custom claim called `job_workflow_ref`"*([GitHub 문서](https://docs.github.com/en/actions/how-tos/secure-your-work/security-harden-deployments/oidc-with-reusable-workflows)). 신뢰 조건의 `sub`(main)가 그대로 통하는지는 첫 실행으로 확인한다.
- `workflow_run`으로 시작한 워크플로는 앞 워크플로가 못 가진 비밀값 · 쓰기 토큰에 접근할 수 있다([이벤트 문서](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#workflow_run), 요약으로 읽음).
- ECS 권한의 리소스 타입: [서비스 권한 목록 JSON](https://servicereference.us-east-1.amazonaws.com/v1/ecs/ecs.json)에서 `DescribeTaskDefinition`은 리소스 없음, `RegisterTaskDefinition` · `RunTask`는 `task-definition`, `DescribeTasks`는 `task`, `UpdateService` · `DescribeServices`는 `service`. 로그 `GetLogEvents`는 `log-stream`([logs JSON](https://servicereference.us-east-1.amazonaws.com/v1/logs/logs.json)).
- 워크플로 문법 · 셸은 actionlint 1.7.7(shellcheck 포함)로 검사해 문제 없음.

</details>

<a name="adr-047"></a>
## ADR-047 워크플로의 외부 액션은 커밋 해시로 고정하고 Dependabot이 갱신 PR을 만든다

- **상황:** 2026-11-14. CD job은 AWS 배포 역할(ECR push, 레시피 등록, 관리자 비밀번호를 받는 스키마 태스크 실행)을 받는다([ADR-046](#adr-046)). 외부 액션을 태그(`@v6`)로 부르면, 액션 저장소가 털렸을 때 태그가 악성 커밋으로 옮겨져 다음 실행에 그대로 들어온다. 앱 저장소가 공개라 Actions 로그도 공개다.
- **검토한 대안:**

  | 대안 | 버린 이유 |
  |---|---|
  | 태그 유지 | 2025-03 `tj-actions/changed-files` 사건처럼 기존 버전 태그가 악성 커밋으로 옮겨지면 막을 수 없다 |
  | 해시 고정만 | 새 버전 · 보안 패치를 따라가려면 사람이 해시를 찾아 바꿔야 해서 결국 오래된 버전에 머문다 |
  | 외부 액션을 안 쓰고 CLI로만 | checkout · 자격 증명 처리를 다시 구현해야 하고, 그쪽 실수가 더 위험하다 |

- **결정:**
  - `actions/checkout` · `actions/setup-node` · `aws-actions/configure-aws-credentials` · `aws-actions/amazon-ecr-login`을 그날 쓰던 태그가 가리키던 커밋 해시로 고정하고 버전을 주석으로 단다(`@<해시> # v6.3.0`). 같은 코드라 동작은 바뀌지 않는다.
  - 고객사 저장소에 `.github/dependabot.yml`(github-actions, 매주)을 두어 새 버전이 나오면 해시를 바꾸는 PR을 받는다. PR은 CI만 돌고, 배포는 병합(main push) 때 된다.
- **근거:** 해시는 내용의 지문이라 바꿔치기하려면 SHA-1 충돌을 만들어야 한다. GitHub 가이드도 믿을 만한 만든이의 태그라도 *"a tag can be moved or deleted if a bad actor gains access to the repository"* 라고 한다.
- **결과:**
  - 고정한 해시: checkout v5.1.0 `fbc6f39…`, setup-node v5.0.0 `a0853c2…`, configure-aws-credentials v6.3.0 `e125382…`, amazon-ecr-login v2.1.7 `03f1aad…` (`git ls-remote --tags`로 태그가 가리키는 커밋을 확인).
  - OIDC라 훔쳐 갈 수 있는 자격 증명은 그 job 동안만 유효한 임시 자격 증명뿐이지만, 그 시간 안에 배포는 할 수 있으므로 고정이 필요하다.
  - npm 패키지는 Dependabot에 넣지 않았다(PR이 많아짐). 공급망 대응은 lock 파일(`npm ci`)까지이고, npm 보안 업데이트 PR은 후속 후보다.

<details>
<summary>확인한 근거와 메모</summary>

- GitHub 보안 가이드: *"Pin actions to a full-length commit SHA"*, *"they would need to generate a SHA-1 collision for a valid Git object payload"*, 태그는 *"Pin actions to a tag only if you trust the creator"*([보안 가이드](https://docs.github.com/en/actions/security-for-github-actions/security-guides/security-hardening-for-github-actions)). 가이드는 이보다 앞서 워크플로 의존성 lockfile을 권하는데, 그 기능의 세부는 확인하지 못했다.
- `tj-actions/changed-files`: *"Attackers retroactively modified multiple version tags to reference a malicious commit, exposing CI/CD secrets in workflow logs."* 2025-03-14 ~ 15, 2만 3천 개 넘는 저장소([GHSA-mrrh-fwg8-r2c3](https://github.com/advisories/GHSA-mrrh-fwg8-r2c3)).

</details>

<a name="adr-048"></a>
## ADR-048 도메인 주소록(Route 53 퍼블릭 호스팅 영역)은 bootstrap에 상시로, 레코드는 global에서 CloudFront와 함께

- **상황:** 2-2 global 준비(2026-11-15). 앱은 `hotel.vundle34.cloud`, 사진은 `img.hotel.vundle34.cloud`로 연다([ADR-035](#adr-035)). 도메인은 가비아에 등록돼 있다. CloudFront 인증서(ACM) DNS 검증과 CloudFront 별칭 레코드를 Terraform으로 처리하려면 주소록이 Route 53에 있어야 한다. 조회해 보니 `vundle34.cloud`는 `.cloud` 등록소에서 이미 Route 53 네임서버 4개(`ns-124.awsdns-15.com` 등)로 위임돼 있었는데, 그 영역은 계정에 없었다. Route 53은 "Query refused", 공용 DNS(8.8.8.8 · 1.1.1.1)는 "Server failed"였다. 예전에 영역만 지우고 위임은 남긴 주인 없는 위임(dangling delegation)이다.
- **검토한 대안:**

  | 대안 | 버린 이유 |
  |---|---|
  | 영역을 global에 두고 매일 만들고 지움 | 영역을 새로 만들 때마다 네임서버 4개가 새로 배정돼 매번 가비아 위임을 다시 해야 하고, 반영에 최대 48시간이 걸린다 |
  | 가비아 DNS를 그대로 쓰고 `hotel`에 CNAME | CloudFront 주소가 apply마다 바뀌어 매번 손으로 고쳐야 하고, 인증서 검증 레코드도 손으로 넣어야 한다 |
  | `hotel` 하위 도메인만 Route 53에 위임 | 가비아에서 하위 도메인 NS 레코드를 지원하는지 확인하지 못했다. 도메인 전체가 이미 Route 53으로 위임돼 있었고 응답하는 곳이 없어 나눌 이점도 없다 |

- **결정:**
  - bootstrap에 퍼블릭 호스팅 영역 `vundle34.cloud`를 두고(상시), 가비아 네임서버를 새로 배정된 4개로 바꾼다.
  - 레코드(`hotel` · `img` → CloudFront, 인증서 검증)는 global 루트에 둔다. CloudFront와 같이 생기고 같이 지워져, 지워진 자원을 가리키는 레코드가 남지 않는다.
- **근거:** 주소록은 상시, 레코드는 자원과 같은 수명. 위임을 한 번만 하면 되고, 레코드가 남아 남이 그 자리를 차지하는 일(남은 DNS 탈취)도 막는다. 이번 작업으로 주인 없던 위임도 고쳐진다.
- **결과:**
  - 2026-11-15 01:40:27 → 01:41:11 관리자 apply(1 · 0 · 0). 새 네임서버 `ns-1268.awsdns-30.org` · `ns-1890.awsdns-44.co.uk` · `ns-242.awsdns-30.com` · `ns-933.awsdns-52.net`. 새 영역은 바로 SOA로 응답했다. 가비아에서 바꾼 뒤 `.cloud` 등록소에는 01:52:30에 반영됐고, 공용 DNS(8.8.8.8 · 1.1.1.1)도 새 네임서버로 조회됐다. 주인 없던 위임이 이것으로 정리됐다.
  - 요금은 영역 하나에 월 $0.50. 2026-05 Route 53 사용료가 크레딧으로 전액 차감된 기록(비용 탐색기 `RECORD_TYPE`)이 있어 크레딧이 적용되는 것으로 본다. 크레딧 만료는 2027-04-11.
  - 영역은 `force_destroy`를 켜지 않아, 레코드가 남아 있으면 bootstrap destroy가 멈춘다(실수로 레코드째 지우지 않게).

<details>
<summary>확인한 근거와 메모</summary>

- 영역을 만들면 Route 53이 네임서버 4개를 배정한다([호스팅 영역 문서](https://docs.aws.amazon.com/Route53/latest/DeveloperGuide/hosted-zones-working-with.html)). 요금은 [Route 53 요금](https://aws.amazon.com/route53/pricing/).
- 가비아 네임서버 변경: My가비아 → 서비스 관리 → 도메인 관리툴 → 도메인 정보 변경 → 네임서버, 호스트 이름만 입력, 소유자 인증, 반영 최대 48시간([가비아 라이브러리](https://library.gabia.com/contents/domain/13641/) · [가비아 FAQ](https://webtraffic.gabia.com/faq/view.php?category1=&category2=&category3=&keyword=&seqno=3287)). 글이 오래돼 메뉴 이름이 다를 수 있다.
- 확인 방법: `.cloud` 등록소 네임서버(`ns01.trs-dns.net`)에 직접 `nslookup -type=NS`, 새 Route 53 네임서버에 직접 `-type=SOA`.

</details>

<a name="adr-049"></a>
## ADR-049 CloudFront → ALB 구간도 HTTPS로, ALB 입구는 VPC Origin 전용 보안 그룹만

- **상황:** global 준비(2026-11-15). [02 6절](02-architecture.md#6-보안)에서 CloudFront와 ALB 사이 구간의 HTTP · HTTPS를 미뤄 두었고, ALB 보안 그룹의 인바운드는 비어 있다(global에서 연다). 지금 앱에 결제는 없지만 실제 숙박 앱은 예약할 때 결제하는 것이 기본이라, 데모 결제를 v2 이후 후보로 적었다([03](03-plan.md#v2-이후-후보)). 결제가 없어도 이 구간으로 비밀번호, 로그인 토큰(JWT), 이름 · 전화번호가 지나간다.
- **검토한 대안:**

  | 대안 | 버린 이유 |
  |---|---|
  | CloudFront → ALB를 HTTP로 | 가장 단순하다. 이 경로는 공용 인터넷이 아니라 AWS 백본으로 가고(AWS 블로그), AWS는 VPC 안의 ALB ↔ 대상 트래픽이 패킷 수준에서 인증된다고 설명한다. 그러나 엣지에서 우리 VPC로 들어오는 구간은 우리가 보거나 통제할 수 없고, 민감 정보가 평문으로 지나간다. 경로를 믿기보다 암호화하는 편이 맞고, DB 구간은 이미 TLS([ADR-045](#adr-045))라 이 구간만 비게 된다 |
  | ALB → 태스크까지 끝까지 HTTPS | 앱 컨테이너에도 TLS가 필요하다(ALB는 대상 인증서를 검증하지 않아 자체 서명도 된다). 범위가 커지고, 이 구간은 위의 패킷 수준 인증 설명이 그대로 해당된다 |
  | ALB 입구를 CloudFront 관리형 접두사 목록(`com.amazonaws.global.cloudfront.origin-facing`)으로 | VPC Origin 전에 미리 열 수 있어 순서가 단순하다. 그러나 CloudFront 전체의 원본 접속 IP를 허용해 범위가 넓다 |

- **결정:**
  - 손님 → CloudFront: HTTPS, **CloudFront → ALB: HTTPS**, ALB → 태스크: HTTP.
  - ALB에 리전별 ACM 인증서와 443 리스너를 둔다(regional 모듈, 같은 Route 53 영역에서 DNS 검증). 이름은 리전마다 다르게 `<리전>.origin.hotel.vundle34.cloud`(예: `ap-northeast-2.origin...`)이고, CloudFront 원본 도메인 이름은 `active_region`의 이름을 쓴다. VPC Origin은 HTTPS만 쓴다.
  - ALB 입구는 VPC Origin을 만들면 CloudFront가 우리 VPC에 만드는 `CloudFront-VPCOrigins-Service-SG`에서 오는 443만 허용한다(global 루트).
- **근거:** 처음 추천은 HTTP(AWS 백본 · VPC 안이라 충분)였고, 사용자가 비밀번호 · 토큰 · 개인정보와 이후 결제를 이유로 HTTPS를 골랐다. AWS Well-Architected(SEC09-BP02)는 VPC 밖과 주고받는 민감 데이터는 암호화하고 VPC 안은 보안 요구에 따라 정하라고 한다. 엣지 → 우리 VPC는 경계를 넘는 구간이라 HTTPS, ALB → 태스크는 VPC 안이라 HTTP로 그 선에 맞췄다(우리 해석). 비용은 인증서 · 리스너 몇 개다. 문서는 서비스 보안 그룹 방식이 우리 배포의 트래픽만 받아 더 엄격하다고 하고, 지금의 보안 그룹 사슬(ALB → 앱 → DB 모두 보안 그룹 참조)과 같은 방식이다.
- **결과:**
  - 서울 apply에 인증서 검증 대기가 더해진다(시간은 실측).
  - CloudFront는 원본 인증서의 이름이 원본 도메인 이름과 맞아야 연결한다(안 맞으면 502). VPC Origin에서 원본 도메인 이름을 ALB 주소 대신 우리 도메인으로 쓸 수 있는지는 가설이었다. 2026-11-15 첫 apply에서 `origin.hotel.vundle34.cloud`(DNS 레코드 없음)로 200 응답을 받아 **확인했다**. CloudFront 보안 그룹 이름 패턴(`CloudFront-VPCOrigins-Service-SG*`)으로 찾는 것도 됐다.
  - **처음에는 두 리전이 같은 이름(`origin.hotel.vundle34.cloud`)을 썼다가 바꿨다(2026-11-15).** 같은 이름이면 인증서 확인 레코드도 같아서, 도쿄 apply가 그 레코드를 덮어쓰고 도쿄 destroy가 지우면서 서울 인증서의 확인 레코드까지 사라졌다(서울 destroy plan이 43이 아니라 42). 서울을 계속 켜 두고 도쿄만 올렸다 내리면 서울 인증서의 자동 갱신용 레코드가 없어지는 구조라, 레코드를 리전마다 따로 소유하도록 이름에 리전을 넣었다. 레코드를 bootstrap(상시)이 갖는 방법은 상시 인증서나 레코드 값을 미리 알아야 해서 버렸다.
  - 서비스 보안 그룹은 VPC Origin을 만든 뒤에 **따로(비동기로)** 생긴다(전환 PoC에서 65초 · 128초, 통로 "완료" 상태와 무관). 그래서 통로는 리전 루트에서 만들고, 입구 규칙은 나중에 apply하는 global 루트에 둔다([ADR-035](#adr-035) PoC 결과). 올릴 때 seoul → global, 내릴 때 global → seoul. 이 보안 그룹이 destroy 뒤 남아 VPC 삭제를 막는지는 destroy 때 확인한다.
  - 리전 전환 때 이 시간차를 없애려고 입구를 CloudFront IP 목록 방식으로 바꾸는 것을 다시 검토했지만, 가끔 있는 전환 때문에 평소에도 넓게 여는 것은 맞지 않아 그대로 서비스 보안 그룹을 쓴다(2026-11-15).
  - 다시 볼 조건: 실제 결제 연동이나 규정 때문에 ALB → 태스크 구간 암호화가 필요해지면 앱 컨테이너에 TLS를 넣는다.

<details>
<summary>확인한 근거와 메모</summary>

- 서비스 보안 그룹과 접두사 목록 두 방식, "can be done only after the VPC origin is created", VPC Origin 상태가 Deployed가 되기까지 최대 15분, 서울 · 도쿄(`apne1-az3` 제외) 지원: [VPC Origin](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/private-content-vpc-origins.html).
- 원본 인증서 이름은 원본 도메인 이름과 맞아야 하고, 아니면 502: [원본 설정](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/DownloadDistValuesOrigin.html).
- ALB는 대상 인증서를 검증하지 않고, VPC 안의 ALB ↔ 대상 트래픽은 *"authenticated at the packet level"*: [ALB 대상 그룹](https://docs.aws.amazon.com/elasticloadbalancing/latest/application/load-balancer-target-groups.html).
- 전송 중 암호화 기준: [SEC09-BP02](https://docs.aws.amazon.com/wellarchitected/latest/security-pillar/sec_protect_data_transit_encrypt.html)(검색 결과로 확인). 국내 개인정보 안전성 확보조치 기준의 전송 암호화(비밀번호 등)가 VPC 안 구간에도 걸리는지는 고시 원문으로 확인하지 못했다.
- CloudFront → VPC Origin 트래픽은 AWS 백본으로 감: [VPC Origin 소개 블로그](https://aws.amazon.com/blogs/networking-and-content-delivery/introducing-cloudfront-virtual-private-cloud-vpc-origins-shield-your-web-applications-from-public-internet/)(검색 결과로 확인). 문서는 "private, secure connection"으로만 표현한다.
- 사용자 지정 도메인을 VPC Origin 원본으로 쓰는 예: [교차 계정 VPC Origin 블로그](https://aws.amazon.com/blogs/networking-and-content-delivery/introducing-cross-account-support-for-amazon-cloudfront-virtual-private-cloud-vpc-origins/)(검색 결과 요약으로만 확인).
- 결제가 있어도 카드 번호는 PG 결제창에 입력되고, 우리 서버는 `paymentKey` · 주문번호 · 금액을 받아 승인 API를 부른다: [토스페이먼츠 결제 흐름](https://docs.tosspayments.com/guides/v2/get-started/payment-flow).

</details>

<a name="adr-050"></a>
## ADR-050 WAF는 앱의 약점에서 골라 요청 수 제한 2개 + 관리형 4개로, global에서 CloudFront와 함께 만들고 지움

- **상황:** global 준비(2026-11-15). 처음에는 "요청 수 제한 + AWS 관리형 기본 3종"을 추천했는데, 사용자가 "앱이 실제로 어디가 약한지부터 봐야 하지 않나"라고 물어 앱 API를 점검했다([10 보안 점검](10-security.md)). 권한 · SQL 인젝션 · 쿠폰 중복은 코드로 막혀 있었고, 남은 약점은 로그인 시도 제한 없음, 가입 제한 없음, 긁어 가기 같은 "횟수 · 자동화" 문제였다.
- **검토한 대안:**

  | 대안 | 버린 이유 |
  |---|---|
  | 요청 수 제한만 | XSS · Log4j · SQL 인젝션 같은 흔한 공격 모양을 2차로 막지 못한다 |
  | 요청 수 제한 + 기본 3종(처음 추천) | 핵심 규칙 세트에 SQL 인젝션 규칙이 없다(별도 그룹). SQL DB를 쓰는 앱인데 2차 방어가 빠진다. 전체 한도 하나로는 비싼 로그인 API를 따로 지키지 못한다 |
  | + Bot Control · ATP | 웹 ACL당 월 $10 이상 추가. IP를 여러 개 쓰는 봇 대책이지만 지금 요구는 없다 |
  | CloudFront 정액 요금제(Free는 WAF 포함 $0) | Free · Pro는 VPC Origin을 지원하지 않고, 지원하는 Business는 월 $200 |
  | 관리형 규칙을 Count(기록만)로 먼저 | 실무의 일반적인 순서지만, 실제 손님이 없어 지켜볼 기간이 의미가 없다 |
  | WAF를 bootstrap에 상시로 | 월 $11가 상시로 나간다. 지킬 CloudFront가 없는 시간에도 요금이 나간다 |

- **결정:**
  - 웹 ACL 하나를 앱 CloudFront에 붙인다. 규칙 6개: ① `POST /api/auth/login` · `register` IP당 5분 100건 ② 전체 IP당 5분 2,000건 ③ 핵심 규칙 세트 ④ 알려진 나쁜 입력 ⑤ Amazon IP 평판 목록 ⑥ SQL 데이터베이스. 모두 Block.
  - global 루트에 두어 CloudFront와 함께 매일 만들고 지운다.
- **근거:** 규칙마다 막는 위험이 [10 보안 점검 2절](10-security.md#2-위험별-점검)에 있다. 권한 · 업무 규칙은 WAF가 못 막아 코드가 1차 방어이고, WAF는 횟수 · 자동화 제한과 알려진 공격 모양의 2차 방어를 맡는다(심층 방어).
- **결과:**
  - 요금은 상시 기준 월 $11(웹 ACL $5 + 규칙 6개 × $1, 관리형 그룹도 하나에 1개)과 요청 100만 건당 $0.60이고, 시간 단위로 일할돼 켠 시간만 낸다. 크레딧 적용 여부는 처음 쓴 다음 날 비용 탐색기로 확인한다.
  - WCU 약 1,140으로 기본 1,500 안이다(plan에서 실제 값 확인).
  - 한도 값(100 · 2,000)은 가설이다. 2026-11-15 첫 확인 결과는 [10 5절](10-security.md#5-apply-뒤-확인할-것): 공격 모양 4종은 403, 한글 검색 · 리뷰 본문은 통과. 로그인 110건을 10초에 보내면 모두 통과하고 약 41초 뒤부터 403이었다. **요청 수 제한은 즉시 막지 않아** 그 사이 요청은 앱까지 가므로, 계정 단위 로그인 실패 제한(앱)이 여전히 필요하다([10 6절](10-security.md#6-후속-후보-보안-확장)).
  - 3단계 k6 부하 시험은 EC2 IP 하나에서 보내 ②에 걸린다. 그때 시험 IP 예외를 정한다.
  - 사진 CloudFront에도 같은 웹 ACL을 붙이되 요청 수 한도는 따로 둔다([ADR-035](#adr-035), 사진 작업 때).

<details>
<summary>확인한 근거와 메모</summary>

- 요금과 일할 계산, 1,500 WCU 초과분 요금: [WAF 요금](https://aws.amazon.com/waf/pricing/). 그룹별 WCU와 규칙 내용: [기본 규칙 그룹](https://docs.aws.amazon.com/waf/latest/developerguide/aws-managed-rule-groups-baseline.html) · [용도별 규칙 그룹](https://docs.aws.amazon.com/waf/latest/developerguide/aws-managed-rule-groups-use-case.html) · [IP 평판](https://docs.aws.amazon.com/waf/latest/developerguide/aws-managed-rule-groups-ip-rep.html).
- 요청 수 제한 최소 10, 평가 기간 1 · 2 · 5 · 10분: [요청 수 규칙](https://docs.aws.amazon.com/waf/latest/developerguide/waf-rule-statement-type-rate-based-high-level-settings.html).
- 정액 요금제의 VPC Origin 지원 범위: [정액 요금제](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/flat-rate-pricing-plan.html).

</details>

<a name="adr-051"></a>
## ADR-051 CloudFront 캐시는 앱이 붙인 Cache-Control을 따르고, `/api/*`는 보관하지 않음

- **상황:** global 준비(2026-11-15). 앱은 이미 응답마다 보관 규칙(`Cache-Control`)을 붙인다: 이름에 해시가 붙은 JS · CSS는 1년(`immutable`), JS · CSS의 새 이름이 적힌 `index.html`과 화면 주소는 쓸 때마다 확인(`no-cache`)([ADR-013](#adr-013)). CloudFront가 이 규칙을 따를지, 자기 규칙을 쓸지 정해야 한다.
- **검토한 대안:**

  | 대안 | 버린 이유 |
  |---|---|
  | 기본 경로에 `CachingOptimized`(흔한 기본값) | 최소 TTL이 1초라 `no-cache`를 무시하고 1초 보관한다. 배포 직후 옛 `index.html`이 나갈 수 있어 앱의 의도와 다르다 |
  | 모든 경로 `CachingDisabled` | 바뀌지 않는 JS · CSS까지 매번 서버로 가서 캐시 이득이 없다 |
  | 캐시 정책을 직접 만들기 | 관리형 정책으로 충분하고 관리할 것만 늘어난다 |

- **결정:**
  - 기본 경로(화면 파일): 관리형 `UseOriginCacheControlHeaders`(최소 0초 · 기본 0초 · 최대 1년). 앱이 붙인 규칙을 그대로 따른다.
  - `/api/*`: `CachingDisabled` + 원본 요청 정책 `AllViewerExceptHostHeader`(손님의 헤더 · 쿼리를 Host만 빼고 전달). 보관하지 않고 통로로만 쓴다.
  - 배포 때 캐시 무효화(invalidation)는 하지 않는다.
- **근거:** 무엇을 얼마나 보관할지는 파일 이름의 해시를 아는 앱이 정하고, CDN은 따른다. API 응답은 사람마다 다르다(내 예약, 남은 객실). 보관하면 남의 정보가 다른 손님에게 나가거나 이미 팔린 객실이 남은 것처럼 보인다. 앱은 Host 헤더를 쓰지 않는다.
- **결과:**
  - JS · CSS는 새 이름으로 배포되므로 무효화 없이도 새 버전이 나간다. `index.html`은 매번 원본에 확인하고, 바뀌지 않았으면 304로 짧게 끝난다.
  - 앱이 규칙을 잘못 붙이면 CloudFront도 그대로 잘못 보관한다. 앱 테스트([static.test.ts](https://github.com/yubin05/hotel-booking-app/blob/7e498d5/test/static.test.ts))가 세 가지 규칙을 검사한다.
  - 문서 표에는 "GET · HEAD 요청은 `Authorization` 헤더를 지우고 원본에 보낸다"고 적혀 있어, `AllViewerExceptHostHeader`가 이를 덮는지는 가설이었다. 2026-11-15 확인: 토큰을 넣은 `GET /api/auth/profile` · `/api/bookings` · `/api/coupons/mine`은 200, 토큰 없이는 401. 원본 요청 정책이 GET의 `Authorization`도 전달한다.
  - 캐시 확인: `index.html`은 `no-cache`, JS는 1년이고 두 번째 요청이 `Hit from cloudfront`.

<details>
<summary>확인한 근거와 메모</summary>

- 관리형 캐시 정책의 TTL · 캐시 키: [관리형 캐시 정책](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/using-managed-cache-policies.html). 최소 TTL이 0보다 크면 `no-cache`가 있어도 최소 TTL만큼 보관: [만료](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/Expiration.html).
- 원본 요청 정책: [관리형 원본 요청 정책](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/using-managed-origin-request-policies.html). GET · HEAD의 `Authorization`: [요청 · 응답 동작](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/RequestAndResponseBehaviorCustomOrigin.html).
- `no-cache`는 보관 금지가 아니라 "쓰기 전에 원본에 확인": [MDN Cache-Control](https://developer.mozilla.org/en-US/docs/Web/HTTP/Headers/Cache-Control).

</details>

<a name="adr-052"></a>
## ADR-052 global 루트는 서울과 함께 매일 만들고 지움 (올릴 때 seoul → global, 내릴 때 global → seoul)

- **상황:** global 준비(2026-11-15). 서울은 쓸 때만 올리고 끝나면 지운다([03 비용 운영](03-plan.md#비용-운영)). global에는 앱 CloudFront, WAF, 인증서(us-east-1), ALB 입구 규칙, Route 53 레코드가 들어간다(VPC Origin은 처음 global에 두었다가 같은 날 리전 루트로 옮김, [ADR-035](#adr-035) PoC 결과).
- **검토한 대안:**

  | 대안 | 버린 이유 |
  |---|---|
  | 인증서 · WAF · 캐시 정책은 bootstrap에 상시, 통로 · CloudFront · 레코드만 매일 | 인증서 검증 몇 분을 아끼지만, 지킬 대상이 없는 시간에도 WAF 월 $11가 나가고 us-east-1을 다루는 루트가 둘이 된다 |
  | global 전체를 상시 | VPC Origin이 서울 ALB를 가리키므로 서울 없이 혼자 있을 수 없다 |

- **결정:** global 전체를 서울과 함께 매일 만들고 지운다. 올릴 때는 seoul → global, 내릴 때는 global → seoul.
- **근거:** WAF는 시간 단위로 일할되어 켠 시간만 낸다([ADR-050](#adr-050)). 레코드가 자원과 같은 수명을 가져야 남은 레코드를 남이 차지하는 일이 없다([ADR-048](#adr-048)). global의 CloudFront와 입구 규칙이 서울 루트의 통로 · ALB 보안 그룹을 쓰므로 서울보다 먼저 지워야 한다.
- **결과:** 매일 apply가 길어진다. VPC Origin은 문서상 Deployed까지 최대 15분이고, 여기에 CloudFront 배포와 인증서 검증이 더해진다. 2026-11-15 첫 global apply는 8개 12분 54초였다(자원별 시간은 기록하지 못함). 서울 apply는 ALB 인증서가 더해져도 9분 12초로 전과 같았다. 통로를 리전 루트로 옮긴 뒤로는 통로 생성 시간이 서울 apply 안으로 들어가고, global apply에서는 빠진다. 새 구조의 destroy는 global 4분 26초, 서울 9분 18초(통로 삭제 대기로 3~4분 늘어남)였다(2026-11-15). 새 구조의 서울 · global apply 시간은 다음 apply에서 잰다.

<details>
<summary>확인한 근거와 메모</summary>

- VPC Origin 최대 15분: [VPC Origin](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/private-content-vpc-origins.html). WAF 일할 계산: [WAF 요금](https://aws.amazon.com/waf/pricing/).

</details>

<a name="adr-053"></a>
## ADR-053 global용 평소 권한은 세 번째 고객 관리형 정책 `operator-edge`로 나눔

- **상황:** global 준비(2026-11-15). 평소 사용자는 고객 관리형 정책 `operator-v2`로 apply한다([ADR-038](#adr-038)). global에는 CloudFront · WAF · 인증서(ACM) · Route 53 레코드 권한이 새로 필요한데, `operator-v2`는 이미 5,062자로 한도 6,144자에 가깝다.
- **검토한 대안:**

  | 대안 | 버린 이유 |
  |---|---|
  | `operator-v2`에 넣고 `cloudfront:*`처럼 와일드카드로 줄이기 | 필요 없는 액션까지 열려 최소 권한이 깨지고, 그래도 한도를 넘을 수 있다 |
  | global만 관리자 역할로 apply | 매일 관리자 권한을 쓰게 되어 실수 하나가 계정 전체에 영향을 준다([ADR-018](#adr-018)) |

- **결정:** 엣지 서비스(손님과 맞닿은 CloudFront · WAF · ACM · Route 53) 권한만 담은 `hotel-booking-aws-v2-operator-edge`를 bootstrap에서 만들고, `attach_operator_edge`로 평소 그룹에 붙인다. 2단계 동안 `operator-v2`와 함께 붙인다.
- **근거:** ADR-038에서 "v2 정책이 커지면 `-edge`처럼 더 나눈다"고 정해 둔 방식이다. 정책마다 6,144자, 그룹당 10개라 여유가 있고, 단계별로 붙였다 뗄 수 있다.
- **결과:** 정책을 만들고 붙이는 bootstrap 관리자 apply가 한 번 필요하다. 액션과 리소스 범위는 global 코드를 쓰며 정한다(리소스 이름이 정해진 뒤 ARN으로 제한).

<details>
<summary>확인한 근거와 메모</summary>

- 정책 크기 · 개수 한도: [IAM 한도](https://docs.aws.amazon.com/IAM/latest/UserGuide/reference_iam-quotas.html). 기존 `operator-v2` 길이는 2026-11-15 기준 5,062자.

</details>

<a name="adr-054"></a>
## ADR-054 로그인 실패는 입력한 이메일마다 DB에 세어, 15분 안에 5번 틀리면 15분 잠금

- **상황:** global 실측(2026-11-15)에서 WAF 로그인 한도(IP당 5분 100번)는 약 41초 늦게 걸려 그 사이 110건이 통과했다. IP 단위라 IP를 바꿔 가며 한 계정을 노리는 공격도 못 막는다([10 보안 점검](10-security.md) 4 · 5). 앱에는 로그인 시도 제한이 없었다.
- **검토한 대안:**

  | 대안 | 버린 이유 |
  |---|---|
  | 실패할수록 대기를 2배로(지수 대기) | 정상 손님 영향은 가장 작지만 구현이 더 복잡하고, 막힌 손님이 이유를 알기 어렵다 |
  | 영구 잠금 후 관리자 해제 | 비밀번호 찾기 기능이 없어 남이 일부러 잠그면 손님이 스스로 풀 방법이 없다 |
  | 실제 회원 ID로 세기 | 없는 계정은 안 잠겨, "잠겼다"는 응답이 곧 "회원이다"가 된다(회원 여부 노출) |
  | 잠겨도 401과 같은 문구 | 정보 노출은 가장 적지만 정상 손님이 잠긴 줄 모르고 계속 시도한다 |
  | 앱 메모리 · Redis | 메모리는 태스크 2개가 따로 세어 한도가 2배이고 배포 때 초기화된다. Redis는 서비스가 늘어나 이 양에는 과하다([ADR-014](#adr-014)와 같은 원칙) |

- **결정:** 입력한 이메일(소문자)마다 새 표 `login_failures`에 실패를 센다(없는 계정 포함). 15분 안에 5번 틀리면 15분 잠그고 429 "로그인 시도가 너무 많습니다. 15분 뒤 다시 시도해주세요."를 준다. 잠긴 동안은 비밀번호 확인(scrypt)을 하지 않고, 로그인에 성공하면 기록을 지운다. 숫자(5번 · 15분 · 15분)는 가설값이다.
- **근거:** OWASP는 실패 횟수를 IP가 아니라 계정에 묶고, 잠금은 남이 일부러 잠그는 공격에 쓰이지 않게 조심하며, 계정이 없을 때 · 틀렸을 때 · 잠겼을 때 응답으로 회원 여부가 드러나지 않게 하라고 한다. 없는 계정도 똑같이 잠그므로 429를 줘도 회원 여부가 드러나지 않는다. NIST 800-63B-4는 연속 실패를 100번 이하로 제한하고 성공하면 지난 실패를 지우라고 한다. 쿼리는 기본 키 조회 · 갱신 1~2번이라 가볍고, 공격 중에는 scrypt를 건너뛰어 앱 부담이 오히려 준다.
- **결과:**
  - 남이 15분마다 5번씩 틀려 특정 계정을 계속 잠그는 공격은 여전히 가능하다. 비밀번호 찾기나 MFA가 생기면 다시 본다.
  - 여러 계정에 유출 비밀번호를 넣는 공격(크리덴셜 스터핑)에는 계정 잠금이 잘 안 통한다. OWASP가 권하는 대책은 MFA다(범위 밖).
  - 없는 이메일을 마구 넣으면 기록 행이 늘어난다. WAF 한도가 증가 속도를 막고, 만료된 행은 다시 쓰일 때 덮어쓴다.
  - 시험 5개(5번 틀리면 6번째 429, 성공하면 초기화, 없는 계정도 잠김, 대소문자 같은 계정, 시간이 지나면 풀림)를 CI가 실제 MySQL로 돌린다.
  - 회원가입은 "이미 사용 중인 이메일"(409)로 회원 여부를 알려 준다. 흔한 절충이라 이번 범위 밖이다([10 6절](10-security.md#6-후속-후보-보안-확장)).

<details>
<summary>확인한 근거와 메모</summary>

- [OWASP Authentication Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html): *"The counter of failed logins should be associated with the account itself, rather than the source IP address"*, 잠금 기준 세 가지(lockout threshold · observation window · lockout duration, 숫자는 없음, 고정 잠금 예시 "ten minutes"), DoS 주의, 일반화된 오류 메시지.
- [NIST SP 800-63B-4](https://pages.nist.gov/800-63-4/sp800-63b.html) 3.2.2: 연속 실패 *"no more than 100"*, 낮춰도 됨, 성공하면 지난 실패를 무시.
- [OWASP Credential Stuffing Prevention](https://cheatsheetseries.owasp.org/cheatsheets/Credential_Stuffing_Prevention_Cheat_Sheet.html): MFA가 가장 좋은 대책, IP 차단만으로는 부족.
- 실무 예: Ruby Devise `lockable`(회원 표에 실패 횟수), django-axes(DB에 시도 기록).

</details>

<a name="adr-055"></a>
## ADR-055 숙소 사진은 숙소 · 객실마다 고유 파일을 640 · 1200 WebP로 미리 만들어 S3(상시, 도쿄 복제)에, 사진 CloudFront는 global, DB에는 크기 없는 주소

- **상황:** [ADR-035](#adr-035)에서 사진 구조를 정했다(`img.hotel.vundle34.cloud` → 사진 CloudFront → 서울 S3(OAC), 도쿄로 복제 + 원본 그룹 장애 조치). 사진 작업(2026-11-16)에서 세부를 정했다. 지금 시드는 Unsplash 사진 11장의 외부 주소를 숙소 1,010곳 · 객실 5,030개가 돌려 쓴다.
- **결정:**

  | 항목 | 고른 것 |
  |---|---|
  | 출처 | 시드의 Unsplash 11장 중 7장은 그대로 쓴다. 사람이 찍힌 4장(01 · 04 · 05 · 06)은 사람 · 상표가 없는 숙소 사진으로 바꾼다. 원본은 사용자가 브라우저로 직접 받고, git에는 넣지 않고 출처 목록만 남긴다 |
  | 고유 파일 | 11장을 사진 칸 7,050개(숙소 1,010곳 × 2장 + 객실 5,030개)에 복사해 칸마다 자기 주소(`hotels/0001/1`, `rooms/0001/1`)를 준다. 그림은 반복돼도 파일과 주소는 숙소 · 객실마다 다르다 |
  | 크기 · 형식 | 640 · 1200 두 크기의 WebP를 미리 만들고, 화면이 `srcset` · `sizes`로 브라우저에게 고르게 한다. 원본 대부분과 같은 3:2로 가운데를 잘라 맞춘다(화면 칸은 모두 가로형이라, 세로 · 정사각형 원본을 통째로 보내면 잘릴 부분까지 전송함). 사진이 1장뿐인 시드 숙소 9곳에는 1장씩 더 넣어 2장으로 맞춘다 |
  | 스크립트 | 이 저장소 `scripts/photos/`(Node + sharp). 사진 이관은 MSP가 하는 To-Be 작업이다([ADR-043](03-plan.md#adr-043)) |
  | 수명 | S3 버킷(서울 · 도쿄) · 복제 설정은 bootstrap, 사진은 처음 한 번 올리고 상시 보관한다. 버킷 정책(그날 배포 ARN만 허용하는 OAC)과 사진 CloudFront는 global에서 매일 만들고 지운다. `operator-edge`에 버킷 정책 권한을 더한다 |
  | 사진 CloudFront | global 루트. 앱 웹 ACL을 같이 쓰고, 사진 요청 한도는 따로 둔다([ADR-035](#adr-035)) |
  | 사진 주소 | DB에는 크기를 뺀 전체 주소(`https://img.hotel.vundle34.cloud/hotels/0001/1`)를 넣고, 화면이 `/640.webp` · `/1200.webp`를 붙인다. 우리 도메인이 아닌 주소는 그대로 쓴다 |

- **검토한 대안:**

  | 대안 | 버린 이유 |
  |---|---|
  | 주소 11개를 모든 숙소가 공유(지금처럼) | 실서비스는 숙소마다 사진이 다르다. CloudFront가 11장만 기억하면 되어 캐시 적중률이 실제보다 높게 나온다 |
  | 요청할 때 만들기(동적 변환: 원본 1장 + `?width=` · `format=auto`, AWS Dynamic Image Transformation) | 브라우저에 맞춰 형식을 자동으로 고르는 등 장점이 크지만, 원본 7,050장(받은 2400px 원본 평균 약 0.8MB로 약 5.4GB, 미리 줄인 파일의 약 5배)을 보관해야 하고 Lambda · 함수가 늘며 매일 만드는 global도 커진다. 크기 종류가 많거나 업로드가 있는 큰 서비스의 방식이다 |
  | 큰 판 1600 | 화면 칸 7종을 계산하면 가장 큰 칸이 1,152px(휴대폰 3배 · 상세 큰 사진)다. 휴대폰은 거의 모든 칸에서 큰 판을 받아, 1600이면 화소가 약 1.8배인 파일을 받는다 |
  | 한 크기만 / 3크기 × WebP + JPEG | 한 크기는 작은 칸에도 큰 파일이 가고, 3크기 × 2형식은 파일이 3배다 |
  | 사진도 매일 올리고 지우기 | 상시 보관은 월 약 $0.05인데, 매일 올리면 하루 약 $0.21(올리기 · 도쿄 복제 · 리전 간 전송), 월 약 $6.3에 매일 업로드 시간까지 든다. S3는 보관한 양만큼만 내고, 비싼 것은 옮기는 일이다 |
  | 버킷 정책을 bootstrap에 두고 "우리 계정의 모든 CloudFront" 허용 | 매일 정책을 바꾸지 않아도 되지만 공식 예시(배포 하나)보다 넓다. ADR-035에서 넓은 허용 규칙을 거부한 기준과 맞지 않는다 |
  | 사진 CloudFront를 seoul 루트에 | 웹 ACL이 global에 있는데 올리는 순서가 seoul → global이라 seoul apply 때 붙일 ACL이 없다. 서울 장애 때 서울 루트를 다시 만들거나 지우는 일에 휘말려 도쿄 장애 조치의 의미가 줄고, `operator-v2`에 CloudFront 권한이 섞인다([ADR-053](#adr-053)) |
  | 사진 전용 루트를 상시로 | 앱이 내려가 있으면 사진만 떠 있어도 볼 사람이 없다. 웹 ACL은 매일 지우므로 상시 배포에는 웹 ACL이 하나 더 필요하다(월 약 $5 이상, ADR-035 비교표) |
  | DB에는 경로만, 서버가 환경 변수로 주소 완성 | 도메인이 바뀌어도 설정만 고치면 되지만, 서버 쿼리 3곳 · 태스크 정의 · 로컬 설정까지 고칠 곳이 많다. 우리 도메인이라 CDN 업체를 바꿀 때는 DNS만 바꾸면 된다(ADR-035) |
  | 시드는 Unsplash 그대로, 3단계 이관 때 주소 교체 | 3단계 전까지 화면에 S3 사진이 나오지 않아 이번 확인을 할 수 없다 |

- **근거:** Unsplash License는 복사 · 수정 · 배포 · 상업 이용을 허락하고 출처 표시도 요구하지 않는다. 다만 사진 속 사람 · 상표 · 작품의 권리는 라이선스 대상이 아니어서, 사람이 찍힌 사진은 뺐다. 핫링크 의무는 API를 쓰는 앱에만 있다. 크기는 화면의 사진 칸 7종을 Tailwind 기준점과 화면 배율(휴대폰 3배 · 노트북 2배)로 계산해 정했다. 작은 칸은 최대 564px(640으로 충분), 휴대폰과 상세 큰 사진은 최대 1,152px(1200으로 충분)다.
- **결과:**
  - WebP를 못 여는 브라우저(Safari 14 미만, macOS 10.15 이하)에는 이미 있는 회색 대체 그림이 나온다.
  - 디자인이 바뀌어 새 크기가 필요하면 다시 만들어 올린다(처음 올리기와 같은 규모, 약 $0.21).
  - 용량 실측(2026-11-16, 원본 11장): 장당 평균 640 40KB · 1200 111KB. 파일 14,100개, **리전당 1,088,089,320바이트(1.01GiB)**로 처음 가정한 2GB의 절반이다.
  - 비용: 보관 GB당 월 $0.025(서울 · 도쿄), PUT 1,000건 $0.0045(서울) · $0.0047(도쿄), 서울 → 도쿄 전송 GB당 $0.080. 보관 월 약 $0.05, 처음 한 번 약 $0.21(서울 올리기 $0.063 + 도쿄 복제 $0.066 + 전송 $0.081).
  - 올리기 · 복제 실측(2026-11-16): `aws s3 sync`로 파일 14,100개를 58초에 올렸다. 마지막 파일을 올린 뒤 40초 안에 도쿄 파일 수 · 용량이 서울과 같아졌다. 계정 전용 이름 공간 버킷끼리도 복제된다(원본 `COMPLETED`, 사본 `REPLICA`, 파일 형식 · Cache-Control도 복제). 사본의 수정 시각은 원본과 같아서, 파일 하나하나의 지연은 이 방법으로는 잴 수 없다.
  - 원본 장애 조치 시험(2026-11-16): 서울 버킷 정책을 지우자 캐시 안 된 사진이 200 · `REPLICA`(도쿄)로 나왔다. 서울에 한 번 거절당하고 다시 요청하는 만큼 약 0.2초 느렸고, 캐시된 사진은 영향이 없었다. global apply 한 번(24초)으로 정책이 돌아왔다. 어느 창고에서 왔는지는 응답 헤더 `x-amz-replication-status`(서울 `COMPLETED` · 도쿄 `REPLICA`)로 손님 쪽에서도 구분된다.
  - WebP는 같은 품질값(80)에서 JPEG(mozjpeg)의 92%로, 8%만 작았다. 품질값은 형식마다 뜻이 달라 정확히 같은 화질의 비교는 아니다. 차이가 작아 WebP를 그대로 쓴다.
  - 복제 규칙을 먼저 만들고 사진을 올린다(규칙 전 객체는 복제되지 않는다). 지운 표시(delete marker)도 복제한다(기본은 안 함). RTC(15분 안 99.9%, 추가 요금)는 쓰지 않고 실제 지연을 잰다. 버전 관리 때문에 남는 옛 버전은 7일 뒤 지운다.
  - 원본 장애 조치 조건은 403 · 404 · 500 · 502 · 503 · 504다. 시험은 서울 버킷 정책을 잠깐 떼서 403을 만든다. 연결 실패로 넘어가는 경우는 기본값으로 최대 30초(10초 × 3번) 걸린다.
  - 캐시 키에서 쿼리 문자열을 빼고([ADR-035](#adr-035)), 사진은 1년 동안 캐시한다.
  - WAF: 사진 요청 한도는 IP당 5분 3,000건(가설값, 한 화면에 사진이 많아 앱의 2,000건보다 높게)이다. 웹 ACL 하나를 두 배포가 같이 쓸 때 요청 수를 배포마다 따로 세는지는 문서에 없다("each instance of a rate-based rule"만 있음). 그래서 어느 쪽이든 결과가 같게 Host 헤더로 나눴다. 앱 한도는 `img.` 요청을 빼고 세고, 사진 한도는 `img.` 요청만 센다.
  - 인증서는 앱 인증서에 `img` 이름을 추가해 같이 쓴다. 버킷 이름은 global이 bootstrap과 같은 규칙으로 만든다(평소 사용자는 bootstrap state를 읽을 수 없음, [ADR-028](#adr-028)).
  - 다시 볼 조건: 크기 종류가 늘거나 사진 업로드 기능이 생기면 동적 변환으로 바꾼다.

<details>
<summary>확인한 근거와 메모</summary>

- 라이선스: [Unsplash License](https://unsplash.com/license)(금지: 크게 손대지 않고 판매, 비슷하거나 경쟁하는 서비스), [약관](https://unsplash.com/terms) 5절(사람 · 상표 · 작품은 라이선스 대상 아님) · 8절(웹사이트를 스크립트로 접근 금지, API 예외, AI 학습 데이터 금지), [핫링크 지침](https://help.unsplash.com/en/articles/2511271-guideline-hotlinking-images)(API 사용 앱 대상). Unsplash+는 [별도 라이선스](https://unsplash.com/plus/license)다.
- 사진 확인: 사용자가 원본 11장을 보고 01 · 05(여행지, 작은 얼굴) · 04(공부 장면, 얼굴 3개) · 06(뒤통수)을 알려 줬다. 교체 후보는 Unsplash 사진 페이지에서 "Free to use under the Unsplash License" 표시와, 설명 · 태그에 사람 · 상표가 없는지 확인했다(2026-11-16). 최종 확인은 받을 때 눈으로 한다.
- S3 복제: [요구 사항](https://docs.aws.amazon.com/AmazonS3/latest/userguide/replication-requirements.html)(양쪽 버전 관리), [복제되는 것과 안 되는 것](https://docs.aws.amazon.com/AmazonS3/latest/userguide/replication-what-is-isnot-replicated.html)(규칙 전 객체 제외, delete marker 기본 제외), [RTC](https://docs.aws.amazon.com/AmazonS3/latest/userguide/replication-time-control.html)("99.9 percent of those objects within 15 minutes").
- CloudFront: [원본 장애 조치](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/high_availability_origin_failover.html)(상태 코드 400 · 403 · 404 · 416 · 429 · 500 · 502 · 503 · 504 중 선택, 기본 10초 × 3번, GET · HEAD · OPTIONS만), [OAC 버킷 정책 예시](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/private-content-restricting-access-to-s3.html)(`AWS:SourceArn`에 배포 하나).
- 가격(2026-11-16 조회): [S3 서울](https://pricing.us-east-1.amazonaws.com/offers/v1.0/aws/AmazonS3/current/ap-northeast-2/index.json) · [S3 도쿄](https://pricing.us-east-1.amazonaws.com/offers/v1.0/aws/AmazonS3/current/ap-northeast-1/index.json)(2026-11-09 게시), [데이터 전송 서울](https://pricing.us-east-1.amazonaws.com/offers/v1.0/aws/AWSDataTransfer/current/ap-northeast-2/index.json)(2026-11-11 게시, 서울 → 도쿄 $0.080/GB).
- 실무 방식: [Dynamic Image Transformation for Amazon CloudFront](https://docs.aws.amazon.com/solutions/dynamic-image-transformation-for-amazon-cloudfront/)(원본 1장을 요청 때 변환), [AWS 블로그(2022)](https://aws.amazon.com/blogs/networking-and-content-delivery/image-optimization-using-amazon-cloudfront-and-aws-lambda/)(`Accept` 헤더로 형식 선택), [web.dev 이미지 CDN](https://web.dev/learn/images/cdn). NOL · 여기어때 메인 화면의 사진 주소는 크기 인자가 없는 파일이었다(NOL은 CloudFront의 `thum/` 폴더). 메인 배너 몇 장만 봐서, 미리 만드는 방식이라는 것은 가설이다.
- 크기 계산: [Tailwind 기준점](https://tailwindcss.com/docs/responsive-design)(sm 640 · md 768 · lg 1024), [MDN 반응형 이미지](https://developer.mozilla.org/en-US/docs/Web/HTML/Guides/Responsive_images), [MDN 이미지 형식(WebP)](https://developer.mozilla.org/en-US/docs/Web/Media/Guides/Formats/Image_types). 칸 7종은 홈 카드, 검색 목록, 상세 큰 사진 · 작은 사진 · 1장 사진, 객실, 예약 · 내 예약 썸네일이다. 검색 목록 칸의 높이와 실제 화면 배율은 구현한 뒤 브라우저에서 확인한다(`currentSrc`).

</details>

<a name="adr-057"></a>
## ADR-057 계정 기본 보안: CloudTrail(90일) · GuardDuty(3개 리전)는 상시, Config + Security Hub CSPM은 하루 켜서 잰 뒤 예산 여유 안이면 상시

- **상황:** [ADR-056](03-plan.md#adr-056)에서 CloudTrail · GuardDuty · Security Hub를 3.5단계 전에 켜기로 했다. Security Hub CSPM의 설정 점검은 대부분 AWS Config 기록이 있어야 돌고, Config는 구성 항목(자원 상태 사진) 1건마다 $0.003이다. Security Hub 30일 무료 체험에도 Config 비용은 들어가지 않는다. 그런데 이 프로젝트는 인프라를 매일 새로 짓고 지운다([ADR-052](#adr-052)). Config를 상시로 켜 두면 매일 전체를 만들 때 한 번, 지울 때 한 번 찍는다. v1에서도 Config 비용이 튀었다.
- **결정:**

  | 항목 | 고른 것 |
  |---|---|
  | CloudTrail | 여러 리전 트레일 1개, 관리 이벤트만, 로그 파일 무결성 검증, 서울 S3에 **90일** 보관 후 자동 삭제. **상시** |
  | GuardDuty | **서울 · 도쿄 · us-east-1**. 평소 사용자 권한의 `aws:RequestedRegion` 범위와 같다(털린 평소 키가 일을 벌일 수 있는 곳). S3 · RDS 로그인 보호는 켜고, EKS · EBS 악성코드 · Lambda · 런타임 모니터링은 끈다. **상시**(리전별 30일 체험이 끝나기 전에 재결정) |
  | 점검 | Config(바뀔 때마다 기록, `ResourceCompliance` 제외, IAM 전역 자원은 서울에서만) + Security Hub CSPM(기준은 FSBP 하나). **서울 + us-east-1**(CloudFront · WAF 점검은 us-east-1에서만 돎) |
  | 점검 기간 | 인프라를 올리기 **전에** 켜고, 하루(올리기 · 낮 · 내리기) 뒤 다음 날 아침 주기 점검 결과까지 보고 끈다. apply 시각으로 구간을 나눠 사진 수를 센다: 켠 직후 bootstrap(1회성)과 매일 반복되는 몫(올리기 + 낮 변화 + 내리기) |
  | 상시 전환 기준 | 보안 4종 합계가 **월 $8 이하**(월 예산 $50 − 작업 시간 기준 추정 $42, [09 비용 추정](09-cost-estimate.md))면 Config · Security Hub도 상시로 둔다 |
  | 코드 위치 | 새 루트 `infra/security`(관리자 apply). 점검은 `posture_check` 변수로 켜고 끈다. bootstrap과 state를 나눈다 |

- **검토한 대안:**

  | 대안 | 버린 이유 |
  |---|---|
  | Config 상시 + 하루 1번 기록 | 건당 $0.012로 연속 기록의 4배다. 매일 전부 바뀌므로 매일 과금되고, 바뀐 것에 대한 점검 결과가 최대 24시간 늦다 |
  | Config 상시 + 기록 종류 줄이기(bootstrap 자원만) | 매일 만드는 ECS · ALB · RDS · 보안 그룹이 점검에서 빠진다 |
  | Config를 매일 켜고 끄기 | 꺼진 동안의 변경 · 삭제를 놓쳐 낡은 결과가 남는다(문서). 기록기를 지웠다 다시 만들면 bootstrap 자원을 매번 다시 찍을 가능성이 있다(가설) |
  | 새 Security Hub(Essentials) | CSPM에 Inspector 취약점 스캔까지 묶은 상품이다. 자원 단위 단가를 확인하지 못했고 범위가 계획보다 크다 |
  | GuardDuty 모든 리전 | 리전 수만큼 코드와 확인이 늘어난다. 평소 권한이 3곳으로 막혀 있어 털린 평소 키는 그 밖에서 자원을 만들지 못한다 |
  | CloudTrail 1년 이상 보관 | 실제 회사는 감사 대응(기록 제출)을 위해 1년 이상 둔다(예: 개인정보 접속기록 1년 이상). 이 계정은 시연용이라 프로젝트가 끝나면 내린다. 무료 콘솔 이벤트 기록과 같은 90일이면 남은 기간을 덮는다 |
  | 점검에 도쿄 포함 | 평소 도쿄에는 사진 복제 버킷과 ECR만 있고 서울과 같은 bootstrap 코드로 만든다. 5단계에서 도쿄를 올릴 때 넣는다 |

- **근거:** 트레일은 보관보다 두 가지 이유가 크다. 하나는 EventBridge가 API 호출 이벤트를 받으려면 기록 중인 트레일이 있어야 한다는 것이다(3.5단계 자동 대응). 다른 하나는 트레일이 없으면 Security Hub CloudTrail.1(High)이 실패한다는 것이다. GuardDuty는 CloudTrail · VPC 흐름 · DNS 기록을 독립 사본으로 직접 읽으므로 우리가 켤 기록이 없다. Config는 켤 때 이미 있는 자원을 모두 찾아 한 번씩 찍으므로, 인프라를 올린 뒤 켜도 점검에는 지장이 없다. 다만 하루치를 재려고 먼저 켠다.
- **결과:**
  - Config 상시 비용 어림(가설)은 월 $14 ~ 30이다. 매일 새로 짓기 때문에 기준을 넘을 가능성이 크다. 시간 단위로 아끼는 결정(ADR-052)이 바뀔 때마다 받는 과금 방식과 반대로 작동하는 경우다. 실측으로 확인한다.
  - GuardDuty 기본 기능은 Fargate 컨테이너 안에서 채굴 프로그램이 도는 것은 보지 못한다(런타임 모니터링 몫, 유료라 꺼 둠). 털린 평소 키로는 EC2를 띄우지 못한다(`ec2:RunInstances` 없음). 그러나 ECS 작업 정의 · 서비스로 컨테이너는 띄울 수 있다. 이 경우는 키 사용 행동(CloudTrail 기반 탐지)과 예산 알림(최대 하루 3번 갱신)으로 잡는다.
  - 직무 분리는 사용자를 늘리지 않고 권한으로 한다(2026-11-17 결정). 평소 사용자 `vundle34`의 operator 정책 3개에는 cloudtrail · guardduty · securityhub · config 권한이 없다. S3 삭제도 state 잠금 파일과 사진 버킷 정책뿐이다. 그래서 평소 키가 털려도 감사 기록을 끄거나 지울 수 없고, `security` 루트는 관리자 역할로만 apply한다. 보안 담당 IAM 사용자를 따로 만드는 안은 버렸다. 오래 가는 키가 하나 늘어나고(AWS 권장은 임시 자격 증명), 쓰는 사람이 같은 한 명이라 관리 부담만 커진다. 읽기 전용 `SecurityAudit` 역할은 후속 후보다.
  - 실서비스라면: CloudTrail 1년 이상(+ 객체 잠금), Config 상시(변경분만 찍혀 쌈), 로그 보관 · 감사용 계정 분리.

<details>
<summary>확인한 근거와 메모</summary>

- [Security Hub CSPM 요금](https://aws.amazon.com/security-hub/cspm/pricing/)(점검 1건 $0.001, Security Hub가 만든 Config 규칙은 무료, 30일 체험), [Config 요금](https://aws.amazon.com/config/pricing/)(연속 $0.003 · 하루 1번 $0.012), [CSPM의 Config 설정](https://docs.aws.amazon.com/securityhub/latest/userguide/securityhub-setup-prereqs.html)(전역 자원은 한 리전, daily 기록은 결과 지연, ResourceCompliance 끄기), [점검 일정](https://docs.aws.amazon.com/securityhub/latest/userguide/securityhub-standards-schedule.html)(주기 12 ~ 24시간).
- [Config 동작](https://docs.aws.amazon.com/config/latest/developerguide/how-does-config-work.html)(켜면 기존 자원 발견), [기록기 끄고 켜기](https://docs.aws.amazon.com/config/latest/developerguide/stop-start-recorder.html), [RecordingGroup](https://docs.aws.amazon.com/config/latest/APIReference/API_RecordingGroup.html)(빼기 방식에서도 IAM 전역 자원은 따로 빼야 함), [Config 버킷 정책](https://docs.aws.amazon.com/config/latest/developerguide/s3-bucket-policy.html), [Config 점검 Config.1](https://docs.aws.amazon.com/securityhub/latest/userguide/config-controls.html)(서비스 연결 역할).
- [CloudTrail 요금](https://aws.amazon.com/cloudtrail/pricing/), [CloudTrail 버킷 정책](https://docs.aws.amazon.com/awscloudtrail/latest/userguide/create-s3-bucket-policy-for-cloudtrail.html), [전역 서비스 이벤트](https://docs.aws.amazon.com/awscloudtrail/latest/userguide/cloudtrail-concepts.html#cloudtrail-concepts-global-service-events), [EventBridge의 CloudTrail 이벤트](https://docs.aws.amazon.com/eventbridge/latest/userguide/eb-service-event-cloudtrail.html)(트레일 필요), [CloudTrail 점검](https://docs.aws.amazon.com/securityhub/latest/userguide/cloudtrail-controls.html).
- [GuardDuty 시작하기](https://docs.aws.amazon.com/guardduty/latest/ug/guardduty_settingup.html)(독립 사본), [GuardDuty 요금 · 체험](https://docs.aws.amazon.com/guardduty/latest/ug/guardduty-pricing.html), [런타임 모니터링 탐지](https://docs.aws.amazon.com/guardduty/latest/ug/findings-runtime-monitoring.html)(컨테이너 채굴 `CryptoCurrency:Runtime/BitcoinTool.B`), [전역 자원 점검은 us-east-1만](https://docs.aws.amazon.com/securityhub/latest/userguide/controls-to-disable.html).
- 개인정보 접속기록 보관: 「개인정보의 안전성 확보조치 기준」 제8조(1년 이상, 요건에 따라 2년 이상). 해설만 확인했고 법제처 원문은 확인하지 않았다.
- 보호 기능 이름은 로컬 AWS CLI 도움말(`create-detector`)로 확인했다. API로 탐지기를 만들 때 어떤 보호 기능이 기본으로 켜지는지는 문서에 없어 6개를 모두 명시했다.

</details>

<a name="adr-061"></a>
## ADR-061 관제 화면은 CloudWatch 고해상도 사용자 지표(앱이 EMF로 1초) + Terraform으로 만드는 CloudWatch 대시보드, 바깥에는 시험 데이터로 만든 한 화면 페이지 (11-18 변경, 처음 결정은 도쿄 Grafana · 스냅샷)

- **변경 (2026-11-18 오후, 사용자):** 아래 처음 결정의 도쿄 EC2 Grafana는 바깥에 대화형 화면을 보여 주는 **시연 · 보고 요구(포트폴리오)**가 주된 이유였다. AWS는 운영 대시보드를 Managed Grafana의 쓰임새로 들지만([AWS 비교](https://aws.amazon.com/compare/cloudwatch-and-managed-grafana/)), 관리형은 Identity Center 문제로 이미 버렸고(아래 대안 표), 직접 운영하면 서버 · Grafana 프로그램 · 도쿄 NAT가 늘어 패치 · 공격 대상 · 비용이 는다. 또 Grafana는 CloudWatch에 있는 것만 그려 **손님 쪽(k6) 값을 같은 화면에 담지 못한다**(사용자 요구: "한 화면에 다, 한눈에").
  - 시험하는 동안: CloudWatch 대시보드 한 화면을 Terraform으로(`modules/regional/dashboard.tf`). apply하면 같이 생겨 바로 녹화할 수 있고 destroy하면 지워진다. 대시보드는 리전에 묶이지 않아 서울 지표를 그대로 보고, 3개까지 무료([개념](https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/cloudwatch_concepts.html), [요금](https://aws.amazon.com/cloudwatch/pricing/)). 배치는 중요한 것을 위에(손님 체감 1초 → 용량 → DB, [Builders' Library](https://aws.amazon.com/builders-library/building-dashboards-for-operational-visibility/)), 칸마다 기준선
  - 바깥에: 시험 데이터(CloudWatch 1초 · 1분 + k6 손님 쪽)로 만든 한 화면 페이지. 1초 데이터는 3시간만 남아 회차마다 `load/cw-metrics.sh`로 받아 둔다
  - 둘 다 만들어 본 뒤 실제 화면을 보고 하나로 정한다(사용자). 1초 그래프: 문서가 엇갈려(지표 개념 문서는 1초 조회 가능, 대시보드 본문 문서는 최소 60초) 시험용 대시보드에 `period: 1`을 넣어 보니 PutDashboard가 검증 메시지 없이 받아들임(2026-11-18, 사용자 실행). 실제로 1초 간격으로 그려지는지는 서울을 올린 날 확인
  - 확인(2026-11-18 14:4x, 서울을 처음 올린 날): `HotelBooking/App` 요청 수가 최근 10분 동안 599점, 1초 간격으로 쌓임(관리자 get-metric-data). EMF 1초 지표가 awslogs 경로로 고해상도 저장됨을 실측으로 확인
  - 평소 정책에 대시보드 권한(이름 `hotel-booking-aws-v2-*`만, 공백 뺀 5,892 / 6,144자). 도쿄 EC2 · NAT · 관제용 읽기 전용 역할은 만들지 않음. 역할은 경보를 정할 때(보류 항목과 함께) 다시 본다

- **상황:** 3단계 쿠폰 스파이크에서 "요청 급증 → 태스크 증가 → 회복"을 한 화면(데이터센터 관제실 대형 화면처럼)에 보여 주고 싶다. 고객사 · 면접관에게 AWS 계정을 빌려줄 수 없다. ALB · ECS 기본 지표는 60초 간격이다([ALB 지표](https://docs.aws.amazon.com/elasticloadbalancing/latest/application/load-balancer-cloudwatch-metrics.html)). 2026-11-18 사용자와 정함.
- **결정:**

  | 항목 | 고른 것 |
  |---|---|
  | 1초 지표 | 앱이 1초 동안 모은 값(요청 수 · 오류 수 · 응답 시간)을 태스크마다 1초에 한 줄, EMF(로그에 지표를 싣는 형식)로 남기고 `StorageResolution: 1`로 저장([EMF 규격](https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/CloudWatch_Embedded_Metric_Format_Specification.html)). 고해상도는 사용자 지표에만 된다. 태스크별로 쪼개지 않고 서비스 하나로 묶어 지표 3개(무료 10개 안) |
  | 1분 지표 | ECS 태스크 수 · CPU, ALB 정상 대상 · 5xx, RDS CPU · 연결 수 (AWS 기본) |
  | 화면 | Grafana가 CloudWatch를 데이터 소스로 읽는다([Grafana CloudWatch](https://grafana.com/docs/grafana/latest/datasources/aws-cloudwatch/configure/)). 대시보드는 JSON으로 저장소에 둔다 |
  | Grafana 위치 | **도쿄** 비공개 서브넷의 작은 EC2. 평소 앱은 서울에서만 돌아 도쿄는 "앱이 쓰지 않는 바깥"(관찰 리전)이다. AWS는 대시보드 · 수집을 별도 리전에 두고([REL11-BP01](https://docs.aws.amazon.com/wellarchitected/latest/reliability-pillar/rel_withstand_component_failures_monitoring_health.html)), 대기 리전에서 주 리전을 바깥에서 보라고 권한다([다중 리전 운영 준비](https://docs.aws.amazon.com/prescriptive-guidance/latest/aws-multi-region-fundamentals/fundamental-4.html)). 서울 CloudWatch는 원격으로 읽는다 |
  | 접속 · 인수인계 | 인터넷에 열지 않는다. SSM 포트 포워딩으로 접속(AWS 로그인 + 관제용 읽기 전용 역할이 있어야 하고 접속 기록이 CloudTrail에 남음). EC2 역할로 CloudWatch를 읽어 키를 만들지 않는다. 데이터 소스 · 대시보드는 파일로 정의해 저장소에 두고(Grafana 프로비저닝), 관제팀에는 Terraform · 파일 · 런북 · 역할을 넘긴다. 데이터는 CloudWatch에 있어 서버를 다시 만들어도 같은 화면 |
  | 바깥에 보여 주기 | 시험이 끝나면 그 구간의 관제 화면을 Grafana 스냅샷으로 만들어 링크를 포트폴리오에 둔다. 보는 사람이 링크로 실제 Grafana 화면을 열어 확대 · 값 확인을 할 수 있다(실시간이 아닌 그 시점 사본). 쿼리 · 패널 링크는 지우고 보이는 값과 시계열 이름만 남으며, 외부 스냅샷 서버(기본 snapshots.raintank.io)에 올려 우리 Grafana는 비공개로 둔다([Grafana 공유](https://grafana.com/docs/grafana/latest/visualizations/dashboards/share-dashboards-panels/)). 녹화 영상은 백업. 화면 공유는 쓰지 않는다(사용자) |
  | 화면 구성 | 지표 그래프 + 기준선(Grafana 임계선). 경보 상태판은 경보를 만든 뒤에 더한다. Grafana는 화면만 맡는다 |
  | 경보 · 알림 · 자동 대응 | **알림 채널은 Slack으로 정함(2026-11-22 사용자):** v3 보안 운영의 경보 · 자동 대응 · AI 사건 보고서도 같은 채널로 모을 수 있어서(Slack 워크스페이스는 새로 만듦, SNS → Amazon Q Developer in chat applications). v3 첫 작업(11-23)으로 만들고, 그 전에는 장애 알림이 없다(지금 알림은 예산 메일뿐). 경보 기준 · 자동 대응은 아래 원칙대로 v3에서. **보류(2026-11-18).** 실제 관제에서 경보를 누가 어떻게 받는지 데이터센터 관제 경력 동료에게 들은 뒤 정한다. 6단계 대응 자동화 시나리오도 바뀔 수 있어 이번 구현은 화면만. 정할 때의 원칙(기록): 경보는 CloudWatch에 두고 Grafana가 꺼져도 AWS가 감시, 알림은 SNS, 이메일은 공개 저장소에 커밋하지 않음(ADR-027), 기준은 정상 k6 최댓값 × 배수. 동료에게 확인할 것: "문제가 나면 관제 직원이 고객사 담당자에게 정해진 시간(예: 15분) 안에 문자로 무슨 일인지 · 조치 요청을 통보한다". 자료로는 국내 관제에서 15분 기준을 찾지 못했고(Akamai는 심각도별 30분 이내 대응), 해외 MSP SLA 예시에 심각도 1 = 15분 내 확인 · 통보, 4시간 내 해결이 흔하다(업체 · 템플릿 자료라 표준 아님, 시계 시작점과 통보 · 확인 · 대응 구분은 계약마다). 정하면 "탐지 → 통보 시간"을 6단계 보고서 지표로. **11-23 확인(사용자가 관제 경력 동료에게 들음):** 트래픽 이상을 확인하면 15분 안에 담당자에게 문자로 통보하고 바로 조치 → 목표 15분, 경로 · 경보는 [ADR-071](#adr-071) |
  | 받아들인 위험 | 도쿄 장애 때는 운영 도구가 멈춘다: Terraform 상태(ADR-025) · 백업 복제본 · Grafana. 서비스(서울)와 경보(서울 · us-east-1)는 그대로. DR로 도쿄가 주 리전이 되면 관찰 리전과 같아진다. 앱이 쓰지 않는 제3 관찰 리전은 우리 규모에 과해 두지 않는다 |
  | 고해상도 켜는 시간 | 서울을 시험할 때만 올리므로 켜져 있는 동안 늘 1초. 상시 운영이면 이벤트 때만 1초로 올리는 것을 고객사 권고로 |
  | 손님 쪽 1초 | k6 요청별 원본으로 3단계 보고서에 함께 쓴다(관제 화면에는 넣지 않음) |

- **검토한 대안:**

  | 대안 | 버린 이유 |
  |---|---|
  | Prometheus 서버 직접 운영 | 서버가 필요하고, 오토스케일링으로 바뀌는 태스크를 찾는 설정(서비스 디스커버리)까지 만들어야 한다. 서울을 내리면 데이터가 사라진다 |
  | k6 → Prometheus → Grafana | 실제 운영에는 k6가 없다. 관제 화면은 서버가 낸 지표여야 실무와 같다 |
  | CloudWatch 대시보드 공유(이메일 지정 · 공개 링크) | 공유받은 사람이 계정의 모든 CloudWatch 지표를 조회할 수 있다([공유 문서](https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/cloudwatch-dashboard-sharing.html)) |
  | 모니터 전용 IAM 사용자 + 직접 만든 실시간 사이트 | 공개 사이트에 오래 쓰는 키가 필요하고, 방문마다 지표 조회 요금이 붙으며, 1분 데이터는 사이트를 만들어도 1분이다 |
  | 앱 관리자 화면에 트래픽 그래프 | 고객사 앱 안에 MSP 관제 화면이 들어가고(저장소 분리 원칙과 충돌), 앱 역할에 CloudWatch 읽기 권한이 붙어 관리자 계정이 털리면 인프라 정보까지 샌다 |
  | Grafana를 로그인 걸고 공개 | 로그인 화면이 공격 대상이 된다. 보고서에는 "공개하지 않은 이유"를 적용한 통제로 쓴다 |
  | 노트북 docker의 Grafana | 관제팀에 인수인계할 수 없다(사용자 지적) |
  | Amazon Managed Grafana | 로그인이 IAM Identity Center나 SAML이고 작업 공간을 만들면 Identity Center가 켜진다([AMG 시작하기](https://docs.aws.amazon.com/grafana/latest/userguide/getting-started-with-AMG.html)). Free 플랜 계정이 Organizations에 가입하면 Paid로 바뀌어 Free Tier 크레딧을 잃을 수 있다([Free Tier FAQ](https://aws.amazon.com/free/free-tier-faqs/)). 되돌릴 수 없어 피한다 |
  | Grafana를 서울에 | 서울 장애 때 감시 화면이 함께 죽는다 |
  | Grafana 외부 공유 대시보드(실시간 공개 링크) | 우리 Grafana가 인터넷에서 닿아야 한다([외부 공유 대시보드](https://grafana.com/docs/grafana/latest/visualizations/dashboards/share-dashboards-panels/shared-dashboards/)) |
  | 발표 · 면접 때 화면 공유 | 사용자가 원하지 않음. 보는 사람이 직접 열어 보는 스냅샷으로 |

- **결과:** 앱 EMF 1초 지표는 2026-11-18 구현(앱 `src/metrics.ts`, `/api` 요청 수 · 5xx · p95, 헬스 체크 제외, 요청 0인 초도 0을 남김)하고 서울 앱 태스크에 `METRICS_EMF=1`로 켰다. 다음에 서울을 올리면 CloudWatch에 `HotelBooking/App` 지표가 1초로 생기는지 확인한다(awslogs 경로의 자동 추출은 [AWS 가이드](https://docs.aws.amazon.com/prescriptive-guidance/latest/implementing-logging-monitoring-cloudwatch/metrics-for-amazon-ecs.html) 기준, 실측 전). 도쿄 Grafana EC2 · 관제용 읽기 전용 역할(인프라 저장소)은 3단계 준비에서 한다. 경보 · SNS · 자동 대응은 보류. 실제 관제에서 알림을 누가 어떻게 받는지는 데이터센터 관제 경력 동료에게 물어 보완한다. 고해상도 사용자 지표 단가와 Grafana에서 1초 간격으로 그려지는지는 그때 확인한다(가설).


## ADR-062 리전 복원은 RDS 자동 백업의 리전 간 복제 + 도쿄 apply 한 번에 시점 복원, 되돌리기는 덤프 이관 도구 재사용 (2026-11-19)

> **2026-11-22 [ADR-066](#adr-066)으로 대체:** 리전 간 백업 복제 · 시점 복원 경로(`seoul/backup.tf`, `restore_*` 변수, 평소 권한 4개)를 뺐다. 되돌리기(덤프 이관 · 대조 · 체크섬)는 그대로 쓴다.

- **상황:** 5단계 리전 복원 드릴을 만들려는데 02 8절 "RDS 백업이 도쿄로 복제됨"을 만드는 코드가 없었고, 런북 3 · 4절에 "DB 복원 · 되돌리는 방법은 5단계에서 정함"이 남아 있었다. 2026-11-19 사용자와 정함.
- **결정:**

  | 항목 | 고른 것 |
  |---|---|
  | 백업을 도쿄로 | RDS 자동 백업 리전 간 복제(스냅샷 + 변경 로그, 서울 → 도쿄 지원 [RDS 문서](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_ReplicateBackups.html)). 서울 루트 `backup.tf`, 드릴 날만 `-var backup_replication=true`. 받는 리전에서 만들어야 해서 서울 루트에 도쿄 공급자 별칭. 보관 1일 |
  | 도쿄 DB 살리기 | `modules/regional` RDS에 `restore_to_point_in_time`(복제된 백업 ARN + 시각). 도쿄 apply 한 번에 인프라 + DB. 관리자 비밀번호 금고는 공급자가 복원 뒤 수정으로 붙인다(공급자 6.73.0 소스 확인). 복원 블록은 바뀌면 DB를 새로 만들어 `ignore_changes`로 막음 |
  | 복원 시점 | 장애 선언 순간의 "가장 최근 복원 가능 시각"으로 고정. 드릴에선 서울 DB가 살아 복제가 계속 따라오므로, 고정하지 않으면 실제보다 RPO가 좋게 나온다 |
  | 되돌리기 | 3단계 이관 도구 재사용: 도쿄 dump 태스크(덤프 · 잠금 → 미리 서명 PUT) → 서울 이관 버킷 → 서울 restore 태스크 → 체크섬. 덮기 전에 서울 옛 DB에서 잃은 쓰기를 뽑아 대조. 서울 RDS는 그대로 두고 내용만 바꿔 Terraform을 건드리지 않음. 덮기 전 상태는 서울 자동 백업(7일 시점 복원)이 있어 수동 스냅샷은 만들지 않음 |
  | 키 | 이관 키는 서울 SSM 한 곳. 도쿄 태스크는 전체 ARN으로 읽는다(다른 리전 파라미터는 전체 ARN, [ECS 문서](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-ssm-paramstore.html)). 실행 역할 권한을 늘리지 않음 |
  | PUT 주소 | AWS CLI `s3 presign`은 GET만 만들어 `drill/presign-put.mjs`가 SigV4로 서명(AWS 문서 예시 서명으로 자체 점검). 관리자 임시 자격 증명, 15분 |
  | 평소 권한 | 복제 시작 · 중지 · 조회, 시점 복원 4개를 `operator-v2`에 추가(공백 뺀 6,067 / 6,144자). bootstrap 관리자 apply 필요 |
  | 되돌릴 때 데이터 맞추기 | 합치지 않는다. 도쿄를 정답으로 서울을 통째로 덮어 도쿄의 추가 · 변경 · 삭제가 모두 그대로 간다(체크섬으로 확인). 복제가 못 따라온 서울만의 몇 분(복원 시점 ~ 장애 선언)은 덮기 전에 예약의 `updated_at`(앱 스키마의 대조용 색인)으로 새 예약 · 날짜 변경 · 취소를 목록으로 뽑아 고객사가 업무로 처리(연락 · 환불 · 재예약, 결제는 결제사 기록과 맞춤). 기계적으로 다시 넣으면 도쿄에서 같은 객실 · 날짜를 받은 예약, 쿠폰 수량과 충돌한다(2026-11-19 사용자 질문). 이 충돌은 이 방식으로 막을 수 없고 찾아서 처리할 뿐이다. 줄이려면 RPO를 초 단위로(도쿄 상시 복제본) = 비용 결정. **2026-11-19 사용자: 비용 때문에 Backup & Restore 유지.** 도쿄 상시 복제본(Pilot Light)은 db.t4g.micro 시간당 $0.025 + gp3 GB당 월 $0.138로 상시 월 약 $21 + 전송(서울 → 도쿄 GB당 $0.08, AWS 가격 목록 2026-11-01 단가). 목표는 AZ 10분 · 리전 1시간 그대로(ADR-036, 드릴 뒤 확정). "기다렸다 전환"(RTO를 늘리고 RPO 0을 노림)은 채택하지 않음. 공식 자료에서 Backup & Restore의 되돌리기 데이터 맞추기 방법은 찾지 못해 우리 설계로 둠 |

- **검토한 대안:**

  | 대안 | 버린 이유 |
  |---|---|
  | 스냅샷 수동 복사 | 마지막 스냅샷 뒤 데이터를 모두 잃어 RPO가 시간 단위, 02 설계와 다름 |
  | 도쿄 읽기 복제본(Pilot Light) | 도쿄 DB가 늘 켜져 비용. 실측 RTO가 1시간을 넘으면 검토(02 9절) |
  | CLI로 복원한 DB를 Terraform 밖에 두기 | 앱 태스크의 DB 주소를 따로 넘겨야 하고 destroy로 안 지워짐 |
  | 되돌리기를 스냅샷 복사 → 서울 RDS 교체 | 서울 RDS를 Terraform으로 갈아 끼워 오래 걸리고(가설), 옛 서울 DB가 지워져 대조 전에 따로 뽑아야 함 |
  | 도쿄 태스크에 S3 쓰기 역할 | bootstrap에 역할 · 정책이 늘어남. 한 번 쓰는 미리 서명 주소가 범위가 더 좁음 |

- **받아들인 위험 · 확인할 것:** 복제된 백업은 서울 DB를 지워도 남아 요금이 쌓인다([RDS 문서](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_DeleteInstance.html)) → 드릴 뒤 `drill/region.sh cleanup`. 첫 apply에서 확인할 가설: 받는 쪽 키로 AWS 관리 키(`aws/rds`) 허용 여부(문서에 없음), 암호화 복제에 미리 서명 주소가 필요한지(API 문서는 GovCloud만, 사용 설명서는 필요로 엇갈림), 보관 1일 허용 여부.

<a name="adr-064"></a>
## ADR-064 실험 관제는 Grafana Cloud 무료(k6 → Prometheus 원격 쓰기, CloudWatch는 키 없는 Assume Role), 공개 LIVE는 외부 공유 대시보드, REPLAY는 원본에서 만든 정적 JSON (2026-11-20)

- **상황:** 2026-11-20 사용자: Cloud Lab을 Grafana k6 스타일로 만들고, 측정 · 분석은 **실제 Grafana**로 한다. 상시 AWS 리소스는 만들지 않는다. [ADR-061](#adr-061)은 운영 관제 화면을 CloudWatch 대시보드로 정했고 "k6 → Prometheus → Grafana"를 "실제 운영에는 k6가 없다"는 이유로 버렸다. 이번 것은 운영 관제가 아니라 **실험 관제**(k6가 실험 도구)라 그 이유가 해당하지 않는다.
- **결정:**

  | 항목 | 고른 것 |
  |---|---|
  | 관제실 | Grafana Cloud 무료 스택(지표 1만 시리즈 · 14일 보관, 사용자 3명, [요금](https://grafana.com/pricing/)). 서버를 두지 않는다 |
  | k6 | 발생기에서 `-o experimental-prometheus-rw`([k6 문서](https://grafana.com/docs/k6/latest/results-output/real-time/grafana-cloud-prometheus/)). 쓰기 전용 토큰(`metrics:write`)은 PC의 `~/.hotel-legacy/grafana.env`에 두고 회차 동안만 발생기에 파일로 넘긴 뒤 지운다. p95 · p99 · 최대를 1초마다, `testid` = 회차 이름. 쿠폰부터(`run-coupon.sh`) |
  | CloudWatch | [Grafana Assume Role](https://grafana.com/docs/grafana/latest/datasources/aws-cloudwatch/aws-authentication/): bootstrap IAM 역할(`grafana.tf`)을 Grafana의 AWS 계정이 외부 ID 조건으로 맡는다. 키를 만들지 않고, `ListMetrics` · `GetMetricData`만, 서울 · 도쿄만 |
  | 공개 LIVE | [외부 공유 대시보드](https://grafana.com/docs/grafana-cloud/visualizations/dashboards/share-dashboards-panels/shared-dashboards/): 링크가 있으면 읽기만, 저장된 쿼리만 돈다. 변수는 안 되고 Grafana Cloud는 패널 iframe을 막아 Cloud Lab에서는 링크로 연다. 실험 날만 켜고 평소에는 멈춘다(Pause access) |
  | REPLAY | Grafana 보관(14일)에 기대지 않는다. 원본 → `scripts/replay-data.mjs` → 정적 JSON([ADR-063](03-plan.md#adr-063) 그대로) |
  | 운영 관제 | ADR-061의 CloudWatch 대시보드 그대로(운영용). 실험 관제와 섞지 않는다 |

- **검토한 대안:**

  | 대안 | 버린 이유 |
  |---|---|
  | Amazon Managed Grafana + 관리형 Prometheus | 로그인에 IAM Identity Center가 필요해 Free 플랜 크레딧을 잃을 수 있다(ADR-061과 같은 이유) |
  | AWS에 Grafana · Prometheus 직접 운영 | 상시 EC2 · 디스크 비용과 패치. 실험 날만 켜면 기록과 공개 링크가 그날만 산다 |
  | Grafana Cloud k6(클라우드 실행) | 무료가 월 500 VUh, 3,000명 계단 1회가 약 950 VUh(추정)라 넘는다 |
  | ADR-063 때 설계한 Vercel 함수 + Vercel OIDC 읽기 역할 | 화면을 직접 만들어야 하고 AWS 역할이 하나 더 는다. 실제 Grafana를 쓰는 공유 대시보드로 대신한다 |

- **받아들인 위험 · 확인할 것:** k6 문서는 원격 쓰기 출력을 실험 기능이라고 적는다. Grafana의 p95는 보낸 주기(1초)마다 계산한 값이라 요청 원본으로 계산하는 REPLAY의 p95와 조금 다를 수 있어 화면에 정의를 적는다. 공유 링크는 볼 때마다 CloudWatch 조회 요금(지표 1,000개당 $0.01)이 생길 수 있다(Grafana 쪽 캐시 여부는 확인 못 함). 외부 공유 대시보드는 무료 플랜에서 된다(2026-11-20 확인: 로그인 없이 열리고, 공개 링크로도 CloudWatch 1분 · 앱 1초 패널에 값이 옴). 무료 플랜 한도(1만 시리즈)는 k6 태그가 늘면 넘을 수 있어 첫 회차 뒤 시리즈 수를 본다.

<a name="adr-066"></a>
## ADR-066 리전 장애 대비를 Pilot Light(도쿄 RDS 읽기 복제본 → 승격)로 바꾸고, 목표를 리전 RTO 30분 · RPO 1분으로 다시 잡는다 (2026-11-22)

- **상황:** [ADR-062](#adr-062) Backup & Restore로 5단계 드릴을 3회 시도했다(2026-11-21, [region-drill](experiments/region-drill.md)). 시도 1은 복원 인자 오류, 시도 2는 도쿄 인프라 + DB 14분 51초 · 실제 RPO 10분 5.6초(시험 예약 600건 유실)였지만 관리자 세션 만료로 스크립트와 측정기가 함께 멈춰 RTO가 비었고, 시도 3은 DB 시점 복원이 끝나지 않아(94분 동안 "복원 완료" 이벤트 없음) Terraform이 50분 대기 뒤 실패했다. 2026-11-22 사용자: 결제가 붙으면 유실 구간의 예약마다 결제 취소 · 연락을 손으로 해야 해서 고객사에 부담이지만, 드문 리전 장애 때문에 상시 DB 비용을 내는 것도 고객사가 꺼릴 수 있다 → 고객사 입장에서 목표를 다시 잡기로 함.
- **판단 근거 (고객사에 설명하는 순서):**
  1. **RPO:** 이 방식은 변경 기록을 5분마다 올리고 그걸 도쿄로 복사해 원리상 수 분 ~ 10분대가 빈다(실측 605.6초, 예상 737 · 749초). 결제 연결 뒤에는 그 구간의 결제를 결제사 기록과 맞춰 환불 · 연락하는 수작업이 생긴다.
  2. **RTO를 약속할 수 없음:** 같은 백업 · 같은 설정에서 DB 복원이 7분(시도 2)과 94분 넘게 미완료(시도 3)로 갈렸다. 원인은 RDS 이벤트로 알 수 없고 우리가 줄일 수 있는 단계가 아니다.
  3. **미리 정한 기준:** [ADR-036](#adr-036) "리전 RTO가 1시간을 넘으면 가장 느린 단계를 Pilot Light로". 가장 느리고 불확실한 단계가 DB 복원이었다.
  4. **비용:** 도쿄 db.t4g.micro 복제본 상시 월 약 $21 + 서울 → 도쿄 전송(ADR-062의 2026-11-01 AWS 가격 목록 단가: 시간당 $0.025, gp3 GB당 월 $0.138, 전송 GB당 $0.08). 설계 월 고정비 약 $204([ADR-034](#adr-034))의 약 10%.
- **결정:**

  | 항목 | 고른 것 |
  |---|---|
  | 평소 도쿄 | 서울 RDS의 다른 리전 읽기 복제본 + 그 DB의 네트워크(VPC · DB 서브넷 · 보안 그룹 · 설정표, 7개). 앱 · ALB · NAT · 통로는 없음. 코드: `modules/regional` `replica_source_arn`(넣으면 복제본, 빼고 apply하면 승격) |
  | 장애 때 | 사람이 선언([ADR-012](#adr-012) 그대로) → 도쿄 apply 한 번에 DB 승격 + 나머지 도쿄 인프라 → 확인 SQL → CloudFront 원본 전환. (처음엔 승격만 `-target`으로 먼저 했으나 [ADR-069](#adr-069)로 관리자 금고를 따로 붙일 일이 없어져 합침). **→ 2026-11-24 ① 복구(NAT 2 · 경보 포함) → ② 보강(DB Multi-AZ, RTO 밖) 두 단계로([ADR-073](#adr-073))** |
  | 목표 | **리전 RTO 30분 · RPO 1분**(잠정, 다음 드릴 3회로 확정). AZ 10분 그대로 |
  | 포트폴리오 | 드릴 날만 `region.sh standby`로 대기 상태를 만든다(Multi-AZ · NAT 2와 같은 방식). 설계는 상시 |
  | 백업 | 서울 자동 백업 7일(시점 복구)은 유지: 복제본은 실수(잘못 지운 데이터)도 그대로 복제한다. 리전 간 백업 복제는 뺀다 |
  | 권한 | 평소 정책에서 백업 복제 시작 · 중지 · 조회, 시점 복원 4개를 빼고 복제본 생성 · 승격 2개를 넣는다(공백 뺀 6,067 → 5,951 / 6,144자). bootstrap 관리자 apply |
  | 되돌리기 | ADR-062 덤프 이관 그대로(도쿄 → 서울 덮기, 대조 목록). 대조 기준 시각은 "도쿄에 남은 마지막 손님 쓰기"로 |
  | 측정 | 측정기 · 도쿄 DB 상태 기록기를 스크립트와 분리, 확인 SQL이 실패해도 전환 계속, 보고서가 측정기 원본만으로 "장애 선언 → 도쿄 첫 예약 성공"을 셈(시도 2 · 3에서 RTO를 잃은 원인) |

- **검토한 대안:**

  | 대안 | 버린 이유 |
  |---|---|
  | Backup & Restore 유지 + 목표를 RPO 15분 · RTO 1시간으로 낮춤 | 비용은 거의 0이지만 복원 시간 편차(시도 3) 때문에 RTO를 약속할 수 없고, 결제 연결 뒤 RPO 수작업이 남는다 |
  | Aurora Global Database | RPO 초 단위 · 승격이 빠르지만(AWS 백서) MySQL → Aurora 엔진 이전과 상시 비용이 이 규모에 과하다 |
  | Warm Standby(도쿄에 앱 · ALB까지 상시) | [ADR-036](#adr-036)이 버린 이유 그대로(상시 비용) |
  | 도쿄도 쓰기를 받는 주 DB로 두고 서로 복제(active-active, 2026-11-22 사용자 질문) | 복제는 읽기 복제본으로도 똑같이 된다(서울 변경 → 도쿄, 초 단위). 차이는 도쿄가 평소에 쓰기를 받느냐뿐인데, 두 곳이 동시에 예약을 받으면 같은 객실 중복 판매 · ID 충돌을 맞춰야 한다([ADR-035](#adr-035) 결과의 "리전 확장", [ADR-012](#adr-012) 3번). 그래서 도쿄는 장애 선언 전까지 읽기 전용, 승격해야 쓰기를 받는다 |
  | 되돌리기를 역방향 복제본으로: 도쿄 → 서울에 새 복제본 → 지연 0 → 쓰기 멈춤 → 서울 승격 (2026-11-22 사용자 질문) | RDS 표준 경로(승격 뒤 원래 리전으로 돌아가려면 새 복제본이 필요, [AWS DR 블로그](https://aws.amazon.com/blogs/database/implementing-a-disaster-recovery-strategy-with-amazon-rds/))이고 복제가 미리 따라와 점검 시간이 데이터 크기와 무관하다. 지금 데이터(예약 약 10만 건)는 덤프 · 복원 2분 47초(1회차)로 끝나는데, 역방향은 회차마다 서울 복제본 생성(standby처럼 약 20분)과 서울 DB를 Terraform으로 교체하는 코드 · 옛 DB 스냅샷이 늘어난다. **바꿀 조건:** 덤프 · 복원이 고객사가 허용한 점검 시간을 넘을 만큼 데이터가 커질 때. 덮기 전 서울 상태는 지금도 서울 자동 백업(7일 시점 복원)으로 남는다([ADR-062](#adr-062)) |
  | 자동 리전 전환 | [ADR-012](#adr-012) 이유 그대로. 게다가 승격은 되돌릴 수 없다("no longer a read replica", [RDS 문서](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_ReadRepl.Promote.html)). 감지 · 알림은 자동, 결정은 사람 |

- **결과 · 받아들인 위험:**
  - RTO 30분은 시도 2(도쿄 51개 14분 51초, 그중 DB 복원 7분 + 첫 백업 약 2분 30초)에서 복원을 빼고 승격(문서상 "몇 분")을 더한 **추정**이다. 드릴로 확정한다.
  - 드릴 한계: 서울 DB가 살아 있어 선언 뒤에도 복제가 따라와 실제 잃은 쓰기는 0에 가깝게 나온다. 선언 때 `ReplicaLag`를 예상 RPO로 같이 적는다.
  - 첫 드릴에서 확인할 가설: 도쿄 AWS 관리 키(`aws/rds`)로 다른 리전 복제본이 되는지(B&R 복제에선 됐음), 승격과 관리자 금고 붙이기가 한 apply에서 되는지(안 되면 한 번 더), standby 시간(RTO 밖).
  - 상시 비용은 결제를 켜는 시점부터. 그 전에는 드릴 날만.
  - `-target`은 Terraform이 평소 쓰지 말라고 경고한다. 대기 상태 만들기 · 승격 두 단계에만 쓰고, 상시 운영이면 모듈에 standby 변수로 나눈다(코드에 shortcut 주석).

<details>
<summary>확인한 근거와 메모</summary>

- RDS는 변경 기록을 5분마다 S3에 올린다(*"every five minutes"*, [PITR](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_PIT.html)). 리전 간 복제 지연은 문서에 숫자가 없다([백업 복제](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_ReplicateBackups.html)).
- 승격: *"The promotion process takes a few minutes to complete"*, 승격 뒤 *"it ceases to function as a read replica"* ([RDS 문서](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_ReadRepl.Promote.html)).
- 공급자 6.73.0: `replicate_source_db`를 빼면 독립 DB로 승격, 복제본은 `username` 지정 불가, 다른 리전 암호화 복제본은 받는 리전 `kms_key_id`, `storage_encrypted`는 무시([db_instance 문서](https://github.com/hashicorp/terraform-provider-aws/blob/v6.73.0/website/docs/r/db_instance.html.markdown)). 그래서 `db_name` · `username` · `kms_key_id`는 `ignore_changes`(승격 apply에서 null → 값이 되어도 DB를 갈아 끼우지 않게).
- AWS DR 백서: 낮은 RPO에는 DR 리전의 살아 있는 DB로 계속 복제하는 것이 최선(*"continuous data replication to live databases ... is the best approach for low RPO"*, [DR 방식](https://docs.aws.amazon.com/whitepapers/latest/disaster-recovery-workloads-on-aws/disaster-recovery-options-in-the-cloud.html)).
- 도쿄 RDS 이벤트(시도 2 · 3 복원 시각): `drill/results/region-tokyo-rds-events-20261121.json`(git 밖, 11-22 조회).
- 11-22 도쿄 standby plan(조회 전용, 서울 ARN은 형식만 맞춤): 7 to add, `kms_key_id` = 도쿄 `aws/rds` 키 ARN으로 읽힘.
</details>

<a name="adr-067"></a>
## ADR-067 AZ 회색 장애는 ALB zonal shift로 그 AZ 노드를 DNS에서 뺀다 — 사람이 시작, autoshift는 보류 (2026-11-22)

- **상황:** 4단계 AZ 차단 3회 모두 10분 내내 손님 실패(중앙 14.6%). 11-22 CloudWatch AZ별 지표로 보니 막힌 AZ의 ALB 노드 요청 0건, 대상 연결 오류 0, ALB 5xx 0 → 실패 요청은 ALB에 닿지 못했다. ALB는 막힌 태스크를 피했지만 **막힌 AZ 노드의 IP가 DNS에 남아** CloudFront가 일부 요청을 거기로 보내 연결이 시간 초과됐다. 대상 그룹 DNS 장애 조치는 cross-zone이 켜져 있으면 모든 AZ 합계로 세서 걸리지 않고, AWS가 스스로 빼는 것은 AWS 인프라 문제일 때다. 이번 원인(NACL)은 AWS가 모르는 회색 장애다([faults 원인 분석](experiments/faults.md#원인-분석-2026-11-22)).
- **검토한 대안:**

  | 대안 | 버린 이유 |
  |---|---|
  | ALB 헬스 체크를 DB까지(`/api/health/deep`) | 실패 요청이 태스크에 닿지 않아 효과 없음. DB 장애 조치 때 모든 태스크가 비정상 → ECS가 교체를 반복할 위험(ECS는 ALB 비정상 태스크를 교체, [ECS 문서](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/ecs_services.html)). 앱이 ALB용 체크에서 DB를 빼 둔 원래 이유 |
  | CloudFront 원본 연결 시간 제한 10 → 2초 | 다른 IP로 다시 연결하는지 문서에 없어 효과 불확실. 한 번에 하나만 바꾸려고 이번엔 안 함 |
  | zonal autoshift | AWS 내부 지표로만 시작해 우리 쪽 원인 장애에는 안 움직이고, 매주 연습 실행이 필수라 그때마다 한 AZ로 몰려 태스크를 미리 늘려야 함([autoshift 문서](https://docs.aws.amazon.com/r53recovery/latest/dg/arc-zonal-autoshift.html)) |

- **결정:** ALB `enable_zonal_shift = true`(기본 꺼짐, zonal shift · autoshift 모두 추가 요금 없음 — [ARC 요금](https://aws.amazon.com/application-recovery-controller/pricing/)). cross-zone이 켜진 ALB도 지원하고, 시작하면 그 AZ의 노드 IP를 DNS에서 빼고 그 AZ 대상으로 가는 트래픽을 막는다([ALB zonal shift](https://docs.aws.amazon.com/elasticloadbalancing/latest/application/zonal-shift.html)). 운영 대응: 감지(손님 오류 증가 + 한 AZ 노드의 요청 수 급감) → 사람이 zonal shift 시작 → AZ 회복 확인 뒤 취소. 드릴: `fault.sh az`가 주입 +60초에 시작(감지 · 판단 흉내), 서브넷을 되돌린 뒤 취소, 만료(차단 시간 + 10분)는 안전장치. 드릴은 AZ 차단과 같은 관리자 세션으로 실행해 평소 권한은 늘리지 않는다.
- **결과:** **2026-11-22 AZ 드릴 3회: 차단 중 실패 중앙 14.6% → 1.1%, zonal shift 뒤 22 ~ 35초에 손님 정상화, 이후 실패 0**([faults](experiments/faults.md#az-장애--zonal-shift-결과-2026-11-22-사용자-실행)). 실행 전 예측은 차단 중 실패 14.6% → 3 ~ 6%( [faults](experiments/faults.md#az-장애--zonal-shift-재시험-계획-2026-11-22)). ALB가 fail open(모든 대상 비정상) 상태면 zonal shift는 효과가 없다(문서). CloudFront VPC 원본이 DNS 변경을 얼마나 빨리 따라가는지는 문서에 없어 드릴로 잰다. 고객사 운영자가 zonal shift를 시작하는 권한(그 ALB ARN 범위)은 고객사 운영 권한 설계 때 정한다.

<a name="adr-068"></a>
## ADR-068 서울에 읽기 복제본을 두지 않는다 — 실측 병목이 DB 읽기가 아님, 조건이 되면 다시 본다 (2026-11-22)

- **상황:** 사용자 질문(2026-11-22, 그 전에도 여러 번): 조회는 읽기 복제본, 예약 같은 쓰기는 주 DB로 나누면 병목이 줄지 않나? Multi-AZ 대기 DB를 읽기에 쓸 수는 없나? 같은 질문이 반복돼 결정으로 남긴다.
- **확인한 사실:**

  | 사실 | 근거 |
  |---|---|
  | 지금 쓰는 Multi-AZ(인스턴스)의 대기 DB는 읽기를 받지 못한다 | *"You can't use a standby replica to serve read traffic"* ([RDS 문서](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/Concepts.MultiAZSingleStandby.html)) |
  | 대기 DB를 읽기에 쓰는 Multi-AZ DB 클러스터는 t3 · t4g 같은 작은 등급을 지원하지 않는다(db.m6gd 등부터) | [Multi-AZ DB 클러스터 문서](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/multi-az-db-clusters-concepts.html) |
  | 3단계 실측: 3,000명 층까지 버팀, 먼저 막힌 곳은 **앱 태스크 CPU**(2,500명부터 평균 95% 이상), RDS CPU 43% | [3단계 k6](experiments/migration.md#2-1단계와-같은-k6-비교) |
  | 쿠폰 오픈의 대기(가설): 쿠폰 한 줄 잠금과 서버당 쿠폰 DB 연결 2개 = **쓰기 쪽** | [3단계 쿠폰](experiments/migration.md) |

- **결정:** 두지 않는다. 읽기 복제본은 주 DB의 **조회** 부담을 덜 뿐, 예약 · 쿠폰 발급 같은 **쓰기는 그대로 주 DB 한 곳**에서 처리한다. 지금 측정된 병목(앱 CPU, 쿠폰 쓰기 잠금)에는 효과가 없고, 비용(서울 db.t4g.micro 1대 월 약 $21, [09](09-cost-estimate.md) 단가로 추정)과 앱 변경만 생긴다.
- **다시 볼 조건(우리가 정한 기준):** 목표 부하에서 RDS CPU가 계속 70% 이상이고, 그 부하가 대부분 조회일 때. 그 전에 싼 순서로: 숙소 목록 · 상세 캐시(CloudFront), 쿠폰 쪽 권고(서버별 소진 기억, READ COMMITTED), DB 인스턴스 크기.
- **넣게 되면 할 일 · 위험:** 복제는 비동기라([RDS 문서](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_ReadRepl.html)) 방금 쓴 내용이 안 보일 수 있다(내 예약 목록, 남은 객실 · 쿠폰 수) → 이런 조회는 주 DB로 보내는 규칙과 연결 풀 2개, 복제본 장애 때 주 DB로 돌리는 처리가 필요하다.
- **비슷한 질문:** 도쿄 복제본([ADR-066](#adr-066))을 서울 조회에 쓰기 → 서울 앱에서 리전을 건너가는 지연이 생겨 쓰지 않는다. 도쿄를 쓰기 가능한 주 DB로 두기 → ADR-066 대안 표.

<a name="adr-069"></a>
## ADR-069 DB 관리자 비밀번호를 RDS 관리 금고에서 bootstrap 금고(서울 원본 · 도쿄 복제)로 옮긴다 (2026-11-22)

- **상황:** Pilot Light([ADR-066](#adr-066)) 첫 standby가 `InvalidParameterValue: Creating read replicas for source instance with engine mysql where ManageMasterUserPassword is enabled is not supported`로 거부됐다(2026-11-22 18:18). RDS 문서도 금고를 RDS가 관리하는 DB의 읽기 복제본 만들기를 제한 사항으로 적는다(*"Creating a read replica when the source DB or DB cluster manages credentials with Secrets Manager"*, MySQL 포함, [RDS 문서](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/rds-secrets-manager.html)). [ADR-041](#adr-041)(11-13)이 관리자 비밀번호를 RDS 관리로 정했는데, ADR-066을 정할 때 이 제약을 확인하지 못했다(Claude). 사용자는 처음부터 금고(Secrets Manager)를 쓰자고 했었다.
- **결정:**

  | 항목 | 고른 것 |
  |---|---|
  | 금고 | bootstrap `hotel-booking-aws-v2/db-admin-password`, 서울 원본 + 도쿄 복제(앱 DB 비밀번호 · JWT 키와 같은 방식). 값은 Terraform이 apply 동안만 만든 임시 값을 쓰기 전용(`secret_string_wo`)으로 넣어 state에 없음 |
  | RDS에 넣기 | 모듈이 리전의 금고를 apply 동안만 읽어(`ephemeral aws_secretsmanager_secret_version`) `password_wo`(쓰기 전용)로 넣음. state에 없음. 복제본은 원본 비밀번호를 물려받아 읽지 않음 |
  | 서울 장애 때 | 승격한 도쿄 DB도 같은 비밀번호이고 금고가 도쿄에 복제돼 있어, 서울 없이 도쿄 이관 · 확인 태스크가 바로 동작(RDS 관리 금고는 서울에만 있어 DR 때 꺼낼 수 없던 빈틈도 메움) |
  | 승격 절차 | 금고를 따로 붙일 일이 없어 도쿄 apply 한 번에 승격 + 나머지 인프라(사람 확인 1번 줄어듦) |
  | 권한 | 실행 역할: 이 금고 읽기 추가, RDS가 만든 `rds!db-*` 금고 읽기는 뺌. 평소 사용자: RDS 관리 금고 만들기(`rds!*` CreateSecret)를 빼고 이 금고 읽기(GetSecretValue, ARN 한정)를 넣음 — Terraform이 apply 때 값을 읽어 RDS에 넣으려면 필요(공백 뺀 5,951 → 5,987 / 6,144자) |
  | 비용 | 금고 1개 + 도쿄 복제 = 월 $0.8([09](09-cost-estimate.md) 단가) |

- **검토한 대안:**

  | 대안 | 버린 이유 |
  |---|---|
  | RDS 관리 금고 유지 + Backup & Restore로 돌아감 | ADR-066을 정한 이유(복원 시간 편차, RPO 10분대)가 그대로 남는다 |
  | DMS 등 별도 복제 도구 | 이 규모에 과하고 운영할 것이 는다 |
  | 서울 apply 때마다 새 비밀번호를 만들어 금고에 쓰기 | 평소 사용자가 금고 버전을 쓰고 지우는 권한까지 필요하고, 공급자가 버전을 다시 읽을 때 결국 읽기 권한도 필요(가설). 고정 값 하나를 bootstrap에서 넣는 쪽이 단순하다 |

- **결과 · 받아들인 위험:**
  - 평소 사용자가 관리자 금고를 읽을 수 있다(ADR-041의 "사람도 모름"보다 약함). 값이 state · 로그에는 남지 않고, 읽기는 CloudTrail에 남는다. 교체는 bootstrap 금고 `secret_string_wo_version`과 모듈 `password_wo_version`을 함께 올린다.
  - 서울 DB를 RDS 관리에서 이 방식으로 바꾸는 서울 apply는 그 자리 수정이다(RDS가 관리 금고를 지우고 새 비밀번호를 씀, [ModifyDBInstance](https://docs.aws.amazon.com/AmazonRDS/latest/APIReference/API_ModifyDBInstance.html)). plan에서 DB가 바뀌기만 하고(`~`) 다시 만들지(`-/+`) 않는지 확인한다.
  - 첫 드릴에서 확인할 가설: 승격과 같은 apply에서 `password_wo_version`(null → 1)이 함께 바뀌어도 공급자가 승격을 먼저 해 오류가 없는지. 오류가 나면 같은 apply를 한 번 더 한다(값은 같은 비밀번호).


<a name="adr-070"></a>
## ADR-070 앱 서버가 없을 때 CloudFront가 503 대신 점검 안내 페이지를 보여 준다 (2026-11-22)

- **상황:** 5단계 Pilot Light 2회차에 사용자가 실제 사이트를 열어 보니, 전환 · 되돌리기 동안 503 글자만 보이거나(화면 요청) 화면은 뜨고 요청만 "요청을 처리하지 못했습니다"였다. 손님은 사이트가 없어졌는지, 결제가 됐는지 알 수 없다. Pilot Light는 전환 동안 앱이 없어(RTO 약 12 ~ 13분) 이 구간이 반드시 생긴다. 2026-11-22 사용자와 정함.
- **결정:**

  | 항목 | 고른 것 |
  |---|---|
  | 무엇을 | 앱 CloudFront의 502 · 503 · 504를 점검 안내 페이지로 바꿔 보여 줌. **상태 코드는 그대로**(200으로 바꾸면 측정기 · 모니터링이 성공으로 셈). 500(앱의 일반 오류)은 그대로 |
  | 페이지 위치 | 사진 창고 버킷(bootstrap, 서울 원본 → 도쿄 복제)의 `maintenance/index.html`. 앱 원본과 달라 앱이 죽어도 받을 수 있고([CloudFront 문서](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/custom-error-pages-procedure.html): 오류 페이지는 앱과 다른 곳, S3 권장), 서울 S3가 안 되면 도쿄 것(사진 배포와 같은 origin group) |
  | 앱 배포 연결 | global: 사진 버킷 두 개를 앱 배포의 원본으로 추가(사진 OAC 재사용) → origin group → `/maintenance/*` 경로. 사진 버킷 정책에 "앱 배포는 `maintenance/*`만 읽기" 추가 |
  | 오류 보관 시간 | 5초(기본 10초, [CloudFront 문서](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/HTTPStatusCodes.html)). 복구 뒤 점검 페이지가 오래 남지 않게. `/api/*`는 캐시를 꺼서 보관하지 않음 |
  | 문구 | 복구 중이거나 접속이 몰림 · 진행 중이던 예약 · 결제는 다시 하기 전에 내 예약에서 확인(새로 고치면 화면의 재전송 키가 새로 생겨 다시 누르면 두 건이 될 수 있어서) · 30초마다 다시 확인 |
  | 화면 코드 | JSON 없는 502 · 503 · 504 응답에 "점검 중이거나 접속이 몰려 있어요" 문구(앱 저장소 `web/src/api.ts`, 지금은 "요청을 처리하지 못했습니다") |
  | 비용 | S3 파일 1개 · 요청 몇 건, 사실상 $0 |

- **검토한 대안:**

  | 대안 | 버린 이유 |
  |---|---|
  | 점검 페이지 전용 새 버킷(us-east-1) | 평소 사용자 정책에 버킷 권한을 더해야 하는데 정책이 6,144자 한도에 거의 참(5,987자). 사진 창고가 이미 상시 · 두 리전 |
  | Lambda@Edge로 화면 경로만 바꾸기 | 경로별로 나눌 수 있지만 함수 · 역할 · 배포가 늘어 이 규모에 과함 |
  | 앱 화면 코드만 고치기 | 화면 파일(index.html)도 앱이 내보내 앱이 없으면 화면 자체가 안 뜸 |

- **결과 · 받아들인 위험:**
  - CloudFront 오류 페이지는 배포 전체에 걸린다(경로별로 나눌 수 없음, [CloudFront 문서](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/DownloadDistValuesErrorPages.html)). 앱이 일부러 보내는 503(DB 혼잡 "지금은 처리할 수 없습니다", 카카오 · 결제 미설정)도 본문이 이 페이지로 바뀔 수 있다. 캐시를 끈 `/api/*`에서도 바뀌는지는 문서에 없어 가설 → 적용 뒤 확인. 상태 코드는 그대로라 측정기 · 부하 실험의 성공 · 실패 판정은 같고, 메시지로 나누던 옛 보고서 스크립트(앱 저장소 e04 ~ e06)는 다시 돌리면 503 분류가 달라질 수 있다
  - 장애 선언 즉시 CloudFront에서 서울로 가는 쓰기를 끊는 것(fencing)은 이번에 하지 않는다. 서울 태스크가 손님에게서 빠지는 16 ~ 19초 동안 쓰기를 받는 문제([region-drill](experiments/region-drill.md#결과--pilot-light))의 후보로 남김
  - **확인 (2026-11-22 23:1x, 사용자 실행):** `region.sh seoul-down`(서울 앱 0) → `/` 503 + 점검 페이지, `/api/health/deep` 503 + 점검 페이지 HTML(**캐시를 끈 경로도 본문이 바뀐다는 가설이 맞음** → 화면 코드의 JSON 없는 502 · 503 · 504 문구가 필요) → `seoul-up` 뒤 `{"status":"ok","db":"ok"}` 200
  - 디자인(11-22 밤 사용자 요청): 앱과 같은 로고 · 색 · 카드 모양, 문구는 [GOV.UK 서비스 이용 불가 패턴](https://design-system.service.gov.uk/patterns/service-unavailable-pages/)(언제 돌아오는지 · 진행 중이던 일이 어떻게 됐는지를 분명하게, "점검" 같은 모호한 말 대신)

<a name="adr-071"></a>
## ADR-071 결제 · 메일 · 카톡 배포 연결과 Slack 장애 알림: 키는 SSM, 메일은 앱 태스크 역할, 경보 → SNS → Amazon Q Developer → Slack (2026-11-23)

- **상황:** 결제 · 알림 앱 코드는 11-18에 끝났지만(앱 APP-001 ~ 003) 배포 환경에는 키 · 메일 권한 · 장애 알림 경로가 없다. 11-22 결정대로 v3 첫 주에 Slack 장애 알림([ADR-061](#adr-061))과 함께 연결하고, 멘토링 전에 전체 인프라를 한 번 올린다(2026-11-23 사용자). 같은 날 사용자가 데이터센터 관제 경력 동료에게 들은 것: **트래픽 이상(눌림)을 확인하면 15분 안에 담당자에게 문자로 통보하고 바로 조치한다.**
- **결정:**

  | 항목 | 고른 것 |
  |---|---|
  | 키 | 토스(시크릿 · 클라이언트) · 카카오(REST API · 클라이언트 시크릿) 4개를 **Secrets Manager 금고 하나(JSON) + 도쿄 복제본**(`hotel-booking-aws-v2/app-integrations`, JWT · DB 비밀번호와 같은 방식 [ADR-041](#adr-041)). 값은 사람이 CLI로 넣음(런북 5-9, 저장소 · state에 없음). ECS가 키별로 꺼냄(`ARN:키::`, [ECS 문서](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html)). 클라이언트 키 · REST API 키는 화면에 드러나는 값이지만 한 방식으로 묶음. 처음 안은 SSM(서울만)이었으나 도쿄 전환 중 결제가 꺼져 바꿈(2026-11-23 사용자) |
  | 메일 권한 | 앱 태스크 역할 `hotel-booking-aws-v2-ecs-task`를 bootstrap에 새로 만듦(평소 사용자는 IAM을 못 만듦, [ADR-025](#adr-025)). `ses:SendEmail`, 서울 `identity/*`, 조건 `ses:FromAddress = no-reply@vundle34.cloud`([SES 권한 문서](https://docs.aws.amazon.com/ses/latest/dg/control-user-access.html)) |
  | 보내는 도메인 | `vundle34.cloud` SES 신원을 **서울 · 도쿄 각각**(Easy DKIM, CNAME 3개씩 Route 53에, bootstrap 상시). 신원 · 샌드박스 · DNS 확인 레코드가 리전마다 따로라서([SES 신원 문서](https://docs.aws.amazon.com/ses/latest/dg/creating-identities.html)). 앱은 `SES_REGION` = 자기 리전. 샌드박스 유지(인증한 주소로만, 하루 200통). 시연 받는 주소는 `terraform.tfvars`(개인 주소라 커밋 안 함)이고 리전마다 인증 |
  | 알림 경로 | CloudWatch 경보(서울) → SNS 주제(bootstrap 상시, 서울) → Amazon Q Developer in chat applications(옛 AWS Chatbot) → Slack 채널. 채널 연결은 `us-east-2`(API가 us-east-2 · us-west-2 · ap-southeast-1 · eu-west-1에만 있음, [API 문서](https://docs.aws.amazon.com/chatbot/latest/APIReference/Welcome.html)). 채널 권한 한도는 `CloudWatchReadOnlyAccess`(비우면 AdministratorAccess가 기본, Terraform 문서) |
  | 경보 | 정상 태스크(ALB `HealthyHostCount` 최솟값)가 3분 연속 2개 미만 → 알림, 돌아오면 복구 알림. 트래픽 눌림(CPU · 5xx · p95)은 기준값(정상 k6 최댓값 × 배수)을 정하는 v3 임계값 작업에서 |
  | 통보 목표 | **탐지 → 통보 15분 이내**(동료 경험 기준, 표준 아님). v3 보고서 지표 |
  | 도쿄 | `app_integrations = true`: 전환해도 결제 · 메일 · 카톡이 돼야 복구로 침(DR 사이트 설정 일치, 2026-11-23 사용자). `alerts`는 false(주제 · 경보가 서울에만) |
  | 비용 | 금고 $0.40/월, 복제본도 금고 하나로 따로 과금([요금](https://aws.amazon.com/secrets-manager/pricing/), [AWS 블로그](https://aws.amazon.com/blogs/security/how-to-replicate-secrets-aws-secrets-manager-multiple-regions/)) → 약 $0.80/월. SES 메일 1,000통 $0.10, 신원 인증 요금 항목 없음([SES 요금](https://aws.amazon.com/ses/pricing/)). Amazon Q Developer 알림 자체의 요금 항목은 요금 페이지에 없음. SNS · 경보 1개 요금은 확인하지 않음(보낸 만큼, 시연 수준) |

- **검토한 대안:**

  | 대안 | 버린 이유 |
  |---|---|
  | 키를 SSM에 서울 · 도쿄 따로 입력 | 무료지만 키를 바꿀 때 한쪽을 빠뜨리면 전환한 날에야 결제 장애로 드러남 |
  | Lambda + Slack 웹훅 | 문구를 마음대로 쓰지만 함수 · 웹훅 비밀값 관리가 늘어남. v3 대응 Lambda가 생기면 사건 보고 메시지는 그쪽에서 다시 검토 |
  | SNS 이메일 구독 | 장애 알림 채널로 약함(["이메일 알림은 가치가 매우 낮고 잡음에 쉽게 묻힌다"](https://sre.google/sre-book/monitoring-distributed-systems/)) |
  | SNS 문자(SMS) | 고객사 통보는 관제 직원이 사람으로 하는 일. 한국 번호 발신 규칙 · 요금을 확인하지 않아 후보로 남김 |
  | 호출 도구(PagerDuty 등: 푸시 → 전화 → 문자, ack · 에스컬레이션) | 1인 포트폴리오에 과함. 실서비스라면 같은 SNS에 하나 더 붙임([PagerDuty 에스컬레이션](https://support.pagerduty.com/main/docs/escalation-policies)) |

- **결과 · 받아들인 위험:**
  - Slack 채널 역할의 신뢰 주체 `chatbot.amazonaws.com`은 공식 문서에서 JSON을 찾지 못한 가설(공개 Terraform 모듈들이 쓰는 값) → **11-23 콘솔 테스트 메시지가 Slack에 도착해 확인**
  - Amazon Q Developer는 콘솔에서 글로벌로 보이고 어느 리전 SNS든 받지만(사용자 관찰 11-23, 문서 "모든 리전에 접근 필요"), 설정 API는 4개 리전에만 있어 Terraform은 `region = "us-east-2"`가 필요. 콘솔 리전 전환은 필요 없었음
  - 태스크가 모두 빠져 대상이 0이면 `HealthyHostCount`가 안 나올 수 있다(가설). 그러면 판단 보류(`missing`)라 **서비스 전체 중단을 이 경보가 놓칠 수 있다.** 확인 뒤 5xx 경보 등으로 보완. `breaching`은 매일 apply 직후 거짓 알림이라 쓰지 않음
  - 평소 사용자 정책 6,004 / 6,144자. PassRole을 `hotel-booking-aws-v2-ecs-*`(실행 · 태스크)로 묶고 경보 태그 읽기를 더함
  - 도쿄로 넘어간 동안은 장애 경보 → Slack이 없다(주제 · 경보가 서울에만). 같은 "DR 설정 일치" 원칙으로 v3에서
  - 금고에 값이 없거나 키 이름이 틀리면 앱 태스크가 시작되지 않는다(키가 빠져도 결제만 꺼지던 SSM 이전 안보다 엄격). 런북 5-9의 확인 명령으로 키 이름 4개를 본다
  - 아무에게나 메일을 보내려면 SES 프로덕션 승인(첫 답변 최대 96시간, [03 계획](03-plan.md)). **11-23 사용자: 샌드박스 유지.** 다른 사람 주소는 SES가 거절(앱 로그 `Email address is not verified`, 예약은 그대로)하므로 다른 테스터는 카카오톡 알림으로만 확인하고, 주소를 하나씩 인증하지 않는다


<a name="adr-072"></a>
## ADR-072 시나리오 A 계정 탈취 탐지 · 자동 대응: 예약 트랜잭션 안에서 판정해 의심 세션의 포인트 사용을 보류하고, 경보는 CloudWatch → Slack (2026-11-23)

- **상황:** v3 대표 시나리오 A는 탈취된 회원 계정의 포인트 사용이다([ADR-058](03-plan.md#adr-058)). 채용 공고 27개를 조사한 결론은 "보완해서 간다"였다. 탐지 · 관제 공고가 공통으로 요구하는 것이 로그 · 탐지 룰 · 자동화 · 사고 대응이고, 수업(4과목 이상탐지 · 5과목 SOAR)도 같은 흐름이다. 그런데 `booking_created` 로그는 예약 커밋 뒤에 남는다. 그래서 로그를 보고 판단하면 첫 거래를 못 막고, 후속 거래도 경보 지연만큼 늦게 막는다. 상세 설계 · 검증 표 · 공고 근거는 [v3-scenario-a.md](v3-scenario-a.md) 1 ~ 3절에 있다.
- **결정:**

  | 항목 | 고른 것 |
  |---|---|
  | 판정 위치 | 포인트를 쓰는 예약 트랜잭션 안, `usePoints` 바로 뒤. 보류도 같은 커밋에 넣는다. 같은 회원의 다음 포인트 사용은 회원 행 잠금(`lockPointsOwner`)에서 기다렸다가 보류를 본다. 그사이 통과 0건이 목표다 |
  | 탐지 조건(임계값 가설) | 새 IP · 새 UA(같은 회원의 최근 30일 세션에 없음), 로그인 후 10분 이내, 사용 전 잔액의 50% 이상 사용. 셋 다 맞아야 한다. 첫 거래는 막지 않는다 |
  | 보류 | 의심 세션의 포인트 사용만 막는다. 검사는 `usePoints()` 맨 앞에서 한다(포인트를 깎는 유일한 함수). 걸리면 403을 주고 트랜잭션을 되돌려 새 예약 · 원장 차감이 남지 않는다. JWT는 폐기하지 않는다 |
  | 재로그인 규칙 | 같은 회원의 다른 세션이 24시간 안에 보류됐고 이 세션도 새 환경이면 보류한다. 다시 로그인해 "첫 거래"를 반복하는 구멍을 막는다(수업의 차단 유효 기간 TTL) |
  | 데이터 | `sessions` 테이블(세션 · 회원 · IP · UA · 시각 · 보류 시각 · 이유). 로그인 · 가입 때 쓴다. **3개월(90일) 뒤 삭제**하고 탐지는 최근 30일만 쓴다. 근거는 국내 서비스 개인정보처리방침의 "통신비밀보호법: 로그인 기록 3개월"과 시행령 제41조 제2항 "3개월 이상"(2008년 조문) |
  | 경보 | 커밋 뒤 `points_hold_applied` 보안 로그를 남긴다. 지표 필터 → CloudWatch 경보 → 기존 SNS → Slack([ADR-071](#adr-071) 경로). 경보는 사람에게 알리는 용도이고, 보류는 경보를 기다리지 않는다 |
  | 운영자 | 확인은 관리자 원장 조회와 Logs Insights로 한다. 복구는 기존 `POST /api/admin/recover`를 쓴다. 오탐이면 새 보류 해제 API로 푼다(영향 확인 → 해제 → 복구 확인 → 임계값 조정 제안) |
  | 보고 | 초동 대응 리포트: 시각표(첫 거래 · 보류 · 경보 · 운영자 확인 · 복구), MTTA · MTTR, 오탐 여부, 규칙 조정 제안. 캡스톤 AI 사건 보고서와 같은 재료를 쓴다 |

- **검토한 대안:**

  | 대안 | 버린 이유 |
  |---|---|
  | 로그 기반(`booking_created` → 지표 → 경보 → Lambda → 보류 API, SOAR 방식) | 경보 지연(분 단위 가설) 동안 후속 거래가 통과한다. Lambda와 관리자 권한도 더 필요하다 |
  | 첫 거래부터 차단 | 여행 중인 정상 회원의 결제가 실패한다. 실무는 추가 인증(step-up)인데 이번 범위 밖이다 |
  | 새 IP 하나로 판단 | 같은 폰으로 여행 중인 회원이 걸린다 |
  | 계정 전체 잠금 | 같은 회원의 정상 세션까지 막혀 원 요청 조건을 어긴다 |
  | JWT 폐기(세션 끊기) | 토큰 차단 목록 인프라가 필요해 보안 강화 단계로 둔다([ADR-060](03-plan.md#adr-060)). 보류는 DB를 보고 판단하므로 토큰이 살아 있어도 효과가 있다 |
  | 접속 기록 30일 보관 | 국내 서비스 관행(로그인 기록 3개월)보다 짧다 |

- **결과 · 받아들인 위험:**
  - 임계값 3개는 가설이다. 정상 대조 사례(여행 · 폰 교체 · 소액 · 평소 세션)가 걸리면 고치고 전 · 후를 기록한다
  - 새 기기 첫날 로그인 직후 큰 금액을 쓰는 정상 회원은 24시간 동안 그 기기에서 포인트를 못 쓴다(결제는 된다). 이 경우 보류 해제 API로 푼다
  - UA는 공격자가 흉내 낼 수 있어 "새 환경" 신호에는 한계가 있다
  - 포인트를 안 쓰는 공격자 예약은 막지 않고 로그로 찾는다(기존 한계)
  - 앱 로그 그룹 보관이 7일이라 90일 원칙과 다르다. 후속 후보로 둔다
  - 2026년 현행 시행령 본문은 확인하지 못했다(2008년 조문과 기업 방침으로 판단). 경보 1개 · 지표 필터 1개 요금은 확인하지 않았다(시연 수준)

<a name="adr-073"></a>
## ADR-073 리전 전환 뒤 도쿄를 서울 설계 수준으로: ① 복구(NAT 2 · ALB · ECS 2 ~ 4) → ② 보강(DB Multi-AZ) 두 단계, 도쿄 장애 경보 추가 (2026-11-24)

- **상황:**
  - 도쿄 루트가 `nat_count = 1` · `db_multi_az = false`로 고정돼 있었고 이유 기록이 없었다([ADR-034](#adr-034)는 서울만 다룸). 장애로 넘어가면 서울을 복구할 때까지 도쿄가 메인인데, NAT · DB가 AZ 한 곳뿐이면 그 AZ가 죽을 때 다른 AZ의 ECS도 바깥 연결(결제 승인 · 카카오 · 금고 · ECR)과 DB를 잃는다. ECS를 AZ 2개에 나눈 효과가 반쯤 사라진다.
  - 도쿄에는 장애 경보가 없었다(SNS 주제가 서울에만, [ADR-071](#adr-071)). 넘어간 뒤 운영 중인 리전에 경보가 없다.
  - 사용자 검토(11-24): 도쿄 NAT를 왜 1개로 두는지, ECS를 1개로 줄이면 어떤지, NAT 1개로 쓰다가 필요하면 늘리면 어떤지 → 아래로 정함.
- **결정:**

  | 항목 | 고른 것 |
  |---|---|
  | 평시(대기) | 그대로: 서울 DB의 읽기 복제본(Single-AZ) + DB 네트워크 7개([ADR-066](#adr-066)). AWS DR 백서의 Pilot Light 정의(*"Resources required to support data replication and backup, such as databases and object storage, are always on"*, 앱 서버는 *"switched off"*)와 같다 |
  | 장애 ① 복구 (RTO 안) | 승격 + NAT 2(AZ마다) · ALB 1 · ECS 2 ~ 4 · VPC Origin · 경보를 apply 한 번에 → 확인 SQL → CloudFront 전환. DB는 아직 Single-AZ |
  | 장애 ② 보강 (RTO 밖) | 손님 쓰기가 도쿄에서 성공한 뒤 `multi_az = true`로 apply해 DB를 Multi-AZ로. RDS 문서도 승격 뒤 선택 단계로 둔다(*"(Optional) Modify the new DB instance to be a Multi-AZ deployment"*) |
  | 도쿄 경보 | bootstrap에 도쿄 SNS 주제를 만들고 같은 Slack 채널 설정에 연결. 도쿄 루트 `alerts = true`(경보 2 · 지표 필터 1). 경보는 같은 리전 주제에만 보낼 수 있다 |
  | 서울 | 그대로(설계 Multi-AZ · NAT 2, 포트폴리오 평소 끔, ADR-034 · ADR-042) |
  | 측정 | 5단계 드릴을 새 조건으로 3회 처음부터 다시 잰다(11-22 3회는 "NAT 1 · 보강 없음" 조건 기록으로 보존). ② 보강 시간과 그동안 손님 쓰기 실패 수를 같이 잰다 |

- **검토한 대안:**

  | 대안 | 버린 이유 |
  |---|---|
  | 도쿄 NAT 1개 유지, 오래 머물면 2개로 | 아끼는 돈이 장애 하루 약 $1.5(서울 기록 단가 NAT + IP $0.064/시간, [03 진행 기록](03-plan.md)). 대가로 장애 대응 중 사람이 판단 · 실행할 단계가 하나 늘고, 늘리는 순간 둘째 AZ의 진행 중 바깥 연결이 끊길 수 있다(가설) |
  | 도쿄 ECS 최소 1개 + 오토스케일링 | 늘어나는 데 약 4분(경보 "1분 × 3번" + 태스크 준비 약 50초, [오토스케일링 실측](experiments/autoscaling/README.md) 합산 추정). 전환 직후 몰림을 1개가 받고, 태스크 하나가 죽으면 새 태스크가 뜰 때까지(약 1분 반) 전체 중단. 아끼는 건 장애 기간 태스크 1개분 |
  | 승격과 Multi-AZ를 apply 한 번에 | 공급자의 처리 순서와 전환 중 중단 여부를 문서로 확인하지 못함 → RTO가 늘거나 apply가 실패할 위험 |
  | 복제본 자체를 상시 Multi-AZ로 | 평시 도쿄 DB 비용 약 2배. MySQL 복제본은 Multi-AZ가 되지만(*"You can create a read replica as a Multi-AZ DB instance"*) 리전 간 복제본에 대한 명시는 찾지 못함 |

- **결과 · 받아들인 위험:**
  - ①과 ② 사이 도쿄 DB는 한 대뿐이다. 그 사이 도쿄 AZ까지 죽으면 DB가 멈춘다(서울 리전 장애와 겹칠 확률은 낮다고 보고 받아들임)
  - 도쿄 ① apply 43 → 48개(NAT · EIP 1쌍 + 경보 2 · 지표 필터 1), destroy 50 → 55개(11-24 빈 도쿄 plan 55 to add로 확인). NAT 2개는 서로 의존이 없어 동시에 만들어지므로 RTO에 거의 영향이 없다고 본다(가설, Terraform 기본 동시 작업 10개). 병목은 그대로 VPC origin(8 ~ 9분)
  - 장애 기간 비용: NAT 1개분($0.064/시간, 서울 단가) + ② 뒤 DB 대기 1대분. 평시 비용은 변화 없음(대기 상태에 NAT · Standby가 없음)
  - Multi-AZ 전환 시간 · 중단 여부는 문서에서 찾지 못해 드릴에서 잰다. Multi-AZ는 쓰기 지연이 늘 수 있다(*"increased write and commit latency"*)
  - 같이 고친 것: 평소 사용자 정책에 지표 필터 권한(`logs:*MetricFilter*`)이 없어 ADR-072 지표 필터 apply가 막힐 상태였다(11-23은 plan만 해서 드러나지 않음). 같은 bootstrap apply로 넣는다(공백 뺀 6,004 → 6,026 / 6,144자)
  - 3단계 성능(k6 3회)은 Single-AZ 조건이었다. Multi-AZ로 1회 비교해 미리 정한 기준 안이면 Single-AZ 기록을 대표값으로 쓴다([3단계 기록](experiments/migration.md#multi-az-조건-비교-1회-2026-11-24-계획))
  - 근거 문서: [RDS 복제본 승격](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_ReadRepl.Promote.html), [RDS Multi-AZ](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/Concepts.MultiAZSingleStandby.html), [MySQL Multi-AZ 읽기 복제본](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_MySQL.Replication.ReadReplicas.MultiAZ.html), [AWS DR 백서](https://docs.aws.amazon.com/whitepapers/latest/disaster-recovery-workloads-on-aws/disaster-recovery-options-in-the-cloud.html), [terraform apply `-parallelism`](https://developer.hashicorp.com/terraform/cli/commands/apply#parallelism-n)

<a name="adr-074"></a>
## ADR-074 DB 크기 · 서버 상한은 실제 손님 부하 시험으로 정한다 (micro · 4대는 1단계 비교용 임시값) (2026-11-25)

- **상황:** RDS `db.t4g.micro`와 서버(태스크) 상한 4대는 1단계 옛 DB 서버(t3.micro)와 같은 급으로 맞춰 "구조만 바꾼 효과"를 비교하려고 정한 가설값이었다(`rds.tf`, [ADR-015](#adr-015) "3단계 부하 뒤 확정"). 3단계에서 태스크 크기만 실측으로 정했고([migration 4절](experiments/migration.md#4-실측-기반-라이트사이징)), DB 크기 · 상한은 확정하지 않았다. 11-24 회차 3,000명 층: 서버 CPU 99%가 먼저 막혔고, DB는 CPU 47% · 연결 40 / 약 60 · 여유 메모리 98MB · 스왑 약 200MB(부하 전부터). 상한 4대가 DB 연결 보호용이라 **DB가 몇 명까지 받는지는 잴 수 없었다**. 측정 중 사용자가 직접 접속하니 첫 화면이 약 1분 걸렸고, k6는 API만 불러 손님 체감을 재지 않았다.
- **결정 (사용자, 2026-11-25):** 고객사 옛 서버 · DB는 운영 중이라 건드리지 않는다. AWS 쪽 DB 크기와 서버 상한은 **실제 손님 행동 부하 시험으로 크기를 바꿔 가며 재고** 목표를 지키는 가장 싼 조합으로 정한다. 순서는 ① 지금 설정(micro · 4대) 한계 → ② DB는 micro 그대로 서버 상한을 올려 **DB 한계** → ③ DB를 키워(small, 2GB) 한계가 얼마나 오르는지. micro · 4대 기록은 "1단계와 같은 급 비교"로 그대로 둔다.
- **근거:** AWS Well-Architected 비용 원칙 COST06-BP01: *"Perform benchmark activities for the workload under different predicted loads and compare the costs."* · *"find the correct size for each resource in the workload, given a specific level of performance."* ([문서](https://docs.aws.amazon.com/wellarchitected/latest/cost-optimization-pillar/cost_type_size_number_resources_cost_modeling.html), 과거 참고용 표시가 있는 페이지). 한계점을 계단으로 찾는 방식은 k6 용어로 breakpoint test(*"Breakpoint testing aims to find system limits."*, [k6](https://grafana.com/docs/k6/latest/testing-guides/test-types/breakpoint-testing/)).
- **정할 것 (Claude 제안, 사용자 확인 대기):**
  - 손님 행동: 방문마다 HTML, 처음 온 손님만 JS · CSS(브라우저 캐시), 로그인은 필요할 때 한 번 뒤 유지, 예약은 방문당 3%(업계 2 ~ 3% 확인, [migration](experiments/migration.md)) + 여정 측정 손님 20명([load/journey.js](../load/journey.js))
  - 판정(손님 기준, 11-25 수정 · 사용자 "3초 · 10초는 너무 길다"): **첫 화면 p95 2.5초 이하**(Google LCP 좋음 기준 *"2.5 seconds or less"*, 75번째 백분위 기준, [web.dev](https://web.dev/articles/lcp). 우리는 더 엄한 95번째지만 화면 그리기는 빠진 HTTP 시간) · **나머지 화면(검색 · 숙소 · 로그인 · 예약 화면 · 예약) 하나마다 p95 1초 이하**(*"1.0 second is about the limit for the user's flow of thought to stay uninterrupted"*, [NN/g](https://www.nngroup.com/articles/response-times-3-important-limits/)) · **예약 성공: 층마다 예약 실패 0건**(부하 손님 + 측정 손님의 예약 요청. 201 생성 · 409 날짜 겹침 거절은 정상 응답, 그 밖의 응답 · 시간 초과가 실패) · **측정 손님 여정(로그인 포함) 실패 0건** · 정합성 검사 겹친 예약 0건을 모두 지키는 맨 위 층. 목표는 AWS 신뢰성 원칙의 온라인 상거래 가용성 99.95%(*"Online commerce, point of sale"*, [AWS](https://docs.aws.amazon.com/wellarchitected/latest/reliability-pillar/availability.html)). 그 표는 "쓸 수 있는 시간" 비율이라 요청 성공 비율로 옮긴 것은 추론이다. 층마다 예약 시도가 2,000건보다 적으면 실패 1건만으로 0.05%를 넘으므로 "0건"으로 판정한다(11-24 회차는 예약 실패 0건, 로그인 실패는 8 ~ 17%). "기다린 시간 합"은 근거 자료가 없어 기준에서 빼고 참고로만 본다. 11-24 회차 로그인 p95가 500명 층에서 이미 2.3초라 이 기준이면 한계가 500명 아래로 나올 수 있다(비밀번호 확인 scrypt가 CPU를 많이 씀)
  - 사용자 직접 확인(11-25 결정): 맨 위 층에서 사용자가 **회원가입부터**(가입 → 자동 로그인 → 검색 → 숙소 → 예약 화면 → 예약) 직접 해 보고 화면마다 걸린 시간을 기록해 측정 손님 값과 대조
  - 로그인 · 가입 비용(11-25 부하 없을 때 1회 실측, 서울 Multi-AZ · 태스크 2개): 가입 0.60초 · 로그인 0.51 ~ 0.55초(3회) · 도시 목록 0.05초. 비밀번호 해시 scrypt N=2^15 · r=8 · p=3은 OWASP가 같은 수준으로 꼽은 최소 설정 5개 중 하나(*"N=2^15 (32 MiB), r=8 (1024 bytes), p=3"*, *"strike a balance between security and performance"*, [OWASP](https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html))라 낮추지 않는다. 로그인 1번에 CPU 약 0.5초를 쓴다고 보면 태스크 4개(2 vCPU)가 초당 약 4번까지라, 11-24 맨 위 층 로그인 초당 약 5.7번이 줄을 섰다(가설). 대책 후보는 로그인 횟수 줄이기(로그인 유지) · 로그인에 CPU 더 주기(②③) · 로그인 요청 수 제한
  - 계단: 500명씩 무너질 때까지(최대 4,000명, 8층 49분). ②는 DB 연결 한도(약 60)를 넘지 않게 서버당 연결 수를 줄여야 해 앱 설정 변경이 같이 필요
  - 쿠폰 스파이크 규모는 이 결과(평소 한계)를 보고 정한다. 그동안 1,000명은 로컬 E-03 비교용 숫자였다
- **받아들인 위험:** 조합마다 측정 시간 · 비용이 늘고 3 ~ 6단계 마감 11-30([ADR-063](03-plan.md#adr-063))과 겹친다. t4g는 CPU 크레딧형이라 오래 몰리면 크레딧이 줄어(11-24 회차 46 → 34) 판정에 크레딧 잔량도 같이 본다.

<a name="adr-075"></a>
## ADR-075 이미지 provenance 증명서를 끄고, 공급망은 태그 불변 · push 스캔 · OIDC로 지킨다 (2026-11-25)

- **상황:** CD는 `docker build`만 썼는데 Docker 기본값으로 provenance 증명서가 붙었다(*"Provenance attestations with the `mode=min` level are added to images by default."*, [Docker](https://docs.docker.com/build/metadata/attestations/)). 우리가 고른 적 없는 값이다(러너 Docker가 언제부터 붙였는지는 확인 못 함). 그래서 push마다 ECR 항목이 3개(커밋 태그가 붙은 OCI 이미지 인덱스 + 태그 없는 이미지 · 증명서)였고, 수명 주기 "최근 10개(태그 무관)"가 11-25 기준 12개 = **배포 4번분(11-22 ~ 11-24)**만 남겨 롤백 범위가 의도한 10번보다 줄었다(정책이 3개를 따로 센 것으로 봄, 가설). 인덱스가 가리키는 이미지는 인덱스보다 먼저 지워지지 않아 이미지가 깨지지는 않는다(*"it cannot be expired or archived without the manifest list being deleted or archived first"*, [ECR](https://docs.aws.amazon.com/AmazonECR/latest/userguide/LifecyclePolicies.html)).
- **결정 (사용자, 2026-11-25):** 앱 저장소 CD를 `docker build --provenance=false`로.
- **근거:** 증명서를 배포에서 검증하지 않아 쓰임이 없다. 공급망 통제는 이미 있다: 태그 불변(IMMUTABLE, [ADR-022](#adr-022)) · push 때 취약점 스캔 · GitHub → AWS OIDC(오래 쓰는 키 없음) · Action 커밋 해시 고정.
- **버린 안:** 켜 두고 수명 주기를 "태그 붙은 것 10개"로(콘솔은 그대로 지저분, bootstrap apply 필요) · 켜 두고 배포 때 서명 · 검증(공급망 다음 단계 후보, 11-30 마감과 겹침).
- **롤백 (사용자 질문 "덮어쓰기 불가인데 수동 롤백 괜찮나"):** 태그 불변은 같은 태그를 **덮어쓰는 것**만 막는다. 롤백은 이미 있는 옛 태그 이미지를 다시 쓰는 것이라 문제없다. 자동: ECS deployment circuit breaker `rollback = true`(새 배포가 실패하면 직전 성공 배포로). 수동: 지금 태스크 정의 개정 번호를 보고 하나 앞 개정으로 서비스를 바꾼다(평소 사용자 권한 `ecs:DescribeServices` · `DescribeTaskDefinition` · `UpdateService`).
  ```bash
  aws ecs describe-services --cluster hotel-booking-aws-v2 --services app --region ap-northeast-2 --query 'services[0].taskDefinition' --output text   # …:N
  aws ecs describe-task-definition --task-definition hotel-booking-aws-v2-app:<N-1> --region ap-northeast-2 --query 'taskDefinition.containerDefinitions[0].image' --output text   # 되돌릴 이미지 확인
  aws ecs update-service --cluster hotel-booking-aws-v2 --service app --task-definition hotel-booking-aws-v2-app:<N-1> --region ap-northeast-2
  ```
  - 같은 커밋을 CD로 다시 돌리면 태그가 이미 있어 빌드를 건너뛰고 배포만 한다. 남아 있는 옛 이미지(인덱스 형식)도 그대로 배포된다.
- **배포는 됐는데 앱 코드에 버그가 있을 때(사용자 질문, 11-25):** health는 정상이라 자동 롤백이 안 걸린다. 개발자는 AWS 권한 없이 GitHub에서 **직전 정상 배포의 CI 실행을 Re-run**하면 된다. 다시 실행은 그때의 커밋으로 돈다(*"the same `GITHUB_SHA` (commit SHA) and `GITHUB_REF`"*, 처음 실행 뒤 30일 안 · 50번까지, [GitHub](https://docs.github.com/en/actions/how-tos/manage-workflow-runs/re-run-workflows-and-jobs)) → 태그가 있어 빌드 없이 옛 이미지로 배포(테스트는 다시 돎). 더 급하면 운영자가 위 `update-service`(빌드 · 테스트 없이 바로). 그 뒤 개발자가 `git revert`로 main을 고친다: 되돌린 커밋은 새 해시라 새 태그로 올라가 태그 불변과 부딪히지 않고, 안 고치면 다음 push가 버그를 다시 배포한다
  - 한계: 되돌릴 이미지가 수명 주기로 지워졌으면 못 돌린다(10번분). 앱만 되돌리고 DB 스키마는 되돌리지 않으므로, 스키마가 바뀐 배포는 옛 앱과 맞는지 먼저 본다(추론).
- **확인할 것:** 다음 push 뒤 ECR에 항목이 1개만 생기는지.

<a name="adr-076"></a>
## ADR-076 운영 · 관제 그룹을 따로 두고 "보는 권한"을 준다: 평소 사용자(운영자)는 운영 그룹 + 관제 그룹 (2026-11-25)

- **상황:** 평소 사용자 정책([ADR-038](#adr-038))은 "Terraform apply에 필요한 권한"만 모아 만들었다(크기 한도 6,144자, v2 정책 6,026자). 그래서 운영자가 **지표(GetMetricData) · 로그 읽기 · ECR 콘솔 목록 · 스캔 결과 · 태스크 목록/상세 · RDS 이벤트 · SNS 주제 · WAF 차단 샘플 · CloudTrail · GuardDuty/Security Hub 결과 · AWS Health**를 볼 수 없었다. 11-24 ~ 25에 Claude도 SNS 주제 조회 · DB 스왑 지표 조회가 막혀 관리자 세션으로 우회했다(평소 일에 가장 높은 권한을 쓴 셈). 사용자가 콘솔에서 ECR을 못 보는 것을 보고 지적했다.
- **결정 (사용자, 2026-11-25):** 관제 그룹 `hotel-booking-aws-v2-monitoring`을 만들고 읽기 전용 정책 `hotel-booking-aws-v2-monitoring-read`([infra/iam/v2-monitoring-policy.json](../infra/iam/v2-monitoring-policy.json))를 붙인다. 운영자 vundle34는 운영 그룹(`normal-user-group`, 바꾸는 권한)과 관제 그룹(보는 권한)에 모두 속한다. 관제만 하는 사람은 관제 그룹에만 넣는다. bootstrap이 관리한다([iam.tf](../infra/bootstrap/iam.tf), 소속은 다른 그룹을 건드리지 않는 `aws_iam_user_group_membership`).
- **범위:** 서울 · 도쿄, CloudFront · WAF · 지표처럼 us-east-1에 있는 것만 us-east-1. 읽기(Describe · List · Get)만이고 바꾸는 작업은 없다. 비용(Cost Explorer)은 관제가 아니라 뺐다. Access Analyzer 정책 검사 지적 0건(11-25), 크기 3,282자.
- **받아들인 위험:** 로그 읽기는 민감하다. 앱 로그에 개인정보가 찍히면 관제 그룹 모두가 본다(앱은 비밀번호 · SQL을 찍지 않게 해 둠, 이메일 등은 따로 확인할 일). 리소스를 우리 것으로 좁히지 않고 리전으로만 좁혔다(이 계정은 이 프로젝트 전용이라 실질 범위는 같다).
- **apply 주의 (11-25 발견):** 집 PC의 bootstrap `terraform.tfvars`가 11-22 판이라 plan이 Slack 경보 연결 · SES 수신자를 지우려 했다(4 to add, 1 to change, 5 to destroy). `scripts/preflight.sh`가 이제 `.example`에 주석 없이 적힌 줄이 이 PC에 있는지 본다. 기대 plan: **4 to add, 0 to change, 0 to destroy**(정책 · 그룹 · 연결 · 소속).

<a name="adr-077"></a>
## ADR-077 관리자 역할 전환은 사람(vundle34)에게만: 신뢰 정책 주체를 사용자로, 전환 권한을 그룹에서 개인으로 (2026-11-25)

- **상황:** `Administrator-Role`(관리자, [ADR-018](#adr-018))의 신뢰 정책 주체가 계정 전체(`…:root`) + MFA였고, 전환 권한(`sts:AssumeRole`)은 운영 그룹 `normal-user-group`의 인라인 정책 `AssumeAdminRolePolicy`에 있었다. 계정 주체는 *"This delegates authority to the account."*라 **운영 그룹에 들어오는 사람은 누구나 관리자로 전환**할 수 있었다(지금은 vundle34 한 명). 사용자 요청: "같은 운영 그룹 안에서도 vundle34만 관리자로 바꾸게".
- **결정 (사용자, 2026-11-25, 사용자 실행 · 집 PC):** ① 신뢰 정책 주체를 `arn:aws:iam::<계정>:user/vundle34`로(MFA 조건 유지, 01:41:21) ② 같은 내용의 전환 권한을 vundle34 개인 인라인 정책으로(01:40:52) ③ 콘솔에서 전환 확인 뒤 그룹 인라인 정책 삭제(01:4x). 그룹은 직무 권한만, 관리자 전환은 사람 단위로 지정한다.
- **근거:** *"Principals must always name specific users."* ([IAM 주체](https://docs.aws.amazon.com/IAM/latest/UserGuide/reference_policies_elements_principal.html)). 두 층(역할 쪽 신뢰 · 사람 쪽 권한) 모두 vundle34만 허용해, 어느 한쪽이 실수로 넓어져도 다른 쪽이 막는다.
- **받아들인 위험 · 주의:** vundle34를 지우고 같은 이름으로 다시 만들면 신뢰 정책이 맞지 않는다(*"The policy no longer applies, even if you recreate the user."*) → 신뢰 정책을 다시 저장. 신뢰 정책을 잘못 바꾸면 관리자 전환이 막히므로 복구 수단은 루트 계정(MFA). 관리자 역할 · 이 두 정책은 처음부터 Terraform 밖이라 손으로 바꾸고 여기와 백업(집 PC `~/iam-backup-20261125/`)으로 남긴다.

<a name="adr-078"></a>
## ADR-078 앱 서버 최대 8대 · 서버당 DB 연결 5 + 1 · 늘리기는 CPU + 요청 수 기준 (2026-11-25)

- **상황:** 최대 4대 · 연결 10 + 2 · CPU 평균 60% 기준은 1단계 비교용 가설값이었다([ADR-015](#adr-015), [ADR-074](#adr-074)). 11-25 실제 손님 행동 시험([migration 2절](experiments/migration.md)): ① 최대 4대에서 서버 부족, ② 8대 고정 · 연결 5 + 1에서 DB micro가 6,000명까지(RDS CPU 91%) 버팀, 늘리기 A(CPU 기준만)는 32분에 6대에서 멈췄고 B(+ 요청 수 기준 1분 4,800건)는 19분에 8대 · 3,000명부터 8대 고정과 같은 응답.
- **결정 (사용자, 2026-11-25):** 서울 · 도쿄 공용 모듈 기본값을 최대 8대(`app_max_tasks`), 서버당 DB 연결 [5, 1](`db_pool_size`, 8 × 6 = 48 / 약 60), 늘리기는 CPU 평균 60%에 **요청 수 기준을 더함**(`app_requests_target = 4800`, 둘 중 하나라도 늘리자면 늘리고 둘 다 줄이자일 때만 줄임 — AWS 규칙). CPU 기준을 빼지 않는 이유: 로그인처럼 CPU를 많이 쓰는 요청이 몰리면 요청 수로는 놓친다.
- **결과 · 주의:** 도쿄도 같은 모듈이라 장애 때 같은 구성(드릴 도쿄 apply 49개 · destroy 56개로 바뀜). 최소 대수 · 목표 추적 범위는 Terraform이 되돌리지 않게 막혀 있어(`ignore_changes`), 이미 떠 있는 서울에는 11-25 명령(최소 2 · 최대 8)으로 넣었고 새로 만들 때부터 코드 값이 들어간다. 1,000 ~ 2,000명은 첫 늘림 동안 여전히 느려 최소 3대 · 목표값 낮추기가 다음 후보(비용 ↔ 응답). 목표값 4,800은 ② 데이터에서 정한 가설값.

<a name="adr-079"></a>
## ADR-079 Slack 알림은 DR 판단 알림 하나: 서울 밖 Route 53 상태 검사 → us-east-1 경보, v3 경보(서버 수 · 포인트 보류)는 꺼 둠 (2026-11-25)

- **상황:** Slack 경로([ADR-071](#adr-071))와 경보 2개(정상 서버 2개 미만 · 포인트 보류 [ADR-072](#adr-072))는 v3 첫 주에 만들었는데 v3는 미뤘다. 사용자 질문(11-25): "장애 알림이 울리면 담당자가 서울에서 이어갈 수 없다고 판단해 DR로 수동 전환하는 게 실무에 맞나?" 확인 결과 [ADR-012](#adr-012) · [ADR-066](#adr-066)(감지 · 알림은 자동, 결정은 사람, 실행은 `drill/region.sh` = 도쿄 apply + global apply)과 같다:
  - *"Automatically initiated failover based on health checks or alarms should be used with caution. … Manually initiated failover is therefore often used. In this case, you should still automate the steps for failover, so that the manual initiation is like the push of a button."* ([AWS DR 백서](https://docs.aws.amazon.com/whitepapers/latest/disaster-recovery-workloads-on-aws/disaster-recovery-options-in-the-cloud.html))
  - *"The failover action itself should be 100 percent automated, but the decision to activate the failover should be made by humans—usually a small number of predetermined individuals in the organization."* ([AWS Multi-Region 기본 원칙 4](https://docs.aws.amazon.com/prescriptive-guidance/latest/aws-multi-region-fundamentals/fundamental-4.html))

  빠진 것 세 가지: ① 경보가 서울 안에 있다 — *"if there is a problem in the primary Region, the observability in the primary could be impaired"*, 대기 리전에서 상태 검사 · canary로 *"an outside view of the health of the primary Region"*(같은 문서 4.c) ② 서버가 0대면 `HealthyHostCount` 값이 없어 경보가 판단 보류(ADR-071 위험) ③ 선언 기준이 없다 — *"the criteria for a failover need to be clearly defined"*(같은 문서 4.d), ADR-012의 "5단계에서 정한다"는 정해지지 않았다.
- **결정 (사용자, 2026-11-25):**

  | 항목 | 고른 것 |
  |---|---|
  | DR 판단 알림 | `global/dr-alert.tf`: Route 53 상태 검사 `dr_check`(HTTPS `hotel.vundle34.cloud/api/health/deep`, 30초, 3번 연속 실패, 전 세계 검사기. 2초 안에 2xx · 3xx가 아니면 실패, 정상이라고 답한 검사기가 18% 이하면 비정상 — [Route 53 문서](https://docs.aws.amazon.com/Route53/latest/DeveloperGuide/dns-failover-determining-health-of-endpoints.html)) → 경보 `dr-alert`(`HealthCheckStatus` 최솟값 < 1, 1분 × 3번, us-east-1: Route 53 지표는 그 리전에서만 보임 [문서](https://docs.aws.amazon.com/Route53/latest/DeveloperGuide/monitoring-health-checks.html)) → SNS `-dr-alert`(bootstrap, us-east-1) → 같은 Slack 채널. 회복 알림도 보냄(서울 복구 · 도쿄 전환 끝). `deep`이라 서울 RDS 장애도 잡는다. global과 같이 만들고 지움 |
  | v3 경보 | **정상 서버 2개 미만(`app-unhealthy`)은 코드까지 지움**(사용자: "2개 미만이어도 AZ 장애라고 확신할 수 없으니 지우자", 아래 대안 1행). 포인트 보류(경보 + 지표 필터)는 모듈 변수 `v3_alarms`(옛 이름 `alerts`: 알림 전체처럼 읽혀 사용자 요청으로 바꿈, 기본 false)로 서울 · 도쿄 모두 꺼 둠. 코드와 서울 · 도쿄 주제는 v3 때 한 줄로 다시 켜도록 남김. `HealthyHostCount`는 CloudWatch · Grafana 대시보드에 그대로 |
  | 매일 순서 | seoul → **CD** → global. migrate 전에는 `deep`이 500이라 거꾸로면 매일 거짓 알림. CD는 서울 ECS 안에서 끝나 공개 주소가 필요 없다(cd.yml) |
  | 권한 | edge 정책에 상태 검사 만들기(`*`) · 조회 · 바꾸기 · 지우기 · 태그(`healthcheck/*`) 2문장(공백 뺀 2,455 → 2,752 / 6,144자). us-east-1 경보는 v2 정책 `AppAutoScaling` 문장(경보 권한 Resource `*`)으로 됨 |
  | 채널 | 지금 켜진 알림이 하나라 채널 하나(Slack에서 이름만 `#dr-alert`로 바꾸면 ID 그대로). 채널은 "누가 · 얼마나 급하게 움직이나"로 나눈다: v3 때 포인트 보류(보안 대응)는 따로 채널. 주제가 용도별로 나뉘어 있어 Slack 채널 연결 하나만 더하면 된다 |

- **근거 (알림 원칙):** *"Every page should be actionable."*, *"It focuses primarily on symptoms for paging, reserving cause-oriented heuristics to serve as aids to debugging problems."* ([Google SRE 6장](https://sre.google/sre-book/monitoring-distributed-systems/)). 손님이 못 쓰는 증상(바깥 검사)으로 알리고, 서버 수 같은 원인 지표는 대시보드에서 본다.
- **검토한 대안:**

  | 대안 | 버린 이유 |
  |---|---|
  | 정상 서버 2개 미만 경보 유지 ("울리면 AZ 문제" 아닌가, 사용자 질문) | AZ가 아니어도 울리고(서버 한 대 반복 실패 · 배포 실패), AZ 문제여도 서버가 늘어난 때(최대 8, [ADR-078](#adr-078)) 하나가 빠지면 4대가 남아 안 울린다. 11-21 AZ 차단 실측에서 AZ별 정상 수가 ALB 노드마다 0 ~ 1로 흔들리고 API는 내내 2([faults](experiments/faults.md)) → AZ 판단 신호로 약함. AZ 알림은 AZ별 요청 수 · 5xx 경보로 v3 임계값 작업에서(zonal shift 판단, [ADR-067](#adr-067)) |
  | 서울 안 경보만으로 DR 판단 | 위 ①: 서울 리전 장애 때 같이 멈출 수 있다 |
  | 자동 리전 전환 | ADR-012 · 066 그대로(오탐 · 되돌릴 수 없는 승격 · 데이터 분기) |
  | 알림마다 채널 지금 나누기 | 켜진 알림이 하나라 나눌 것이 없다. v3 때 |

- **결과 · 주의:**
  - 알림까지 약 4 ~ 5분(검사 30초 × 3 + 경보 1분 × 3, 가설). 리전 드릴 때 "장애 선언 ↔ Slack 알림" 시각을 같이 잰다
  - **선언 기준 (사용자, 2026-11-28):** 리전 전환은 되돌릴 수 없는 큰 결정이라 "서울 한 부분의 고장"이 아니라 **영향이 서울 리전 단위이고 서울 안에서 회복될 전망이 없을 때만** 선언한다(사용자: "서울 리전 전체에 문제가 있다고 판단될 정도가 돼야 넘어간다. 수동 전환으로 한 이유도 그것"). ECS 0대처럼 서울 안에서 고칠 수 있는 장애는 일반 장애 대응(재배포 · 서버 늘리기)이 먼저다. 선언 = 아래 1 + 2 + 3 중 하나 이상:
    1. DR 판단 알림 ALARM
    2. 알림 뒤 10분 안에 회복 안 됨 (11-28 실측으로 장애 시작 → 복구 ≈ 감지 6분 11초 + 판단 최대 10분 + 복구 12분 37초 ≈ 29분, [ADR-082](#adr-082))
    3. 리전 단위 신호: 서울 안 복구 시도 실패 또는 서울 콘솔 · API 무응답 / AWS Health Dashboard의 서울 리전 이벤트 / 여러 서비스(ECS · RDS · ALB) 동시 이상
  - 드릴의 서울 ECS 0대는 "서울이 손님을 못 받는 상태"를 만드는 장치이고 위 3번은 가정한다(장애 = 선언 = t0, 11-22와 같은 정의). 판단 연습은 상황 카드로 하는 탁상 훈련으로 따로. 보고서는 "실제 장애 예상 = 감지(알림 이력 실측) + 판단(최대 10분) + 복구(실측)"로 나눠 적는다
  - 부하 시험 중 `deep`이 2초를 넘으면 실패로 센다 → 극한 부하에선 울릴 수 있다(손님도 못 쓰는 상태라 맞는 신호, DR은 아님 — 판단은 사람). 매시 정각 약 13초 정지는 90초 기준에 못 미쳐 안 울림
  - **확인 (11-25 집 PC):** global apply 22:56:58 → 22:58:57 경보가 데이터 부족 → OK, 그 순간 dr-alert 주제 전송 성공 → Slack에 OK 알림 도착(사용자 확인). 매일 올린 직후 OK 한 번 = "오늘 감시 켜짐" 확인으로 쓴다. 전 세계 검사기 16곳 모두 HTTP 200. 평소 사용자에겐 검사 결과 조회(`GetHealthCheckStatus`) 권한이 없어 관리자로 봄(Terraform엔 불필요해 안 넣음)
  - 도쿄 전환 뒤에도 같은 주소라 도쿄를 본다. 서울 · 도쿄 주제와 `region.sh`의 도쿄 주제 확인은 v3용으로 그대로
  - 개수: 서울 51(Multi-AZ 53) · 도쿄 드릴 apply 46 · destroy 53 · global 15(WAF 예외 날 16) · bootstrap 1 추가 · 2 변경(주제 · Slack 연결 · edge 정책)
  - 비용: 상태 검사 기본 $0.75 + HTTPS $2/월(AWS 밖 엔드포인트 기준 최대 $2.75, 일할, [요금](https://aws.amazon.com/route53/pricing/)), global이 떠 있는 시간만. CloudFront가 무료 "AWS 엔드포인트"로 잡히는지는 미확인. 경보 1개 요금은 확인 안 함

## ADR-080 쿠폰 쏠림: 발급은 이벤트 때만 켜는 쿠폰 서버로 분리, 수량은 ElastiCache Serverless for Valkey 번호표 (2026-11-26)

- **상황:** 3,000명 · 100장 쿠폰 오픈([실험 기록](experiments/migration.md) 해결 (가) ~ 회차 8)
  - ① 탈락자 약 2,900명이 쿠폰 한 행 앞에 줄 → 503 847 ~ 1,217(회차 1 · 3) → 앱 "소진 기억"으로 0(회차 4 · 5)
  - ② 쏠림 중 조회 p95 2.2초: 같은 앱 서버에서 발급과 부딪힘 → 쿠폰 서버 분리로 0.9초(회차 6 · 7, ALB 로그로 앱 · ALB 구간 확인)
  - ③ 회차 8: 당첨자 100명이 쿠폰 행 하나를 한 명씩 거쳐 소진 T+3.71초 → 기다리던 탈락자 133명이 DB 3초 상한(503). 쿠폰 서버를 늘려도 행은 한 줄(100장 소진: 2대 4.86초 · 4대 3.17 ~ 3.71초 · 약 4 ~ 5대 2.58초) → **100장이 이미 한계 위**
- **결정 (사용자, 2026-11-26):**
  1. **쿠폰 서버:** 쿠폰 받기(`/api/coupons/*/claim`)만 ALB 경로 규칙으로 쿠폰 전용 ECS 서비스에 보냄(격벽). 평소 0대 · 규칙 없음(비용 0), 고객사가 알려 준 이벤트 때만 켬(`coupon_service`) — MSP가 이벤트 일정에 맞춰 미리 켜고 끄는 절차(런북). 켤 때 대상 그룹(리스너 기본 동작 가중치 0) → 서버(정상까지 대기) → 규칙, 끌 때 규칙 → 서버(0.2초 측정 503 0). 쏠림 2 ~ 3초엔 자동 확장이 못 늘려 대수 고정(`coupon_tasks`, 3,000명은 4). 이벤트 때 일반 서버 최대 4(`scale_events.max`) → DB 연결 4 × 6 + 4 × 6 = 48 / 약 60
  2. **수량:** ElastiCache Serverless for Valkey의 번호표(원자적 INCR, 첫 요청 때 DB 발급 수로 시작). 번호 > 수량이면 도착 즉시 409, 당첨자는 받은 기록만 넣고 발급 수는 따로 1 올림(쿠폰 행 잠금을 아주 짧게). Valkey가 없거나 답하지 않으면 예전 DB 경로(쿠폰 행 조건부 UPDATE)로 지킴. **스위치 없이 서울 스택과 같이 올리고 내림**, 도쿄(DR)는 꺼서 DB 경로 → 2026-11-28 도쿄도 켬([ADR-081](#adr-081))
- **왜 ElastiCache(Valkey Serverless)인가:**
  - 여러 쿠폰 서버가 **함께 보는 원자적 카운터**가 필요함. 서버 메모리("소진 기억")는 서버마다 따로라 소진 전 탈락자를 못 가리고, DB의 쿠폰 행은 그 카운터 자체가 병목
  - **Valkey:** Redis 명령 호환, 노드형 시간당 약 20% 저렴, Serverless 저장 최소 과금 100MB(Redis OSS는 1GB) ([ElastiCache 요금](https://aws.amazon.com/elasticache/pricing/), [FAQ](https://aws.amazon.com/elasticache/faqs/))
  - **Serverless:** 여러 AZ에 자동 저장 · 가용성 SLA 99.99%(설정 없음, [배포 방식 문서](https://docs.aws.amazon.com/AmazonElastiCache/latest/dg/WhatIs.deployment.html)), 크기 계획 없음, 쓴 만큼(저장 GB-시간 + ECPU, 명령 최소 요금 없음). 시험 때만 켜는 우리 사용에서 노드형(cache.t4g.micro 서울 시간당 약 $0.0192, 제3자 자료)보다 쌈(AWS 예시 단가로 저장 최소 100MB면 시간당 약 $0.0084, **서울 단가 미확인**)
  - 항상 클러스터 모드 · TLS 필수라 앱은 `rediss://` + 클러스터 클라이언트(ioredis `Redis.Cluster`)로 붙음
  - 실무 근거: 예정된 쏠림은 미리 늘려 둠([Games Lens GAMEOPS03-BP05](https://docs.aws.amazon.com/wellarchitected/latest/games-industry-lens/gameops03-bp05.html), [AWS Countdown(옛 IEM)](https://aws.amazon.com/premiumsupport/programs/iem/)) — 쿠폰 서버 켜기가 이것. 캐시는 서비스 구조의 일부라 상시(이벤트마다 만들고 지우지 않음)
- **다른 안:**
  - 쿠폰 서버만 늘리기: 쿠폰 행이 한 줄이라 소진 시각이 크게 안 당겨짐(위 숫자)
  - 쿠폰 받기의 대기 상한만 3 → 5초: 503은 없어지지만 탈락자가 소진을 4초 가까이 뒤에 들음, 수량을 늘리면 다시 넘침
  - 노드형 ElastiCache: 상시 비용 · 크기 · 복제본을 직접 정해야 함
- **결과 · 주의:**
  - 권한: 평소 사용자 edge 정책에 우리 캐시 이름의 ElastiCache 서버리스 권한 + ElastiCache 전용 VPC 연결점 만들기(AWS 관리형 AmazonElastiCacheFullAccess의 조건을 그대로 좁힘), bootstrap에 ElastiCache 서비스 연결 역할. bootstrap 21:50:37 ~ 21:50:43, 서울 Valkey 생성 21:51:23 ~ 21:52:39(캐시 1분 11초)
  - Valkey와 DB 숫자가 어긋날 수 있는 곳: 번호표를 받고 받은 기록 INSERT가 실패(반납함) · 쿠폰 연결을 기다리다 시간 초과(반납함) · 3초 상한 뒤 이미 보낸 COMMIT(못 막음, 원래 있던 한계). 회차마다 확인 SQL로 발급 수 · 받은 기록을 대조
  - 효과는 회차 9로 확인([실험 기록](experiments/migration.md)). 남은 것: CloudFront 엣지 구간 지연(회차별로 0.4 ~ 1.5초 흔들림), 대시보드에 쿠폰 서버 · Valkey 추가, 이벤트 켜고 끄기 자동화

<a name="adr-081"></a>
## ADR-081 전환 뒤 도쿄는 서울과 같은 구성으로 복구: Valkey 상시 생성, 쿠폰 서버 · 이벤트 늘림은 서울과 같은 스위치 (2026-11-28)

- **상황:** ADR-080은 도쿄(DR)에서 Valkey를 꺼 DB 경로로 두었다. 그러면 DR 중 쿠폰 이벤트는 회차 8 수준(100장에서 503 가능)이고, 도쿄 루트에는 쿠폰 서버 · 이벤트 늘림 스위치도 없었다. 사용자(11-28): "도쿄도 서울처럼 아키텍처를 똑같이 하고 쿠폰도 대비하자. 서울처럼 똑같이 복구하는 게 맞지 않나?"
- **결정 (사용자, 2026-11-28):**

  | 항목 | 고른 것 |
  |---|---|
  | Valkey | 도쿄 `valkey` 기본 true. 장애 ① apply에서 같이 만듦(캐시 · 보안 그룹 · 접근 규칙 +3 → 도쿄 ① 49 · 1 · 0, 빈 도쿄 plan 56). 번호표는 첫 요청 때 DB 발급 수로 시작하므로(ADR-080) 승격한 DB의 쿠폰 데이터와 맞음 |
  | 쿠폰 서버 · 이벤트 늘림 | 도쿄 루트에 서울과 같은 `coupon_service` · `coupon_tasks` · `scale_events`. 평소 꺼 둠, DR 중 고객사 이벤트가 있으면 서울 런북 순서 그대로 켬 |
  | 서울과 일부러 다르게 두는 것 | DB Multi-AZ는 손님을 받은 뒤 ② 보강(ADR-073, 승격과 한 apply에서 전환 순서 · 중단 여부 미확인), 시연 계정(`demo_accounts`: migrate 태스크용, DB가 복제돼 불필요), ALB 접근 로그(버킷이 서울에만, 진단 날만 쓰는 스위치) |
  | 평시(대기) | 그대로 Pilot Light: DB 복제본 + 네트워크 7개만(ADR-066). "같은 구성"은 전환한 뒤의 모습이고, 평시에 다 띄우면 Warm Standby(상시 비용) |

- **이유:** 서울 · 도쿄가 같은 모듈(`modules/regional`)이라 다른 점은 루트의 스위치뿐이다. 장애 기간에 손님이 보는 서비스 수준을 서울과 같게 하는 게 ADR-073의 원칙("전환하면 도쿄가 메인이라 서울 설계와 같게")과 맞고, 다른 점이 적을수록 DR 때 "서울에서는 됐는데 도쿄에서는 안 되는" 일이 줄어든다.
- **받아들인 위험 · 비용:** Valkey 생성이 실패하면 장애 ① apply가 멈춤(11-28 드릴 1회차에서 확인). 생성 시간(서울 1분 11초)은 VPC origin(8 ~ 9분) 옆에서 돌아 RTO에 거의 영향 없다고 봄(가설, 드릴로 확인). 비용은 장애 기간 동안만 Serverless 사용량.

<a name="adr-082"></a>
## ADR-082 리전 복구 목표를 RTO 15분(장애 선언 → 손님 복구)으로 강화, 11-28 최종 조건 3회로 충족 (2026-11-28)

- **상황:** ADR-066의 리전 RTO 30분은 Pilot Light 첫 드릴 전 잠정값이었다. 11-22 3회 중앙 12분 28초 뒤 포트폴리오에는 "최종 재검증의 개선 목표 RTO 15분 이내"로 적어 두었고(측정 전), 11-28 최종 조건(NAT 2 · Multi-AZ 보강 · DR 알림 · 도쿄 Valkey, [ADR-073](#adr-073) · [ADR-079](#adr-079) · [ADR-081](#adr-081)) 3회를 잼.
- **결정 (사용자, 2026-11-28):** 리전 **목표 RTO 15분 · RPO 1분**. RTO는 지금까지와 같은 정의 = **장애 선언 → 손님 쓰기가 도쿄에서 성공**(측정기 원본).
- **결과:** 3회 모두 충족 — RTO 801.9 · 746.6 · 756.9초(중앙 12분 37초, 최대 13분 22초), 선언 때 `ReplicaLag` 0.0초 3회, 체크섬 13개 표 일치 · 중복 0([5단계 기록](experiments/region-drill.md)).
- **같이 적는 것 · 받아들인 위험:**
  - AWS 정의의 RTO는 *"between the interruption of service and restoration of service"*([AWS DR 백서](https://docs.aws.amazon.com/whitepapers/latest/disaster-recovery-workloads-on-aws/business-continuity-plan-bcp.html))로 장애 시작부터다. 그 기준 예상은 감지 6분 11초(실측) + 판단 최대 10분(ADR-079 선언 기준) + 복구 12분 37초 ≈ **약 29분**. 15분은 "선언부터"라는 기준점을 항상 같이 쓴다
  - 여유가 작다: 최대 회차 13분 22초 → 1분 38초. 가장 긴 길인 VPC origin 생성이 8분 17초 ~ 9분 12초로 흔들림
  - **RPO 실측 (11-29, 1회):** 도쿄 복제를 멈춰 "서울 DB가 죽은 순간"을 만들고 서울 서브넷 6개 차단 + 부하 1,000명 → 실제 유실 1건(죽기 약 1초 전 예약), RTO 13분 36초. 목표 RPO 1분 충족([5단계 기록](experiments/region-drill.md))
  - 장애 시작부터도 15분 안을 노리려면 다음 후보: ① VPC origin과 그 대상 ALB를 standby에 미리(복구 약 5분대 가설, ALB 상시 비용) ② 경보 조건 단축(1분 × 2 등, 거짓 알림 증가) ③ 판단 시간 단축(선언 기준 조정)

