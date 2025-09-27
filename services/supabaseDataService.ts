import { supabase } from '../supabaseConfig';
import { Category, type CategoryData, type FichaTecnica, type Ingredient, type CheckListItem, type ShoppingListItem } from '../types';

// Tabelas esperadas no Supabase:
// - fichas_tecnicas(id, category, title, subcategory, image_url)
// - ingredientes(id, ficha_id, name, quantity, unit)
// - passos(id, ficha_id, step_index, text)
// - checklist_items(id, category, text, completed)
// - shopping_list_items(id, category, name, quantity, acquired)

export class SupabaseDataService {
  private static readonly TABLE_FICHAS = 'fichas_tecnicas';
  private static readonly TABLE_INGREDIENTS = 'ingredients';
  private static readonly TABLE_PASSOS = 'passos';
  private static readonly TABLE_CHECKLIST = 'checklist_items';
  private static readonly TABLE_SHOPPING = 'shopping_list_items';

  // Carrega todos os dados de uma categoria
  static async fetchCategoryData(category: Category): Promise<CategoryData> {
    // Fichas técnicas
    const { data: fichasRows, error: fichasErr } = await supabase
      .from(this.TABLE_FICHAS)
      .select('*')
      .eq('category_id', category);
    if (fichasErr) throw fichasErr;

    const fichasIds = (fichasRows || []).map((f: any) => f.id);

    // Ingredientes das fichas
    let ingredientesMap: Record<string, Ingredient[]> = {};
    if (fichasIds.length > 0) {
      let ingRows: any[] = [];
      const { data, error } = await supabase
        .from(this.TABLE_INGREDIENTS)
        .select('*')
        .in('ficha_id', fichasIds);
      if (error) throw error;
      ingRows = data || [];
      (ingRows || []).forEach((row: any) => {
        const ing: Ingredient = {
          id: row.id,
          name: row.name,
          quantity: row.quantity,
          unit: row.unit,
        };
        const fk = row.ficha_id; // padronizado em ficha_id
        if (!fk) return;
        ingredientesMap[fk] = ingredientesMap[fk] || [];
        ingredientesMap[fk].push(ing);
      });
    }

    // Passos das fichas
    let passosMap: Record<string, string[]> = {};
    if (fichasIds.length > 0) {
      const { data: passosRows, error: passosErr } = await supabase
        .from(this.TABLE_PASSOS)
        .select('*')
        .in('ficha_id', fichasIds)
        .order('step_index', { ascending: true });
      if (passosErr) throw passosErr;
      (passosRows || []).forEach((row: any) => {
        passosMap[row.ficha_id] = passosMap[row.ficha_id] || [];
        passosMap[row.ficha_id].push(row.text);
      });
    }

    const fichas: FichaTecnica[] = (fichasRows || []).map((row: any) => ({
      id: row.id,
      title: row.title,
      subcategory: row.subcategory ?? undefined,
      imageUrl: row.image_url || '',
      ingredients: ingredientesMap[row.id] || [],
      steps: passosMap[row.id] || [],
    }));

    // Checklist
    const { data: clRows, error: clErr } = await supabase
      .from(this.TABLE_CHECKLIST)
      .select('*')
      .eq('category_id', category);
    if (clErr) throw clErr;
    const checklist: CheckListItem[] = (clRows || []).map((row: any) => ({
      id: row.id,
      text: row.text,
      completed: !!row.completed,
    }));

    // Shopping list
    const { data: slRows, error: slErr } = await supabase
      .from(this.TABLE_SHOPPING)
      .select('*')
      .eq('category_id', category);
    if (slErr) throw slErr;
    const shoppingList: ShoppingListItem[] = (slRows || []).map((row: any) => ({
      id: row.id,
      name: row.name,
      quantity: row.quantity,
      acquired: !!row.acquired,
    }));

    return { fichas, checklist, shoppingList };
  }

  // CRUD Fichas Técnicas
  static async createFicha(category: Category, ficha: FichaTecnica): Promise<void> {
    const { error } = await supabase.from(this.TABLE_FICHAS).insert({
      id: ficha.id,
      category_id: category,
      title: ficha.title,
      subcategory: ficha.subcategory || null,
      image_url: ficha.imageUrl || null,
    });
    if (error) throw error;
    // Inserir ingredientes
    for (const ing of ficha.ingredients) {
      await this.addIngredient(ficha.id, ing);
    }
    // Inserir passos
    ficha.steps.forEach(async (text, idx) => {
      await this.addStep(ficha.id, text, idx);
    });
  }

  static async updateFichaTitle(fichaId: string, title: string): Promise<void> {
    const { error } = await supabase.from(this.TABLE_FICHAS).update({ title }).eq('id', fichaId);
    if (error) throw error;
  }
  static async updateFichaSubcategory(fichaId: string, subcategory: string): Promise<void> {
    const { error } = await supabase.from(this.TABLE_FICHAS).update({ subcategory }).eq('id', fichaId);
    if (error) throw error;
  }
  static async updateFichaImage(fichaId: string, imageUrl: string): Promise<void> {
    const { error } = await supabase.from(this.TABLE_FICHAS).update({ image_url: imageUrl }).eq('id', fichaId);
    if (error) throw error;
  }
  static async deleteFicha(fichaId: string): Promise<void> {
    // Remover ingredientes e passos vinculados
    const { error: ingErr } = await supabase.from(this.TABLE_INGREDIENTS).delete().eq('ficha_id', fichaId);
    if (ingErr) throw ingErr;
    const { error: passosErr } = await supabase.from(this.TABLE_PASSOS).delete().eq('ficha_id', fichaId);
    if (passosErr) throw passosErr;
    const { error } = await supabase.from(this.TABLE_FICHAS).delete().eq('id', fichaId);
    if (error) throw error;
  }

  // CRUD Ingredientes
  static async addIngredient(fichaId: string, ingredient: Omit<Ingredient, 'id'> & { id?: string }): Promise<Ingredient> {
    const id = ingredient.id || `ing-${Date.now()}-${Math.random().toString(16).slice(2)}`;
    const { error } = await supabase.from(this.TABLE_INGREDIENTS).insert({
      id,
      ficha_id: fichaId,
      name: ingredient.name,
      quantity: ingredient.quantity,
      unit: ingredient.unit,
    });
    if (error) throw error;
    return { id, ...ingredient } as Ingredient;
  }
  static async updateIngredient(ingredientId: string, ingredient: Omit<Ingredient, 'id'>): Promise<void> {
    const { error } = await supabase.from(this.TABLE_INGREDIENTS).update({
      name: ingredient.name,
      quantity: ingredient.quantity,
      unit: ingredient.unit,
    }).eq('id', ingredientId);
    if (error) throw error;
  }
  static async deleteIngredient(ingredientId: string): Promise<void> {
    const { error } = await supabase.from(this.TABLE_INGREDIENTS).delete().eq('id', ingredientId);
    if (error) throw error;
  }

  // CRUD Passos
  static async addStep(fichaId: string, text: string, index?: number): Promise<void> {
    // Se não informado, calcular próximo índice
    let step_index = index ?? 0;
    if (index === undefined) {
      const { data, error } = await supabase.from(this.TABLE_PASSOS).select('step_index').eq('ficha_id', fichaId).order('step_index', { ascending: false }).limit(1);
      if (error) throw error;
      step_index = (data?.[0]?.step_index ?? -1) + 1;
    }
    const { error: insertErr } = await supabase.from(this.TABLE_PASSOS).insert({ id: `step-${Date.now()}-${Math.random().toString(16).slice(2)}`, ficha_id: fichaId, text, step_index });
    if (insertErr) throw insertErr;
  }
  static async updateStep(fichaId: string, stepIndex: number, text: string): Promise<void> {
    const { error } = await supabase.from(this.TABLE_PASSOS).update({ text }).eq('ficha_id', fichaId).eq('step_index', stepIndex);
    if (error) throw error;
  }
  static async deleteStep(fichaId: string, stepIndex: number): Promise<void> {
    const { error } = await supabase.from(this.TABLE_PASSOS).delete().eq('ficha_id', fichaId).eq('step_index', stepIndex);
    if (error) throw error;
    // Compactar índices pode ser feito futuramente
  }

  // CRUD Checklist
  static async addChecklistItem(category: Category, item: Omit<CheckListItem, 'id'> & { id?: string }): Promise<CheckListItem> {
    const id = item.id || `cl-${Date.now()}-${Math.random().toString(16).slice(2)}`;
    const { error } = await supabase.from(this.TABLE_CHECKLIST).insert({ id, category_id: category, text: item.text, completed: !!item.completed });
    if (error) throw error;
    return { id, ...item } as CheckListItem;
  }
  static async toggleChecklistItem(id: string, completed: boolean): Promise<void> {
    const { error } = await supabase.from(this.TABLE_CHECKLIST).update({ completed }).eq('id', id);
    if (error) throw error;
  }
  static async deleteChecklistItem(id: string): Promise<void> {
    const { error } = await supabase.from(this.TABLE_CHECKLIST).delete().eq('id', id);
    if (error) throw error;
  }
  static async updateChecklistItem(id: string, text: string): Promise<void> {
    const { error } = await supabase.from(this.TABLE_CHECKLIST).update({ text }).eq('id', id);
    if (error) throw error;
  }

  // CRUD Shopping List
  static async addShoppingListItem(category: Category, item: Omit<ShoppingListItem, 'id'> & { id?: string }): Promise<ShoppingListItem> {
    const id = item.id || `sl-${Date.now()}-${Math.random().toString(16).slice(2)}`;
    const { error } = await supabase.from(this.TABLE_SHOPPING).insert({ id, category_id: category, name: item.name, quantity: item.quantity, acquired: !!item.acquired });
    if (error) throw error;
    return { id, ...item } as ShoppingListItem;
  }
  static async toggleShoppingListItem(id: string, acquired: boolean): Promise<void> {
    const { error } = await supabase.from(this.TABLE_SHOPPING).update({ acquired }).eq('id', id);
    if (error) throw error;
  }
  static async deleteShoppingListItem(id: string): Promise<void> {
    const { error } = await supabase.from(this.TABLE_SHOPPING).delete().eq('id', id);
    if (error) throw error;
  }
  static async updateShoppingListItem(id: string, name: string, quantity: string): Promise<void> {
    const { error } = await supabase.from(this.TABLE_SHOPPING).update({ name, quantity }).eq('id', id);
    if (error) throw error;
  }
}