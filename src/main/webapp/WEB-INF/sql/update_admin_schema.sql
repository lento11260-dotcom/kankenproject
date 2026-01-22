-- 관리자 기능을 위한 데이터베이스 스키마 업데이트

-- users 테이블에 is_active 컬럼 추가
ALTER TABLE users ADD is_active CHAR(1) DEFAULT 'Y' CHECK (is_active IN ('Y', 'N'));

-- 방문 로그 테이블 생성
CREATE TABLE visit_log (
    visit_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id VARCHAR2(50) REFERENCES users(user_id) ON DELETE SET NULL,
    post_id NUMBER REFERENCES posts(post_id) ON DELETE SET NULL,
    ip_address VARCHAR2(45),
    user_agent VARCHAR2(500),
    visit_date TIMESTAMP DEFAULT SYSTIMESTAMP,
    referrer VARCHAR2(1000)
);

-- 게시물 조회수 테이블 생성
CREATE TABLE post_views (
    view_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    post_id NUMBER NOT NULL REFERENCES posts(post_id) ON DELETE CASCADE,
    view_date TIMESTAMP DEFAULT SYSTIMESTAMP,
    ip_address VARCHAR2(45)
);

-- 관리자 계정 생성 (기존에 없는 경우)
-- 비밀번호는 'admin123' (실제 운영환경에서는 반드시 변경 필요)
INSERT INTO users (user_id, password, name, email, is_admin, is_active)
SELECT 'admin', '8c6976e5b5410415bde908bd4dee15dfb167a9c873fc4bb8a81f6f2ab448a918', '관리자', 'admin@example.com', 'Y', 'Y'
FROM dual
WHERE NOT EXISTS (SELECT 1 FROM users WHERE user_id = 'admin');

-- posts 테이블에 deleted, deleted_by, deleted_at 컬럼 추가 (소프트 삭제용)
ALTER TABLE posts ADD (
    deleted CHAR(1) DEFAULT 'N' CHECK (deleted IN ('Y', 'N')),
    deleted_by VARCHAR2(50) REFERENCES users(user_id) ON DELETE SET NULL,
    deleted_at TIMESTAMP
);

-- posts 테이블에 view_count 컬럼 추가 (성능 최적화용)
ALTER TABLE posts ADD view_count NUMBER DEFAULT 0;

-- 인덱스 생성
CREATE INDEX idx_visit_log_date ON visit_log(visit_date);
CREATE INDEX idx_post_views_post ON post_views(post_id);

COMMIT;
