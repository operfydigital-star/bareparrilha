-- Script SIMPLES para políticas RLS do Storage (bucket quintal)
-- Execute este script no SQL Editor do Supabase

-- 1. Remover políticas existentes se houver
DROP POLICY IF EXISTS "Allow anonymous uploads to quintal bucket" ON storage.objects;
DROP POLICY IF EXISTS "Allow anonymous select from quintal bucket" ON storage.objects;
DROP POLICY IF EXISTS "Allow anonymous update in quintal bucket" ON storage.objects;
DROP POLICY IF EXISTS "Allow anonymous delete from quintal bucket" ON storage.objects;

-- 2. Criar políticas SIMPLES e permissivas

-- Permitir INSERT (upload) para usuários anônimos
CREATE POLICY "Allow anonymous uploads to quintal bucket"
ON storage.objects FOR INSERT
WITH CHECK (bucket_id = 'quintal');

-- Permitir SELECT (download/visualização) para usuários anônimos
CREATE POLICY "Allow anonymous select from quintal bucket"
ON storage.objects FOR SELECT
USING (bucket_id = 'quintal');

-- Permitir UPDATE para usuários anônimos
CREATE POLICY "Allow anonymous update in quintal bucket"
ON storage.objects FOR UPDATE
USING (bucket_id = 'quintal')
WITH CHECK (bucket_id = 'quintal');

-- Permitir DELETE para usuários anônimos
CREATE POLICY "Allow anonymous delete from quintal bucket"
ON storage.objects FOR DELETE
USING (bucket_id = 'quintal');

-- 3. Configurar o bucket 'quintal'
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
    'quintal',
    'quintal',
    true,
    52428800, -- 50MB limit
    ARRAY['image/jpeg', 'image/jpg', 'image/png', 'image/webp', 'image/gif']
) ON CONFLICT (id) DO UPDATE SET
    public = true,
    file_size_limit = 52428800,
    allowed_mime_types = ARRAY['image/jpeg', 'image/jpg', 'image/png', 'image/webp', 'image/gif'];

-- 4. Verificar políticas criadas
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
WHERE tablename = 'objects' 
AND schemaname = 'storage'
AND policyname LIKE '%quintal%'
ORDER BY cmd;

-- 5. Verificar configuração do bucket
SELECT 
    id,
    name,
    public,
    file_size_limit,
    allowed_mime_types,
    created_at,
    updated_at
FROM storage.buckets
WHERE id = 'quintal';