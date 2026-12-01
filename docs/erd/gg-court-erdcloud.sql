CREATE TABLE `users` (
	`id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '회원 ID',
	`provider` VARCHAR(20) NOT NULL COMMENT '소셜 로그인 제공자 / UK1',
	`provider_id` VARCHAR(255) NOT NULL COMMENT '제공자 측 회원 ID / UK1',
	`nickname` VARCHAR(20) NULL COMMENT '고정닉 / UK2 / 최초 설정 전 NULL',
	`role` VARCHAR(20) NOT NULL DEFAULT 'USER' COMMENT 'USER / ADMIN',
	`status` VARCHAR(20) NOT NULL DEFAULT 'ACTIVE' COMMENT 'ACTIVE / SUSPENDED / BANNED',
	`suspended_until` DATETIME(6) NULL COMMENT '일시 정지 종료 시각',
	`terms_agreed_at` DATETIME(6) NULL COMMENT '약관 동의 시각 / 동의 전 NULL',
	`created_at` DATETIME(6) NOT NULL COMMENT '가입 시각',
	`updated_at` DATETIME(6) NOT NULL COMMENT '수정 시각',
	PRIMARY KEY (`id`)
);

CREATE TABLE `notification_settings` (
	`id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '알림 설정 ID',
	`user_id` BIGINT NOT NULL COMMENT '회원 ID / UK / 회원당 1개',
	`verdict_comment_enabled` BOOLEAN NOT NULL DEFAULT TRUE COMMENT '내 판결의 댓글 알림',
	`comment_reply_enabled` BOOLEAN NOT NULL DEFAULT TRUE COMMENT '내 댓글의 답글 알림',
	`verdict_closed_enabled` BOOLEAN NOT NULL DEFAULT TRUE COMMENT '투표한 판결의 마감 알림',
	`created_at` DATETIME(6) NOT NULL COMMENT '생성 시각',
	`updated_at` DATETIME(6) NOT NULL COMMENT '수정 시각',
	PRIMARY KEY (`id`)
);

CREATE TABLE `riot_verifications` (
	`id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '티어 인증 ID',
	`user_id` BIGINT NOT NULL COMMENT '회원 ID / UK1 / 회원당 1개',
	`puuid` VARCHAR(100) NOT NULL COMMENT 'Riot PUUID / UK2',
	`riot_id` VARCHAR(50) NOT NULL COMMENT 'Riot ID / 게임이름#태그',
	`tier` VARCHAR(20) NULL COMMENT '솔로랭크 티어 / 언랭크 NULL',
	`tier_band` VARCHAR(10) NULL COMMENT 'LOW / MID / HIGH / 언랭크 NULL',
	`method` VARCHAR(10) NOT NULL COMMENT 'ICON / RSO',
	`verified_at` DATETIME(6) NOT NULL COMMENT '인증 완료 시각',
	`tier_updated_at` DATETIME(6) NOT NULL COMMENT '마지막 티어 갱신 시각',
	`created_at` DATETIME(6) NOT NULL COMMENT '생성 시각',
	`updated_at` DATETIME(6) NOT NULL COMMENT '수정 시각',
	PRIMARY KEY (`id`)
);

CREATE TABLE `verdicts` (
	`id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '판결 ID',
	`author_id` BIGINT NOT NULL COMMENT '작성자 회원 ID',
	`title` VARCHAR(100) NOT NULL COMMENT '제목',
	`clip_url` VARCHAR(500) NOT NULL COMMENT '외부 영상 링크',
	`clip_start_sec` INT NOT NULL DEFAULT 0 COMMENT '영상 시작 초',
	`match_tier` VARCHAR(20) NOT NULL COMMENT '경기 티어',
	`status` VARCHAR(20) NOT NULL DEFAULT 'OPEN' COMMENT 'OPEN / CLOSED / BLINDED / DELETED',
	`daily_date` DATE NULL COMMENT '오늘의 판결 노출일 / UK / 미지정 NULL',
	`closes_at` DATETIME(6) NOT NULL COMMENT '마감 시각 / 기본 등록 후 72시간',
	`vote_count` INT NOT NULL DEFAULT 0 COMMENT '투표 수 / 목록용 비정규화',
	`comment_count` INT NOT NULL DEFAULT 0 COMMENT '댓글 수 / 목록용 비정규화',
	`report_count` INT NOT NULL DEFAULT 0 COMMENT '신고 수 / 자동 블라인드 판단',
	`created_at` DATETIME(6) NOT NULL COMMENT '등록 시각',
	`updated_at` DATETIME(6) NOT NULL COMMENT '수정 시각',
	PRIMARY KEY (`id`)
);

CREATE TABLE `verdict_sides` (
	`id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '입장 ID',
	`verdict_id` BIGINT NOT NULL COMMENT '판결 ID / UK',
	`label` VARCHAR(1) NOT NULL COMMENT 'A / B / UK',
	`champion` VARCHAR(50) NOT NULL COMMENT '챔피언',
	`position` VARCHAR(10) NOT NULL COMMENT 'TOP / JUNGLE / MID / BOTTOM / SUPPORT / 목록 필터용',
	`statement` TEXT NOT NULL COMMENT '주장',
	`written_by_author` BOOLEAN NOT NULL DEFAULT TRUE COMMENT '판결 작성자가 쓴 입장인지 여부',
	`created_at` DATETIME(6) NOT NULL COMMENT '생성 시각',
	`updated_at` DATETIME(6) NOT NULL COMMENT '수정 시각',
	PRIMARY KEY (`id`)
);

CREATE TABLE `votes` (
	`id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '투표 ID',
	`verdict_id` BIGINT NOT NULL COMMENT '판결 ID / UK1 / UK2',
	`side_id` BIGINT NOT NULL COMMENT '잘못했다고 선택한 입장 ID',
	`user_id` BIGINT NULL COMMENT '회원 ID / UK1 / 유동 NULL',
	`guest_key` VARCHAR(64) NULL COMMENT 'IP와 쿠키 ID의 해시 / UK2 / 고닉 NULL',
	`voter_type` VARCHAR(10) NOT NULL COMMENT 'GUEST / MEMBER / VERIFIED / 투표 시점 값',
	`tier_band` VARCHAR(10) NULL COMMENT 'LOW / MID / HIGH / 투표 시점 값',
	`ip_hash` VARCHAR(64) NULL COMMENT '유동 IP 해시 / 고닉 NULL',
	`created_at` DATETIME(6) NOT NULL COMMENT '투표 시각 / 변경 불가',
	PRIMARY KEY (`id`)
);

CREATE TABLE `comments` (
	`id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '댓글 ID',
	`verdict_id` BIGINT NOT NULL COMMENT '판결 ID',
	`parent_id` BIGINT NULL COMMENT '답글을 단 대상 댓글 ID / 최상위 NULL',
	`root_id` BIGINT NULL COMMENT '묶음의 최상위 댓글 ID / 최상위 NULL / FK 없음',
	`user_id` BIGINT NULL COMMENT '회원 ID / 유동 NULL',
	`side_id` BIGINT NULL COMMENT '투표한 입장 ID / 진영 배지 / 미투표 관리자만 NULL',
	`guest_nickname` VARCHAR(20) NULL COMMENT '유동 닉네임 / 고닉 NULL',
	`guest_password_hash` VARCHAR(100) NULL COMMENT '유동 비밀번호 BCrypt 해시 / 고닉 NULL',
	`ip_prefix` VARCHAR(20) NULL COMMENT '유동 표시용 IP 앞 두 자리 / 고닉 NULL',
	`ip_hash` VARCHAR(64) NULL COMMENT '유동 IP 해시 / 고닉 NULL',
	`tier_band` VARCHAR(10) NULL COMMENT 'LOW / MID / HIGH / 작성 시점 값',
	`body` TEXT NOT NULL COMMENT '본문',
	`status` VARCHAR(20) NOT NULL DEFAULT 'VISIBLE' COMMENT 'VISIBLE / BLINDED / DELETED',
	`report_count` INT NOT NULL DEFAULT 0 COMMENT '신고 수 / 자동 블라인드 판단',
	`created_at` DATETIME(6) NOT NULL COMMENT '작성 시각',
	`updated_at` DATETIME(6) NOT NULL COMMENT '수정 시각',
	PRIMARY KEY (`id`)
);

CREATE TABLE `verdict_results` (
	`id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '집계 ID',
	`verdict_id` BIGINT NOT NULL COMMENT '판결 ID / UK',
	`side_id` BIGINT NOT NULL COMMENT '입장 ID / UK',
	`segment` VARCHAR(10) NOT NULL COMMENT 'ALL / MEMBER / LOW / MID / HIGH / UK',
	`vote_count` INT NOT NULL DEFAULT 0 COMMENT '마감 확정 및 백업용 득표 수',
	`created_at` DATETIME(6) NOT NULL COMMENT '생성 시각',
	`updated_at` DATETIME(6) NOT NULL COMMENT '수정 시각',
	PRIMARY KEY (`id`)
);

CREATE TABLE `reports` (
	`id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '신고 ID',
	`reporter_id` BIGINT NULL COMMENT '신고자 회원 ID / UK1 / 유동 NULL',
	`reporter_ip_hash` VARCHAR(64) NULL COMMENT '유동 신고자 IP 해시 / UK2 / 고닉 NULL',
	`target_type` VARCHAR(20) NOT NULL COMMENT 'VERDICT / COMMENT / UK1 / UK2',
	`target_id` BIGINT NOT NULL COMMENT '신고 대상 ID / UK1 / UK2 / 다형 참조라 FK 없음',
	`reason` VARCHAR(30) NOT NULL COMMENT '신고 사유 코드',
	`detail` VARCHAR(1000) NULL COMMENT '신고 상세 내용',
	`status` VARCHAR(20) NOT NULL DEFAULT 'PENDING' COMMENT 'PENDING / REJECTED / BLINDED / SANCTIONED',
	`created_at` DATETIME(6) NOT NULL COMMENT '신고 시각',
	`updated_at` DATETIME(6) NOT NULL COMMENT '수정 시각',
	PRIMARY KEY (`id`)
);

CREATE TABLE `sanctions` (
	`id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '제재 ID',
	`target_type` VARCHAR(20) NOT NULL COMMENT 'USER / IP / IP_PREFIX',
	`user_id` BIGINT NULL COMMENT '제재 대상 회원 ID / USER일 때만',
	`ip_hash` VARCHAR(64) NULL COMMENT '제재 대상 IP 해시 / IP일 때만',
	`ip_prefix` VARCHAR(20) NULL COMMENT '제재 대상 IP 대역 / IP_PREFIX일 때만',
	`level` VARCHAR(20) NOT NULL COMMENT 'WARNING / SUSPENSION / BAN',
	`reason` VARCHAR(255) NOT NULL COMMENT '제재 사유 / 안내 알림에 표시',
	`report_id` BIGINT NULL COMMENT '원인 신고 ID / 관리자 직접 제재 NULL',
	`starts_at` DATETIME(6) NOT NULL COMMENT '시작 시각',
	`ends_at` DATETIME(6) NULL COMMENT '종료 시각 / BAN은 NULL이면 영구 / WARNING은 NULL',
	`revoked_at` DATETIME(6) NULL COMMENT '관리자 해제 시각 / 해제 전 NULL',
	`created_at` DATETIME(6) NOT NULL COMMENT '생성 시각',
	`updated_at` DATETIME(6) NOT NULL COMMENT '수정 시각',
	PRIMARY KEY (`id`)
);

CREATE TABLE `notifications` (
	`id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '알림 ID',
	`user_id` BIGINT NOT NULL COMMENT '수신자 회원 ID',
	`type` VARCHAR(30) NOT NULL COMMENT 'VERDICT_COMMENT / COMMENT_REPLY / VERDICT_CLOSED / SANCTION',
	`verdict_id` BIGINT NULL COMMENT '관련 판결 ID',
	`comment_id` BIGINT NULL COMMENT '관련 댓글 ID',
	`sanction_id` BIGINT NULL COMMENT '관련 제재 ID',
	`is_read` BOOLEAN NOT NULL DEFAULT FALSE COMMENT '읽음 여부',
	`created_at` DATETIME(6) NOT NULL COMMENT '생성 시각',
	`updated_at` DATETIME(6) NOT NULL COMMENT '수정 시각',
	PRIMARY KEY (`id`)
);

ALTER TABLE `notification_settings` ADD CONSTRAINT `fk_notification_settings_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

ALTER TABLE `riot_verifications` ADD CONSTRAINT `fk_riot_verifications_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

ALTER TABLE `verdicts` ADD CONSTRAINT `fk_verdicts_author` FOREIGN KEY (`author_id`) REFERENCES `users` (`id`);

ALTER TABLE `verdict_sides` ADD CONSTRAINT `fk_verdict_sides_verdict` FOREIGN KEY (`verdict_id`) REFERENCES `verdicts` (`id`);

ALTER TABLE `votes` ADD CONSTRAINT `fk_votes_verdict` FOREIGN KEY (`verdict_id`) REFERENCES `verdicts` (`id`);

ALTER TABLE `votes` ADD CONSTRAINT `fk_votes_side` FOREIGN KEY (`side_id`) REFERENCES `verdict_sides` (`id`);

ALTER TABLE `votes` ADD CONSTRAINT `fk_votes_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

ALTER TABLE `comments` ADD CONSTRAINT `fk_comments_verdict` FOREIGN KEY (`verdict_id`) REFERENCES `verdicts` (`id`);

ALTER TABLE `comments` ADD CONSTRAINT `fk_comments_parent` FOREIGN KEY (`parent_id`) REFERENCES `comments` (`id`);

ALTER TABLE `comments` ADD CONSTRAINT `fk_comments_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

ALTER TABLE `comments` ADD CONSTRAINT `fk_comments_side` FOREIGN KEY (`side_id`) REFERENCES `verdict_sides` (`id`);

ALTER TABLE `verdict_results` ADD CONSTRAINT `fk_verdict_results_verdict` FOREIGN KEY (`verdict_id`) REFERENCES `verdicts` (`id`);

ALTER TABLE `verdict_results` ADD CONSTRAINT `fk_verdict_results_side` FOREIGN KEY (`side_id`) REFERENCES `verdict_sides` (`id`);

ALTER TABLE `reports` ADD CONSTRAINT `fk_reports_reporter` FOREIGN KEY (`reporter_id`) REFERENCES `users` (`id`);

ALTER TABLE `sanctions` ADD CONSTRAINT `fk_sanctions_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

ALTER TABLE `sanctions` ADD CONSTRAINT `fk_sanctions_report` FOREIGN KEY (`report_id`) REFERENCES `reports` (`id`);

ALTER TABLE `notifications` ADD CONSTRAINT `fk_notifications_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

ALTER TABLE `notifications` ADD CONSTRAINT `fk_notifications_verdict` FOREIGN KEY (`verdict_id`) REFERENCES `verdicts` (`id`);

ALTER TABLE `notifications` ADD CONSTRAINT `fk_notifications_comment` FOREIGN KEY (`comment_id`) REFERENCES `comments` (`id`);

ALTER TABLE `notifications` ADD CONSTRAINT `fk_notifications_sanction` FOREIGN KEY (`sanction_id`) REFERENCES `sanctions` (`id`);
