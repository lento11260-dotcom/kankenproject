-- LIKES 테이블 생성 SQL (Oracle)
-- 좋아요 정보를 저장하는 테이블

-- 시퀀스 생성
CREATE SEQUENCE likes_seq
    START WITH 1
    INCREMENT BY 1
    NOCACHE
    NOCYCLE;

-- LIKES 테이블 생성
CREATE TABLE LIKES (
    LIKE_ID NUMBER PRIMARY KEY,
    POST_ID NUMBER,
    COMMENT_ID NUMBER,
    USER_ID VARCHAR2(50) NOT NULL,
    REG_DATE DATE DEFAULT SYSDATE NOT NULL,
    CONSTRAINT CHK_LIKE_TARGET CHECK (
        (POST_ID IS NOT NULL AND COMMENT_ID IS NULL) OR 
        (POST_ID IS NULL AND COMMENT_ID IS NOT NULL)
    )
);

-- 인덱스 생성 (성능 향상)
CREATE INDEX IDX_LIKES_POST_ID ON LIKES(POST_ID);
CREATE INDEX IDX_LIKES_COMMENT_ID ON LIKES(COMMENT_ID);
CREATE INDEX IDX_LIKES_USER_ID ON LIKES(USER_ID);

-- 중복 좋아요 방지를 위한 유니크 제약조건
-- (게시글 좋아요: POST_ID와 USER_ID 조합이 유니크)
-- (댓글 좋아요: COMMENT_ID와 USER_ID 조합이 유니크)
-- 주의: Oracle에서는 함수 기반 인덱스나 조건부 유니크 인덱스를 사용해야 하므로,
-- 애플리케이션 레벨에서 중복 체크를 수행합니다 (LikeDAO.hasPostLike 메서드)

COMMIT;

