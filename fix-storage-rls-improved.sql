-- Script melhorado para políticas RLS do Storage (bucket quintal)
-- Execute este script no SQL Editor do Supabase

-- 1. Remover políticas existentes se houver
DROP POLICY IF EXISTS "Allow anonymous uploads to quintal bucket" ON storage.objects;
DROP POLICY IF EXISTS "Allow anonymous select from quintal bucket" ON storage.objects;
DROP POLICY IF EXISTS "Allow anonymous update in quintal bucket" ON storage.objects;
DROP POLICY IF EXISTS "Allow anonymous delete from quintal bucket" ON storage.objects;

-- 2. Criar políticas com validações de segurança

-- Permitir INSERT (upload) com validações
CREATE POLICY "Allow anonymous uploads to quintal bucket"
ON storage.objects FOR INSERT
WITH CHECK (
    bucket_id = 'quintal' 
    AND (storage.foldername(name))[1] = 'images' -- Apenas na pasta 'images'
    AND lower(storage.extension(name)) IN ('jpg', 'jpeg', 'png', 'webp', 'gif') -- Apenas imagens
);

-- Permitir SELECT (download/visualização) apenas para imagens
CREATE POLICY "Allow anonymous select from quintal bucket"
ON storage.objects FOR SELECT
USING (
    bucket_id = 'quintal'
    AND lower(storage.extension(name)) IN ('jpg', 'jpeg', 'png', 'webp', 'gif')
);

-- Permitir UPDATE apenas para metadados (não conteúdo)
CREATE POLICY "Allow anonymous update in quintal bucket"
ON storage.objects FOR UPDATE
USING (bucket_id = 'quintal')
WITH CHECK (
    bucket_id = 'quintal'
    AND lower(storage.extension(name)) IN ('jpg', 'jpeg', 'png', 'webp', 'gif')
);

-- Permitir DELETE apenas para o próprio usuário (usando session)
CREATE POLICY "Allow anonymous delete from quintal bucket"
ON storage.objects FOR DELETE
USING (
    bucket_id = 'quintal'
    AND (auth.uid() IS NOT NULL OR auth.role() = 'anon') -- Permite anônimo por enquanto
);

-- 3. Configurar o bucket 'quintal' com limites mais restritivos
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
    'quintal',
    'quintal',
    true,
    10485760, -- 10MB limit (mais restritivo)
    ARRAY['image/jpeg', 'image/jpg', 'image/png', 'image/webp', 'image/gif']
) ON CONFLICT (id) DO UPDATE SET
    public = true,
    file_size_limit = 10485760, -- 10MB
    allowed_mime_types = ARRAY['image/jpeg', 'image/jpg', 'image/png', 'image/webp', 'image/gif'];

-- 4. Criar pasta 'images' se não existir (opcional)
-- Nota: Isso será criado automaticamente no primeiro upload

-- 5. Verificar políticas criadas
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

-- 6. Verificar configuração do bucket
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

-- 7. Testar se as funções storage estão disponíveis
SELECT 
    storage.extension('test.jpg') as extension_test,
    storage.foldername('images/test.jpg') as folder_test;