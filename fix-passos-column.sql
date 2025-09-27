-- Script para corrigir coluna 'text' na tabela passos
-- O código espera 'text' mas o schema criou 'description'

-- 1. Verificar se a coluna 'description' existe e renomear para 'text'
DO $$
BEGIN
    -- Se existe 'description', renomear para 'text'
    IF EXISTS (
        SELECT FROM information_schema.columns 
        WHERE table_schema = 'public' 
        AND table_name = 'passos' 
        AND column_name = 'description'
    ) THEN
        ALTER TABLE public.passos RENAME COLUMN description TO text;
        RAISE NOTICE 'Coluna "description" renomeada para "text" na tabela passos';
    END IF;
    
    -- Se não existe nem 'description' nem 'text', criar 'text'
    IF NOT EXISTS (
        SELECT FROM information_schema.columns 
        WHERE table_schema = 'public' 
        AND table_name = 'passos' 
        AND column_name = 'text'
    ) THEN
        ALTER TABLE public.passos ADD COLUMN text text NOT NULL DEFAULT '';
        RAISE NOTICE 'Coluna "text" criada na tabela passos';
    END IF;
END $$;

-- 2. Verificar estrutura final da tabela passos
SELECT 
    column_name,
    data_type,
    is_nullable,
    column_default
FROM information_schema.columns 
WHERE table_schema = 'public' 
AND table_name = 'passos'
ORDER BY ordinal_position;

-- 3. Verificar se há dados na tabela
SELECT COUNT(*) as total_passos FROM public.passos;

-- 4. Mostrar alguns registros se existirem
SELECT * FROM public.passos LIMIT 5;