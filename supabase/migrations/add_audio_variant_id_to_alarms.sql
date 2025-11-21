-- Добавление колонки audio_variant_id в таблицу alarms
-- Эта колонка хранит ID выбранного аудиотрека для будильника

ALTER TABLE alarms
ADD COLUMN IF NOT EXISTS audio_variant_id TEXT;

-- Добавляем комментарий к колонке
COMMENT ON COLUMN alarms.audio_variant_id IS 'ID аудиотрека для будильника (опциональное поле)';
