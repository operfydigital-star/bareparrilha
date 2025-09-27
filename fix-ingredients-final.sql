-- Script DEFINITIVO para corrigir coluna na tabela ingredients
-- Execute este script no SQL Editor do Supabase

-- 1. Verificar estrutura atual
SELECT 'ESTRUTURA ATUAL:' as info;
SELECT column_name, data_type, is_nullable 
FROM information_schema.columns 
WHERE table_schema = 'public' 
  AND table_name = 'ingredients'
ORDER BY ordinal_position;

-- 2. Forçar a correção da coluna
DO $$
BEGIN
    -- Primeiro, verificar se a tabela existe
    IF EXISTS (SELECT FROM information_schema.tables WHERE table_schema = 'public' AND table_name = 'ingredients') THEN
        
        -- Se existe ficha_tecnica_id, renomear para ficha_id
        IF EXISTS (SELECT FROM information_schema.columns WHERE table_schema = 'public' AND table_name = 'ingredients' AND column_name = 'ficha_tecnica_id') THEN
            
            -- Se ficha_id já existe, remover ficha_tecnica_id
            IF EXISTS (SELECT FROM information_schema.columns WHERE table_schema = 'public' AND table_name = 'ingredients' AND column_name = 'ficha_id') THEN
                -- Copiar dados de ficha_tecnica_id para ficha_id se ficha_id estiver vazio
                UPDATE public.ingredients 
                SET ficha_id = ficha_tecnica_id 
                WHERE ficha_id IS NULL OR ficha_id = '';
                
                -- Remover coluna ficha_tecnica_id
                ALTER TABLE public.ingredients DROP COLUMN ficha_tecnica_id;
                RAISE NOTICE 'Coluna ficha_tecnica_id removida. Dados copiados para ficha_id.';
            ELSE
                -- Renomear ficha_tecnica_id para ficha_id
                ALTER TABLE public.ingredients RENAME COLUMN ficha_tecnica_id TO ficha_id;
                RAISE NOTICE 'Coluna ficha_tecnica_id renomeada para ficha_id.';
            END IF;
            
        ELSE
            -- Se não existe ficha_tecnica_id, verificar se ficha_id existe
            IF NOT EXISTS (SELECT FROM information_schema.columns WHERE table_schema = 'public' AND table_name = 'ingredients' AND column_name = 'ficha_id') THEN
                -- Criar coluna ficha_id
                ALTER TABLE public.ingredients ADD COLUMN ficha_id text NOT NULL DEFAULT '';
                RAISE NOTICE 'Coluna ficha_id criada.';
            ELSE
                RAISE NOTICE 'Coluna ficha_id já existe e está correta.';
            END IF;
        END IF;
        
    ELSE
        RAISE NOTICE 'Tabela ingredients não existe!';
    END IF;
END $$;

-- 3. Verificar estrutura final
SELECT 'ESTRUTURA FINAL:' as info;
SELECT column_name, data_type, is_nullable 
FROM information_schema.columns 
WHERE table_schema = 'public' 
  AND table_name = 'ingredients'
ORDER BY ordinal_position;

-- 4. Mostrar dados existentes
SELECT 'DADOS EXISTENTES:' as info;
SELECT COUNT(*) as total_ingredients FROM public.ingredients;

-- 5. Mostrar primeiros registros (se existirem)
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM public.ingredients LIMIT 1) THEN
        RAISE NOTICE 'Primeiros registros da tabela ingredients:';
    ELSE
        RAISE NOTICE 'Tabela ingredients está vazia.';
    END IF;
END $$;

SELECT * FROM public.ingredients LIMIT 10;