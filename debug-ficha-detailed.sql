-- Script detalhado para debugar delete da ficha "eder fff" (ID: ficha-1759006359230)

SELECT 'VERIFICANDO INGREDIENTES LIGADOS À FICHA:' as info;
SELECT id, ficha_id, name, quantity, unit, created_at
FROM public.ingredients 
WHERE ficha_id = 'ficha-1759006359230';

SELECT 'VERIFICANDO PASSOS LIGADOS À FICHA:' as info;
SELECT id, ficha_id, step_index, description, created_at
FROM public.passos 
WHERE ficha_id = 'ficha-1759006359230';

SELECT 'VERIFICANDO POLÍTICAS RLS PARA FICHAS_TECNICAS:' as info;
SELECT schemaname, tablename, policyname, permissive, roles, cmd, qual, with_check
FROM pg_policies 
WHERE tablename = 'fichas_tecnicas' AND cmd = 'DELETE';

SELECT 'VERIFICANDO POLÍTICAS RLS PARA INGREDIENTS:' as info;
SELECT schemaname, tablename, policyname, permissive, roles, cmd, qual, with_check
FROM pg_policies 
WHERE tablename = 'ingredients' AND cmd = 'DELETE';

SELECT 'VERIFICANDO POLÍTICAS RLS PARA PASSOS:' as info;
SELECT schemaname, tablename, policyname, permissive, roles, cmd, qual, with_check
FROM pg_policies 
WHERE tablename = 'passos' AND cmd = 'DELETE';

SELECT 'VERIFICANDO SE RLS ESTÁ ATIVO:' as info;
SELECT schemaname, tablename, rowsecurity 
FROM pg_tables 
WHERE tablename IN ('fichas_tecnicas', 'ingredients', 'passos');

SELECT 'TESTANDO DELETE MANUAL DOS INGREDIENTES:' as info;
-- DELETE FROM public.ingredients WHERE ficha_id = 'ficha-1759006359230';

SELECT 'TESTANDO DELETE MANUAL DOS PASSOS:' as info;
-- DELETE FROM public.passos WHERE ficha_id = 'ficha-1759006359230';

SELECT 'TESTANDO DELETE MANUAL DA FICHA:' as info;
-- DELETE FROM public.fichas_tecnicas WHERE id = 'ficha-1759006359230';

SELECT 'VERIFICANDO CONSTRAINTS DE FOREIGN KEY:' as info;
SELECT 
    tc.constraint_name, 
    tc.table_name, 
    kcu.column_name, 
    ccu.table_name AS foreign_table_name,
    ccu.column_name AS foreign_column_name 
FROM 
    information_schema.table_constraints AS tc 
    JOIN information_schema.key_column_usage AS kcu
      ON tc.constraint_name = kcu.constraint_name
      AND tc.table_schema = kcu.table_schema
    JOIN information_schema.constraint_column_usage AS ccu
      ON ccu.constraint_name = tc.constraint_name
      AND ccu.table_schema = tc.table_schema
WHERE tc.constraint_type = 'FOREIGN KEY' 
AND (tc.table_name IN ('ingredients', 'passos') OR ccu.table_name = 'fichas_tecnicas');