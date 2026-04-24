# API 명세서

Rootian HR Backend REST API 명세

---

## 공통 사항

### Base URL
- 개발: `http://localhost:8080`
- 운영: `https://api.rootian.co`

### 인증
- JWT Bearer Token: `Authorization: Bearer {accessToken}`
- 인증 제외: `/api/auth/login`, `/api/auth/refresh`, `/api/health`, `/swagger-ui/**`

### 공통 응답 포맷

성공
```json
{ "success": true, "data": {...}, "timestamp": "..." }
```

실패
```json
{ "success": false, "error": { "code": "...", "message": "..." }, "timestamp": "..." }
```

페이징
```json
{ "success": true, "data": { "content": [...], "page": 1, "size": 20, "totalElements": 135, "totalPages": 7 }}
```

### 공통 쿼리 파라미터
- 페이징: `?page=1&size=20`
- 정렬: `?sort=createdAt,desc`
- 검색: `?search=검색어`

### HTTP 상태 코드
200 OK | 201 Created | 204 No Content | 400 Bad Request | 401 Unauthorized | 403 Forbidden | 404 Not Found | 409 Conflict | 500 Internal Server Error

### 권한 표기
- 공개: 인증 불필요
- 인증: 로그인 사용자 전체
- 본인: 본인 리소스만
- MANAGER+: MANAGER, HR, ADMIN
- HR+: HR, ADMIN
- ADMIN: ADMIN만

상세는 `@docs/permissions.md` 참고.

---

## 전체 API 목록

### Phase 1: 기반

| Method | URL | 설명 | 권한 |
|--------|-----|------|------|
| GET | /api/health | 헬스체크 | 공개 |

### Phase 2: 인증 / 내 정보

| Method | URL | 설명 | 권한 |
|--------|-----|------|------|
| POST | /api/auth/login | 로그인 | 공개 |
| POST | /api/auth/refresh | 토큰 갱신 | 공개 |
| POST | /api/auth/logout | 현재 기기 로그아웃 | 인증 |
| POST | /api/auth/logout-all | 전체 기기 로그아웃 | 인증 |
| GET | /api/users/me | 내 정보 조회 | 인증 |
| PATCH | /api/users/me | 내 정보 수정 | 본인 |
| PATCH | /api/users/me/password | 비밀번호 변경 | 본인 |

### Phase 3: 마스터 관리

**회사/근무 설정**
| Method | URL | 설명 | 권한 |
|--------|-----|------|------|
| GET | /api/company | 회사 정보 조회 | 인증 |
| PATCH | /api/company | 회사 정보 수정 | ADMIN |
| GET | /api/work-settings | 근무 설정 조회 | 인증 |
| PATCH | /api/work-settings | 근무 설정 수정 | ADMIN |

**부서**
| Method | URL | 설명 | 권한 |
|--------|-----|------|------|
| GET | /api/departments | 부서 목록 | 인증 |
| POST | /api/departments | 부서 등록 | HR+ |
| PATCH | /api/departments/{deptSeq} | 부서 수정 | HR+ |
| DELETE | /api/departments/{deptSeq} | 부서 비활성화 | HR+ |

**사원**
| Method | URL | 설명 | 권한 |
|--------|-----|------|------|
| GET | /api/users | 사원 목록 (검색/필터) | 인증 |
| GET | /api/users/{userSeq} | 사원 상세 | 인증 |
| POST | /api/users | 사원 등록 | HR+ |
| PATCH | /api/users/{userSeq} | 사원 수정 | HR+ |
| DELETE | /api/users/{userSeq} | 사원 비활성화 | HR+ |
| GET | /api/users/export | 사원 CSV 내보내기 | HR+ |
| POST | /api/users/{userSeq}/password-reset | 비밀번호 초기화 | HR+ |

**휴가 종류**
| Method | URL | 설명 | 권한 |
|--------|-----|------|------|
| GET | /api/leave-types | 휴가 종류 목록 | 인증 |
| POST | /api/leave-types | 휴가 종류 등록 | ADMIN |
| PATCH | /api/leave-types/{typeCode} | 휴가 종류 수정 | ADMIN |
| DELETE | /api/leave-types/{typeCode} | 휴가 종류 비활성화 | ADMIN |

**서류 유형**
| Method | URL | 설명 | 권한 |
|--------|-----|------|------|
| GET | /api/document-types | 서류 유형 목록 | 인증 |
| POST | /api/document-types | 서류 유형 등록 | ADMIN |
| PATCH | /api/document-types/{typeCode} | 서류 유형 수정 | ADMIN |
| DELETE | /api/document-types/{typeCode} | 서류 유형 비활성화 | ADMIN |

**포상 휴가**
| Method | URL | 설명 | 권한 |
|--------|-----|------|------|
| GET | /api/bonus-leaves | 포상 휴가 정책 목록 | 인증 |
| POST | /api/bonus-leaves | 포상 휴가 정책 등록 | ADMIN |
| PATCH | /api/bonus-leaves/{bonusSeq} | 포상 휴가 정책 수정 | ADMIN |
| DELETE | /api/bonus-leaves/{bonusSeq} | 포상 휴가 정책 비활성화 | ADMIN |

**메뉴/권한**
| Method | URL | 설명 | 권한 |
|--------|-----|------|------|
| GET | /api/menus | 내 권한 메뉴 목록 | 인증 |
| GET | /api/roles | 역할 목록 | ADMIN |
| GET | /api/roles/{roleCode}/menus | 역할별 메뉴 권한 조회 | ADMIN |
| PUT | /api/roles/{roleCode}/menus | 역할별 메뉴 권한 일괄 수정 | ADMIN |

### Phase 4: 연차

**현황**
| Method | URL | 설명 | 권한 |
|--------|-----|------|------|
| GET | /api/leaves/status/me | 내 연차 현황 조회 | 인증 |
| GET | /api/leaves/status | 전체 연차 현황 | HR+ |
| POST | /api/leaves/status | 연차 부여 | HR+ |
| PATCH | /api/leaves/status/{statusSeq} | 연차 수동 조정 | HR+ |

**신청**
| Method | URL | 설명 | 권한 |
|--------|-----|------|------|
| POST | /api/leaves | 연차 신청 | 인증 |
| GET | /api/leaves/me | 내 신청 내역 | 인증 |
| GET | /api/leaves/{requestSeq} | 신청 상세 | 본인/MANAGER+ |
| PATCH | /api/leaves/{requestSeq}/cancel | 신청 취소 | 본인 |
| GET | /api/leaves | 전체 신청 내역 | MANAGER+ |

**캘린더**
| Method | URL | 설명 | 권한 |
|--------|-----|------|------|
| GET | /api/leaves/calendar | 팀 캘린더 (월별) | 인증 |
| GET | /api/holidays | 공휴일 목록 | 인증 |

### Phase 5: 부가 기능

**공지**
| Method | URL | 설명 | 권한 |
|--------|-----|------|------|
| GET | /api/notices | 공지 목록 | 인증 |
| GET | /api/notices/{noticeSeq} | 공지 상세 | 인증 |
| POST | /api/notices | 공지 등록 | HR+ |
| PATCH | /api/notices/{noticeSeq} | 공지 수정 | HR+ |
| DELETE | /api/notices/{noticeSeq} | 공지 삭제 | HR+ |
| PATCH | /api/notices/{noticeSeq}/pin | 상단 고정 토글 | HR+ |

**알림**
| Method | URL | 설명 | 권한 |
|--------|-----|------|------|
| GET | /api/notifications/me | 내 알림 목록 | 인증 |
| GET | /api/notifications/me/unread-count | 미확인 알림 개수 | 인증 |
| PATCH | /api/notifications/{seq}/read | 알림 읽음 처리 | 본인 |
| PATCH | /api/notifications/me/read-all | 전체 읽음 처리 | 인증 |

**서류**
| Method | URL | 설명 | 권한 |
|--------|-----|------|------|
| POST | /api/documents | 서류 업로드 | HR+ |
| GET | /api/users/{userSeq}/documents | 사원별 서류 목록 | 본인/HR+ |
| GET | /api/documents/{docSeq}/download | 서류 다운로드 | 본인/HR+ |
| DELETE | /api/documents/{docSeq} | 서류 삭제 | HR+ |

### Phase 6: 대시보드

| Method | URL | 설명 | 권한 |
|--------|-----|------|------|
| GET | /api/dashboard | 대시보드 통합 조회 | 인증 |
| GET | /api/statistics/leave-usage | 연차 사용률 통계 | HR+ |
| GET | /api/statistics/departments | 부서별 인원 통계 | HR+ |

---

## 상세 명세 (복잡한 API만)

단순 CRUD는 Swagger UI에서 확인. 비즈니스 로직이 복잡한 API만 아래에 상세 기술.

---

### [AUTH] POST /api/auth/login

로그인 + JWT 발급. Refresh Token은 DB에 해시로 저장.

**Request**
```json
{
  "email": "sumin@rootian.co",
  "password": "password1234",
  "keepLogin": true
}
```

**Response 200**
```json
{
  "success": true,
  "data": {
    "accessToken": "eyJhbGc...",
    "refreshToken": "eyJhbGc...",
    "user": {
      "userSeq": 46,
      "empNo": "RT-0046",
      "userName": "이수민",
      "nickName": "수민",
      "email": "sumin@rootian.co",
      "roleCode": "EMPLOYEE",
      "deptName": "Product",
      "positionNm": "Product Designer"
    }
  }
}
```

**Error**
- 400 VALIDATION_001: 이메일 형식 오류
- 401 AUTH_001: 이메일/비밀번호 불일치
- 403 AUTH_005: 비활성 계정 (RESIGNED)

**비고**
- `keepLogin=true`: Refresh Token 30일
- `keepLogin=false`: Refresh Token 1일
- 비밀번호 5회 연속 실패 시 계정 잠금 (추후 구현)

---

### [LEAVE] POST /api/leaves

연차/휴가 신청. 원자적 트랜잭션으로 잔여 차감 + 이력 기록 + 알림 생성.

**Request**
```json
{
  "typeCode": "ANNUAL",
  "startDate": "2026-05-04",
  "endDate": "2026-05-06",
  "startTime": null,
  "endTime": null,
  "reason": "가족 여행"
}
```

| 필드 | 타입 | 필수 | 설명 |
|------|------|------|------|
| typeCode | string | Y | `mst_leave_type.type_code` |
| startDate | date | Y | 시작일 |
| endDate | date | Y | 종료일 |
| startTime | HH:mm | 조건부 | 반차/시차 시 필수 |
| endTime | HH:mm | 조건부 | 반차/시차 시 필수 |
| reason | string | N | 최대 500자 |

**Response 201**
```json
{
  "success": true,
  "data": {
    "requestSeq": 1024,
    "typeCode": "ANNUAL",
    "typeName": "연차",
    "startDate": "2026-05-04",
    "endDate": "2026-05-06",
    "deductHours": 24.0,
    "reqStatus": "COMPLETED",
    "displayStatus": "예정",
    "remainHours": 88.0
  }
}
```

**Error**
- 400 LEAVE_002: 시작일이 종료일보다 이후
- 400 LEAVE_003: 반차/시차인데 시간 미지정
- 409 LEAVE_001: 잔여 연차 부족
- 409 LEAVE_004: 이미 신청한 날짜와 중복
- 400 LEAVE_005: 과거 날짜 신청 불가

**처리 로직**
1. `mst_leave_type` 조회 → `deduct_hours` 계산
2. `dat_leave_balance` 조회 (`SELECT ... FOR UPDATE` 비관적 락)
3. 잔여 시간 확인
4. 중복 신청 확인 (날짜 범위 겹침)
5. `dat_leave_request` INSERT
6. `dat_leave_balance` UPDATE (used/remain)
7. `his_leave_balance` INSERT (change_type='USE')
8. `dat_notification` INSERT (본인)

상세 규칙: `@docs/business-logic.md`

---

### [LEAVE] GET /api/leaves/calendar

월별 팀 캘린더. 부서별 필터 가능.

**Query**
| 파라미터 | 타입 | 필수 | 설명 |
|----------|------|------|------|
| year | int | Y | 조회 연도 |
| month | int | Y | 조회 월 (1-12) |
| deptSeq | long | N | 부서 필터 |

**Response 200**
```json
{
  "success": true,
  "data": {
    "year": 2026,
    "month": 4,
    "events": [
      {
        "requestSeq": 1020,
        "userSeq": 51,
        "userName": "한도윤",
        "nickName": "도윤",
        "typeCode": "ANNUAL",
        "typeName": "연차",
        "colorCode": "#A8D5BA",
        "startDate": "2026-04-20",
        "endDate": "2026-04-22"
      }
    ],
    "holidays": [
      { "date": "2026-05-05", "name": "어린이날" }
    ]
  }
}
```

---

### [DASHBOARD] GET /api/dashboard

대시보드 화면에 필요한 데이터 통합 조회 (4개 API를 1개로 통합).

**Response 200**
```json
{
  "success": true,
  "data": {
    "leaveStatus": {
      "workYears": 3,
      "baseHours": 128,
      "bonusHours": 24,
      "totalHours": 152,
      "usedHours": 32,
      "remainHours": 120,
      "baseDays": 16,
      "bonusDays": 3,
      "totalDays": 19,
      "usedDays": 4,
      "remainDays": 15,
      "grantDate": "2022-04-18"
    },
    "myUpcomingLeaves": [
      {
        "requestSeq": 1024,
        "typeCode": "HALF_PM",
        "typeName": "오후반차",
        "startDate": "2026-04-28",
        "deductHours": 4,
        "reason": "병원 진료"
      }
    ],
    "teamUpcomingLeaves": [
      {
        "userName": "임채원",
        "nickName": "채원",
        "typeCode": "CONDOLENCE",
        "typeName": "경조사",
        "startDate": "2026-04-23",
        "endDate": "2026-04-25"
      }
    ],
    "recentNotices": [
      {
        "noticeSeq": 5,
        "tagCode": "NOTICE",
        "title": "2분기 전체 회의 일정 안내",
        "pinnedYn": "Y",
        "publishDate": "2026-04-21"
      }
    ]
  }
}
```

**비고**
- `myUpcomingLeaves`: 오늘 이후 시작되는 본인 신청 (최대 5건)
- `teamUpcomingLeaves`: 오늘 이후 시작되는 팀원 신청 (최대 5건)
- `recentNotices`: 최근 3개 (상단 고정 우선)

---

### [STATS] GET /api/statistics/leave-usage

사원별 연차 사용률 통계 (연차 사용 현황 화면용).

**Query**
| 파라미터 | 타입 | 설명 |
|----------|------|------|
| year | int | 조회 연도 (기본 올해) |
| deptSeq | long | 부서 필터 |
| search | string | 이름/사번 검색 |

**Response 200**
```json
{
  "success": true,
  "data": {
    "summary": {
      "totalUsagePercent": 38,
      "totalUsedDays": 71,
      "totalGrantDays": 185,
      "avgUsedDaysPerUser": 5.58,
      "totalRemainDays": 114
    },
    "users": [
      {
        "userSeq": 51,
        "empNo": "RT-0051",
        "userName": "한도윤",
        "nickName": "도윤",
        "deptName": "Engineering",
        "positionNm": "Backend Engineer",
        "workYears": 3,
        "baseDays": 15,
        "bonusDays": 0,
        "totalDays": 15,
        "usedDays": 12,
        "remainDays": 3,
        "usagePercent": 80
      }
    ]
  }
}
```

---

## 참고

- 비즈니스 로직 상세: `@docs/business-logic.md`
- 권한 정책: `@docs/permissions.md`
- 에러 코드: `@docs/error-codes.md`