-- ============================================================
-- SCHEMA: Social Network Database Layer
-- ============================================================

-- 1. Bảng Users
CREATE TABLE users (
    user_id    INT          NOT NULL AUTO_INCREMENT,
    username   VARCHAR(50)  NOT NULL UNIQUE,
    email      VARCHAR(100) NOT NULL UNIQUE,
    password   VARCHAR(255) NOT NULL,
    created_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id)
);

-- 2. Bảng Posts (có cột is_deleted cho Soft Delete)
CREATE TABLE posts (
    post_id    INT          NOT NULL AUTO_INCREMENT,
    user_id    INT          NOT NULL,
    content    TEXT         NOT NULL,
    is_deleted BOOLEAN      NOT NULL DEFAULT FALSE,
    created_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (post_id),
    CONSTRAINT fk_posts_user
        FOREIGN KEY (user_id) REFERENCES users(user_id)
        ON DELETE CASCADE
);

-- 3. Bảng Likes
CREATE TABLE likes (
    like_id  INT NOT NULL AUTO_INCREMENT,
    post_id  INT NOT NULL,
    user_id  INT NOT NULL,
    PRIMARY KEY (like_id),
    UNIQUE KEY uq_like (post_id, user_id),          -- mỗi user chỉ like 1 lần/post
    CONSTRAINT fk_likes_post
        FOREIGN KEY (post_id) REFERENCES posts(post_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_likes_user
        FOREIGN KEY (user_id) REFERENCES users(user_id)
        ON DELETE CASCADE
);

-- 4. Bảng Comments
CREATE TABLE comments (
    comment_id INT          NOT NULL AUTO_INCREMENT,
    post_id    INT          NOT NULL,
    user_id    INT          NOT NULL,
    body       TEXT         NOT NULL,
    created_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (comment_id),
    CONSTRAINT fk_comments_post
        FOREIGN KEY (post_id) REFERENCES posts(post_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_comments_user
        FOREIGN KEY (user_id) REFERENCES users(user_id)
        ON DELETE CASCADE
);

-- 5. Bảng Friends
CREATE TABLE friends (
    friendship_id INT         NOT NULL AUTO_INCREMENT,
    user_id       INT         NOT NULL,
    friend_id     INT         NOT NULL,
    status        VARCHAR(20) NOT NULL DEFAULT 'pending',  -- 'pending' | 'accepted'
    PRIMARY KEY (friendship_id),
    UNIQUE KEY uq_friendship (user_id, friend_id),
    CONSTRAINT fk_friends_user
        FOREIGN KEY (user_id)   REFERENCES users(user_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_friends_friend
        FOREIGN KEY (friend_id) REFERENCES users(user_id)
        ON DELETE CASCADE
);

-- ============================================================
-- INDEX bắt buộc: tối ưu truy vấn sắp xếp theo thời gian
-- ============================================================
CREATE INDEX idx_posts_created_at ON posts(created_at);

-- 3 người dùng
INSERT INTO users (username, email, password) VALUES
    ('alice',   'alice@example.com',   SHA2('pass_alice', 256)),
    ('bob',     'bob@example.com',     SHA2('pass_bob',   256)),
    ('charlie', 'charlie@example.com', SHA2('pass_charlie', 256));

-- 3 bài viết
INSERT INTO posts (user_id, content) VALUES
    (1, 'Chào mọi người! Đây là bài viết đầu tiên của Alice.'),
    (2, 'Bob đang học MySQL Stored Procedures, rất thú vị!'),
    (3, 'Charlie chia sẻ: Hôm nay thời tiết đẹp quá.');

-- Lượt thích
INSERT INTO likes (post_id, user_id) VALUES
    (1, 2),   -- Bob thích bài của Alice
    (1, 3),   -- Charlie thích bài của Alice
    (2, 1),   -- Alice thích bài của Bob
    (3, 1);   -- Alice thích bài của Charlie

-- Bình luận
INSERT INTO comments (post_id, user_id, body) VALUES
    (1, 2, 'Chào Alice! Mình là Bob.'),
    (1, 3, 'Chào Alice! Mình là Charlie.'),
    (2, 3, 'Bob cố lên nhé!'),
    (3, 2, 'Đúng rồi, hôm nay đẹp lắm Charlie!');

-- Kết bạn (đã chấp nhận)
INSERT INTO friends (user_id, friend_id, status) VALUES
    (1, 2, 'accepted'),   -- Alice ↔ Bob
    (2, 1, 'accepted'),
    (1, 3, 'accepted'),   -- Alice ↔ Charlie
    (3, 1, 'accepted'),
    (2, 3, 'pending');    -- Bob gửi lời mời cho Charlie (chưa chấp nhận)