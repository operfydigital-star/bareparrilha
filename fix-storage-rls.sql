-- Script para corrigir políticas RLS do Storage (bucket quintal)
-- Execute este script no SQL Editor do Supabase

-- 1. Remover políticas existentes se houver
DROP POLICY IF EXISTS "Allow anonymous uploads to quintal bucket" ON storage.objects;
DROP POLICY IF EXISTS "Allow anonymous select from quintal bucket" ON storage.objects;
DROP POLICY IF EXISTS "Allow anonymous update in quintal bucket" ON storage.objects;
DROP POLICY IF EXISTS "Allow anonymous delete from quintal bucket" ON storage.objects;

-- 2. Criar políticas permissivas para o bucket 'quintal'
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

-- 2. Verificar se o bucket 'quintal' existe, se não, criar
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
    'quintal',
    'quintal',
    true,
    52428800, -- 50MB limit
    ARRAY['image/jpeg', 'image/png', 'image/webp', 'image/gif']
) ON CONFLICT (id) DO UPDATE SET
    public = true,
    file_size_limit = 52428800,
    allowed_mime_types = ARRAY['image/jpeg', 'image/png', 'image/webp', 'image/gif'];

-- 3. Verificar políticas criadas
SELECT 
    p.id,
    p.bucket_id,
    p.name,
    p.command,
    p.definition,
    p.check_expression
FROM storage.policies p
WHERE p.bucket_id = 'quintal'
ORDER BY p.command;

-- 4. Verificar configuração do bucket
SELECT 
    id,
    name,
    public,
    file_size_limit,
    allowed_mime_types
FROM storage.buckets
WHERE id = 'quintal';