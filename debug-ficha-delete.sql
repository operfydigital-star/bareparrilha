-- Script para debugar problema específico com delete da ficha "eder fff"
-- Execute este script no SQL Editor do Supabase

-- 1. Verificar se a ficha "eder fff" existe
SELECT 'FICHA EDER FFF:' as info;
SELECT id, category_id, title, subcategory, image_url, created_at
FROM public.fichas_tecnicas 
WHERE title ILIKE '%eder fff%' OR title ILIKE '%eder%';

-- 2. Verificar ingredientes vinculados à ficha
SELECT 'INGREDIENTES DA FICHA:' as info;
SELECT i.id, i.ficha_id, i.name, i.quantity, i.unit
FROM public.ingredients i
JOIN public.fichas_tecnicas f ON i.ficha_id = f.id
WHERE f.title ILIKE '%eder fff%' OR f.title ILIKE '%eder%';

-- 3. Verificar passos vinculados à ficha
SELECT 'PASSOS DA FICHA:' as info;
SELECT p.id, p.ficha_id, p.step_index, p.text
FROM public.passos p
JOIN public.fichas_tecnicas f ON p.ficha_id = f.id
WHERE f.title ILIKE '%eder fff%' OR f.title ILIKE '%eder%';

-- 4. Verificar políticas RLS para DELETE na tabela fichas_tecnicas
SELECT 'POLÍTICAS RLS FICHAS_TECNICAS:' as info;
SELECT policyname, permissive, roles, cmd, qual, with_check
FROM pg_policies 
WHERE schemaname = 'public' 
AND tablename = 'fichas_tecnicas'
AND cmd = 'DELETE';

-- 5. Verificar se RLS está habilitado
SELECT 'RLS STATUS:' as info;
SELECT schemaname, tablename, rowsecurity
FROM pg_tables 
WHERE schemaname = 'public' 
AND tablename = 'fichas_tecnicas';

-- 6. Testar DELETE manualmente (descomente para testar)
-- IMPORTANTE: Só descomente se quiser realmente deletar a ficha!
-- DELETE FROM public.ingredients WHERE ficha_id IN (
--     SELECT id FROM public.fichas_tecnicas WHERE title ILIKE '%eder fff%'
-- );
-- DELETE FROM public.passos WHERE ficha_id IN (
--     SELECT id FROM public.fichas_tecnicas WHERE title ILIKE '%eder fff%'
-- );
-- DELETE FROM public.fichas_tecnicas WHERE title ILIKE '%eder fff%';

-- 7. Verificar todas as fichas existentes
SELECT 'TODAS AS FICHAS:' as info;
SELECT id, category_id, title, subcategory, created_at
FROM public.fichas_tecnicas 
ORDER BY created_at DESC
LIMIT 10;