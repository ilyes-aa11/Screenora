CREATE TABLE account (
  account_id     BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  email          VARCHAR(255)    NOT NULL,
  password_hash  VARCHAR(255)    NOT NULL,
  display_name   VARCHAR(100)    NULL,
  email_verified TINYINT(1)      NOT NULL DEFAULT 0,
  created_at     TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at     TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (account_id),
  UNIQUE KEY uq_accounts_email (email)
);

CREATE TABLE personal_app_limits (
  app_limit_id      BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  account_id BIGINT UNSIGNED NOT NULL,
  package_name      VARCHAR(255) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  limit_minutes     SMALLINT UNSIGNED NOT NULL,
  enabled           TINYINT(1) NOT NULL DEFAULT 1,
  created_at        TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at        TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (app_limit_id),
  UNIQUE KEY uq_account_package (account_id, package_name),
  CONSTRAINT fk_limit_account  FOREIGN KEY (account_id)  REFERENCES account (account_id)  ON DELETE CASCADE,
);

CREATE TABLE parental_app_limits (
  app_limit_id      BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  parent_id         BIGINT UNSIGNED NOT NULL,
  child_id          BIGINT UNSIGNED NOT NULL,
  package_name      VARCHAR(255) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  limit_minutes     SMALLINT UNSIGNED NOT NULL,
  enabled           TINYINT(1) NOT NULL DEFAULT 1,
  created_at        TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at        TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (app_limit_id),
  UNIQUE KEY uq_child_package (child_id, package_name),
  CONSTRAINT fk_limit_parent  FOREIGN KEY (parent_id)  REFERENCES account (account_id)  ON DELETE CASCADE,
  CONSTRAINT fk_limit_child  FOREIGN KEY (child_id)  REFERENCES account (account_id)  ON DELETE CASCADE
);

CREATE TABLE personal_scheduled_windows (
  window_id         BIGINT UNSIGNED  NOT NULL AUTO_INCREMENT,
  account_id        BIGINT UNSIGNED  NOT NULL,
  label             VARCHAR(100)     NOT NULL, -- name of the scheduled window
  start_time        TIME             NOT NULL,
  end_time          TIME             NOT NULL,
  -- Sun=1 Mon=2 Tue=4 Wed=8 Thu=16 Fri=32 Sat=64 (weekdays=31, weekends=96, all=127)
  -- set as 1 for the start of the window (considers overnight windows for example from 22:00 to 7:00)
  days_of_week      TINYINT UNSIGNED NOT NULL DEFAULT 127
                    COMMENT 'Bitmask: Mon=1 Tue=2 Wed=4 Thu=8 Fri=16 Sat=32 Sun=64',
  enabled           TINYINT(1)       NOT NULL DEFAULT 1,
  created_at        TIMESTAMP        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at        TIMESTAMP        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (window_id),
  UNIQUE KEY uq_account_label (account_id,label),
  CONSTRAINT chk_window_days  CHECK (days_of_week BETWEEN 1 AND 127),
  CONSTRAINT chk_window_times CHECK (start_time <> end_time),
  CONSTRAINT fk_window_account FOREIGN KEY (account_id) REFERENCES account (account_id) ON DELETE CASCADE
);

CREATE TABLE family_link (
  parent_id       BIGINT UNSIGNED NOT NULL,
  child_id        BIGINT UNSIGNED NOT NULL,
  enabled         TINYINT(1) NOT NULL DEFAULT 1,
  created_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (child_id),
  CONSTRAINT fk_link_parent  FOREIGN KEY (parent_id)  REFERENCES account (account_id)  ON DELETE CASCADE,
  CONSTRAINT fk_link_child  FOREIGN KEY (child_id)  REFERENCES account (account_id)  ON DELETE CASCADE
);