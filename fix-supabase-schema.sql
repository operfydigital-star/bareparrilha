-- Script para corrigir problemas de schema no Supabase
-- Execute este script no SQL Editor do Supabase

-- 1. Corrigir constraint NOT NULL na coluna image_url da tabela fichas_tecnicas
ALTER TABLE public.fichas_tecnicas 
ALTER COLUMN image_url DROP NOT NULL;

-- 2. Verificar se a tabela ingredients existe e adicionar coluna ficha_id
DO $$
BEGIN
    -- Verificar se a tabela ingredients existe
    IF EXISTS (SELECT FROM information_schema.tables WHERE table_schema = 'public' AND table_name = 'ingredients') THEN
        -- Verificar se a coluna ficha_id já existe
        IF NOT EXISTS (SELECT FROM information_schema.columns WHERE table_schema = 'public' AND table_name = 'ingredients' AND column_name = 'ficha_id') THEN
            -- Adicionar coluna ficha_id
            ALTER TABLE public.ingredients ADD COLUMN ficha_id text;
            
            -- Se existir coluna fichaId, copiar dados e depois remover
            IF EXISTS (SELECT FROM information_schema.columns WHERE table_schema = 'public' AND table_name = 'ingredients' AND column_name = 'fichaId') THEN
                UPDATE public.ingredients SET ficha_id = "fichaId";
                ALTER TABLE public.ingredients DROP COLUMN "fichaId";
            END IF;
        END IF;
    ELSE
        -- Criar tabela ingredients se não existir
        CREATE TABLE public.ingredients (
            id text PRIMARY KEY DEFAULT gen_random_uuid()::text,
            ficha_id text NOT NULL,
            name text NOT NULL,
            quantity text,
            unit text,
            created_at timestamptz DEFAULT now(),
            updated_at timestamptz DEFAULT now()
        );
    END IF;
END $$;

-- 3. Criar tabela passos se não existir
CREATE TABLE IF NOT EXISTS public.passos (
    id text PRIMARY KEY DEFAULT gen_random_uuid()::text,
    ficha_id text NOT NULL,
    step_index integer NOT NULL,
    description text NOT NULL,
    created_at timestamptz DEFAULT now(),
    updated_at timestamptz DEFAULT now()
);

-- 4. Verificar e ajustar outras tabelas necessárias
-- Tabela checklist_items
CREATE TABLE IF NOT EXISTS public.checklist_items (
    id text PRIMARY KEY DEFAULT gen_random_uuid()::text,
    category_id text NOT NULL,
    name text NOT NULL,
    checked boolean DEFAULT false,
    created_at timestamptz DEFAULT now(),
    updated_at timestamptz DEFAULT now()
);

-- Tabela shopping_list_items  
CREATE TABLE IF NOT EXISTS public.shopping_list_items (
    id text PRIMARY KEY DEFAULT gen_random_uuid()::text,
    category_id text NOT NULL,
    name text NOT NULL,
    quantity text,
    unit text,
    purchased boolean DEFAULT false,
    created_at timestamptz DEFAULT now(),
    updated_at timestamptz DEFAULT now()
);

-- 5. Verificar se fichas_tecnicas tem as colunas corretas
DO $$
BEGIN
    -- Renomear category para category_id se necessário
    IF EXISTS (SELECT FROM information_schema.columns WHERE table_schema = 'public' AND table_name = 'fichas_tecnicas' AND column_name = 'category') THEN
        IF NOT EXISTS (SELECT FROM information_schema.columns WHERE table_schema = 'public' AND table_name = 'fichas_tecnicas' AND column_name = 'category_id') THEN
            ALTER TABLE public.fichas_tecnicas RENAME COLUMN category TO category_id;
        END IF;
    END IF;
    
    -- Garantir que category_id existe
    IF NOT EXISTS (SELECT FROM information_schema.columns WHERE table_schema = 'public' AND table_name = 'fichas_tecnicas' AND column_name = 'category_id') THEN
        ALTER TABLE public.fichas_tecnicas ADD COLUMN category_id text;
    END IF;
END $$;

-- 6. Criar índices para melhor performance
CREATE INDEX IF NOT EXISTS idx_ingredients_ficha_id ON public.ingredients(ficha_id);
CREATE INDEX IF NOT EXISTS idx_passos_ficha_id ON public.passos(ficha_id);
CREATE INDEX IF NOT EXISTS idx_passos_step_index ON public.passos(ficha_id, step_index);
CREATE INDEX IF NOT EXISTS idx_checklist_items_category_id ON public.checklist_items(category_id);
CREATE INDEX IF NOT EXISTS idx_shopping_list_items_category_id ON public.shopping_list_items(category_id);

-- 7. Adicionar foreign key constraints (opcional, mas recomendado)
-- Descomente se quiser garantir integridade referencial
/*
ALTER TABLE public.ingredients 
ADD CONSTRAINT fk_ingredients_ficha_id 
FOREIGN KEY (ficha_id) REFERENCES public.fichas_tecnicas(id) ON DELETE CASCADE;

ALTER TABLE public.passos 
ADD CONSTRAINT fk_passos_ficha_id 
FOREIGN KEY (ficha_id) REFERENCES public.fichas_tecnicas(id) ON DELETE CASCADE;
*/

-- 8. Configurar RLS (Row Level Security) - Políticas permissivas para desenvolvimento
-- ATENÇÃO: Estas políticas são permissivas para desenvolvimento. Ajuste para produção!

-- Habilitar RLS nas tabelas
ALTER TABLE public.fichas_tecnicas ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ingredients ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.passos ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.checklist_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.shopping_list_items ENABLE ROW LEVEL SECURITY;

-- Políticas permissivas para desenvolvimento (permitir tudo para usuários anônimos)
DROP POLICY IF EXISTS "Allow all for fichas_tecnicas" ON public.fichas_tecnicas;
CREATE POLICY "Allow all for fichas_tecnicas" ON public.fichas_tecnicas FOR ALL USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "Allow all for ingredients" ON public.ingredients;
CREATE POLICY "Allow all for ingredients" ON public.ingredients FOR ALL USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "Allow all for passos" ON public.passos;
CREATE POLICY "Allow all for passos" ON public.passos FOR ALL USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "Allow all for checklist_items" ON public.checklist_items;
CREATE POLICY "Allow all for checklist_items" ON public.checklist_items FOR ALL USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "Allow all for shopping_list_items" ON public.shopping_list_items;
CREATE POLICY "Allow all for shopping_list_items" ON public.shopping_list_items FOR ALL USING (true) WITH CHECK (true);

-- Verificação final - Mostrar estrutura das tabelas
SELECT 
    table_name,
    column_name,
    data_type,
    is_nullable,
    column_default
FROM information_schema.columns 
WHERE table_schema = 'public' 
    AND table_name IN ('fichas_tecnicas', 'ingredients', 'passos', 'checklist_items', 'shopping_list_items')
ORDER BY table_name, ordinal_position;