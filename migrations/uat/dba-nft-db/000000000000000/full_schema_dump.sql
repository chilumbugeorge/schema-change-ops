
CREATE DATABASE /*!32312 IF NOT EXISTS*/ `kraken_media_test` /*!40100 DEFAULT CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci */;

USE `kraken_media_test`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `active_custom_path` (
  `path_id` bigint(20) unsigned NOT NULL,
  `media_id` bigint(20) unsigned NOT NULL,
  `date_created` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`path_id`),
  KEY `active_custom_path_media_idx` (`media_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `bar` (
  `bar_id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `val` bigint(20) unsigned DEFAULT NULL,
  PRIMARY KEY (`bar_id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `custom_path` (
  `path_id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `path` varchar(2048) NOT NULL,
  `path_digest` binary(32) NOT NULL,
  PRIMARY KEY (`path_id`),
  UNIQUE KEY `unique_path_digest` (`path_digest`)
) ENGINE=InnoDB AUTO_INCREMENT=100022 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `derive_specs` (
  `derive_spec_id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `type` enum('Image','Sanitize','Video') NOT NULL,
  `image_width` int(10) unsigned DEFAULT NULL,
  `image_height` int(10) unsigned DEFAULT NULL,
  `image_fit` enum('Contain','Cover') DEFAULT NULL,
  `image_scaling_rule` enum('Always','DownOnly','Never') DEFAULT 'Always',
  `image_scaling_alg` enum('Bicubic','NearestNeighbor') DEFAULT 'Bicubic',
  `image_output` enum('image/jpeg','image/png','image/gif','video/mp4','image/webp','video/webm') DEFAULT NULL,
  `max_duration` double DEFAULT NULL,
  `max_framerate` int(10) unsigned DEFAULT NULL,
  `video_codec` enum('H264') DEFAULT NULL,
  `keep_audio` tinyint(1) DEFAULT NULL,
  PRIMARY KEY (`derive_spec_id`),
  CONSTRAINT `check_valid` CHECK (`type` = 'Image' and `image_fit` is not null and `image_scaling_rule` is not null and `image_scaling_alg` is not null and `image_output` is not null or `type` = 'Sanitize' and coalesce(`image_width`,`image_height`,`image_fit`,`image_scaling_rule`,`image_scaling_alg`,`image_output`) is null or `type` = 'Video' and `image_fit` is not null and `image_scaling_rule` is not null and `image_output` is not null and `video_codec` is not null and `keep_audio` is not null)
) ENGINE=InnoDB AUTO_INCREMENT=23023757 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `derive_tasks` (
  `derive_task_id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `input` bigint(20) unsigned NOT NULL,
  `derive_spec_id` bigint(20) unsigned NOT NULL,
  `date_started` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `derive_state` varchar(100) NOT NULL,
  `output` bigint(20) unsigned DEFAULT NULL,
  `error` text DEFAULT NULL,
  `date_ended` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`derive_task_id`),
  KEY `derive_task_idx` (`input`,`derive_spec_id`,`derive_state`),
  CONSTRAINT `check_valid` CHECK (`derive_state` = 'Pending' and `output` is null and `error` is null or `derive_state` = 'Ok' and `output` is not null and `error` is null or `derive_state` = 'Error' and `output` is null and `error` is not null)
) ENGINE=InnoDB AUTO_INCREMENT=2048051 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `foo` (
  `foo_id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `bar` bigint(20) unsigned DEFAULT NULL,
  `val` bigint(20) unsigned DEFAULT NULL,
  PRIMARY KEY (`foo_id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `media` (
  `media_id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `is_primary` tinyint(1) DEFAULT NULL,
  `data_url` varchar(2048) DEFAULT NULL,
  `data` longblob DEFAULT NULL,
  `date_created` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `media_type_id` bigint(20) unsigned NOT NULL,
  `digest_sha2_256` binary(32) NOT NULL,
  `digest_sha3_256` binary(32) NOT NULL,
  `size` bigint(20) unsigned NOT NULL,
  PRIMARY KEY (`media_id`),
  UNIQUE KEY `unique_content` (`media_type_id`,`digest_sha2_256`,`digest_sha3_256`),
  CONSTRAINT `check_has_data` CHECK (`data_url` is not null or `data` is not null),
  CONSTRAINT `check_data_size` CHECK (octet_length(`data`) <= 100 * 1024 * 1024)
) ENGINE=InnoDB AUTO_INCREMENT=271486 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `media_derive_subscriptions` (
  `media_id` bigint(20) unsigned NOT NULL,
  `subscription_key_id` bigint(20) NOT NULL,
  `subscriber_id` bigint(20) DEFAULT NULL,
  `derive_spec_id` bigint(20) unsigned NOT NULL,
  `date_created` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`subscription_key_id`,`derive_spec_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `media_sources` (
  `source_id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `source_type` enum('Blob','Url','GenerateEns') NOT NULL,
  `blob_id` bigint(20) unsigned DEFAULT NULL,
  `url_id` bigint(20) unsigned DEFAULT NULL,
  `domain_name` text DEFAULT NULL,
  `ens_version` enum('v1','v1w','v2') DEFAULT NULL,
  `ens_normalized` tinyint(1) DEFAULT NULL,
  `_media_id` bigint(20) unsigned DEFAULT NULL,
  PRIMARY KEY (`source_id`),
  KEY `source_by_url_idx` (`url_id`),
  CONSTRAINT `check_source` CHECK (`source_type` = 'Blob' and `blob_id` is not null and `url_id` is null and `domain_name` is null and `ens_version` is null and `ens_normalized` is null or `source_type` = 'Url' and `blob_id` is null and `url_id` is not null and `domain_name` is null and `ens_version` is null and `ens_normalized` is null or `source_type` = 'GenerateEns' and `blob_id` is null and `url_id` is null and `domain_name` is not null and `ens_version` is not null and `ens_normalized` is not null)
) ENGINE=InnoDB AUTO_INCREMENT=113689 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `media_subscriptions` (
  `media_id` bigint(20) unsigned NOT NULL,
  `subscription_key_id` bigint(20) NOT NULL,
  `subscriber_id` bigint(20) DEFAULT NULL,
  `date_created` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`subscription_key_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `media_types` (
  `media_type_id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `media_type` varchar(1024) NOT NULL,
  `media_type_digest` binary(32) NOT NULL,
  PRIMARY KEY (`media_type_id`),
  UNIQUE KEY `unique_media_type_digest` (`media_type_digest`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `outbox_media_s0` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT COMMENT 'Internal id for this outbox event',
  `key` varbinary(255) DEFAULT NULL COMMENT 'Unique key describing this event. Can be used for deduplication.',
  `payload` blob NOT NULL COMMENT 'Serialized event data',
  `headers` blob DEFAULT NULL COMMENT 'Outbox event headers/metadata',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=17948290 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci COMMENT='Table used to implement the outbox pattern';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `retryable_job` (
  `retryable_job_id` bigint(20) unsigned NOT NULL AUTO_INCREMENT COMMENT 'Internal id for this retryable job (group of individual jobs).',
  `job_type` enum('Download','GenerateSource','Process') NOT NULL COMMENT 'Job type. This controls which Rust function to run and where individual result will be stored:\n- Download: `url_requests`, fetch sources from HTTP(S) or IPFS urls\n- GenerateSource: `source_generation_jobs`, generate source from metadata (ENS logo)\n- Process: `derive_tasks`, generate variants of the source media (e.g. resized image, rasterized SVG)\n\nUpdate this enum when implementing new job types.',
  `input` bigint(20) unsigned NOT NULL COMMENT 'Main input for the job. This depends on `job_type`\n- Download: `url_requests.url_id`, URL to download\n- GenerateSource: `source_generation_jobs.source_id`, description of the source to generate\n- Process: `derive_tasks.input`, input media to process\n\nUpdate this comment when implementing new job types.',
  `input2` bigint(20) unsigned NOT NULL COMMENT 'Secondary input for the job. This depends on `job_type`\n- Download: must be `0`\n- GenerateSource: must be `0`\n- Process: `derive_tasks.derive_spec_id`, specification of the transformation to apply\n\nUpdate this comment when implementing new job types.\n\n`0` is used instead of `NULL` when there is no secondary input because `0`\nallows using a unique index while `NULL` does not (because all NULL values\nare distinct, see MySQL bugs #6829, #8173, #17825, #25544, #66512, ... or\nMariaDB bug MDEV-21527)',
  `state` enum('Disabled','Wait','Running','Ok','Error') NOT NULL COMMENT 'State of the retryable job as a whole.\n- `Disabled`: manually force-disabled; should be set to `Wait` once active again\n- `Wait`: needs to be run, waiting on being scheduled\n- `Running`: an individual job is currently running\n- `Ok`: the job succeeded\n- `Error`: the job failed\n',
  `date_started` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp() COMMENT 'When the retry job started\nMatching individual jobs must start after this time',
  `date_ended` timestamp NULL DEFAULT NULL COMMENT 'When the retry job ended (success or failure)\nMatching individual jobs must end before this time',
  `priority` int(11) NOT NULL DEFAULT 0 COMMENT 'Priority for this variant, used to help scheduling of background jobs.\nA higher value means a higher priority. The default is `0`.',
  `next_job_not_before` timestamp NULL DEFAULT NULL COMMENT 'If present, the next individual job can''t be started before this time.\nThis is used for error timeouts. If NULL, there are no restrictions.',
  `job_id` bigint(20) unsigned DEFAULT NULL COMMENT 'Foreign key into the latest (or currently running) individual job.\nThe actual target table depends on the job type. See comment on the field `job_type`.\n\nThis field may be `NULL` if the state is `Wait` or `Error` and no individual job\nwas ever scheduled.\n',
  `dependent_witness` bigint(20) unsigned NOT NULL COMMENT 'Foreign key to one of the subscriptions depending on this job.\n\nDue to deduplication, there may be multiple subscriptions depending on the same\nretryable job. This field is a "witness" for at least one of them.\nThe main goals of this field are debugging ("why did we create this job?") and\ncancellation/garbage collection ("do we still need this job?").',
  `_job_count` bigint(20) unsigned DEFAULT 0 COMMENT 'Denormalized field: total number of individual jobs\n\nUPDATE retryable_job AS rj\nSET _job_count = CASE source_type\n    --     WHEN ''Blob'' THEN source_blob_id\n    --     WHEN ''Url'' THEN (\n    --         SELECT content\n    --         FROM url_requests AS req\n    --         WHERE state = ''Ok'' AND content IS NOT NULL\n    --         AND req.url_id = source_url_id\n    --         ORDER BY url_request_id DESC\n    --         LIMIT 1)\n    --     WHEN ''Download'' THEN (SELECT COUNT(*) FROM url_requests AS j WHERE url_id = ... AND rj.date_started <= j.date_started AND j.date_ended <= COALESCE(rj.date_ended, ...))\n    --     ELSE NULL\n    --     END\n',
  `_media_id` bigint(20) unsigned DEFAULT NULL COMMENT 'Denormalized field: if the variant was generated successfully, foreign key into the corresponding output media through `media.media_id`.\n\nUsed to avoid joins with the jobs table once processing succeeds.\n\nThis corresponds to the following query:\n```\n(TODO)\n```\n',
  PRIMARY KEY (`retryable_job_id`),
  UNIQUE KEY `unique_by_input` (`job_type`,`input`,`input2`),
  KEY `index_schedule_by_type` (`job_type`,`state`,`priority`,`next_job_not_before`),
  CONSTRAINT `check_inputs` CHECK (`job_type` = 'Download' and `input2` = 0 or `job_type` = 'GenerateSource' and `input2` = 0 or `job_type` = 'Process' and `input2` > 0)
) ENGINE=InnoDB AUTO_INCREMENT=271025 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci COMMENT='Table representing jobs across retries.\nThis is the main table used for scheduling. Individual jobs and their results are\nstored in the tables `url_requests ,`source_generation_jobs`, `derive_tasks`\nafter they are scheduled to run.\n\nThis was previously (before 2023-02) called `url_derive_subscriptions`.\nThis only stores active wanted derives. If a subscription is updated so a\nwanted derive is removed, then the row id deleted from the table. If keeping\na full history is needed, this behavior could be changed in the future using\n[periods without overlaps](https://mariadb.com/kb/en/application-time-periods/),\nbut it requires MariaDB 10.5 (we have MariaDB 10.3 as of 2023-02).\n\nIndividual jobs will be scheduled until the whole retryable job completes.\nIndividual jobs are part of the retry job if the inputs match and the individual\njob was running while the retry job is active:\n`retry_job.date_started <= individual_job.date_start <= individual_job.date_ended <= retry_job.date_ended`\n';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `source_generation_jobs` (
  `job_id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `source_id` bigint(20) unsigned NOT NULL,
  `worker_version` bigint(20) unsigned NOT NULL,
  `date_started` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `date_ended` timestamp NULL DEFAULT NULL,
  `state` enum('Pending','Ok','Error') NOT NULL,
  `output` bigint(20) unsigned DEFAULT NULL,
  `error` text DEFAULT NULL,
  PRIMARY KEY (`job_id`),
  KEY `source_id_idx` (`source_id`,`state`),
  CONSTRAINT `check_state` CHECK (`state` = 'Pending' and `date_ended` is null and `output` is null and `error` is null or `state` = 'Ok' and `date_ended` is not null and `output` is not null and `error` is null or `state` = 'Error' and `date_ended` is not null and `output` is null and `error` is not null)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `subscribers` (
  `subscriber_id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `subscriber_key` varchar(2048) NOT NULL,
  `subscriber_key_digest` binary(32) NOT NULL,
  PRIMARY KEY (`subscriber_id`),
  UNIQUE KEY `unique_subscriber_key_digest` (`subscriber_key_digest`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `subscription_keys` (
  `subscription_key_id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `subscription_key_namespace` varchar(2048) NOT NULL,
  `subscription_key_name` varchar(2048) NOT NULL,
  `subscription_key_digest` binary(32) NOT NULL,
  PRIMARY KEY (`subscription_key_id`),
  UNIQUE KEY `unique_subscription_key_digest` (`subscription_key_digest`)
) ENGINE=InnoDB AUTO_INCREMENT=128185507 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `subscriptions` (
  `subscription_key_id` bigint(20) unsigned NOT NULL,
  `source_type` enum('Blob','Url','Fk') NOT NULL,
  `source_blob_id` bigint(20) unsigned DEFAULT NULL,
  `source_url_id` bigint(20) unsigned DEFAULT NULL,
  `_media_id` bigint(20) unsigned DEFAULT NULL,
  `date_created` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `source_id` bigint(20) unsigned DEFAULT NULL,
  `wanted_custom_path` bigint(20) unsigned DEFAULT NULL,
  `metadata` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT 'null' CHECK (json_valid(`metadata`)),
  `api_v4` tinyint(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`subscription_key_id`),
  KEY `subscription_by_source_url_idx` (`source_url_id`),
  KEY `subscription_by_source_idx` (`source_id`),
  KEY `subscription_by_media_idx` (`_media_id`),
  KEY `api_v4_idx` (`api_v4`),
  CONSTRAINT `check_source` CHECK (`source_type` = 'Blob' and `source_blob_id` is not null and `source_url_id` is null and `source_id` is null or `source_type` = 'Url' and `source_blob_id` is null and `source_url_id` is not null and `source_id` is null or `source_type` = 'Fk' and `source_blob_id` is null and `source_url_id` is null and `source_id` is not null)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `tmp_high_priority_url` (
  `url_id` int(10) unsigned NOT NULL,
  PRIMARY KEY (`url_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `url_derive_subscriptions` (
  `url_id` bigint(20) unsigned NOT NULL,
  `subscription_key_id` bigint(20) NOT NULL,
  `subscriber_id` bigint(20) DEFAULT NULL,
  `derive_spec_id` bigint(20) unsigned NOT NULL,
  `date_created` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`subscription_key_id`,`derive_spec_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `url_requests` (
  `url_request_id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `url_id` bigint(20) unsigned NOT NULL,
  `date_started` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `state` varchar(100) NOT NULL,
  `response_code` smallint(5) unsigned DEFAULT NULL,
  `content` bigint(20) unsigned DEFAULT NULL,
  `error` text DEFAULT NULL CHECK (`state` = 'Pending' and `content` is null and `error` is null or `state` = 'Ok' and `content` is not null and `error` is null or `state` = 'Error' and `content` is null and `error` is not null),
  PRIMARY KEY (`url_request_id`)
) ENGINE=InnoDB AUTO_INCREMENT=20927 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `url_subscriptions` (
  `url_id` bigint(20) unsigned NOT NULL,
  `subscription_key_id` bigint(20) NOT NULL,
  `subscriber_id` bigint(20) DEFAULT NULL,
  `date_created` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `_media_id` bigint(20) unsigned DEFAULT NULL,
  PRIMARY KEY (`subscription_key_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `urls` (
  `url_id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `url` varchar(2048) NOT NULL,
  `url_digest` binary(32) NOT NULL,
  PRIMARY KEY (`url_id`),
  UNIQUE KEY `unique_url_digest` (`url_digest`)
) ENGINE=InnoDB AUTO_INCREMENT=58455 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `wanted_variant` (
  `wanted_variant_id` bigint(20) unsigned NOT NULL AUTO_INCREMENT COMMENT 'Primary key for this wanted variant.',
  `subscription_key_id` bigint(20) unsigned NOT NULL COMMENT 'Foreign key into `subscriptions.subscription_key_id`.\nRepresents the subscription with this wanted variant.',
  `variant_key` varchar(2048) NOT NULL COMMENT 'Key identifying this variant in the scope of this subscription.\nThe pair (subscription_key_id, variant_key) is unique.',
  `variant_key_digest` binary(32) NOT NULL COMMENT 'SHA2-256 digest of `variant_key`, used for indexing (MariaDB 10.3 used in prod\nprod as of 2023-11 does not support VARCHAR in indexes.',
  `spec_id` bigint(20) unsigned NOT NULL COMMENT 'Foreign key into `derive_specs.derive_spec_id`.\nRepresents the processing spec used to generate this variant.',
  `date_created` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp() COMMENT 'Time when this variant was added to this subscription.\nThis usually corresponds to the time when the subscription itself was created but may\nbe different if the subscription is updated to add new variants.\nThis is mostly intended for debugging.',
  `priority` int(11) NOT NULL DEFAULT 0 COMMENT 'Priority for this variant, used to help scheduling of background jobs.\nA higher value means a higher priority.',
  `allow_gc` tinyint(1) NOT NULL DEFAULT 1 COMMENT 'If true, the media generated by this variant can be deleted if this\n`wanted_variant` is deleted. If false, the media exists forever.',
  `_media_id` bigint(20) unsigned DEFAULT NULL COMMENT 'If the variant was generated successfully, foreign key into the corresponding output media through `media.media_id`.\n\nThe `_` prefix indicates it is a denormalized field. It is used to avoid joins with the jobs table once processing succeeds.\n\nThis corresponds to the following query:\n```\n-- This query depends on the denormalized field `subscriptions._media_id`. Make sure to compute it first.\nUPDATE wanted_variant AS wv\nINNER JOIN subscriptions AS s ON s.subscription_key_id = wv.subscription_key_id\nLEFT OUTER JOIN derive_tasks AS dt ON dt.input = s._media_id AND dt.derive_spec_id = wv.derive_spec_id\nSET _media_id = derive_tasks.output\n```\n',
  PRIMARY KEY (`wanted_variant_id`),
  UNIQUE KEY `unique_subscription_and_key` (`subscription_key_id`,`variant_key_digest`),
  KEY `wanted_variant_by_spec_idx` (`spec_id`),
  KEY `wanted_variant_by_media_idx` (`_media_id`)
) ENGINE=InnoDB AUTO_INCREMENT=94135982 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci COMMENT='Variants to generate once the source is resolved.\nThis was previously (before 2024-01) called `url_derive_subscriptions`.\nThis only stores active wanted derives. If a subscription is updated so a\nwanted derive is removed, then the row id deleted from the table. If keeping\na full history is needed, this behavior could be changed in the future using\n[periods without overlaps](https://mariadb.com/kb/en/application-time-periods/),\nbut it requires MariaDB 10.5 (we have MariaDB 10.3 as of 2023-02).';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `wanted_variants` (
  `subscription_key_id` bigint(20) unsigned NOT NULL COMMENT 'Foreign key into susbscriptions.subscription_key_id.\nRepresents the subscription with this wanted variant.',
  `derive_spec_id` bigint(20) unsigned NOT NULL COMMENT 'Foreign key into `derive_specs.subscription_key_id`.\nRepresents the subscription with this wanted variant.',
  `date_created` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp() COMMENT 'Time when this variant was added to this subscription.\nThis usually corresponds to the time when the subscription itself was created but may\nbe different if the subscription is updated to add new variants.\nThis is mostly intended for debugging.',
  `priority` int(11) NOT NULL DEFAULT 0 COMMENT 'Priority for this variant, used to help scheduling of background jobs.\nA higher value means a higher priority.',
  `_media_id` bigint(20) unsigned DEFAULT NULL COMMENT 'Denormalized field: if the variant was generated successfully, foreign key into the corresponding output media through `media.media_id`.\n\nUsed to avoid joins with the jobs table once processing succeeds.'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci COMMENT='Variants to generate once the source is resolved.\nThis was previously (before 2023-02) called `url_derive_subscriptions`.\nThis only stores active wanted derives. If a subscription is updated so a\nwanted derive is removed, then the row id deleted from the table. If keeping\na full history is needed, this behavior could be changed in the future using\n[periods](https://mariadb.com/kb/en/application-time-periods/), but it requires\nMariaDB 10.4 (we have MariaDB 10.3 as of 2023-02).';
/*!40101 SET character_set_client = @saved_cs_client */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `kraken_nft_catalog_test` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci */;

USE `kraken_nft_catalog_test`;
CREATE SEQUENCE `object_id_sequence` start with 1 minvalue 1 maxvalue 9223372036854775806 increment by 1 cache 1000 nocycle ENGINE=InnoDB;
SELECT SETVAL(`object_id_sequence`, 48049, 0);
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `assets_catalog` (
  `id` smallint(5) unsigned NOT NULL,
  `scale` tinyint(3) unsigned NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `id` (`id`,`scale`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `auction_info` (
  `id` bigint(20) unsigned NOT NULL,
  `status` tinyint(3) unsigned NOT NULL,
  `start_time` bigint(20) unsigned DEFAULT NULL,
  `expiry_time` bigint(20) unsigned DEFAULT NULL,
  `reserve_price` bigint(20) unsigned DEFAULT NULL,
  `buyout_price` bigint(20) unsigned DEFAULT NULL,
  `asset_class` tinyint(4) unsigned NOT NULL,
  `asset_id` smallint(5) unsigned NOT NULL,
  `auction_type` tinyint(3) unsigned NOT NULL,
  `quote_id` bigint(20) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `auction_items` (
  `auction_id` bigint(20) unsigned NOT NULL,
  `nft_id` bigint(20) unsigned NOT NULL,
  UNIQUE KEY `idx_auction_items_nft_id_auction_id` (`nft_id`,`auction_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `auction_orders` (
  `order_id` bigint(20) unsigned NOT NULL,
  `auction_id` bigint(20) DEFAULT NULL,
  `nft_id` bigint(20) unsigned DEFAULT NULL,
  `price` bigint(20) NOT NULL,
  `volume` bigint(20) NOT NULL,
  `vol_executed` bigint(20) NOT NULL,
  `time` bigint(20) NOT NULL,
  `public_user_id` bigint(20) NOT NULL,
  `asset_id` bigint(20) NOT NULL,
  `side` tinyint(4) NOT NULL,
  `status` tinyint(3) unsigned NOT NULL,
  `price_scale` tinyint(3) unsigned DEFAULT NULL,
  `quote_id` bigint(20) unsigned DEFAULT NULL,
  `counter_party_user_id` int(10) unsigned DEFAULT NULL,
  `sub_state` int(10) unsigned DEFAULT NULL,
  `expire_time` bigint(20) unsigned DEFAULT NULL,
  `lock_time` bigint(20) unsigned DEFAULT NULL,
  PRIMARY KEY (`order_id`),
  KEY `idx_auction_orders_nft_id` (`nft_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `auction_quotes` (
  `id` bigint(20) unsigned NOT NULL,
  `version` bigint(20) unsigned NOT NULL,
  `amount` bigint(20) NOT NULL,
  `asset_class` tinyint(3) unsigned NOT NULL,
  `asset_id` smallint(5) unsigned NOT NULL,
  `nft_id` bigint(20) unsigned NOT NULL,
  `expire_time` bigint(20) unsigned DEFAULT NULL,
  `user_id` int(10) unsigned NOT NULL,
  `status` enum('cancelled','placed','executing','filled') NOT NULL,
  `source_marketplace` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `nft_id` (`nft_id`,`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `auction_trades` (
  `trade_id` bigint(20) unsigned NOT NULL,
  `auction_id` bigint(20) DEFAULT NULL,
  `nft_id` bigint(20) unsigned DEFAULT NULL,
  `asset_id` bigint(20) NOT NULL,
  `price` bigint(20) NOT NULL,
  `volume` bigint(20) NOT NULL,
  `seller_public_id` bigint(20) NOT NULL,
  `buyer_public_id` bigint(20) NOT NULL,
  `price_usd` bigint(20) unsigned DEFAULT NULL,
  `quote_id` bigint(20) unsigned DEFAULT NULL,
  `fee` bigint(20) DEFAULT NULL,
  `purchase_trade_id` bigint(20) unsigned DEFAULT NULL,
  PRIMARY KEY (`trade_id`),
  KEY `idx_auction_trades_nft_id` (`nft_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `categories` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `ix_categories_name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `category_m2m` (
  `category_id` bigint(20) unsigned NOT NULL,
  `object_id` bigint(20) unsigned NOT NULL,
  `ordering` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`category_id`,`object_id`),
  KEY `ix_category_m2m_object_id` (`object_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `cloudflare_image` (
  `cloudflare_image_uuid` binary(16) NOT NULL,
  `date_uploaded` bigint(20) DEFAULT NULL,
  `date_added` bigint(20) NOT NULL,
  `date_removed` bigint(20) DEFAULT NULL,
  `alive` tinyint(1) NOT NULL,
  `media_type` varchar(255) NOT NULL,
  `digest_sha2_256` binary(32) NOT NULL,
  `digest_sha3_256` binary(32) NOT NULL,
  `size` bigint(20) unsigned NOT NULL,
  `date_next_deletion_request` bigint(20) DEFAULT NULL,
  `date_deletion_response` bigint(20) DEFAULT NULL,
  `deletion_error` text DEFAULT NULL,
  `deletion_error_count` bigint(20) unsigned NOT NULL DEFAULT 0,
  PRIMARY KEY (`cloudflare_image_uuid`),
  KEY `ix_input` (`media_type`,`digest_sha2_256`,`digest_sha3_256`,`size`),
  KEY `ix_date_next_deletion_request` (`date_next_deletion_request`),
  CONSTRAINT `check_alive` CHECK (`alive` <> 0 and `date_next_deletion_request` is null and `date_removed` is null or `alive` = 0 and (`date_removed` is null and `date_next_deletion_request` is not null or `date_removed` is not null and `date_next_deletion_request` is null))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `collection_creator` (
  `collection_id` bigint(20) unsigned NOT NULL,
  `creator_id` bigint(20) unsigned NOT NULL,
  PRIMARY KEY (`collection_id`,`creator_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `collections` (
  `collection_id` bigint(20) unsigned NOT NULL,
  `name` varchar(1024) NOT NULL,
  `description` mediumtext DEFAULT NULL,
  `region_whitelist` varchar(1024) DEFAULT NULL,
  `floor_price` bigint(20) DEFAULT NULL,
  `floor_price_asset_id` smallint(5) unsigned DEFAULT NULL,
  `total_items` bigint(20) unsigned NOT NULL,
  `total_owners` bigint(20) unsigned NOT NULL,
  `total_volume` bigint(20) DEFAULT NULL,
  `total_volume_asset_id` smallint(5) unsigned DEFAULT NULL,
  `verified` tinyint(1) NOT NULL,
  `date_added` bigint(20) NOT NULL,
  `metadata` mediumtext DEFAULT NULL,
  `total_items_changes` bigint(20) unsigned DEFAULT 0,
  `attrs_frequencies_ver` bigint(20) unsigned DEFAULT 0,
  `core_generation` bigint(20) unsigned DEFAULT 0,
  `search_generation` bigint(20) unsigned DEFAULT NULL,
  `stale_search` tinyint(1) GENERATED ALWAYS AS (`search_generation` is null or `search_generation` <> `core_generation`) STORED,
  `market_cap` bigint(20) DEFAULT NULL,
  `market_cap_asset_id` smallint(5) unsigned DEFAULT NULL,
  `seven_day_volume` bigint(20) DEFAULT NULL,
  `seven_day_volume_asset_id` smallint(5) unsigned DEFAULT NULL,
  `seven_day_volume_change` bigint(20) DEFAULT NULL,
  `creator_fee` int(10) unsigned DEFAULT NULL,
  `max_rarity_score` bigint(20) DEFAULT NULL,
  `date_removed` bigint(20) DEFAULT NULL,
  `alive` tinyint(1) GENERATED ALWAYS AS (`date_removed` is null) STORED,
  `rarity_data_status` enum('notsupported','supported') NOT NULL DEFAULT 'supported',
  `rarity_data_version` bigint(20) DEFAULT NULL,
  `date_verified` bigint(20) DEFAULT NULL,
  `claimable` tinyint(1) NOT NULL DEFAULT 0,
  `creator_fee_enforced` tinyint(1) NOT NULL DEFAULT 0,
  `day_1_volume` bigint(20) DEFAULT NULL,
  `day_1_volume_asset_id` smallint(5) unsigned DEFAULT NULL,
  `day_1_volume_change` bigint(20) DEFAULT NULL,
  `day_30_volume` bigint(20) DEFAULT NULL,
  `day_30_volume_asset_id` smallint(5) unsigned DEFAULT NULL,
  `day_30_volume_change` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`collection_id`),
  KEY `ix_stale_search` (`stale_search`),
  KEY `floor_price_idx` (`floor_price`,`floor_price_asset_id`),
  FULLTEXT KEY `ix_collections_name_description` (`name`,`description`),
  CONSTRAINT `date_removed_after_date_added` CHECK (`date_removed` >= `date_added`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `creator_eth_relations` (
  `creator_id` bigint(20) unsigned NOT NULL,
  `address` varchar(50) NOT NULL,
  `blockchain` enum('ethereum','polygon') NOT NULL DEFAULT 'ethereum',
  PRIMARY KEY (`creator_id`,`address`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `creator_sol_relations` (
  `creator_id` bigint(20) unsigned NOT NULL,
  `address` varchar(50) NOT NULL,
  PRIMARY KEY (`creator_id`,`address`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `creators` (
  `creator_id` bigint(20) unsigned NOT NULL,
  `name` varchar(1024) NOT NULL,
  `description` mediumtext NOT NULL,
  `verified` tinyint(1) NOT NULL,
  `username` varchar(64) DEFAULT NULL,
  `core_generation` bigint(20) unsigned DEFAULT 0,
  `search_generation` bigint(20) unsigned DEFAULT NULL,
  `stale_search` tinyint(1) GENERATED ALWAYS AS (`search_generation` is null or `search_generation` <> `core_generation`) STORED,
  `date_added` bigint(20) NOT NULL DEFAULT unix_timestamp(current_timestamp()),
  `date_removed` bigint(20) DEFAULT NULL,
  `alive` tinyint(1) GENERATED ALWAYS AS (`date_removed` is null) STORED,
  `date_verified` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`creator_id`),
  KEY `ix_stale_search` (`stale_search`),
  FULLTEXT KEY `ix_creators_name_description` (`name`,`description`),
  CONSTRAINT `date_removed_after_date_added` CHECK (`date_removed` >= `date_added`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `eth_groups` (
  `eth_group_id` bigint(20) unsigned NOT NULL,
  `address` varchar(50) NOT NULL,
  `token_symbol` varchar(32) DEFAULT NULL,
  `token_standard` varchar(32) DEFAULT NULL,
  `collection_id` bigint(20) unsigned DEFAULT NULL,
  `whitelisted` tinyint(1) NOT NULL,
  `blockchain` enum('ethereum','polygon') NOT NULL DEFAULT 'ethereum',
  `project_id` bigint(20) unsigned DEFAULT NULL,
  PRIMARY KEY (`eth_group_id`),
  UNIQUE KEY `un_address_collection_id` (`address`,`collection_id`),
  UNIQUE KEY `un_address_project_id` (`address`,`project_id`),
  UNIQUE KEY `un_collection_id_project_id` (`collection_id`,`project_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `eth_owners` (
  `eth_token_id` bigint(20) unsigned NOT NULL,
  `address` varchar(50) NOT NULL,
  `count` bigint(20) unsigned NOT NULL,
  `balance` bigint(20) NOT NULL,
  PRIMARY KEY (`eth_token_id`,`address`),
  KEY `ix_eth_owners_address` (`address`),
  KEY `ix_eth_owners_eth_token_id_address` (`eth_token_id`,`address`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `eth_tokens` (
  `eth_token_id` bigint(20) unsigned NOT NULL,
  `token_number` varchar(100) NOT NULL,
  `contract_address` varchar(100) NOT NULL,
  `nft_id` bigint(20) unsigned DEFAULT NULL,
  `eth_group_id` bigint(20) unsigned NOT NULL,
  PRIMARY KEY (`eth_token_id`),
  UNIQUE KEY `uq_eth_tokens_contract_address_token_number` (`contract_address`,`token_number`),
  KEY `ix_eth_tokens_nft_id` (`nft_id`),
  KEY `ix_eth_tokens_eth_group_id` (`eth_group_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `event` (
  `event_id` bigint(20) NOT NULL AUTO_INCREMENT,
  `stream_id` varchar(64) NOT NULL,
  `sequence_id` bigint(20) unsigned NOT NULL,
  `aggregate_type` varchar(64) NOT NULL,
  `event_type` varchar(64) NOT NULL,
  `event_version` bigint(20) unsigned NOT NULL,
  `timestamp` bigint(20) NOT NULL,
  `source` varchar(128) NOT NULL,
  `data` text NOT NULL,
  PRIMARY KEY (`event_id`),
  UNIQUE KEY `stream_id` (`stream_id`,`aggregate_type`,`sequence_id`)
) ENGINE=InnoDB AUTO_INCREMENT=65928 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `exchange_rates` (
  `trading_pair_id` int(10) unsigned DEFAULT NULL,
  `source_asset_id` smallint(5) unsigned NOT NULL,
  `target_asset_id` smallint(5) unsigned NOT NULL,
  `rate` bigint(20) NOT NULL,
  `rate_scale` tinyint(3) unsigned NOT NULL,
  `version` bigint(20) NOT NULL DEFAULT 0,
  PRIMARY KEY (`source_asset_id`,`target_asset_id`),
  UNIQUE KEY `source_asset_id` (`source_asset_id`,`target_asset_id`,`rate`,`rate_scale`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `grid_pass_memberships` (
  `user_id` int(10) unsigned NOT NULL,
  `williams_user_id` varchar(64) DEFAULT NULL,
  `status` enum('active','inactive') NOT NULL,
  `is_grid_pass_nft_owned` tinyint(1) NOT NULL,
  `created_at` bigint(20) NOT NULL,
  `updated_at` bigint(20) NOT NULL,
  PRIMARY KEY (`user_id`),
  KEY `ix_grid_pass_memberships_williams_user_id` (`williams_user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `kraken_volume_collection_stats` (
  `collection_id` bigint(20) unsigned NOT NULL,
  `total_usd` bigint(20) NOT NULL DEFAULT 0,
  `days_30_usd` bigint(20) NOT NULL DEFAULT 0,
  `days_7_usd` bigint(20) NOT NULL DEFAULT 0,
  `hours_24_usd` bigint(20) NOT NULL DEFAULT 0,
  `days_7_change` bigint(20) NOT NULL DEFAULT 0,
  `hours_24_change` bigint(20) NOT NULL DEFAULT 0,
  PRIMARY KEY (`collection_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `linked_accounts` (
  `user_id` int(10) unsigned NOT NULL,
  `external_account_kind` enum('williams_racing') NOT NULL,
  `external_account_id` varchar(64) NOT NULL,
  `external_account_username` varchar(128) NOT NULL,
  `linking_code_id` varchar(64) NOT NULL,
  `linked_at` bigint(20) NOT NULL,
  PRIMARY KEY (`user_id`,`external_account_kind`),
  UNIQUE KEY `ix_linked_accounts_external_account_id_external_account_kind` (`external_account_id`,`external_account_kind`),
  UNIQUE KEY `ix_linked_accounts_linking_code_id_external_account_kind` (`linking_code_id`,`external_account_kind`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `media` (
  `media_id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `object_id` bigint(20) unsigned NOT NULL,
  `kind` varchar(20) NOT NULL,
  `media_type` varchar(100) DEFAULT NULL,
  `url` varchar(2048) DEFAULT NULL,
  `date_processed` bigint(20) DEFAULT NULL,
  `date_deleted` bigint(20) DEFAULT NULL,
  `object_type` enum('collection','creator','group','media','nft') NOT NULL,
  `data_binary` mediumblob DEFAULT NULL,
  `processed_payload` blob DEFAULT NULL,
  `processed_type_version` varchar(20) DEFAULT NULL,
  `sort_index` bigint(20) unsigned DEFAULT NULL,
  `source_type` enum('Url','Blob','BlobRef','GenerateEns') DEFAULT NULL,
  `src_sha2_256` binary(32) DEFAULT NULL,
  `src_sha3_256` binary(32) DEFAULT NULL,
  `src_domain_name` text DEFAULT NULL,
  `src_ens_version` varchar(32) DEFAULT NULL,
  `src_ens_normalized` tinyint(1) DEFAULT NULL,
  `image_rendering_hint` enum('Smooth','CrispEdges') DEFAULT NULL,
  `processing_version` bigint(20) unsigned NOT NULL DEFAULT 1,
  `processing_state` enum('Wait','Source','Process','Ready') NOT NULL DEFAULT 'Wait',
  `processing_error` text DEFAULT NULL,
  `use_cloudflare` tinyint(1) DEFAULT NULL,
  `date_next_cloudflare_request` bigint(20) DEFAULT NULL,
  `date_cloudflare` bigint(20) DEFAULT NULL,
  `cloudflare_id` tinytext DEFAULT NULL,
  `cloudflare_error` text DEFAULT NULL,
  `cloudflare_error_count` bigint(20) unsigned NOT NULL DEFAULT 0,
  `is_cloudflare_compatible` tinyint(1) DEFAULT NULL,
  `date_added` bigint(20) DEFAULT NULL,
  `fallback_media_id` bigint(20) unsigned DEFAULT NULL,
  `cloudflare_uuid` binary(16) DEFAULT NULL,
  `processing_priority` int(11) NOT NULL DEFAULT 0,
  `date_next_processing_job` bigint(20) DEFAULT NULL,
  `processed_type_version_major` smallint(5) unsigned DEFAULT NULL,
  `api_v4` tinyint(1) NOT NULL DEFAULT 0,
  `alive` tinyint(1) GENERATED ALWAYS AS (`date_deleted` is null) STORED,
  PRIMARY KEY (`media_id`),
  KEY `ix_media_object_id` (`object_id`),
  KEY `idx_media_processing_version` (`processing_version`,`object_type`,`kind`),
  KEY `idx_media_processing_state` (`processing_state`),
  KEY `date_next_cloudflare_request` (`date_next_cloudflare_request`),
  KEY `ix_cloudflare_uuid` (`cloudflare_uuid`),
  KEY `ix_next_cloudflare_request` (`date_next_cloudflare_request`),
  KEY `idx_processing_job` (`processing_priority`,`date_next_processing_job`),
  KEY `idx_fallback_media_id` (`fallback_media_id`),
  KEY `idx_processing_version_major` (`processed_type_version_major`),
  KEY `idx_alive_processing_version_major` (`alive`,`processed_type_version_major`),
  KEY `idx_api_v4` (`api_v4`),
  CONSTRAINT `check_source` CHECK (`url` is not null and `media_type` is null and `data_binary` is null or `url` is null and `media_type` is not null and `data_binary` is not null),
  CONSTRAINT `date_cf_req_preconditions` CHECK (`date_next_cloudflare_request` is null or `is_cloudflare_compatible` <> 0 and `processing_state` in ('Process','Ready')),
  CONSTRAINT `date_deleted_after_date_added` CHECK (`date_deleted` >= `date_added`)
) ENGINE=InnoDB AUTO_INCREMENT=18005 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `metadata_upload_job` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `start_index` bigint(20) NOT NULL,
  `end_index` bigint(20) NOT NULL,
  `next_index` bigint(20) NOT NULL,
  `generator_id` bigint(20) unsigned NOT NULL,
  PRIMARY KEY (`id`),
  CONSTRAINT `next_index_check` CHECK (`start_index` <= `next_index` and `next_index` <= `end_index`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `nft` (
  `nft_id` bigint(20) unsigned NOT NULL,
  `collection_id` bigint(20) unsigned DEFAULT NULL,
  `max_count` bigint(20) unsigned NOT NULL,
  `name` varchar(1024) NOT NULL,
  `description` mediumtext DEFAULT NULL,
  `external_url` varchar(2048) DEFAULT NULL,
  `date_added` bigint(20) NOT NULL,
  `date_minted` bigint(20) DEFAULT NULL,
  `token_uri` varchar(2048) DEFAULT NULL,
  `metadata` mediumtext DEFAULT NULL,
  `rarity_score` bigint(20) DEFAULT NULL,
  `last_sale_price` bigint(20) DEFAULT NULL,
  `last_sale_asset_id` smallint(5) unsigned DEFAULT NULL,
  `last_sale_type` enum('mint','transfer') DEFAULT NULL,
  `last_internal_sale_date` bigint(20) DEFAULT NULL,
  `best_offer` bigint(20) DEFAULT NULL,
  `best_offer_asset_id` smallint(5) unsigned DEFAULT NULL,
  `bidders` mediumtext DEFAULT NULL,
  `verified` tinyint(1) NOT NULL,
  `core_generation` bigint(20) unsigned DEFAULT 0,
  `search_generation` bigint(20) unsigned DEFAULT NULL,
  `stale_search` tinyint(1) GENERATED ALWAYS AS (`search_generation` is null or `search_generation` <> `core_generation`) STORED,
  `buy_now_price` bigint(20) DEFAULT NULL,
  `buy_now_asset_id` smallint(5) unsigned DEFAULT NULL,
  `last_auction_sale_price` bigint(20) DEFAULT NULL,
  `last_auction_sale_asset_id` smallint(5) unsigned DEFAULT NULL,
  `on_sale_until` bigint(20) DEFAULT NULL,
  `creator_fee` int(10) unsigned DEFAULT NULL,
  `on_sale_since` bigint(20) DEFAULT NULL,
  `last_external_sale_date` bigint(20) DEFAULT NULL,
  `sale_in_progress` tinyint(1) NOT NULL DEFAULT 0,
  `last_sale_date` bigint(20) DEFAULT NULL,
  `date_removed` bigint(20) DEFAULT NULL,
  `alive` tinyint(1) GENERATED ALWAYS AS (`date_removed` is null) STORED,
  `mint_count` tinyint(4) DEFAULT NULL,
  `rarity_data_version` bigint(20) DEFAULT NULL,
  `rarity_rank` bigint(20) unsigned DEFAULT NULL,
  `rarity_data_status` enum('notsupported') DEFAULT NULL,
  `expiry_date` bigint(20) DEFAULT NULL,
  `blockchain_timestamp` bigint(20) DEFAULT NULL,
  `date_verified` bigint(20) DEFAULT NULL,
  `last_sale_price_str` text DEFAULT NULL,
  `listing_external_marketplace` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`nft_id`),
  KEY `ix_nft_collection_id` (`collection_id`),
  KEY `ix_stale_search` (`stale_search`),
  KEY `idx_nft_last_sale_date` (`last_sale_date`),
  KEY `idx_nft_rarity_score` (`rarity_score`),
  KEY `idx_nft_date_added` (`date_added`),
  CONSTRAINT `date_removed_after_date_added` CHECK (`date_removed` >= `date_added`),
  CONSTRAINT `date_removed_after_date_minted` CHECK (`date_removed` >= `date_minted`),
  CONSTRAINT `date_removed_after_last_sale_date` CHECK (`date_removed` >= `last_sale_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `nft_attr_info` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `collection_id` bigint(20) unsigned NOT NULL,
  `value` varchar(1024) NOT NULL,
  `trait_type` varchar(100) NOT NULL,
  `count` bigint(20) unsigned NOT NULL,
  `value_digest_sha2_256` binary(32) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `collection_id` (`collection_id`,`value_digest_sha2_256`,`trait_type`)
) ENGINE=InnoDB AUTO_INCREMENT=319542 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `nft_attrs` (
  `nft_attr_id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `nft_id` bigint(20) unsigned NOT NULL,
  `trait_type` varchar(100) NOT NULL,
  `value` varchar(1024) NOT NULL,
  `display_type` varchar(32) NOT NULL,
  `max_value` bigint(20) DEFAULT NULL,
  `frequency` int(10) unsigned DEFAULT NULL,
  PRIMARY KEY (`nft_attr_id`),
  KEY `ix_nft_attrs_nft_id` (`nft_id`)
) ENGINE=InnoDB AUTO_INCREMENT=311578 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `nft_attrs_json` AS SELECT
 1 AS `nft_attr_id`,
  1 AS `nft_id`,
  1 AS `attribute` */;
SET character_set_client = @saved_cs_client;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `nft_creator` (
  `nft_id` bigint(20) unsigned NOT NULL,
  `creator_id` bigint(20) unsigned NOT NULL,
  PRIMARY KEY (`nft_id`,`creator_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `outbox_chacap_collection` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `key` varbinary(255) DEFAULT NULL,
  `payload` blob NOT NULL,
  `headers` blob DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `outbox_chacap_creator` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `key` varbinary(255) DEFAULT NULL,
  `payload` blob NOT NULL,
  `headers` blob DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `outbox_chacap_nft` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `key` varbinary(255) DEFAULT NULL,
  `payload` blob NOT NULL,
  `headers` blob DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `outbox_change_capture_collection` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `key` varbinary(255) DEFAULT NULL,
  `payload` blob DEFAULT NULL,
  `headers` blob DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=1046288 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `outbox_change_capture_creator` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `key` varbinary(255) DEFAULT NULL,
  `payload` blob DEFAULT NULL,
  `headers` blob DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=630862 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `outbox_change_capture_nft` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `key` varbinary(255) DEFAULT NULL,
  `payload` blob DEFAULT NULL,
  `headers` blob DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=11159948 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `outbox_nft_catalog_internal_s0` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `key` varbinary(255) DEFAULT NULL,
  `payload` blob DEFAULT NULL,
  `metadata` blob DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=19636695 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `outbox_nft_catalog_s0` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `key` varbinary(255) DEFAULT NULL,
  `payload` blob NOT NULL,
  `headers` blob DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `populate_elasticsearch_indexes_tasks` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `status` varchar(64) NOT NULL DEFAULT 'Pending',
  `started_at` bigint(20) DEFAULT NULL,
  `terminated_at` bigint(20) DEFAULT NULL,
  `last_processed_nft_id` bigint(20) unsigned DEFAULT NULL,
  `last_processed_creator_id` bigint(20) unsigned DEFAULT NULL,
  `last_processed_collection_id` bigint(20) unsigned DEFAULT NULL,
  `params` varchar(2048) DEFAULT NULL,
  `search_pipeline` enum('v2','v3') NOT NULL DEFAULT 'v3',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=34 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `provenance` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `nft_id` bigint(20) unsigned NOT NULL,
  `blockchain` tinyint(3) unsigned NOT NULL,
  `timestamp` bigint(20) NOT NULL,
  `from_address` varchar(50) NOT NULL,
  `to_address` varchar(50) NOT NULL,
  `token_count` bigint(20) unsigned NOT NULL,
  `blockchain_txid` varchar(100) NOT NULL,
  `amount` bigint(20) DEFAULT NULL,
  `amount_scale` tinyint(3) unsigned DEFAULT NULL,
  `amount_asset_id` smallint(5) unsigned DEFAULT NULL,
  `fsg_ref` varchar(100) NOT NULL,
  `provenance_type` enum('mint','transfer','burn') NOT NULL,
  `amount_asset_name` varchar(50) DEFAULT NULL,
  `amount_str` text DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_provenance_fsg_ref_blockchain` (`fsg_ref`,`blockchain`),
  KEY `ix_provenance_timestamp` (`timestamp`),
  KEY `ix_provenance_nft_id_fsg_ref_timestamp` (`nft_id`,`fsg_ref`,`timestamp`)
) ENGINE=InnoDB AUTO_INCREMENT=3723 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `social_links` (
  `object_id` bigint(20) unsigned NOT NULL,
  `kind` enum('discord','facebook','instagram','twitter','web') NOT NULL,
  `url` varchar(2048) NOT NULL,
  PRIMARY KEY (`object_id`,`kind`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `sol_creators` (
  `sol_creator_id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `sol_token_id` bigint(20) unsigned NOT NULL,
  `address` varchar(50) NOT NULL,
  `share` bigint(20) NOT NULL,
  `share_scale` tinyint(3) unsigned NOT NULL,
  `verified` tinyint(1) NOT NULL,
  PRIMARY KEY (`sol_creator_id`),
  KEY `ix_sol_creators_sol_token_id` (`sol_token_id`)
) ENGINE=InnoDB AUTO_INCREMENT=94 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `sol_groups` (
  `sol_group_id` bigint(20) unsigned NOT NULL,
  `update_authority` varchar(50) NOT NULL,
  `token_symbol` varchar(32) DEFAULT NULL,
  `collection_id` bigint(20) unsigned DEFAULT NULL,
  `whitelisted` tinyint(1) NOT NULL,
  `name` varchar(256) DEFAULT NULL,
  PRIMARY KEY (`sol_group_id`),
  UNIQUE KEY `uq_sol_groups_update_authority_token_symbol_name` (`update_authority`,`token_symbol`,`name`),
  KEY `ix_sol_groups_collection_id` (`collection_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `sol_owners` (
  `sol_token_id` bigint(20) unsigned NOT NULL,
  `address` varchar(50) NOT NULL,
  `count` bigint(20) unsigned NOT NULL,
  `balance` bigint(20) NOT NULL,
  PRIMARY KEY (`sol_token_id`,`address`),
  KEY `ix_sol_owners_address` (`address`),
  KEY `ix_sol_owners_sol_token_id_address` (`sol_token_id`,`address`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `sol_tokens` (
  `sol_token_id` bigint(20) unsigned NOT NULL,
  `token_address` varchar(100) NOT NULL,
  `nft_id` bigint(20) unsigned DEFAULT NULL,
  `sol_group_id` bigint(20) unsigned NOT NULL,
  PRIMARY KEY (`sol_token_id`),
  UNIQUE KEY `uq_sol_tokens_token_address` (`token_address`),
  KEY `ix_sol_tokens_nft_id` (`nft_id`),
  KEY `ix_sol_tokens_sol_group_id` (`sol_group_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `stale_search_model_objects` (
  `object_type` enum('collection','creator','nft') NOT NULL,
  `object_id` bigint(20) unsigned NOT NULL,
  `core_model_generation` bigint(20) unsigned DEFAULT 0,
  PRIMARY KEY (`object_type`,`object_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `tag_m2m` (
  `tag_id` bigint(20) unsigned NOT NULL,
  `object_id` bigint(20) unsigned NOT NULL,
  `ordering` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`tag_id`,`object_id`),
  KEY `ix_tag_m2m_object_id` (`object_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `tags` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `ix_tags_name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `transactions` (
  `user_id` int(10) unsigned NOT NULL,
  `nft_id` bigint(20) unsigned NOT NULL,
  `type` tinyint(3) unsigned NOT NULL,
  `token_count` bigint(20) unsigned NOT NULL,
  `status` tinyint(3) unsigned NOT NULL,
  `quote_id` bigint(20) unsigned DEFAULT NULL,
  `price` bigint(20) DEFAULT NULL,
  `asset_id` smallint(5) unsigned DEFAULT NULL,
  `fee` bigint(20) DEFAULT NULL,
  `txid` bigint(20) unsigned NOT NULL,
  `timestamp` bigint(20) unsigned NOT NULL,
  `creator_fee` bigint(20) DEFAULT NULL,
  `rebate` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`txid`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `user_balance` (
  `nft_id` bigint(20) unsigned NOT NULL,
  `user_id` int(10) unsigned NOT NULL,
  `token_count` bigint(20) unsigned NOT NULL,
  `pending_count` bigint(20) DEFAULT NULL,
  `pending_date` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`nft_id`,`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `user_preferences` (
  `id` int(10) NOT NULL AUTO_INCREMENT,
  `userid` int(10) unsigned NOT NULL,
  `preference_key` varchar(64) NOT NULL,
  `preference_value` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`preference_value`)),
  `last_modified_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `userid` (`userid`,`preference_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `view_active_media_by_object` AS SELECT
 1 AS `object_type`,
  1 AS `object_id`,
  1 AS `media` */;
SET character_set_client = @saved_cs_client;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `view_active_media_json` AS SELECT
 1 AS `media_id`,
  1 AS `object_type`,
  1 AS `object_id`,
  1 AS `sort_index`,
  1 AS `kind`,
  1 AS `media` */;
SET character_set_client = @saved_cs_client;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `view_attributes_by_nft` AS SELECT
 1 AS `nft_id`,
  1 AS `attributes` */;
SET character_set_client = @saved_cs_client;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `view_categories_by_object` AS SELECT
 1 AS `object_id`,
  1 AS `categories` */;
SET character_set_client = @saved_cs_client;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `view_collection_blockchain` AS SELECT
 1 AS `collection_id`,
  1 AS `blockchain` */;
SET character_set_client = @saved_cs_client;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `view_collection_blockchains_by_creator` AS SELECT
 1 AS `creator_id`,
  1 AS `blockchains` */;
SET character_set_client = @saved_cs_client;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `view_collection_creators` AS SELECT
 1 AS `collection_id`,
  1 AS `creators` */;
SET character_set_client = @saved_cs_client;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `view_collection_relations` AS SELECT
 1 AS `collection_id`,
  1 AS `relations` */;
SET character_set_client = @saved_cs_client;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `view_collection_search_doc` AS SELECT
 1 AS `collection_id`,
  1 AS `search_doc` */;
SET character_set_client = @saved_cs_client;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `view_collections_by_creator` AS SELECT
 1 AS `creator_id`,
  1 AS `collections` */;
SET character_set_client = @saved_cs_client;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `view_creator_collection_blockchain` AS SELECT
 1 AS `creator_id`,
  1 AS `blockchain` */;
SET character_set_client = @saved_cs_client;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `view_creator_relations` AS SELECT
 1 AS `creator_id`,
  1 AS `relations` */;
SET character_set_client = @saved_cs_client;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `view_creator_search_doc` AS SELECT
 1 AS `creator_id`,
  1 AS `search_doc` */;
SET character_set_client = @saved_cs_client;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `view_creators_by_collection` AS SELECT
 1 AS `collection_id`,
  1 AS `creators` */;
SET character_set_client = @saved_cs_client;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `view_creators_by_nft` AS SELECT
 1 AS `nft_id`,
  1 AS `creators` */;
SET character_set_client = @saved_cs_client;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `view_kraken_volume_collection_stats` AS SELECT
 1 AS `collection_id`,
  1 AS `volume_stats` */;
SET character_set_client = @saved_cs_client;
