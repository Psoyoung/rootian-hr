# 비즈니스 로직 명세

Rootian HR Backend의 도메인별 핵심 규칙과 처리 로직

---

## 목차
1. 인증 / 세션
2. 연차 / 휴가
3. 공지사항
4. 알림
5. 서류
6. 사원 관리
7. 공통 규칙

---

## 1. 인증 / 세션

### 1.1 비밀번호 정책
- 최소 8자, 영문/숫자/특수문자 중 2종 이상
- BCrypt 해시 저장 (strength 12)
- 초기 비밀번호: HR이 사원 등록 시 발급 (사번 + 생년월일 4자리 등)
- 로그 및 응답 본문에 절대 노출 금지

### 1.2 JWT 토큰 정책

| 종류 | 만료 | 저장 위치 | 용도 |
|------|------|-----------|------|
| Access Token | 1시간 | 클라이언트만 (메모리) | API 인증 |
| Refresh Token | 1일 또는 30일 | 클라이언트 + DB (해시) | Access 재발급 |

- `keepLogin=true` → Refresh 30일
- `keepLogin=false` → Refresh 1일
- Refresh Token은 DB에 SHA-256 해시로 저장 (원본 저장 금지)
- Token Rotation: Refresh 사용 시 새 Refresh Token 발급 + 기존 세션 갱신

### 1.3 세션 관리
- **동시 로그인 허용** (여러 기기 가능)
- 각 기기마다 `dat_user_session` 레코드 1건
- 로그아웃: 해당 세션 DELETE
- 전체 로그아웃: 해당 user_seq 모든 세션 DELETE
- 만료된 세션은 스케줄러로 주기 삭제 (매일 새벽 3시)

### 1.4 로그인 실패 처리
- 이메일/비밀번호 불일치 → 401 AUTH_001
- 비활성 계정 (`emp_status='RESIGNED'`) → 403 AUTH_005
- 존재하지 않는 이메일도 AUTH_001 반환 (계정 탐색 방지)

### 1.5 비밀번호 변경 후 처리
- 비밀번호 변경 성공 시 **전체 세션 자동 삭제**
- 모든 기기에서 강제 로그아웃

---

## 2. 연차 / 휴가

### 2.1 기본 개념: 시간 단위 관리

**모든 연차는 DB에 시간(hours) 단위로 저장한다.**

- `mst_work_setting.full_day_hours` (기본 8) 기준으로 일수 변환
- 화면 표시 시 `remain_hours / full_day_hours = remain_days`
- 예: 잔여 120시간 → 15일 (full_day_hours=8 기준)

### 2.2 휴가 종류 및 차감 시간

| type_code | 휴가명 | deduct_hours | deduct_yn | 비고 |
|-----------|--------|--------------|-----------|------|
| ANNUAL | 연차 | 8.0 | Y | 1일 사용 |
| HALF_AM | 오전반차 | 4.0 | Y | 09:00-13:00 |
| HALF_PM | 오후반차 | 4.0 | Y | 14:00-18:00 |
| TIME | 시차 | 1.0~3.0 | Y | 1시간 단위 가변 |
| CONDOLENCE | 경조사 | 8.0 | N | 차감 안 함 |
| SICK | 병가 | 8.0 | N | 차감 안 함 |
| OFFICIAL | 공가 | 8.0 | N | 차감 안 함 |

### 2.3 연차 부여 규칙

**기준일**: 사원 입사일 (`hire_date`)

#### 2.3.1 근속연수별 기본 연차

| 근속연수 | 연차 개수 | 발생 방식 |
|----------|-----------|-----------|
| 입사 1년 미만 | 월 1개 | 매월 입사일 도래 시 1일(8시간) 자동 부여 (최대 11개) |
| 1년 ~ 2년 미만 | 15개 | 입사 1주년 시점 일괄 부여 |
| 2년 ~ 3년 미만 | 15개 | 동일 |
| 3년 ~ 5년 미만 | 16개 | 2년마다 1개씩 증가 |
| 5년 ~ 7년 미만 | 17개 | |
| 7년 ~ 9년 미만 | 18개 | |
| 9년 ~ 11년 미만 | 19개 | |
| 11년 ~ 13년 미만 | 20개 | |
| ... | ... | 최대 25개까지 (근로기준법) |

**계산 공식** (근속 1년 이상):
```
기본 연차 = 15 + floor((근속연수 - 1) / 2)
최대 25개 (근로기준법 제60조)
```

예시:
- 1년: 15
- 3년: 16
- 5년: 17
- 10년: 19
- 21년: 25 (상한)

#### 2.3.2 포상 휴가 (근속 보상)

특정 근속연수 도달 시 추가 휴가 부여.  
**정책은 `mst_bonus_leave` 테이블에서 관리** (HR이 화면에서 수정 가능).

**기본 정책 (시드 데이터)**

| 근속연수 | 포상 휴가 |
|----------|-----------|
| 3년 | +3일 |
| 5년 | +5일 |
| 10년 | +10일 |

- `dat_leave_status.bonus_hours` 에 저장
- 해당 연도에 한해 기본 연차와 별도로 합산 지급
- 소멸: 기본 연차와 동일하게 1년 내 미사용 시 소멸 (이월 없음)

**예시**

| 근속연수 | 기본 연차 | 포상 | 총 부여 | bonus_hours |
|----------|-----------|------|---------|-------------|
| 3년 | 16일 (128h) | +3일 | 19일 | 24h |
| 5년 | 17일 (136h) | +5일 | 22일 | 40h |
| 10년 | 19일 (152h) | +10일 | 29일 | 80h |

#### 2.3.3 부여 방식

**입사 1년 미만 (월차)**
- 매월 입사 해당일에 1일 자동 부여 (최대 11개)
- 예: 2025-04-18 입사 → 2025-05-18 부여(1개) → ... → 2026-03-18 부여(11개)
- 입사 1주년(2026-04-18)에 월차 잔여 소멸 + 연차 15개로 전환
- 월차는 `base_hours` 에 누적 (bonus_hours=0)

**입사 1년 이후 (연차)**
- 매년 입사 해당일에 기본 연차 일괄 부여
- 포상 휴가 해당 연도면 `bonus_hours` 에 24시간 추가 부여
- 전년도 미사용 연차는 소멸 (이월 없음)

#### 2.3.4 자동 부여 스케줄러

**매일 새벽 2시 실행**: 해당일이 입사 해당일인 사원 대상

**입사 1년 미만 사원 (월차)**:
```
1. 기존 dat_leave_status 조회 (해당 연도)
2. 없으면 INSERT, 있으면 UPDATE
   - base_hours += 8
   - total_hours = base_hours + bonus_hours
   - remain_hours += 8
3. his_leave_status INSERT
   - change_type='GRANT'
   - change_hours=8
   - remark='월차 1일 부여'
4. dat_notification INSERT
```

**입사 1주년 이상 사원 (연차)**:
```
1. 기존 dat_leave_status use_yn='N' (소멸 처리)
   - his_leave_status INSERT (change_type='EXPIRE')
2. 근속연수 계산
   - 근속연수 = FLOOR((TODAY - hire_date) / 365)
3. 기본 연차 계산
   - 1년차: 15
   - 2년 이상: 15 + floor((근속연수 - 1) / 2), 최대 25
4. 포상 휴가 계산
   - mst_bonus_leave 조회: WHERE years = 근속연수 AND use_yn = 'Y'
   - 매칭되는 레코드 있으면: bonus_hours = bonus_days × 8
   - 없으면: bonus_hours = 0
5. dat_leave_status INSERT
   - base_hours = 기본 연차 × 8
   - bonus_hours = 포상 × 8
   - total_hours = base_hours + bonus_hours
   - used_hours = 0
   - remain_hours = total_hours
   - grant_date = 오늘
6. his_leave_status INSERT (change_type='GRANT')
7. dat_notification INSERT
```

**근속연수 계산 주의**:
- `FLOOR((today - hire_date) / 365)` (윤년 무시, 단순 365일)
- 입사일 당일 도래 시 근속연수 +1

#### 2.3.5 수동 부여 (HR 조정)

HR/ADMIN이 `POST /api/leaves/status` 로 추가 부여 가능.

- 용도: 특별 포상, 보상 휴가, 누락 보정 등
- `dat_leave_status.bonus_hours` 에 추가
- `his_leave_status.change_type='ADJUST'`
- 사유(`remark`) 필수 입력

#### 2.3.6 이월 정책

- **기본: 이월 없음** (소멸)
- 입사일 도래 시 전년도 잔여는 전부 소멸
- 월차 미사용분도 1주년 도래 시 소멸
- `his_leave_status.change_type='EXPIRE'` 로 이력 기록
- 이월이 필요한 경우 HR이 수동 조정 (ADJUST)

### 2.4 연차 신청 로직

**입력 검증 순서:**
1. `typeCode`가 `mst_leave_type`에 존재 + `use_yn='Y'`
2. `startDate <= endDate`
3. 과거 날짜 불가 (오늘 포함 허용)
4. 반차/시차는 `startDate == endDate` 필수
5. 반차/시차는 `startTime`, `endTime` 필수
6. 연차는 `startTime`, `endTime`이 NULL

**차감 시간 계산:**
- 연차: `(endDate - startDate + 1) × 8시간` (주말/공휴일 제외)
- 반차: 4시간 고정
- 시차: `endTime - startTime` (시간 차이, 1시간 단위)
- 경조사/병가/공가: 차감 없음 (`deduct_yn='N'`)

**주말/공휴일 제외:**
- `mst_holiday` 조회하여 해당 날짜 제외
- 토/일 제외
- 예: 2026-05-04(월) ~ 05-06(수), 05-05 어린이날 → 2일 차감

**원자적 트랜잭션 (`@Transactional`):**
```
1. mst_leave_type 조회 → deduct_hours, deduct_yn 확인
2. dat_leave_status 조회 (SELECT ... FOR UPDATE)  ← 비관적 락
3. 잔여 시간 확인
   - deduct_yn='Y' AND remain_hours < deduct_hours → LEAVE_001
4. 중복 신청 확인 (본인 + 같은 날짜 범위)
   - 겹치는 COMPLETED 신청 있으면 → LEAVE_004
5. dat_leave_request INSERT (req_status='COMPLETED')
6. 차감 대상이면:
   - dat_leave_status UPDATE (used_hours += X, remain_hours -= X)
   - his_leave_status INSERT (change_type='USE', ref_type='LEAVE_REQUEST')
7. dat_notification INSERT (본인)
```

### 2.5 연차 취소 로직

**취소 가능 조건:**
- 본인 신청만 가능
- `req_status='COMPLETED'` 만 취소 가능
- 시작일 이후(진행/완료) 신청은 취소 불가 (관리자 수동 조정만 가능)

**처리 순서:**
```
1. dat_leave_request UPDATE (req_status='CANCELED', cancel_date, cancel_reason)
2. 차감 대상이었다면:
   - dat_leave_status UPDATE (used_hours -= X, remain_hours += X)
   - his_leave_status INSERT (change_type='CANCEL')
3. dat_notification INSERT (취소 완료 알림)
```

### 2.6 연차 상태 표시 (동적 계산)

DB의 `req_status`는 `COMPLETED` / `CANCELED` 2가지만 저장.
화면 표시용 `displayStatus`는 조회 시 동적으로 계산:

| 조건 | displayStatus |
|------|---------------|
| `req_status='CANCELED'` | 취소 |
| `start_date > TODAY` | 예정 |
| `end_date < TODAY` | 완료 |
| 그 외 (오늘이 범위 내) | 진행중 |

### 2.7 잔여 조회 쿼리

```sql
SELECT
  ls.base_hours,
  ls.bonus_hours,
  ls.total_hours,
  ls.used_hours,
  ls.remain_hours,
  ROUND(ls.base_hours   / ws.full_day_hours, 1) AS base_days,
  ROUND(ls.bonus_hours  / ws.full_day_hours, 1) AS bonus_days,
  ROUND(ls.total_hours  / ws.full_day_hours, 1) AS total_days,
  ROUND(ls.used_hours   / ws.full_day_hours, 1) AS used_days,
  ROUND(ls.remain_hours / ws.full_day_hours, 1) AS remain_days
FROM dat_leave_status ls
CROSS JOIN mst_work_setting ws
WHERE ls.user_seq = ?
  AND EXTRACT(YEAR FROM ls.grant_date) = EXTRACT(YEAR FROM CURRENT_DATE)
  AND ls.use_yn = 'Y'
ORDER BY ls.grant_date DESC
LIMIT 1
```

### 2.8 "사용 예정" 개념

대시보드에서 "사용 4 / 잔여 11" 처럼 표시할 때:
- **사용**: `req_status='COMPLETED' AND end_date < TODAY`의 합
- **예정**: `req_status='COMPLETED' AND start_date >= TODAY`의 합
- **잔여**: DB의 `remain_hours` 그대로 (이미 차감된 상태)

### 2.9 포상 휴가 정책 관리

포상 휴가 정책은 `mst_bonus_leave` 테이블에서 관리.

**정책 변경 시 영향 범위**
- 정책 수정/삭제는 **이후 부여분에만 적용** (기존 부여된 연차에는 영향 없음)
- 과거에 부여된 `dat_leave_status.bonus_hours`는 그대로 유지

**등록/수정 시 검증**
- `years` 는 1 이상의 양수
- 같은 `years` 값은 중복 등록 불가 (`UNIQUE INDEX`)
- `bonus_days` 는 1 이상

**비활성화 (Soft Delete)**
- `use_yn = 'N'` 처리
- 이후 자동 부여 스케줄러에서 제외
- 기존 부여된 포상은 영향 없음

---

## 3. 공지사항

### 3.1 작성 권한
- HR, ADMIN만 작성 가능
- 태그 종류: `NOTICE`(공지), `HR`(인사), `WELFARE`(복지), `ETC`(기타)

### 3.2 상단 고정 (pinned_yn)
- 공지 목록 조회 시 `pinned_yn='Y'` 먼저 표시
- 고정 개수 제한 없음 (실무상 3~5개 권장)
- 정렬: `pinned_yn DESC, publish_date DESC`

### 3.3 조회수
- 공지 상세 조회 시 `view_count += 1`
- 본인이 쓴 공지도 카운트 (단순 처리)
- 중복 방지 로직 없음

### 3.4 등록 시 알림
- 공지 등록 성공 시 **전체 재직자에게 알림 발송**
- `emp_status='ACTIVE'` 인 사용자만 대상
- 알림 타입: `NOTICE`
- 내용: "새 공지사항: {title}"

---

## 4. 알림

### 4.1 알림 생성 트리거

| 트리거 | 알림 대상 | noti_type | 제목 예시 |
|--------|-----------|-----------|-----------|
| 공지 등록 | 전체 재직자 | NOTICE | 새 공지사항: 2분기 회의 일정 |
| 연차 신청 완료 | 본인 | LEAVE_CREATED | 연차 신청이 완료되었습니다 |
| 연차 취소 완료 | 본인 | LEAVE_CANCELED | 연차가 취소되었습니다 |
| 연차 부여 | 본인 | LEAVE_GRANTED | 연차 15일이 부여되었습니다 |
| 월차 부여 | 본인 | LEAVE_GRANTED | 월차 1일이 부여되었습니다 |
| 포상 휴가 부여 | 본인 | LEAVE_GRANTED | 포상 휴가 3일이 부여되었습니다 |
| 비밀번호 초기화 | 본인 | PASSWORD_RESET | 비밀번호가 초기화되었습니다 |

### 4.2 알림 참조 구조 (다형성)

`ref_type` + `ref_seq` 로 원본 데이터 참조:

| ref_type | ref_seq | 클릭 시 이동 |
|----------|---------|-------------|
| NOTICE | `dat_notice.notice_seq` | /notices/{seq} |
| LEAVE | `dat_leave_request.request_seq` | /leaves/{seq} |
| USER | `mst_user.user_seq` | /users/{seq} |

### 4.3 읽음 처리
- 알림 클릭 시 `read_yn='Y'`, `read_date=NOW()` 업데이트
- "모두 읽음" 기능: `user_seq` 기준 전체 UPDATE
- 미확인 개수 API: `WHERE read_yn='N' AND user_seq=?` COUNT

### 4.4 알림 보관 기간
- 생성 후 30일 경과 시 물리 삭제 (스케줄러 매일 새벽 4시)
- 읽지 않은 알림도 30일 후 삭제

---

## 5. 서류

### 5.1 업로드 권한
- HR, ADMIN만 업로드 가능
- 본인 서류는 본인/HR/ADMIN만 조회/다운로드 가능

### 5.2 파일 제약
- 최대 크기: 10MB
- 허용 확장자: PDF, JPG, PNG, DOCX, XLSX
- 저장 경로: `/uploads/documents/{userSeq}/{yyyyMM}/{uuid}.{ext}`
- 원본 파일명은 `dat_employee_document.file_name` 에 저장

### 5.3 서류 유형별 특성

| type_code | 유형 | doc_year 필수 | doc_month 필수 |
|-----------|------|---------------|----------------|
| LABOR | 근로계약서 | N | N |
| SALARY | 연봉계약서 | Y | N |
| PAYSLIP | 급여명세서 | Y | Y |
| TAX | 연말정산자료 | Y | N |

### 5.4 다운로드 시 보안
- 다운로드 URL에 직접 파일 경로 노출 금지
- `GET /api/documents/{docSeq}/download` → 서버에서 권한 확인 후 스트리밍
- Content-Disposition에 원본 파일명 설정

---

## 6. 사원 관리

### 6.1 사번 생성 규칙
- 포맷: `RT-{4자리 숫자}` (예: RT-0046)
- 자동 생성: 현재 최대 사번 + 1
- 수동 지정 불가

### 6.2 사원 등록 시 처리
```
1. 사번 자동 채번
2. 초기 비밀번호 생성 및 BCrypt 해시
3. mst_user INSERT
4. 입사일에 따라 dat_leave_status INSERT
   - 입사 당일이면 월차 0개로 시작
   - 과거 입사자 등록 시 근속연수 기반으로 계산
5. his_leave_status INSERT (change_type='GRANT')
```

### 6.3 사원 비활성화 (퇴사)
- `emp_status='RESIGNED'`, `leave_date=퇴사일`, `use_yn='N'`
- 연차 현황은 보존 (삭제 X)
- 해당 사용자의 모든 세션 삭제 (강제 로그아웃)
- 진행 중인 연차 신청은 그대로 유지

### 6.4 역할 변경
- ADMIN만 변경 가능
- 본인의 역할은 변경 불가 (자기 자신을 일반 사원으로 강등 방지)
- 회사에 ADMIN은 최소 1명 유지 (마지막 ADMIN 강등 불가)

### 6.5 CSV 내보내기
- 포함 필드: 사번, 이름, 이메일, 부서, 직책, 입사일, 재직상태
- **민감정보 제외**: 비밀번호, 주민번호, 주소, 전화번호
- 파일명: `employees_YYYYMMDD.csv`
- UTF-8 with BOM (엑셀 한글 호환)

---

## 7. 공통 규칙

### 7.1 Soft Delete
- 모든 마스터/데이터 테이블은 `use_yn='N'` 업데이트
- 조회 쿼리는 기본적으로 `WHERE use_yn='Y'` 포함
- 관리자 복원 기능은 향후 고려

### 7.2 감사 필드 (Audit)
- `i_user`, `i_date`: 등록 시 현재 사용자/시각 자동 입력
- `u_user`, `u_date`: 수정 시 현재 사용자/시각 자동 갱신
- Spring Security 컨텍스트에서 현재 사용자 추출
- 시스템 자동 처리 시 `i_user='SYSTEM'`

### 7.3 날짜 처리
- DB 저장: `TIMESTAMPTZ` (UTC 기준)
- API 응답: ISO 8601 (`2026-04-22T10:30:00Z`)
- 화면 표시: 클라이언트에서 로컬 타임존 변환
- `DATE` 타입은 타임존 없음 (`2026-04-22`)

### 7.4 트랜잭션 경계
- 기본: 조회 메서드는 `@Transactional(readOnly=true)`
- 쓰기 메서드는 `@Transactional`
- 여러 테이블 연관 수정은 반드시 하나의 트랜잭션
- 알림 발송은 트랜잭션 내에서 처리 (실패 시 롤백)

### 7.5 동시성 제어
- 연차 잔여 차감: 비관적 락 (`SELECT ... FOR UPDATE`)
- 사번 자동 채번: 비관적 락 또는 시퀀스 사용
- 공지/알림: 락 없음

### 7.6 페이징 기본값
- `page` 미지정: 1
- `size` 미지정: 20
- `size` 최대: 100 (초과 시 400 에러)
- 정렬 기본: `i_date DESC`

---

## 참고

- API 명세: `@docs/api-spec.md`
- 권한 정책: `@docs/permissions.md`
- 에러 코드: `@docs/error-codes.md`