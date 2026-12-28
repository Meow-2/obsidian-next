-- 镀锌二阶段配对结果表（新建草案）。在空目标表名下执行，已有同名表时整批回滚。
-- 两表只保留当前判定。写入端须按方案在同一事务内锁定两表并核对跨表唯一性。
BEGIN;

-- 先定义公共列及约束，再复制结构。分表特有的非空约束在复制后添加。
CREATE TABLE public.zn_unsteady_scan_pair (
    coil_no text NOT NULL,
    updated_at timestamptz NOT NULL DEFAULT now(),
    steel_grade text,
    width_mm double precision NOT NULL CHECK (width_mm > 0),
    thickness_mm double precision CHECK (thickness_mm > 0),
    -- 上、下表面镀锌目标（g/m²），当前分别取产品双面设定值的一半。
    upper_target_gm2 double precision CHECK (upper_target_gm2 > 0),
    lower_target_gm2 double precision CHECK (lower_target_gm2 > 0),
    upper_start_at timestamptz NOT NULL,
    upper_end_at timestamptz NOT NULL,
    lower_start_at timestamptz NOT NULL,
    lower_end_at timestamptz NOT NULL,
    upper_start_mm bigint NOT NULL,
    upper_end_mm bigint NOT NULL,
    lower_start_mm bigint NOT NULL,
    lower_end_mm bigint NOT NULL,
    overlap_ratio double precision NOT NULL CHECK (overlap_ratio > 0 AND overlap_ratio <= 1),
    -- 上下表面按采集顺序保存 thickness_at、thickness_length_mm、knife_at、knife_length_mm、x_mm、x_norm、weight_gm2。
    -- 两个工位分别取 Zn_thickness_L2 和 pos_realtime_knife 的 UTC 时间及原始计长（整数毫米）。
    -- 未匹配时 knife_at 和 knife_length_mm 均为 JSON null。计长偏差按气刀计长减测厚计长计算。
    upper_points jsonb NOT NULL CHECK (jsonb_typeof(upper_points) = 'array' AND jsonb_array_length(upper_points) > 0),
    lower_points jsonb NOT NULL CHECK (jsonb_typeof(lower_points) = 'array' AND jsonb_array_length(lower_points) > 0),
    knife_start_at timestamptz,
    knife_end_at timestamptz,
    -- 工况列只取双面合并区间的实际反馈均值。设备设定值不参与稳态判断、工况统计和缺测补值。
    speed_m_min double precision,
    upper_pressure_mbar double precision,
    lower_pressure_mbar double precision,
    upper_distance_mm double precision,
    lower_distance_mm double precision,
    upper_angle_deg double precision,
    lower_angle_deg double precision,
    knife_height_mm double precision,
    frame_os_mm double precision,
    frame_ds_mm double precision,
    roll_mm double precision,
    -- 双面合并区间内各自的采样均值。非稳态表允许缺测字段为空。
    tension_kn double precision,       -- 镀锌段张力（kN）
    upper_gas_temp_c double precision, -- 上气刀入口气体温度（℃）
    lower_gas_temp_c double precision, -- 下气刀入口气体温度（℃）
    strip_temp_c double precision,     -- 带钢入锅温度（℃）
    pot_temp_c double precision,       -- 锌液实际温度（℃），取 Zn_pot.pv_temp_zn
    window_stats jsonb NOT NULL CHECK (jsonb_typeof(window_stats) = 'object'),
    -- 分面核对横扫的时间和计长范围，避免仅按采集时间误判重复。
    PRIMARY KEY (coil_no, upper_start_at, upper_end_at, upper_start_mm, upper_end_mm),
    UNIQUE (coil_no, lower_start_at, lower_end_at, lower_start_mm, lower_end_mm),
    CHECK (upper_start_at <= upper_end_at AND lower_start_at <= lower_end_at),
    CHECK (upper_start_mm < upper_end_mm AND lower_start_mm < lower_end_mm),
    CHECK (least(upper_end_mm, lower_end_mm) > greatest(upper_start_mm, lower_start_mm)),
    CHECK ((knife_start_at IS NULL) = (knife_end_at IS NULL)),
    CHECK (knife_start_at <= knife_end_at)
);

CREATE TABLE public.zn_steady_scan_pair (
    LIKE public.zn_unsteady_scan_pair INCLUDING DEFAULTS INCLUDING CONSTRAINTS INCLUDING INDEXES
);

-- 稳态样本必须具备完整工况，数值阈值由判定程序检查。
ALTER TABLE public.zn_steady_scan_pair
    ALTER COLUMN steel_grade SET NOT NULL,
    ALTER COLUMN thickness_mm SET NOT NULL,
    ALTER COLUMN upper_target_gm2 SET NOT NULL,
    ALTER COLUMN lower_target_gm2 SET NOT NULL,
    ALTER COLUMN knife_start_at SET NOT NULL,
    ALTER COLUMN knife_end_at SET NOT NULL,
    ALTER COLUMN speed_m_min SET NOT NULL,
    ALTER COLUMN upper_pressure_mbar SET NOT NULL,
    ALTER COLUMN lower_pressure_mbar SET NOT NULL,
    ALTER COLUMN upper_distance_mm SET NOT NULL,
    ALTER COLUMN lower_distance_mm SET NOT NULL,
    ALTER COLUMN upper_angle_deg SET NOT NULL,
    ALTER COLUMN lower_angle_deg SET NOT NULL,
    ALTER COLUMN knife_height_mm SET NOT NULL,
    ALTER COLUMN frame_os_mm SET NOT NULL,
    ALTER COLUMN frame_ds_mm SET NOT NULL,
    ALTER COLUMN roll_mm SET NOT NULL,
    ALTER COLUMN pot_temp_c SET NOT NULL,
    ALTER COLUMN tension_kn SET NOT NULL,
    ALTER COLUMN upper_gas_temp_c SET NOT NULL,
    ALTER COLUMN lower_gas_temp_c SET NOT NULL,
    ALTER COLUMN strip_temp_c SET NOT NULL,
    ADD CHECK (speed_m_min > 0 AND upper_pressure_mbar > 0 AND lower_pressure_mbar > 0),
    ADD CHECK (upper_start_at < upper_end_at AND lower_start_at < lower_end_at),
    ADD CHECK (knife_start_at < knife_end_at AND knife_end_at < greatest(upper_end_at,lower_end_at));

-- 一对曲线可能同时触发多条规则，原因数组至少包含一项。
ALTER TABLE public.zn_unsteady_scan_pair
    ADD COLUMN reasons jsonb NOT NULL CHECK (
        jsonb_typeof(reasons) = 'array' AND jsonb_array_length(reasons) > 0
    );

CREATE INDEX zn_unsteady_reasons ON public.zn_unsteady_scan_pair USING gin (reasons jsonb_path_ops);

COMMENT ON TABLE public.zn_steady_scan_pair IS '各卷已配对且通过稳态检查的双面曲线，每对一行';
COMMENT ON TABLE public.zn_unsteady_scan_pair IS '各卷已配对但未通过稳态检查的双面曲线，含数据不足';
COMMENT ON COLUMN public.zn_unsteady_scan_pair.reasons IS '未通过原因数组，逐项记录原因码、检查区间、字段、实测值、限值及单位';
COMMIT;
