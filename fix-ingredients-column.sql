-- Script para corrigir problema de coluna na tabela ingredients
-- Execute este script no SQL Editor do Supabase

-- 1. Verificar estrutura atual da tabela ingredients
SELECT column_name, data_type, is_nullable 
FROM information_schema.columns 
WHERE table_schema = 'public' 
  AND table_name = 'ingredients'
ORDER BY ordinal_position;

-- 2. Verificar se existe coluna ficha_tecnica_id e renomear para ficha_id
DO $$
BEGIN
    -- Se existe ficha_tecnica_id, renomear para ficha_id
    IF EXISTS (
        SELECT FROM information_schema.columns 
        WHERE table_schema = 'public' 
          AND table_name = 'ingredients' 
          AND column_name = 'ficha_tecnica_id'
    ) THEN
        -- Verificar se ficha_id já existe
        IF NOT EXISTS (
            SELECT FROM information_schema.columns 
            WHERE table_schema = 'public' 
              AND table_name = 'ingredients' 
              AND column_name = 'ficha_id'
        ) THEN
            -- Renomear ficha_tecnica_id para ficha_id
            ALTER TABLE public.ingredients 
            RENAME COLUMN ficha_tecnica_id TO ficha_id;
            
            RAISE NOTICE 'Coluna ficha_tecnica_id renomeada para ficha_id com sucesso!';
        ELSE
            RAISE NOTICE 'Coluna ficha_id já existe. Verificando dados...';
        END IF;
    ELSE
        -- Se não existe ficha_tecnica_id, verificar se ficha_id existe
        IF NOT EXISTS (
            SELECT FROM information_schema.columns 
            WHERE table_schema = 'public' 
              AND table_name = 'ingredients' 
              AND column_name = 'ficha_id'
        ) THEN
            -- Criar coluna ficha_id
            ALTER TABLE public.ingredients 
            ADD COLUMN ficha_id text NOT NULL DEFAULT '';
            
            RAISE NOTICE 'Coluna ficha_id criada com sucesso!';
        ELSE
            RAISE NOTICE 'Coluna ficha_id já existe!';
        END IF;
    END IF;
END $$;

-- 3. Verificar estrutura final da tabela ingredients
SELECT column_name, data_type, is_nullable 
FROM information_schema.columns 
WHERE table_schema = 'public' 
  AND table_name = 'ingredients'
ORDER BY ordinal_position;

-- 4. Mostrar dados existentes na tabela (se houver)
SELECT COUNT(*) as total_ingredients FROM public.ingredients;
SELECT * FROM public.ingredients LIMIT 5;