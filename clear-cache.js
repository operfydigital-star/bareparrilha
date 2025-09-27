// Script para limpar cache e localStorage
// Execute este script no console do navegador (F12 > Console)

console.log('🧹 Iniciando limpeza de cache e localStorage...');

// 1. Limpar localStorage
localStorage.clear();
console.log('✅ localStorage limpo');

// 2. Limpar sessionStorage
sessionStorage.clear();
console.log('✅ sessionStorage limpo');

// 3. Limpar Service Worker cache
if ('serviceWorker' in navigator && 'caches' in window) {
    caches.keys().then(function(cacheNames) {
        return Promise.all(
            cacheNames.map(function(cacheName) {
                console.log('🗑️ Deletando cache:', cacheName);
                return caches.delete(cacheName);
            })
        );
    }).then(function() {
        console.log('✅ Todos os caches do Service Worker foram limpos');
        
        // 4. Desregistrar Service Worker
        navigator.serviceWorker.getRegistrations().then(function(registrations) {
            for(let registration of registrations) {
                registration.unregister();
                console.log('✅ Service Worker desregistrado');
            }
        });
        
        console.log('🎉 Limpeza completa! Recarregue a página (F5) para ver as mudanças.');
        console.log('💡 A aplicação agora carregará dados frescos do Supabase.');
        
    }).catch(function(error) {
        console.error('❌ Erro ao limpar caches:', error);
    });
} else {
    console.log('⚠️ Service Worker ou Cache API não disponível');
    console.log('🎉 localStorage limpo! Recarregue a página (F5).');
}