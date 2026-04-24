# 권한 정책

Rootian HR Backend 역할 기반 접근 제어 (RBAC) 정책

---

## 역할 정의

| role_code | 역할명 | 대상 | 설명 |
|-----------|--------|------|------|
| ADMIN | 시스템 관리자 | 개발/운영팀, HR | 전체 관리 권한 |
| MANAGER | 부서장 | 팀 리더 | 팀 단위 조회 권한 |
| EMPLOYEE | 사원 | 일반 직원 | 본인 기능 전용 |

---

## 1. 메뉴 접근 권한

### 1.1 공통 메뉴 (모든 역할 접근 가능)

| 메뉴 | 설명 |
|------|------|
| 대시보드 | 메인 화면 |
| 공지사항 | 공지 목록/상세 |
| 회사 정보 | 회사 정보 조회 |
| 사원 목록 | 전체 사원 목록/상세 |
| 연차 신청 | 연차 신청 폼 |
| 내 정보 수정 | 본인 정보 수정 |
| 팀 캘린더 | 월별 캘린더 |

### 1.2 역할별 전용 메뉴

| 메뉴 | EMPLOYEE | MANAGER | ADMIN |
|------|----------|---------|-------|
| 사원별 연차 현황 | X | O | O |
| 연차 신청 내역 (본인) | O | X | X |

**비고**
- `연차 신청 내역`: 본인 신청 목록만 표시되는 화면 → EMPLOYEE 전용
- `사원별 연차 현황`: 여러 사원의 연차 사용률을 보는 관리 화면 → MANAGER/ADMIN 전용
- MANAGER/ADMIN도 본인 신청 이력은 `사원별 연차 현황`에서 확인 가능

---

## 2. 버튼(액션) 권한

화면에 들어갔을 때 **버튼/액션 표시 여부**.

### 2.1 ADMIN 전용 버튼

아래 버튼/액션은 **ADMIN에게만 표시**. MANAGER/EMPLOYEE에게는 숨김.

| 화면 | 버튼/액션 |
|------|-----------|
| 사원 목록 | 사원 등록, 사원 정보 수정, 서류 관리 |
| 공지사항 | 공지 등록, 수정, 삭제, 상단 고정 토글 |
| 회사 정보 | 수정 |

### 2.2 공통 버튼 (모든 역할)

| 화면 | 버튼/액션 |
|------|-----------|
| 대시보드 | 연차 신청 바로가기 |
| 연차 신청 내역 | 신청 취소 (본인 건) |
| 사원 목록 | 상세 조회 |
| 공지사항 | 상세 조회 |
| 내 정보 수정 | 저장, 비밀번호 변경 |

---

## 3. 데이터 조회 범위 (부서 필터링)

`사원별 연차 현황`, `팀 캘린더` 화면에서 조회되는 데이터 범위.

| 역할 | 조회 범위 |
|------|----------|
| ADMIN | 전체 부서 |
| MANAGER | 본인이 속한 부서만 |
| EMPLOYEE | 본인이 속한 부서만 |

**구현 방식**

서버에서 로그인 사용자의 `dept_seq` 를 기반으로 쿼리 조건 자동 추가.

```sql
-- ADMIN: 조건 없음
SELECT ... FROM dat_leave_status ls
JOIN mst_user u ON u.user_seq = ls.user_seq
WHERE 1=1
  AND (:deptSeq IS NULL OR u.dept_seq = :deptSeq)  -- 화면 필터

-- MANAGER/EMPLOYEE: 본인 부서로 자동 제한
SELECT ... FROM dat_leave_status ls
JOIN mst_user u ON u.user_seq = ls.user_seq
WHERE u.dept_seq = :myDeptSeq                      -- 강제 제한
```

**부서 필터 드롭다운**
- ADMIN: "전체 부서" 옵션 + 모든 부서 선택 가능
- MANAGER/EMPLOYEE: 본인 부서만 표시, 변경 불가

---

## 4. 기능별 권한 매트릭스

### 4.1 인증 / 내 정보

| 기능 | EMPLOYEE | MANAGER | ADMIN | 비고 |
|------|----------|---------|-------|------|
| 로그인/로그아웃 | O | O | O | 공개 |
| 내 정보 조회/수정 | O | O | O | 본인만 |
| 비밀번호 변경 | O | O | O | 본인만 |

### 4.2 사원 관리

| 기능 | EMPLOYEE | MANAGER | ADMIN | 비고 |
|------|----------|---------|-------|------|
| 사원 목록 조회 | O | O | O | 민감정보 제외 |
| 사원 상세 조회 | X | X | O | |
| 사원 등록 | X | X | O | |
| 사원 수정 | X | X | O | |
| 사원 비활성화 | X | X | O | |
| 비밀번호 초기화 | X | X | O | |
| 역할 변경 | X | X | O | |
| 서류 관리 | X | X | O | 본인 서류는 본인도 조회 가능 |

### 4.3 연차 / 휴가

| 기능 | EMPLOYEE | MANAGER | ADMIN | 비고 |
|------|----------|---------|-------|------|
| 내 연차 현황 조회 | O | O | O | 본인만 |
| 사원별 연차 현황 | X | O (팀) | O (전체) | |
| 연차 부여 (수동) | X | X | O | |
| 연차 수동 조정 | X | X | O | |
| 연차 신청 | O | O | O | 본인만 |
| 내 신청 내역 | O | O | O | 본인만 |
| 신청 취소 | O | O | O | 본인 건만 |
| 팀 캘린더 | O (팀) | O (팀) | O (전체) | |
| 공휴일 조회 | O | O | O | |

### 4.4 공지사항

| 기능 | EMPLOYEE | MANAGER | ADMIN |
|------|----------|---------|-------|
| 공지 목록/상세 조회 | O | O | O |
| 공지 등록/수정/삭제 | X | X | O |
| 상단 고정 토글 | X | X | O |

### 4.5 회사 / 마스터 데이터

| 기능 | EMPLOYEE | MANAGER | ADMIN |
|------|----------|---------|-------|
| 회사 정보 조회 | O | O | O |
| 회사 정보 수정 | X | X | O |
| 근무 설정 조회 | O | O | O |
| 근무 설정 수정 | X | X | O |
| 부서 조회 | O | O | O |
| 부서 CRUD | X | X | O |
| 휴가 종류 조회 | O | O | O |
| 휴가 종류 CRUD | X | X | O |
| 포상 휴가 정책 조회 | O | O | O |
| 포상 휴가 정책 CRUD | X | X | O |
| 서류 유형 CRUD | X | X | O |
| 역할/메뉴 권한 관리 | X | X | O |

### 4.6 알림 / 서류

| 기능 | EMPLOYEE | MANAGER | ADMIN | 비고 |
|------|----------|---------|-------|------|
| 내 알림 조회/읽음 처리 | O | O | O | 본인만 |
| 내 서류 조회/다운로드 | O | O | O | 본인만 |
| 타인 서류 조회/업로드/삭제 | X | X | O | |

---

## 5. 본인 확인 로직

"본인만" 권한은 서버에서 `user_seq` 일치 확인 필수.

**예시: 연차 신청 취소**
```java
@PreAuthorize("isAuthenticated()")
public void cancelLeave(Long requestSeq, UserPrincipal principal) {
    LeaveRequest request = findByRequestSeq(requestSeq);
    if (!request.getUserSeq().equals(principal.getUserSeq())) {
        throw new BusinessException(AUTH_007);
    }
    // 취소 로직
}
```

**예시: 부서 범위 조회 (MANAGER/EMPLOYEE는 본인 부서)**
```java
@PreAuthorize("isAuthenticated()")
public List<LeaveStatus> getLeaveStatusList(UserPrincipal principal) {
    if (principal.hasRole("ADMIN")) {
        return leaveStatusMapper.findAll();
    }
    return leaveStatusMapper.findByDeptSeq(principal.getDeptSeq());
}
```

---

## 6. Spring Security 어노테이션

| 상황 | 어노테이션 |
|------|-----------|
| 로그인만 필요 | `@PreAuthorize("isAuthenticated()")` |
| ADMIN 전용 | `@PreAuthorize("hasRole('ADMIN')")` |
| MANAGER+ | `@PreAuthorize("hasAnyRole('MANAGER', 'ADMIN')")` |
| 본인 또는 ADMIN | 서비스 레이어에서 직접 확인 |

---

## 7. 특수 규칙

### 7.1 마지막 ADMIN 보호
- `role_code='ADMIN'` 활성 사용자가 1명 이하인 경우:
  - 해당 사용자의 역할 변경 불가 (AUTH_008)
  - 해당 사용자 비활성화 불가 (AUTH_009)

### 7.2 본인 역할 변경 금지
- ADMIN이라도 자기 자신의 역할은 변경 불가 (AUTH_010)

### 7.3 퇴사자 접근 차단
- `emp_status='RESIGNED'` 사용자는 로그인 불가 (AUTH_005)
- 퇴사 처리 시 기존 세션 전부 삭제

### 7.4 부서 비활성화 시
- 해당 부서 소속 사원의 `dept_seq`는 NULL 처리
- MANAGER가 속한 부서가 비활성화되면 해당 MANAGER는 전체 조회 불가 상태
- ADMIN이 부서 재지정 필요

---

## 8. 동적 메뉴 권한 (`map_role_menu`)

좌측 네비게이션 표시는 DB 기반으로 관리.

**구조**
```
mst_role (ADMIN, MANAGER, EMPLOYEE)
    ↕ map_role_menu
mst_menu (DASHBOARD, LEAVE_STATUS, EMPLOYEES, ...)
```

**컬럼**
- `read_yn`: 메뉴 노출 여부
- `write_yn`: 등록/수정 버튼 표시 여부
- `delete_yn`: 삭제 버튼 표시 여부

**내 권한 메뉴 조회 (`GET /api/menus`)**
```sql
SELECT m.*, rm.read_yn, rm.write_yn, rm.delete_yn
FROM mst_menu m
JOIN map_role_menu rm ON rm.menu_code = m.menu_code
WHERE rm.role_code = ?
  AND rm.read_yn = 'Y'
  AND m.use_yn = 'Y'
  AND rm.use_yn = 'Y'
ORDER BY m.menu_order
```

**프론트엔드 활용**
- `read_yn`: 사이드바 메뉴 노출 결정
- `write_yn`: 등록/수정 버튼 표시 결정
- `delete_yn`: 삭제 버튼 표시 결정

**주의**
- 메뉴 권한은 화면 제어용
- 실제 API 권한은 `@PreAuthorize` 로 서버에서 이중 검증

---

## 9. 시드 데이터

### 9.1 역할
```sql
INSERT INTO mst_role (role_code, role_name, description) VALUES
('ADMIN',    '시스템 관리자', '전체 시스템 관리 권한'),
('MANAGER',  '부서장',       '팀 단위 연차/캘린더 조회'),
('EMPLOYEE', '사원',         '본인 기능 전용');
```

### 9.2 메뉴별 역할 권한 (기본값)

| menu_code | 메뉴명 | ADMIN | MANAGER | EMPLOYEE |
|-----------|--------|-------|---------|----------|
| DASHBOARD | 대시보드 | R | R | R |
| NOTICES | 공지사항 | R/W/D | R | R |
| COMPANY | 회사 정보 | R/W | R | R |
| EMPLOYEES | 사원 목록 | R/W/D | R | R |
| LEAVE_REQUEST | 연차 신청 | R | R | R |
| MY_INFO | 내 정보 수정 | R | R | R |
| CALENDAR | 팀 캘린더 | R | R | R |
| LEAVE_STATUS | 사원별 연차 현황 | R | R | X |
| MY_LEAVE_LIST | 연차 신청 내역 | X | X | R |
| BONUS_LEAVE | 포상 휴가 정책 | R/W/D | X | X |
| LEAVE_TYPES | 휴가 종류 | R/W/D | X | X |
| DOCUMENT_TYPES | 서류 유형 | R/W/D | X | X |
| ROLES | 역할/권한 | R/W/D | X | X |

**표기**
- `R`: read_yn=Y
- `W`: write_yn=Y (등록/수정 버튼)
- `D`: delete_yn=Y (삭제 버튼)
- `X`: 메뉴 자체 숨김

---

## 참고

- API 명세: `@docs/api-spec.md`
- 비즈니스 로직: `@docs/business-logic.md`
- 에러 코드: `@docs/error-codes.md`