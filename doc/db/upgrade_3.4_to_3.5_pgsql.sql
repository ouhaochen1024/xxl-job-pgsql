-- 3.4.0 -> 3.5.0 的 PostgreSQL 升级脚本（schema: dev）
-- 变更点：xxl_job_group.title -> name（并放宽到 64）、新增 access_token；xxl_job_info.job_desc -> name
-- 说明：3.5.0 起这两张表用 name 作为业务名称字段，老库必须先执行本脚本再换 jar。
-- 幂等：重复执行不会报错（列已改名时跳过）。

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM information_schema.columns
                WHERE table_schema = 'dev' AND table_name = 'xxl_job_group' AND column_name = 'title') THEN
        ALTER TABLE dev.xxl_job_group RENAME COLUMN title TO name;
    END IF;

    IF EXISTS (SELECT 1 FROM information_schema.columns
                WHERE table_schema = 'dev' AND table_name = 'xxl_job_info' AND column_name = 'job_desc') THEN
        ALTER TABLE dev.xxl_job_info RENAME COLUMN job_desc TO name;
    END IF;
END $$;

-- 名称长度与 3.5.0 对齐（老库是 varchar(12)）
ALTER TABLE dev.xxl_job_group ALTER COLUMN name TYPE VARCHAR(64);

-- 3.5.0 新增：执行器级 AccessToken
ALTER TABLE dev.xxl_job_group ADD COLUMN IF NOT EXISTS access_token VARCHAR(255);

-- 日志报告表按天 upsert 需要唯一索引（老库已有；这里兜底，避免新装库漏建）
CREATE UNIQUE INDEX IF NOT EXISTS i_trigger_day ON dev.xxl_job_log_report (trigger_day);
