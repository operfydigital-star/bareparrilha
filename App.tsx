
import React, { useState, useEffect } from 'react';
import { Sidebar } from './components/Sidebar';
import MainContent from './components/MainContent';
import LoginPage from './components/LoginPage';
import { CATEGORIES } from './constants';
import { mockData } from './mockData';
import { Category, type CategoryData, type FichaTecnica, type Ingredient, type CheckListItem, type ShoppingListItem } from './types';
import { MenuIcon } from './components/icons/MenuIcon';
import { ImageService } from './services/imageService';
import { SupabaseDataService } from './services/supabaseDataService';

function App() {
    const [isAuthenticated, setIsAuthenticated] = useState<boolean>(() => {
        return localStorage.getItem('isAuthenticated') === 'true';
    });

    const [data, setData] = useState<Record<Category, CategoryData>>(() => {
        const savedData = localStorage.getItem('appData');
        return savedData ? JSON.parse(savedData) : mockData;
    });

    const [selectedCategory, setSelectedCategory] = useState<Category>(CATEGORIES[0].id);
    const [isSidebarOpen, setSidebarOpen] = useState(false);

    useEffect(() => {
        localStorage.setItem('appData', JSON.stringify(data));
    }, [data]);

    // Verificar autenticação no carregamento
    useEffect(() => {
        const authStatus = localStorage.getItem('isAuthenticated');
        setIsAuthenticated(authStatus === 'true');
        
        // Bucket deve ser criado manualmente no Supabase; não criar via cliente (RLS)
        // if (authStatus === 'true') {
        //     ImageService.ensureBucketExists().catch(console.error);
        // }
    }, []);

    // Carregar dados do Supabase quando autenticado
    useEffect(() => {
        if (!isAuthenticated) return;
        (async () => {
            try {
                const results = await Promise.all(CATEGORIES.map(c => SupabaseDataService.fetchCategoryData(c.id)));
                const newData: Record<Category, CategoryData> = {} as any;
                CATEGORIES.forEach((c, idx) => { newData[c.id] = results[idx]; });
                setData(newData);
                console.log('Dados carregados do Supabase com sucesso.');
            } catch (err) {
                console.error('Erro ao carregar dados do Supabase:', err);
            }
        })();
    }, [isAuthenticated]);

    // Código de criação automática da ficha 'eder fff' removido
    // para permitir que ela seja deletada permanentemente

    const handleLogout = () => {
        localStorage.removeItem('isAuthenticated');
        localStorage.removeItem('userEmail');
        setIsAuthenticated(false);
    };

    // Se não estiver autenticado, mostrar página de login
    if (!isAuthenticated) {
        return <LoginPage onLogin={() => setIsAuthenticated(true)} />;
    }

    const currentCategoryInfo = CATEGORIES.find(c => c.id === selectedCategory)!;
    const currentCategoryData = data[selectedCategory];

    const updateCategoryData = (categoryId: Category, updates: Partial<CategoryData>) => {
        setData(prevData => ({
            ...prevData,
            [categoryId]: {
                ...prevData[categoryId],
                ...updates
            }
        }));
    };

    // Ficha Técnica Handlers
    const handleSaveNewFicha = async (newFichaData: Omit<FichaTecnica, 'id'>) => {
        const newFicha: FichaTecnica = {
            ...newFichaData,
            id: `ficha-${Date.now()}`
        };
        try {
            await SupabaseDataService.createFicha(selectedCategory, newFicha);
            const updatedFichas = [...currentCategoryData.fichas, newFicha];
            updateCategoryData(selectedCategory, { fichas: updatedFichas });
        } catch (err) {
            console.error('Erro ao criar ficha no Supabase:', err);
        }
    };

    const handleDeleteFicha = async (fichaId: string) => {
        try {
            await SupabaseDataService.deleteFicha(fichaId);
            const updatedFichas = currentCategoryData.fichas.filter(f => f.id !== fichaId);
            updateCategoryData(selectedCategory, { fichas: updatedFichas });
        } catch (err) {
            console.error('Erro ao excluir ficha no Supabase:', err);
        }
    };
    
    const updateFicha = (fichaId: string, updates: Partial<FichaTecnica>) => {
        const updatedFichas = currentCategoryData.fichas.map(f =>
            f.id === fichaId ? { ...f, ...updates } : f
        );
        updateCategoryData(selectedCategory, { fichas: updatedFichas });
    };

    const handleUpdateFichaTitle = async (fichaId: string, newTitle: string) => {
        try {
            await SupabaseDataService.updateFichaTitle(fichaId, newTitle);
            updateFicha(fichaId, { title: newTitle });
        } catch (err) {
            console.error('Erro ao atualizar título da ficha no Supabase:', err);
        }
    };
    const handleUpdateFichaSubcategory = async (fichaId: string, newSubcategory: string) => {
        try {
            await SupabaseDataService.updateFichaSubcategory(fichaId, newSubcategory);
            updateFicha(fichaId, { subcategory: newSubcategory });
        } catch (err) {
            console.error('Erro ao atualizar subcategoria da ficha no Supabase:', err);
        }
    };
    const handleUpdateFichaImage = async (fichaId: string, imageUrl: string) => {
        try {
            await SupabaseDataService.updateFichaImage(fichaId, imageUrl);
            updateFicha(fichaId, { imageUrl });
        } catch (err) {
            console.error('Erro ao atualizar imagem da ficha no Supabase:', err);
        }
    };

    // Ingredient Handlers
    const handleAddIngredient = async (fichaId: string, newIngredientData: Omit<Ingredient, 'id'>) => {
        try {
            const inserted = await SupabaseDataService.addIngredient(fichaId, newIngredientData);
            const ficha = currentCategoryData.fichas.find(f => f.id === fichaId);
            if (ficha) {
                const updatedIngredients = [...ficha.ingredients, inserted];
                updateFicha(fichaId, { ingredients: updatedIngredients });
            }
        } catch (err) {
            console.error('Erro ao adicionar ingrediente no Supabase:', err);
        }
    };

    const handleUpdateIngredient = async (fichaId: string, ingredientId: string, updatedIngredient: Omit<Ingredient, 'id'>) => {
        try {
            await SupabaseDataService.updateIngredient(ingredientId, updatedIngredient);
            const ficha = currentCategoryData.fichas.find(f => f.id === fichaId);
            if (ficha) {
                const updatedIngredients = ficha.ingredients.map(ing => 
                    ing.id === ingredientId ? { id: ing.id, ...updatedIngredient } : ing
                );
                updateFicha(fichaId, { ingredients: updatedIngredients });
            }
        } catch (err) {
            console.error('Erro ao atualizar ingrediente no Supabase:', err);
        }
    };
    
    const handleDeleteIngredient = async (fichaId: string, ingredientId: string) => {
        try {
            await SupabaseDataService.deleteIngredient(ingredientId);
            const ficha = currentCategoryData.fichas.find(f => f.id === fichaId);
            if (ficha) {
                const updatedIngredients = ficha.ingredients.filter(ing => ing.id !== ingredientId);
                updateFicha(fichaId, { ingredients: updatedIngredients });
            }
        } catch (err) {
            console.error('Erro ao excluir ingrediente no Supabase:', err);
        }
    };

    // Step Handlers
    const handleAddStep = async (fichaId: string, newStep: string) => {
        try {
            await SupabaseDataService.addStep(fichaId, newStep);
            const ficha = currentCategoryData.fichas.find(f => f.id === fichaId);
            if (ficha) {
                updateFicha(fichaId, { steps: [...ficha.steps, newStep] });
            }
        } catch (err) {
            console.error('Erro ao adicionar passo no Supabase:', err);
        }
    };

    const handleUpdateStep = async (fichaId: string, stepIndex: number, updatedStep: string) => {
        try {
            await SupabaseDataService.updateStep(fichaId, stepIndex, updatedStep);
            const ficha = currentCategoryData.fichas.find(f => f.id === fichaId);
            if (ficha) {
                const updatedSteps = [...ficha.steps];
                updatedSteps[stepIndex] = updatedStep;
                updateFicha(fichaId, { steps: updatedSteps });
            }
        } catch (err) {
            console.error('Erro ao atualizar passo no Supabase:', err);
        }
    };

    const handleDeleteStep = async (fichaId: string, stepIndex: number) => {
        try {
            await SupabaseDataService.deleteStep(fichaId, stepIndex);
            const ficha = currentCategoryData.fichas.find(f => f.id === fichaId);
            if (ficha) {
                const updatedSteps = ficha.steps.filter((_, index) => index !== stepIndex);
                updateFicha(fichaId, { steps: updatedSteps });
            }
        } catch (err) {
            console.error('Erro ao excluir passo no Supabase:', err);
        }
    };

    // Checklist Handlers
    const handleAddChecklistItem = async (text: string) => {
        const item = { text, completed: false };
        try {
            const inserted = await SupabaseDataService.addChecklistItem(selectedCategory, item);
            updateCategoryData(selectedCategory, { checklist: [...currentCategoryData.checklist, inserted] });
        } catch (err) {
            console.error('Erro ao adicionar item de checklist no Supabase:', err);
        }
    };

    const handleToggleChecklistItem = async (id: string) => {
        const current = currentCategoryData.checklist.find(i => i.id === id);
        if (!current) return;
        const newCompleted = !current.completed;
        try {
            await SupabaseDataService.toggleChecklistItem(id, newCompleted);
            const updatedChecklist = currentCategoryData.checklist.map(item =>
                item.id === id ? { ...item, completed: newCompleted } : item
            );
            updateCategoryData(selectedCategory, { checklist: updatedChecklist });
        } catch (err) {
            console.error('Erro ao alternar item de checklist no Supabase:', err);
        }
    };

    const handleDeleteChecklistItem = async (id: string) => {
        try {
            await SupabaseDataService.deleteChecklistItem(id);
            const updatedChecklist = currentCategoryData.checklist.filter(item => item.id !== id);
            updateCategoryData(selectedCategory, { checklist: updatedChecklist });
        } catch (err) {
            console.error('Erro ao excluir item de checklist no Supabase:', err);
        }
    };
    
    const handleUpdateChecklistItem = async (id: string, text: string) => {
        try {
            await SupabaseDataService.updateChecklistItem(id, text);
            const updatedChecklist = currentCategoryData.checklist.map(item =>
                item.id === id ? { ...item, text } : item
            );
            updateCategoryData(selectedCategory, { checklist: updatedChecklist });
        } catch (err) {
            console.error('Erro ao atualizar item de checklist no Supabase:', err);
        }
    };

    // Shopping List Handlers
    const handleAddShoppingListItem = async (name: string, quantity: string) => {
        const item = { name, quantity, acquired: false };
        try {
            const inserted = await SupabaseDataService.addShoppingListItem(selectedCategory, item);
            updateCategoryData(selectedCategory, { shoppingList: [...currentCategoryData.shoppingList, inserted] });
        } catch (err) {
            console.error('Erro ao adicionar item na lista de compras no Supabase:', err);
        }
    };

    const handleToggleShoppingListItem = async (id: string) => {
        const current = currentCategoryData.shoppingList.find(i => i.id === id);
        if (!current) return;
        const newAcquired = !current.acquired;
        try {
            await SupabaseDataService.toggleShoppingListItem(id, newAcquired);
            const updatedList = currentCategoryData.shoppingList.map(item =>
                item.id === id ? { ...item, acquired: newAcquired } : item
            );
            updateCategoryData(selectedCategory, { shoppingList: updatedList });
        } catch (err) {
            console.error('Erro ao alternar item na lista de compras no Supabase:', err);
        }
    };

    const handleDeleteShoppingListItem = async (id: string) => {
        try {
            await SupabaseDataService.deleteShoppingListItem(id);
            const updatedList = currentCategoryData.shoppingList.filter(item => item.id !== id);
            updateCategoryData(selectedCategory, { shoppingList: updatedList });
        } catch (err) {
            console.error('Erro ao excluir item na lista de compras no Supabase:', err);
        }
    };
    
    const handleUpdateShoppingListItem = async (id: string, name: string, quantity: string) => {
        try {
            await SupabaseDataService.updateShoppingListItem(id, name, quantity);
            const updatedList = currentCategoryData.shoppingList.map(item =>
                item.id === id ? { ...item, name, quantity } : item
            );
            updateCategoryData(selectedCategory, { shoppingList: updatedList });
        } catch (err) {
            console.error('Erro ao atualizar item na lista de compras no Supabase:', err);
        }
    };

    return (
        <div className="flex h-screen bg-gray-100 font-sans">
            <Sidebar 
                categories={CATEGORIES}
                selectedCategory={selectedCategory}
                onSelectCategory={setSelectedCategory}
                isSidebarOpen={isSidebarOpen}
                setSidebarOpen={setSidebarOpen}
                onLogout={handleLogout}
            />
            <div className="flex-1 flex flex-col overflow-hidden">
                <header className="flex justify-between items-center p-4 bg-white/50 backdrop-blur-md border-b border-gray-200/50">
                    <div className="flex items-center">
                        <button onClick={() => setSidebarOpen(!isSidebarOpen)} className="text-gray-500 mr-4 lg:hidden">
                            <MenuIcon className="h-6 w-6" />
                        </button>
                        <h1 className="text-2xl font-bold text-gray-800">{currentCategoryInfo?.name || 'Categoria'}</h1>
                    </div>
                </header>
                <main className="flex-1 overflow-x-hidden overflow-y-auto bg-gray-100 p-4 sm:p-6">
                    <MainContent
                        categoryInfo={currentCategoryInfo || CATEGORIES[0]}
                        data={currentCategoryData}
                        onSaveNewFicha={handleSaveNewFicha}
                        onDeleteFicha={handleDeleteFicha}
                        onUpdateFichaTitle={handleUpdateFichaTitle}
                        onUpdateFichaSubcategory={handleUpdateFichaSubcategory}
                        onUpdateFichaImage={handleUpdateFichaImage}
                        onAddIngredient={handleAddIngredient}
                        onUpdateIngredient={handleUpdateIngredient}
                        onDeleteIngredient={handleDeleteIngredient}
                        onAddStep={handleAddStep}
                        onUpdateStep={handleUpdateStep}
                        onDeleteStep={handleDeleteStep}
                        onAddChecklistItem={handleAddChecklistItem}
                        onToggleChecklistItem={handleToggleChecklistItem}
                        onDeleteChecklistItem={handleDeleteChecklistItem}
                        onUpdateChecklistItem={handleUpdateChecklistItem}
                        onAddShoppingListItem={handleAddShoppingListItem}
                        onToggleShoppingListItem={handleToggleShoppingListItem}
                        onDeleteShoppingListItem={handleDeleteShoppingListItem}
                        onUpdateShoppingListItem={handleUpdateShoppingListItem}
                    />
                </main>
            </div>
        </div>
    );
}

export default App;
