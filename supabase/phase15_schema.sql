-- AQA Phase 15: allow books up to 50 MB (the Supabase free plan maximum per file).
update storage.buckets set file_size_limit = 52428800 where id = 'aqa-study-materials';
