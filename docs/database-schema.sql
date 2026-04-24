-- ============================================================
-- Rootian HR Backend - Database Schema
-- PostgreSQL 15
-- 논리적 FK 방식 (물리적 FK 사용 안 함)
-- ============================================================


-- ============================================================
-- 부서 마스터
-- ============================================================
CREATE TABLE mst_department (
    dept_seq        BIGSERIAL PRIMARY KEY,
    dept_name       VARCHAR(100) NOT NULL,
    description     VARCHAR(500),
    use_yn          CHAR(1) DEFAULT 'Y',
    i_user          VARCHAR(50),
    i_date          TIMESTAMPTZ DEFAULT NOW(),
    u_user          VARCHAR(50),
    u_date          TIMESTAMPTZ DEFAULT NOW()
);
COMMENT ON TABLE  mst_department             IS '부서 마스터';
COMMENT ON COLUMN mst_department.dept_seq    IS '부서 일련번호';
COMMENT ON COLUMN mst_department.dept_name   IS '부서명';
COMMENT ON COLUMN mst_department.description IS '부서 설명';
COMMENT ON COLUMN mst_department.use_yn      IS '사용여부 (Y/N)';


-- ============================================================
-- 역할 마스터
-- ============================================================
CREATE TABLE mst_role (
    role_code       VARCHAR(10) PRIMARY KEY,
    role_name       VARCHAR(100) NOT NULL,
    description     VARCHAR(500),
    use_yn          CHAR(1) DEFAULT 'Y',
    i_user          VARCHAR(50),
    i_date          TIMESTAMPTZ DEFAULT NOW(),
    u_user          VARCHAR(50),
    u_date          TIMESTAMPTZ DEFAULT NOW()
);
COMMENT ON TABLE  mst_role             IS '역할 마스터';
COMMENT ON COLUMN mst_role.role_code   IS '역할 코드 (ADMIN/MANAGER/EMPLOYEE)';
COMMENT ON COLUMN mst_role.role_name   IS '역할명';
COMMENT ON COLUMN mst_role.description IS '역할 설명';


-- ============================================================
-- 사용자 마스터
-- ============================================================
CREATE TABLE mst_user (
    user_seq        BIGSERIAL PRIMARY KEY,
    emp_no          VARCHAR(20) NOT NULL,
    user_name       VARCHAR(100) NOT NULL,
    nick_name       VARCHAR(50),
    email           VARCHAR(100) NOT NULL,
    password_hash   VARCHAR(255) NOT NULL,
    phone           VARCHAR(20),
    birth_date      DATE,
    hire_date       DATE NOT NULL,
    leave_date      DATE,
    address         VARCHAR(500),
    profile_image   VARCHAR(500),
    dept_seq        BIGINT NULL,
    position_nm     VARCHAR(100),
    role_code       VARCHAR(10) DEFAULT 'EMPLOYEE',
    emp_status      VARCHAR(20) DEFAULT 'ACTIVE',
    last_login_date TIMESTAMPTZ,
    use_yn          CHAR(1) DEFAULT 'Y',
    i_user          VARCHAR(50),
    i_date          TIMESTAMPTZ DEFAULT NOW(),
    u_user          VARCHAR(50),
    u_date          TIMESTAMPTZ DEFAULT NOW()
);
COMMENT ON TABLE  mst_user                 IS '사용자 마스터';
COMMENT ON COLUMN mst_user.user_seq        IS '사용자 일련번호';
COMMENT ON COLUMN mst_user.emp_no          IS '사번 (RT-0046 등)';
COMMENT ON COLUMN mst_user.user_name       IS '이름';
COMMENT ON COLUMN mst_user.nick_name       IS '표시명/닉네임 (수민, 지훈 등)';
COMMENT ON COLUMN mst_user.email           IS '이메일 (로그인 ID)';
COMMENT ON COLUMN mst_user.password_hash   IS '비밀번호 해시 (bcrypt)';
COMMENT ON COLUMN mst_user.phone           IS '휴대전화';
COMMENT ON COLUMN mst_user.birth_date      IS '생년월일';
COMMENT ON COLUMN mst_user.hire_date       IS '입사일';
COMMENT ON COLUMN mst_user.leave_date      IS '퇴사일';
COMMENT ON COLUMN mst_user.address         IS '주소';
COMMENT ON COLUMN mst_user.profile_image   IS '프로필 이미지 경로';
COMMENT ON COLUMN mst_user.dept_seq        IS '부서 일련번호 (논리적 FK: mst_department.dept_seq)';
COMMENT ON COLUMN mst_user.position_nm     IS '직책명';
COMMENT ON COLUMN mst_user.role_code       IS '권한코드 (ADMIN/MANAGER/EMPLOYEE)';
COMMENT ON COLUMN mst_user.emp_status      IS '재직상태 (ACTIVE/LEAVE/RESIGNED)';
COMMENT ON COLUMN mst_user.last_login_date IS '마지막 로그인 일시';


-- ============================================================
-- 사용자 세션 (JWT Refresh Token)
-- ============================================================
CREATE TABLE dat_user_session (
    session_seq     BIGSERIAL PRIMARY KEY,
    user_seq        BIGINT NOT NULL,
    refresh_token   VARCHAR(500) NOT NULL,
    keep_login_yn   CHAR(1) DEFAULT 'N',
    ip_address      VARCHAR(45),
    expire_date     TIMESTAMPTZ NOT NULL,
    i_date          TIMESTAMPTZ DEFAULT NOW()
);
COMMENT ON TABLE  dat_user_session                IS '사용자 세션 (JWT Refresh Token)';
COMMENT ON COLUMN dat_user_session.session_seq    IS '세션 일련번호';
COMMENT ON COLUMN dat_user_session.user_seq       IS '사용자 일련번호 (논리적 FK: mst_user.user_seq)';
COMMENT ON COLUMN dat_user_session.refresh_token  IS 'JWT Refresh Token';
COMMENT ON COLUMN dat_user_session.keep_login_yn  IS '로그인 상태 유지 (Y=30일/N=1일)';
COMMENT ON COLUMN dat_user_session.ip_address     IS '접속 IP (감사용)';
COMMENT ON COLUMN dat_user_session.expire_date    IS '토큰 만료일시';
COMMENT ON COLUMN dat_user_session.i_date         IS '세션 생성일시 (로그인 시각)';


-- ============================================================
-- 회사 정보 마스터 (단일 레코드)
-- ============================================================
CREATE TABLE mst_company (
    company_seq      BIGSERIAL PRIMARY KEY,
    company_name     VARCHAR(100) NOT NULL,
    company_slogan   VARCHAR(500),
    ceo_name         VARCHAR(100),
    biz_no           VARCHAR(20),
    biz_type         VARCHAR(100),
    biz_item         VARCHAR(100),
    phone            VARCHAR(20),
    fax              VARCHAR(20),
    email            VARCHAR(100),
    website          VARCHAR(200),
    address          VARCHAR(500),
    established_year INTEGER,
    logo_image       VARCHAR(500),
    use_yn           CHAR(1) DEFAULT 'Y',
    i_user           VARCHAR(50),
    i_date           TIMESTAMPTZ DEFAULT NOW(),
    u_user           VARCHAR(50),
    u_date           TIMESTAMPTZ DEFAULT NOW()
);
COMMENT ON TABLE  mst_company                  IS '회사 정보 마스터';
COMMENT ON COLUMN mst_company.company_seq      IS '회사 일련번호';
COMMENT ON COLUMN mst_company.company_name     IS '회사명';
COMMENT ON COLUMN mst_company.company_slogan   IS '회사 슬로건';
COMMENT ON COLUMN mst_company.ceo_name         IS '대표이사';
COMMENT ON COLUMN mst_company.biz_no           IS '사업자번호';
COMMENT ON COLUMN mst_company.biz_type         IS '업태';
COMMENT ON COLUMN mst_company.biz_item         IS '업종';
COMMENT ON COLUMN mst_company.phone            IS '전화번호';
COMMENT ON COLUMN mst_company.fax              IS '팩스';
COMMENT ON COLUMN mst_company.email            IS '대표 이메일';
COMMENT ON COLUMN mst_company.website          IS '웹사이트';
COMMENT ON COLUMN mst_company.address          IS '주소';
COMMENT ON COLUMN mst_company.established_year IS '설립연도';
COMMENT ON COLUMN mst_company.logo_image       IS '로고 이미지 경로';


-- ============================================================
-- 근무 설정
-- ============================================================
CREATE TABLE mst_work_setting (
    work_setting_seq    BIGSERIAL PRIMARY KEY,
    work_start_time     VARCHAR(5),
    work_end_time       VARCHAR(5),
    lunch_start_time    VARCHAR(5),
    lunch_end_time      VARCHAR(5),
    annual_leave_base   INTEGER DEFAULT 15,
    full_day_hours      INTEGER DEFAULT 8,
    use_yn              CHAR(1) DEFAULT 'Y',
    i_user              VARCHAR(50),
    i_date              TIMESTAMPTZ DEFAULT NOW(),
    u_user              VARCHAR(50),
    u_date              TIMESTAMPTZ DEFAULT NOW()
);
COMMENT ON TABLE  mst_work_setting                   IS '근무 설정';
COMMENT ON COLUMN mst_work_setting.work_setting_seq  IS '근무설정 일련번호';
COMMENT ON COLUMN mst_work_setting.work_start_time   IS '출근 시간 (HH:MM)';
COMMENT ON COLUMN mst_work_setting.work_end_time     IS '퇴근 시간 (HH:MM)';
COMMENT ON COLUMN mst_work_setting.lunch_start_time  IS '점심 시작 (HH:MM)';
COMMENT ON COLUMN mst_work_setting.lunch_end_time    IS '점심 종료 (HH:MM)';
COMMENT ON COLUMN mst_work_setting.annual_leave_base IS '기본 연차 일수';
COMMENT ON COLUMN mst_work_setting.full_day_hours    IS '하루 근무 시간';


-- ============================================================
-- 휴가 종류 마스터
-- ============================================================
CREATE TABLE mst_leave_type (
    type_code       VARCHAR(20) PRIMARY KEY,
    type_name       VARCHAR(100) NOT NULL,
    deduct_yn       CHAR(1) DEFAULT 'Y',
    deduct_hours    NUMERIC(5,2) DEFAULT 8.0,
    color_code      VARCHAR(20),
    description     VARCHAR(500),
    use_yn          CHAR(1) DEFAULT 'Y',
    i_user          VARCHAR(50),
    i_date          TIMESTAMPTZ DEFAULT NOW(),
    u_user          VARCHAR(50),
    u_date          TIMESTAMPTZ DEFAULT NOW()
);
COMMENT ON TABLE  mst_leave_type              IS '휴가 종류 마스터';
COMMENT ON COLUMN mst_leave_type.type_code    IS '휴가 코드 PK (ANNUAL/HALF_AM/HALF_PM/TIME/CONDOLENCE/SICK/OFFICIAL)';
COMMENT ON COLUMN mst_leave_type.type_name    IS '휴가명 (연차/오전반차/오후반차/시차/경조사/병가/공가)';
COMMENT ON COLUMN mst_leave_type.deduct_yn    IS '연차 잔여 차감 여부 (Y=차감, N=차감안함 - 경조/공가 등)';
COMMENT ON COLUMN mst_leave_type.deduct_hours IS '기본 차감 시간 (연차 8h / 반차 4h / 시차 1h 등)';
COMMENT ON COLUMN mst_leave_type.color_code   IS '캘린더 표시 색상 (#RRGGBB)';
COMMENT ON COLUMN mst_leave_type.description  IS '설명';


-- ============================================================
-- 포상 휴가 정책 마스터
-- ============================================================
CREATE TABLE mst_bonus_leave (
    bonus_seq       BIGSERIAL PRIMARY KEY,
    years           INTEGER NOT NULL,
    bonus_days      INTEGER NOT NULL,
    description     VARCHAR(500),
    use_yn          CHAR(1) DEFAULT 'Y',
    i_user          VARCHAR(50),
    i_date          TIMESTAMPTZ DEFAULT NOW(),
    u_user          VARCHAR(50),
    u_date          TIMESTAMPTZ DEFAULT NOW()
);
COMMENT ON TABLE  mst_bonus_leave              IS '포상 휴가 정책 마스터';
COMMENT ON COLUMN mst_bonus_leave.bonus_seq    IS '일련번호';
COMMENT ON COLUMN mst_bonus_leave.years        IS '근속연수';
COMMENT ON COLUMN mst_bonus_leave.bonus_days   IS '포상 일수';
COMMENT ON COLUMN mst_bonus_leave.description  IS '설명';


-- ============================================================
-- 연차 현황 (부여/사용/잔여, 시간 단위)
-- ============================================================
CREATE TABLE dat_leave_status (
    status_seq      BIGSERIAL PRIMARY KEY,
    user_seq        BIGINT NOT NULL,
    grant_date      DATE NOT NULL,
    base_hours      NUMERIC(7,2) DEFAULT 0,
    bonus_hours     NUMERIC(7,2) DEFAULT 0,
    total_hours     NUMERIC(7,2) DEFAULT 0,
    used_hours      NUMERIC(7,2) DEFAULT 0,
    remain_hours    NUMERIC(7,2) DEFAULT 0,
    use_yn          CHAR(1) DEFAULT 'Y',
    i_user          VARCHAR(50),
    i_date          TIMESTAMPTZ DEFAULT NOW(),
    u_user          VARCHAR(50),
    u_date          TIMESTAMPTZ DEFAULT NOW()
);
COMMENT ON TABLE  dat_leave_status              IS '연차 현황 (부여/사용/잔여)';
COMMENT ON COLUMN dat_leave_status.status_seq   IS '현황 일련번호';
COMMENT ON COLUMN dat_leave_status.user_seq     IS '사용자 일련번호 (논리적 FK: mst_user.user_seq)';
COMMENT ON COLUMN dat_leave_status.grant_date   IS '부여일';
COMMENT ON COLUMN dat_leave_status.base_hours   IS '기본 연차 시간 (근속 기반)';
COMMENT ON COLUMN dat_leave_status.bonus_hours  IS '추가 연차 시간 (포상/수동 조정)';
COMMENT ON COLUMN dat_leave_status.total_hours  IS '총 부여 시간 (base_hours + bonus_hours)';
COMMENT ON COLUMN dat_leave_status.used_hours   IS '사용 완료 시간';
COMMENT ON COLUMN dat_leave_status.remain_hours IS '잔여 시간';


-- ============================================================
-- 연차 현황 변동 이력 (시간 단위)
-- ============================================================
CREATE TABLE his_leave_status (
    leave_his_seq   BIGSERIAL PRIMARY KEY,
    user_seq        BIGINT NOT NULL,
    change_date     DATE NOT NULL,
    change_type     VARCHAR(20) NOT NULL,
    change_hours    NUMERIC(6,2) NOT NULL,
    before_remain   NUMERIC(7,2),
    after_remain    NUMERIC(7,2),
    ref_type        VARCHAR(20),
    ref_seq         BIGINT,
    remark          VARCHAR(500)
);
COMMENT ON TABLE  his_leave_status                IS '연차 현황 변동 이력';
COMMENT ON COLUMN his_leave_status.leave_his_seq  IS '이력 일련번호';
COMMENT ON COLUMN his_leave_status.user_seq       IS '사용자 일련번호 (논리적 FK: mst_user.user_seq)';
COMMENT ON COLUMN his_leave_status.change_date    IS '변동일';
COMMENT ON COLUMN his_leave_status.change_type    IS '변동 유형 (GRANT/USE/CANCEL/EXPIRE/ADJUST)';
COMMENT ON COLUMN his_leave_status.change_hours   IS '변동 시간 (+부여, -사용)';
COMMENT ON COLUMN his_leave_status.before_remain  IS '변경 전 잔여 시간';
COMMENT ON COLUMN his_leave_status.after_remain   IS '변경 후 잔여 시간';
COMMENT ON COLUMN his_leave_status.ref_type       IS '참조 유형 (LEAVE_REQUEST/ADJUST 등)';
COMMENT ON COLUMN his_leave_status.ref_seq        IS '참조 seq';
COMMENT ON COLUMN his_leave_status.remark         IS '비고';


-- ============================================================
-- 연차/휴가 신청 (시간 단위 차감)
-- ============================================================
CREATE TABLE dat_leave_request (
    request_seq     BIGSERIAL PRIMARY KEY,
    user_seq        BIGINT NOT NULL,
    type_code       VARCHAR(20) NOT NULL,
    start_date      DATE NOT NULL,
    end_date        DATE NOT NULL,
    start_time      VARCHAR(5),
    end_time        VARCHAR(5),
    deduct_hours    NUMERIC(6,2) NOT NULL DEFAULT 0,
    reason          VARCHAR(500),
    req_status      VARCHAR(20) DEFAULT 'COMPLETED',
    req_date        TIMESTAMPTZ DEFAULT NOW(),
    approve_date    TIMESTAMPTZ,
    approve_user    BIGINT,
    reject_reason   VARCHAR(500),
    cancel_date     TIMESTAMPTZ,
    cancel_reason   VARCHAR(500),
    use_yn          CHAR(1) DEFAULT 'Y',
    i_user          VARCHAR(50),
    i_date          TIMESTAMPTZ DEFAULT NOW(),
    u_user          VARCHAR(50),
    u_date          TIMESTAMPTZ DEFAULT NOW()
);
COMMENT ON TABLE  dat_leave_request                IS '연차/휴가 신청 (시간 단위 차감)';
COMMENT ON COLUMN dat_leave_request.request_seq    IS '신청 일련번호';
COMMENT ON COLUMN dat_leave_request.user_seq       IS '신청자 (논리적 FK: mst_user.user_seq)';
COMMENT ON COLUMN dat_leave_request.type_code      IS '휴가 코드 (논리적 FK: mst_leave_type.type_code)';
COMMENT ON COLUMN dat_leave_request.start_date     IS '시작일';
COMMENT ON COLUMN dat_leave_request.end_date       IS '종료일';
COMMENT ON COLUMN dat_leave_request.start_time     IS '시작 시각 HH:MM (반차/시차용, 연차는 NULL)';
COMMENT ON COLUMN dat_leave_request.end_time       IS '종료 시각 HH:MM (반차/시차용, 연차는 NULL)';
COMMENT ON COLUMN dat_leave_request.deduct_hours   IS '실제 차감 시간 (연차 1일=8h, 반차=4h, 시차=1~3h)';
COMMENT ON COLUMN dat_leave_request.reason         IS '사유';
COMMENT ON COLUMN dat_leave_request.req_status     IS '상태 (COMPLETED/CANCELED)';
COMMENT ON COLUMN dat_leave_request.req_date       IS '신청일시';
COMMENT ON COLUMN dat_leave_request.approve_date   IS '승인일시';
COMMENT ON COLUMN dat_leave_request.approve_user   IS '승인자 (논리적 FK: mst_user.user_seq)';
COMMENT ON COLUMN dat_leave_request.reject_reason  IS '반려 사유';
COMMENT ON COLUMN dat_leave_request.cancel_date    IS '취소일시';
COMMENT ON COLUMN dat_leave_request.cancel_reason  IS '취소 사유';


-- ============================================================
-- 공지사항
-- ============================================================
CREATE TABLE dat_notice (
    notice_seq      BIGSERIAL PRIMARY KEY,
    tag_code        VARCHAR(20) DEFAULT 'NOTICE',
    title           VARCHAR(100) NOT NULL,
    content         TEXT NOT NULL,
    pinned_yn       CHAR(1) DEFAULT 'N',
    view_count      INTEGER DEFAULT 0,
    publish_date    TIMESTAMPTZ DEFAULT NOW(),
    use_yn          CHAR(1) DEFAULT 'Y',
    i_user          VARCHAR(50),
    i_date          TIMESTAMPTZ DEFAULT NOW(),
    u_user          VARCHAR(50),
    u_date          TIMESTAMPTZ DEFAULT NOW()
);
COMMENT ON TABLE  dat_notice              IS '공지사항';
COMMENT ON COLUMN dat_notice.notice_seq   IS '공지 일련번호';
COMMENT ON COLUMN dat_notice.tag_code     IS '태그 (NOTICE/HR/WELFARE/ETC)';
COMMENT ON COLUMN dat_notice.title        IS '제목';
COMMENT ON COLUMN dat_notice.content      IS '내용';
COMMENT ON COLUMN dat_notice.pinned_yn    IS '상단 고정 여부';
COMMENT ON COLUMN dat_notice.view_count   IS '조회수';
COMMENT ON COLUMN dat_notice.publish_date IS '게시일시';


-- ============================================================
-- 알림
-- ============================================================
CREATE TABLE dat_notification (
    notification_seq    BIGSERIAL PRIMARY KEY,
    user_seq            BIGINT NOT NULL,
    noti_type           VARCHAR(20) NOT NULL,
    title               VARCHAR(100) NOT NULL,
    content             VARCHAR(500),
    ref_type            VARCHAR(20),
    ref_seq             BIGINT,
    link_url            VARCHAR(500),
    read_yn             CHAR(1) DEFAULT 'N',
    read_date           TIMESTAMPTZ
);
COMMENT ON TABLE  dat_notification                  IS '알림';
COMMENT ON COLUMN dat_notification.notification_seq IS '알림 일련번호';
COMMENT ON COLUMN dat_notification.user_seq         IS '수신자 (논리적 FK: mst_user.user_seq)';
COMMENT ON COLUMN dat_notification.noti_type        IS '알림 유형 (NOTICE/LEAVE_CREATED/LEAVE_CANCELED 등)';
COMMENT ON COLUMN dat_notification.title            IS '알림 제목';
COMMENT ON COLUMN dat_notification.content          IS '알림 내용';
COMMENT ON COLUMN dat_notification.ref_type         IS '참조 유형 (NOTICE/LEAVE 등)';
COMMENT ON COLUMN dat_notification.ref_seq          IS '참조 대상 seq';
COMMENT ON COLUMN dat_notification.link_url         IS '연결 URL';
COMMENT ON COLUMN dat_notification.read_yn          IS '읽음 여부';
COMMENT ON COLUMN dat_notification.read_date        IS '읽은 일시';


-- ============================================================
-- 서류 유형 마스터
-- ============================================================
CREATE TABLE mst_document_type (
    type_code       VARCHAR(10) PRIMARY KEY,
    type_name       VARCHAR(100) NOT NULL,
    type_order      INTEGER DEFAULT 0,
    use_yn          CHAR(1) DEFAULT 'Y',
    i_user          VARCHAR(50),
    i_date          TIMESTAMPTZ DEFAULT NOW(),
    u_user          VARCHAR(50),
    u_date          TIMESTAMPTZ DEFAULT NOW()
);
COMMENT ON TABLE  mst_document_type            IS '서류 유형 마스터';
COMMENT ON COLUMN mst_document_type.type_code  IS '서류 유형 코드 PK (LABOR/SALARY/PAYSLIP/TAX)';
COMMENT ON COLUMN mst_document_type.type_name  IS '서류 유형명 (근로계약서/연봉계약서/급여명세서/연말정산자료)';
COMMENT ON COLUMN mst_document_type.type_order IS '정렬 순서';


-- ============================================================
-- 사원별 서류 파일
-- ============================================================
CREATE TABLE dat_employee_document (
    doc_seq         BIGSERIAL PRIMARY KEY,
    user_seq        BIGINT NOT NULL,
    type_code       VARCHAR(10) NOT NULL,
    file_name       VARCHAR(255) NOT NULL,
    file_path       VARCHAR(500) NOT NULL,
    file_size       BIGINT,
    file_ext        VARCHAR(20),
    doc_title       VARCHAR(100),
    doc_year        INTEGER,
    doc_month       INTEGER,
    use_yn          CHAR(1) DEFAULT 'Y',
    i_user          VARCHAR(50),
    i_date          TIMESTAMPTZ DEFAULT NOW(),
    u_user          VARCHAR(50),
    u_date          TIMESTAMPTZ DEFAULT NOW()
);
COMMENT ON TABLE  dat_employee_document           IS '사원 서류 파일';
COMMENT ON COLUMN dat_employee_document.doc_seq   IS '서류 일련번호';
COMMENT ON COLUMN dat_employee_document.user_seq  IS '대상 사용자 (논리적 FK: mst_user.user_seq)';
COMMENT ON COLUMN dat_employee_document.type_code IS '서류 유형 코드 (논리적 FK: mst_document_type.type_code)';
COMMENT ON COLUMN dat_employee_document.file_name IS '원본 파일명';
COMMENT ON COLUMN dat_employee_document.file_path IS '저장 경로';
COMMENT ON COLUMN dat_employee_document.file_size IS '파일 크기 (bytes)';
COMMENT ON COLUMN dat_employee_document.file_ext  IS '파일 확장자';
COMMENT ON COLUMN dat_employee_document.doc_title IS '서류 표시명';
COMMENT ON COLUMN dat_employee_document.doc_year  IS '대상 연도 (급여명세서 등)';
COMMENT ON COLUMN dat_employee_document.doc_month IS '대상 월';


-- ============================================================
-- 메뉴 마스터
-- ============================================================
CREATE TABLE mst_menu (
    menu_code       VARCHAR(30) PRIMARY KEY,
    menu_name       VARCHAR(100) NOT NULL,
    menu_url        VARCHAR(200),
    menu_icon       VARCHAR(50),
    menu_order      INTEGER DEFAULT 0,
    menu_group      VARCHAR(20),
    use_yn          CHAR(1) DEFAULT 'Y',
    i_user          VARCHAR(50),
    i_date          TIMESTAMPTZ DEFAULT NOW(),
    u_user          VARCHAR(50),
    u_date          TIMESTAMPTZ DEFAULT NOW()
);
COMMENT ON TABLE  mst_menu            IS '메뉴 마스터';
COMMENT ON COLUMN mst_menu.menu_code  IS '메뉴 코드 PK (DASHBOARD/LEAVE_LIST/LEAVE_STATUS/EMPLOYEES 등)';
COMMENT ON COLUMN mst_menu.menu_name  IS '메뉴명';
COMMENT ON COLUMN mst_menu.menu_url   IS '라우트 경로';
COMMENT ON COLUMN mst_menu.menu_icon  IS '아이콘 키';
COMMENT ON COLUMN mst_menu.menu_order IS '정렬 순서';
COMMENT ON COLUMN mst_menu.menu_group IS '메뉴 그룹 (WORKSPACE/SHORTCUT)';


-- ============================================================
-- 역할별 메뉴 권한 매핑
-- ============================================================
CREATE TABLE map_role_menu (
    role_code       VARCHAR(10) NOT NULL,
    menu_code       VARCHAR(30) NOT NULL,
    read_yn         CHAR(1) DEFAULT 'Y',
    write_yn        CHAR(1) DEFAULT 'N',
    delete_yn       CHAR(1) DEFAULT 'N',
    use_yn          CHAR(1) DEFAULT 'Y',
    i_user          VARCHAR(50),
    i_date          TIMESTAMPTZ DEFAULT NOW(),
    u_user          VARCHAR(50),
    u_date          TIMESTAMPTZ DEFAULT NOW(),
    PRIMARY KEY (role_code, menu_code)
);
COMMENT ON TABLE  map_role_menu           IS '역할-메뉴 권한 매핑';
COMMENT ON COLUMN map_role_menu.role_code IS '역할 코드 (논리적 FK: mst_role.role_code)';
COMMENT ON COLUMN map_role_menu.menu_code IS '메뉴 코드 (논리적 FK: mst_menu.menu_code)';
COMMENT ON COLUMN map_role_menu.read_yn   IS '조회 권한 (메뉴 노출)';
COMMENT ON COLUMN map_role_menu.write_yn  IS '등록/수정 권한';
COMMENT ON COLUMN map_role_menu.delete_yn IS '삭제 권한';


-- ============================================================
-- UNIQUE 인덱스 (중복 방지)
-- ============================================================
CREATE UNIQUE INDEX idx_mst_user_email         ON mst_user(email)  WHERE use_yn = 'Y';
CREATE UNIQUE INDEX idx_mst_user_emp_no        ON mst_user(emp_no) WHERE use_yn = 'Y';
CREATE UNIQUE INDEX idx_mst_bonus_leave_years  ON mst_bonus_leave(years) WHERE use_yn = 'Y';
CREATE UNIQUE INDEX idx_dat_user_session_token ON dat_user_session(refresh_token);
