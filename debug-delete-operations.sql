-- Script para verificar e corrigir políticas RLS para operações DELETE
-- Execute este script no SQL Editor do Supabase

-- 1. Verificar políticas RLS existentes para DELETE
SELECT 
    schemaname,
    tablename,
    policyname,
    permissive,
    roles,
    cmd,
    qual,
    with_check
FROM pg_policies 
WHERE schemaname = 'public' 
AND cmd = 'DELETE'
ORDER BY tablename, policyname;

-- 2. Verificar se RLS está habilitado nas tabelas
SELECT 
    schemaname,
    tablename,
    rowsecurity
FROM pg_tables 
WHERE schemaname = 'public' 
AND tablename IN ('fichas_tecnicas', 'ingredients', 'passos', 'checklist_items', 'shopping_list_items');

-- 3. Criar/Atualizar políticas DELETE permissivas para todas as tabelas

-- Fichas Técnicas
DROP POLICY IF EXISTS "Allow all delete for fichas_tecnicas" ON public.fichas_tecnicas;
CREATE POLICY "Allow all delete for fichas_tecnicas" 
ON public.fichas_tecnicas FOR DELETE 
USING (true);

-- Ingredientes
DROP POLICY IF EXISTS "Allow all delete for ingredients" ON public.ingredients;
CREATE POLICY "Allow all delete for ingredients" 
ON public.ingredients FOR DELETE 
USING (true);

-- Passos
DROP POLICY IF EXISTS "Allow all delete for passos" ON public.passos;
CREATE POLICY "Allow all delete for passos" 
ON public.passos FOR DELETE 
USING (true);

-- Checklist Items
DROP POLICY IF EXISTS "Allow all delete for checklist_items" ON public.checklist_items;
CREATE POLICY "Allow all delete for checklist_items" 
ON public.checklist_items FOR DELETE 
USING (true);

-- Shopping List Items
DROP POLICY IF EXISTS "Allow all delete for shopping_list_items" ON public.shopping_list_items;
CREATE POLICY "Allow all delete for shopping_list_items" 
ON public.shopping_list_items FOR DELETE 
USING (true);

-- 4. Verificar políticas DELETE após criação
SELECT 
    schemaname,
    tablename,
    policyname,
    permissive,
    roles,
    cmd,
    qual,
    with_check
FROM pg_policies 
WHERE schemaname = 'public' 
AND cmd = 'DELETE'
ORDER BY tablename, policyname;

-- 5. Testar operações DELETE (opcional - descomente para testar)
-- SELECT 'Testando DELETE permissions...' as status;

-- 6. Verificar dados existentes nas tabelas
SELECT 'fichas_tecnicas' as tabela, COUNT(*) as total FROM public.fichas_tecnicas
UNION ALL
SELECT 'ingredients' as tabela, COUNT(*) as total FROM public.ingredients
UNION ALL
SELECT 'passos' as tabela, COUNT(*) as total FROM public.passos
UNION ALL
SELECT 'checklist_items' as tabela, COUNT(*) as total FROM public.checklist_items
UNION ALL
SELECT 'shopping_list_items' as tabela, COUNT(*) as total FROM public.shopping_list_items;