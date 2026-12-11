CREATE TABLE IF NOT EXISTS child_limit_event (
  event_id      BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  profile_id    BIGINT UNSIGNED NOT NULL,
  usage_day     DATE NOT NULL,
  package_name  VARCHAR(255) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT '',
  created_at    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (event_id),
  UNIQUE KEY uq_child_limit_event (profile_id, usage_day, package_name),
  CONSTRAINT fk_child_limit_event_profile FOREIGN KEY (profile_id)
    REFERENCES child_profile (profile_id) ON DELETE CASCADE
);
