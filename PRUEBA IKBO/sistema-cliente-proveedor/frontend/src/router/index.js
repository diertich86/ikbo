import { createRouter, createWebHistory } from 'vue-router'
import { useAuthStore } from '../stores/auth'

const routes = [
  {
    path: '/',
    name: 'Home',
    component: () => import('../views/Home.vue'),
    meta: { requiresAuth: true }
  },
  {
    path: '/login',
    name: 'Login',
    component: () => import('../views/Login.vue'),
    meta: { guest: true }
  },
  {
    path: '/register',
    name: 'Register',
    component: () => import('../views/Register.vue'),
    meta: { guest: true }
  },
  {
    path: '/dashboard',
    name: 'Dashboard',
    component: () => import('../views/Dashboard.vue'),
    meta: { requiresAuth: true }
  },
  {
    path: '/profile',
    name: 'Profile',
    component: () => import('../views/Profile.vue'),
    meta: { requiresAuth: true }
  },
  {
    path: '/client',
    name: 'ClientDashboard',
    component: () => import('../views/ClientDashboard.vue'),
    meta: { requiresAuth: true, role: 'client' }
  },
  {
    path: '/supplier',
    name: 'SupplierDashboard',
    component: () => import('../views/SupplierDashboard.vue'),
    meta: { requiresAuth: true, role: 'supplier' }
  }
]

const router = createRouter({
  history: createWebHistory(),
  routes
})

// Guards de navegación
router.beforeEach(async (to, from, next) => {
  const authStore = useAuthStore()
  
  // Inicializar auth si hay token
  if (authStore.isAuthenticated && !authStore.user) {
    await authStore.initializeAuth()
  }

  // Rutas que requieren autenticación
  if (to.meta.requiresAuth) {
    if (!authStore.isAuthenticated) {
      next('/login')
      return
    }

    // Verificar rol específico
    if (to.meta.role && authStore.userRole !== to.meta.role) {
      next('/dashboard')
      return
    }
  }

  // Rutas para invitados (no autenticados)
  if (to.meta.guest && authStore.isAuthenticated) {
    next('/dashboard')
    return
  }

  next()
})

export default router