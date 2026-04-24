-- ============================================================
-- V2: 기초 시드 데이터
-- ============================================================

-- ============================================================
-- 역할 마스터
-- ============================================================
INSERT INTO mst_role (role_code, role_name, description, use_yn, i_user)
VALUES
    ('ADMIN',    '시스템 관리자', '전체 시스템 관리 권한',    'Y', 'SYSTEM'),
    ('MANAGER',  '부서장',       '팀 단위 연차/캘린더 조회', 'Y', 'SYSTEM'),
    ('EMPLOYEE', '사원',         '본인 기능 전용',            'Y', 'SYSTEM');

-- ============================================================
-- 메뉴 마스터 (13개)
-- ============================================================
INSERT INTO mst_menu (menu_code, menu_name, menu_url, menu_icon, menu_order, menu_group, use_yn, i_user)
VALUES
    ('DASHBOARD',      '대시보드',          '/dashboard',       'dashboard',      1,  'WORKSPACE', 'Y', 'SYSTEM'),
    ('NOTICES',        '공지사항',          '/notices',         'notice',         2,  'WORKSPACE', 'Y', 'SYSTEM'),
    ('COMPANY',        '회사 정보',         '/company',         'company',        3,  'WORKSPACE', 'Y', 'SYSTEM'),
    ('EMPLOYEES',      '사원 목록',         '/employees',       'employees',      4,  'WORKSPACE', 'Y', 'SYSTEM'),
    ('LEAVE_REQUEST',  '연차 신청',         '/leave/request',   'leave',          5,  'WORKSPACE', 'Y', 'SYSTEM'),
    ('MY_INFO',        '내 정보 수정',      '/my-info',         'person',         6,  'WORKSPACE', 'Y', 'SYSTEM'),
    ('CALENDAR',       '팀 캘린더',         '/calendar',        'calendar',       7,  'WORKSPACE', 'Y', 'SYSTEM'),
    ('LEAVE_STATUS',   '사원별 연차 현황',  '/leave/status',    'leave-status',   8,  'WORKSPACE', 'Y', 'SYSTEM'),
    ('MY_LEAVE_LIST',  '연차 신청 내역',    '/leave/my-list',   'list',           9,  'WORKSPACE', 'Y', 'SYSTEM'),
    ('BONUS_LEAVE',    '포상 휴가 정책',    '/settings/bonus-leave',   'bonus',  10, 'SHORTCUT',  'Y', 'SYSTEM'),
    ('LEAVE_TYPES',    '휴가 종류',         '/settings/leave-types',   'types',  11, 'SHORTCUT',  'Y', 'SYSTEM'),
    ('DOCUMENT_TYPES', '서류 유형',         '/settings/document-types','doc',    12, 'SHORTCUT',  'Y', 'SYSTEM'),
    ('ROLES',          '역할/권한',         '/settings/roles',         'role',   13, 'SHORTCUT',  'Y', 'SYSTEM');

-- ============================================================
-- 역할-메뉴 권한 매핑 (permissions.md 섹션 9.2 기준)
-- X 항목은 미삽입 (read_yn=N 행 불필요)
-- ============================================================
INSERT INTO map_role_menu (role_code, menu_code, read_yn, write_yn, delete_yn, use_yn, i_user)
VALUES
    -- DASHBOARD: 전 역할 R
    ('ADMIN',    'DASHBOARD',     'Y', 'N', 'N', 'Y', 'SYSTEM'),
    ('MANAGER',  'DASHBOARD',     'Y', 'N', 'N', 'Y', 'SYSTEM'),
    ('EMPLOYEE', 'DASHBOARD',     'Y', 'N', 'N', 'Y', 'SYSTEM'),
    -- NOTICES: ADMIN R/W/D, MANAGER/EMPLOYEE R
    ('ADMIN',    'NOTICES',       'Y', 'Y', 'Y', 'Y', 'SYSTEM'),
    ('MANAGER',  'NOTICES',       'Y', 'N', 'N', 'Y', 'SYSTEM'),
    ('EMPLOYEE', 'NOTICES',       'Y', 'N', 'N', 'Y', 'SYSTEM'),
    -- COMPANY: ADMIN R/W, MANAGER/EMPLOYEE R
    ('ADMIN',    'COMPANY',       'Y', 'Y', 'N', 'Y', 'SYSTEM'),
    ('MANAGER',  'COMPANY',       'Y', 'N', 'N', 'Y', 'SYSTEM'),
    ('EMPLOYEE', 'COMPANY',       'Y', 'N', 'N', 'Y', 'SYSTEM'),
    -- EMPLOYEES: ADMIN R/W/D, MANAGER/EMPLOYEE R
    ('ADMIN',    'EMPLOYEES',     'Y', 'Y', 'Y', 'Y', 'SYSTEM'),
    ('MANAGER',  'EMPLOYEES',     'Y', 'N', 'N', 'Y', 'SYSTEM'),
    ('EMPLOYEE', 'EMPLOYEES',     'Y', 'N', 'N', 'Y', 'SYSTEM'),
    -- LEAVE_REQUEST: 전 역할 R
    ('ADMIN',    'LEAVE_REQUEST', 'Y', 'N', 'N', 'Y', 'SYSTEM'),
    ('MANAGER',  'LEAVE_REQUEST', 'Y', 'N', 'N', 'Y', 'SYSTEM'),
    ('EMPLOYEE', 'LEAVE_REQUEST', 'Y', 'N', 'N', 'Y', 'SYSTEM'),
    -- MY_INFO: 전 역할 R
    ('ADMIN',    'MY_INFO',       'Y', 'N', 'N', 'Y', 'SYSTEM'),
    ('MANAGER',  'MY_INFO',       'Y', 'N', 'N', 'Y', 'SYSTEM'),
    ('EMPLOYEE', 'MY_INFO',       'Y', 'N', 'N', 'Y', 'SYSTEM'),
    -- CALENDAR: 전 역할 R
    ('ADMIN',    'CALENDAR',      'Y', 'N', 'N', 'Y', 'SYSTEM'),
    ('MANAGER',  'CALENDAR',      'Y', 'N', 'N', 'Y', 'SYSTEM'),
    ('EMPLOYEE', 'CALENDAR',      'Y', 'N', 'N', 'Y', 'SYSTEM'),
    -- LEAVE_STATUS: ADMIN/MANAGER R, EMPLOYEE X
    ('ADMIN',    'LEAVE_STATUS',  'Y', 'N', 'N', 'Y', 'SYSTEM'),
    ('MANAGER',  'LEAVE_STATUS',  'Y', 'N', 'N', 'Y', 'SYSTEM'),
    -- MY_LEAVE_LIST: EMPLOYEE R, ADMIN/MANAGER X
    ('EMPLOYEE', 'MY_LEAVE_LIST', 'Y', 'N', 'N', 'Y', 'SYSTEM'),
    -- BONUS_LEAVE: ADMIN R/W/D, MANAGER/EMPLOYEE X
    ('ADMIN',    'BONUS_LEAVE',   'Y', 'Y', 'Y', 'Y', 'SYSTEM'),
    -- LEAVE_TYPES: ADMIN R/W/D, MANAGER/EMPLOYEE X
    ('ADMIN',    'LEAVE_TYPES',   'Y', 'Y', 'Y', 'Y', 'SYSTEM'),
    -- DOCUMENT_TYPES: ADMIN R/W/D, MANAGER/EMPLOYEE X
    ('ADMIN',    'DOCUMENT_TYPES','Y', 'Y', 'Y', 'Y', 'SYSTEM'),
    -- ROLES: ADMIN R/W/D, MANAGER/EMPLOYEE X
    ('ADMIN',    'ROLES',         'Y', 'Y', 'Y', 'Y', 'SYSTEM');

-- ============================================================
-- 휴가 종류 (7종)
-- ============================================================
INSERT INTO mst_leave_type (type_code, type_name, deduct_yn, deduct_hours, color_code, description, use_yn, i_user)
VALUES
    ('ANNUAL',     '연차',    'Y', 8.0, '#4A90D9', '연차 휴가 (1일 = 8시간)',           'Y', 'SYSTEM'),
    ('HALF_AM',    '오전반차', 'Y', 4.0, '#7EC8E3', '오전 반차 (오전 근무 중 사용)',     'Y', 'SYSTEM'),
    ('HALF_PM',    '오후반차', 'Y', 4.0, '#7EC8E3', '오후 반차 (오후 근무 중 사용)',     'Y', 'SYSTEM'),
    ('TIME',       '시차',    'Y', 1.0, '#A8D8A8', '시간 단위 연차 (1시간 단위)',        'Y', 'SYSTEM'),
    ('CONDOLENCE', '경조사',  'N', 0.0, '#F4A261', '경조사 휴가 (연차 미차감)',          'Y', 'SYSTEM'),
    ('SICK',       '병가',    'N', 0.0, '#E07575', '병가 (연차 미차감)',                'Y', 'SYSTEM'),
    ('OFFICIAL',   '공가',    'N', 0.0, '#B39DDB', '공무/공가 (연차 미차감)',           'Y', 'SYSTEM');

-- ============================================================
-- 서류 유형 (4종)
-- ============================================================
INSERT INTO mst_document_type (type_code, type_name, type_order, use_yn, i_user)
VALUES
    ('LABOR',   '근로계약서',   1, 'Y', 'SYSTEM'),
    ('SALARY',  '연봉계약서',   2, 'Y', 'SYSTEM'),
    ('PAYSLIP', '급여명세서',   3, 'Y', 'SYSTEM'),
    ('TAX',     '연말정산자료', 4, 'Y', 'SYSTEM');

-- ============================================================
-- 근무 설정 (기본값 1건)
-- ============================================================
INSERT INTO mst_work_setting (work_start_time, work_end_time, lunch_start_time, lunch_end_time, annual_leave_base, full_day_hours, use_yn, i_user)
VALUES ('09:00', '18:00', '12:00', '13:00', 15, 8, 'Y', 'SYSTEM');

-- ============================================================
-- 포상 휴가 정책 (3건)
-- ============================================================
INSERT INTO mst_bonus_leave (years, bonus_days, description, use_yn, i_user)
VALUES
    (3,  3, '근속 3년 이상 포상 휴가 +3일',  'Y', 'SYSTEM'),
    (5,  5, '근속 5년 이상 포상 휴가 +5일',  'Y', 'SYSTEM'),
    (10, 10,'근속 10년 이상 포상 휴가 +10일', 'Y', 'SYSTEM');
