# Rootian HR Backend

사내 인사관리 시스템 백엔드. 200명 규모, 단일 회사(멀티테넌시 없음).

---

## 기술 스택

- 언어/프레임워크: Java 17, Spring Boot 3.3.x
- 빌드: Maven 3.9.x
- DB: PostgreSQL 15 + MyBatis 3.5.x
- 인증: Spring Security + JWT
- 마이그레이션: Flyway
- 문서: SpringDoc OpenAPI (Swagger)
- 테스트: JUnit 5 + Mockito + Testcontainers
- 유틸: Lombok, BCrypt

---

## 자주 쓰는 명령어

```bash
./mvnw spring-boot:run           # 개발 서버 실행
./mvnw test                      # 전체 테스트
./mvnw test -Dtest=XxxTest       # 특정 테스트
./mvnw clean package             # 빌드
./mvnw clean package -DskipTests # 테스트 제외 빌드
```

---

## 프로젝트 구조

```
src/main/
├── java/co/rootian/hr/
│   ├── common/          공통 (응답, 예외, 보안, 유틸)
│   ├── config/          설정 (MyBatis, Swagger, CORS)
│   └── domain/          도메인별 모듈
│       └── {도메인}/
│           ├── controller/
│           ├── service/
│           ├── mapper/   (MyBatis Interface)
│           ├── param/    (API 요청/응답)
│           └── vo/       (DB 매핑 객체)
└── resources/
    ├── sql/             MyBatis XML (도메인별 폴더)
    └── db/migration/    Flyway SQL
```

---

## 핵심 규칙

### DB & MyBatis

| 규칙 | 설명 |
|------|------|
| 논리적 FK만 | 물리적 FOREIGN KEY 제약 금지 |
| Soft delete | `use_yn = 'N'` 업데이트 (hard delete 금지) |
| XML 매퍼 필수 | `@Select` 등 어노테이션 SQL 금지 |
| `#{}` 바인딩 | SQL Injection 방지 (`${}` 는 동적 컬럼명 한정) |
| 자동 매핑 | `snake_case` ↔ `camelCase` (MyBatis 설정) |

### 비즈니스

| 규칙 | 설명 |
|------|------|
| 연차는 시간 단위 | DB 저장은 hour, 화면은 `full_day_hours`로 일수 변환 |
| "예정"은 동적 계산 | DB에 저장 X, `start_date` vs 오늘로 판단 |
| 연차 신청 = 트랜잭션 | request + balance + history + notification 원자적 처리 |
| JWT 만료 | Access 1h / Refresh 30d(keep_login) or 1d |

### 공통 컬럼

모든 테이블에 `use_yn`, `i_user`, `i_date`, `u_user`, `u_date` 필수.

예외 (공통 컬럼 없음): `dat_user_session`, `dat_notification`, `his_leave_balance`

---

## 네이밍 컨벤션

| 대상 | 규칙 | 예시 |
|------|------|------|
| 패키지 | 소문자 | `co.rootian.hr.domain.leave` |
| 클래스 | PascalCase | `LeaveRequestService` |
| 메서드/변수 | camelCase | `findByUserSeq` |
| DB 컬럼 | snake_case | `user_seq` |
| VO 필드 | camelCase (자동 매핑) | `userSeq` |
| API URL | kebab-case | `/api/leave-requests` |
| JSON 필드 | camelCase | `requestSeq` |

---

## 레이어별 역할

```
Controller  ->  HTTP 요청/응답만 (5줄 이내)
    v
Service     ->  비즈니스 로직 + @Transactional
    v
Mapper      ->  DB 접근 (XML 쿼리 호출)
    v
VO          ->  DB row 매핑 객체
```

DTO: Controller ↔ Service 데이터 전달 (VO 직접 노출 금지)

---

## 절대 금지

- MyBatis 어노테이션 SQL (`@Select`, `@Insert` 등)
- `${}` 파라미터 바인딩 (동적 컬럼명 제외)
- Hard DELETE 쿼리
- 물리적 FK 제약
- VO를 Controller 응답에 직접 노출
- Entity/VO에 `@Setter` 남발 (비즈니스 메서드 우선)
- `System.out.println` (Logger 사용)
- `SELECT *` (컬럼 명시)
- 비밀번호 로그/응답 노출
- Flyway 기존 마이그레이션 파일 수정 (신규만 추가)

---

## 참고 문서

- DB 스키마: `@docs/database-schema.sql`
- API 명세: `@docs/api-spec.md`
- 비즈니스 로직: `@docs/business-logic.md`
- 권한 매트릭스: `@docs/permissions.md`
- 에러 코드: `@docs/error-codes.md`
- 상세 컨벤션: `@docs/conventions.md`

---

## 진행 상태

- [x] Phase 1: 프로젝트 기반 (초기 세팅, 공통 모듈)
- [ ] Phase 2: 인증/권한 (로그인, JWT, 내 정보)
- [ ] Phase 3: 마스터 관리 (회사, 부서, 사원, 메뉴)
- [ ] Phase 4: 연차 핵심 (잔여, 신청, 캘린더)
- [ ] Phase 5: 부가 기능 (공지, 알림, 서류)
- [ ] Phase 6: 대시보드 (통합 조회, 통계)

## 커밋 규칙
- Phase 단계 완료 시, 또는 기능 단위 완성 시에만 커밋
- 커밋 전 반드시 테스트 통과 확인
- 커밋은 /commit 명령으로 수행 (자동 커밋 금지)
- 커밋 메시지 형식: [Phase X.Y] 설명