<template>
  <div class="min-h-screen bg-gray-50">
    <nav class="bg-white shadow">
      <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div class="flex justify-between h-16">
          <div class="flex items-center">
            <h1 class="text-xl font-semibold">Sistema de Solicitudes</h1>
          </div>
          
          <div class="flex items-center space-x-4">
            <span class="text-sm text-gray-700">
              Hola, {{ authStore.user?.firstName }}
            </span>
            <span class="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium"
                  :class="roleClasses">
              {{ roleText }}
            </span>
            <button
              @click="handleLogout"
              class="text-gray-400 hover:text-gray-500"
            >
              Cerrar Sesión
            </button>
          </div>
        </div>
      </div>
    </nav>

    <main class="max-w-7xl mx-auto py-6 sm:px-6 lg:px-8">
      <div class="px-4 py-6 sm:px-0">
        <div class="border-4 border-dashed border-gray-200 rounded-lg h-96 p-8">
          <div class="text-center">
            <h2 class="text-2xl font-bold text-gray-900 mb-4">
              ¡Bienvenido al Dashboard!
            </h2>
            <p class="text-gray-600 mb-8">
              Tu rol: <strong>{{ roleText }}</strong>
            </p>
            
            <div class="space-y-4">
              <router-link
                to="/profile"
                class="inline-block bg-indigo-600 text-white px-6 py-3 rounded-md hover:bg-indigo-700 transition-colors"
              >
                Ver Perfil
              </router-link>
              
              <div class="mt-4">
                <router-link
                  v-if="authStore.isClient"
                  to="/client"
                  class="inline-block bg-green-600 text-white px-6 py-3 rounded-md hover:bg-green-700 transition-colors"
                >
                  Panel de Cliente
                </router-link>
                
                <router-link
                  v-if="authStore.isSupplier"
                  to="/supplier"
                  class="inline-block bg-blue-600 text-white px-6 py-3 rounded-md hover:bg-blue-700 transition-colors"
                >
                  Panel de Proveedor
                </router-link>
              </div>
            </div>
          </div>
        </div>
      </div>
    </main>
  </div>
</template>

<script setup>
import { computed } from 'vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '../stores/auth'

const router = useRouter()
const authStore = useAuthStore()

const roleText = computed(() => {
  return authStore.userRole === 'client' ? 'Cliente' : 'Proveedor'
})

const roleClasses = computed(() => {
  return authStore.userRole === 'client' 
    ? 'bg-green-100 text-green-800'
    : 'bg-blue-100 text-blue-800'
})

const handleLogout = async () => {
  await authStore.logout()
  router.push('/login')
}
</script>