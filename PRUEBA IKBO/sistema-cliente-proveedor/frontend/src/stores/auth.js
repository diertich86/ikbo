import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import axios from 'axios'

const API_URL = import.meta.env.VITE_API_URL || 'http://localhost:5000/api'

// Configurar axios
axios.defaults.baseURL = API_URL
axios.defaults.timeout = 10000

export const useAuthStore = defineStore('auth', () => {
  // Estado
  const user = ref(null)
  const accessToken = ref(localStorage.getItem('accessToken'))
  const refreshToken = ref(localStorage.getItem('refreshToken'))
  const loading = ref(false)
  const error = ref(null)

  // Getters
  const isAuthenticated = computed(() => !!accessToken.value)
  const userRole = computed(() => user.value?.role)
  const isClient = computed(() => userRole.value === 'client')
  const isSupplier = computed(() => userRole.value === 'supplier')

  // Configurar interceptors de axios
  const setupInterceptors = () => {
    // Request interceptor - agregar token
    axios.interceptors.request.use(
      (config) => {
        if (accessToken.value) {
          config.headers.Authorization = `Bearer ${accessToken.value}`
        }
        return config
      },
      (error) => Promise.reject(error)
    )

    // Response interceptor - manejar token expirado
    axios.interceptors.response.use(
      (response) => response,
      async (error) => {
        const originalRequest = error.config

        if (error.response?.status === 401 && !originalRequest._retry) {
          originalRequest._retry = true

          if (refreshToken.value) {
            try {
              const response = await axios.post('/auth/refresh', {
                refreshToken: refreshToken.value
              })
              
              const { accessToken: newAccessToken } = response.data
              setTokens(newAccessToken, refreshToken.value)
              
              // Reintentar request original
              originalRequest.headers.Authorization = `Bearer ${newAccessToken}`
              return axios(originalRequest)
            } catch (refreshError) {
              await logout()
              window.location.href = '/login'
            }
          } else {
            await logout()
            window.location.href = '/login'
          }
        }

        return Promise.reject(error)
      }
    )
  }

  // Acciones
  const setTokens = (access, refresh) => {
    accessToken.value = access
    refreshToken.value = refresh
    localStorage.setItem('accessToken', access)
    localStorage.setItem('refreshToken', refresh)
  }

  const clearTokens = () => {
    accessToken.value = null
    refreshToken.value = null
    localStorage.removeItem('accessToken')
    localStorage.removeItem('refreshToken')
  }

  const register = async (userData) => {
    try {
      loading.value = true
      error.value = null

      const response = await axios.post('/auth/register', userData)
      const { user: userData, accessToken: access, refreshToken: refresh } = response.data

      user.value = userData
      setTokens(access, refresh)

      return response.data
    } catch (err) {
      error.value = err.response?.data?.error || 'Error en el registro'
      throw err
    } finally {
      loading.value = false
    }
  }

  const login = async (credentials) => {
    try {
      loading.value = true
      error.value = null

      const response = await axios.post('/auth/login', credentials)
      const { user: userData, accessToken: access, refreshToken: refresh } = response.data

      user.value = userData
      setTokens(access, refresh)

      return response.data
    } catch (err) {
      error.value = err.response?.data?.error || 'Error en el login'
      throw err
    } finally {
      loading.value = false
    }
  }

  const logout = async () => {
    try {
      if (refreshToken.value) {
        await axios.post('/auth/logout', { refreshToken: refreshToken.value })
      }
    } catch (err) {
      console.error('Error en logout:', err)
    } finally {
      user.value = null
      clearTokens()
    }
  }

  const fetchProfile = async () => {
    try {
      const response = await axios.get('/users/profile')
      user.value = response.data.user
      return response.data.user
    } catch (err) {
      console.error('Error obteniendo perfil:', err)
      throw err
    }
  }

  const updateProfile = async (profileData) => {
    try {
      loading.value = true
      const response = await axios.put('/users/profile', profileData)
      user.value = response.data.user
      return response.data
    } catch (err) {
      error.value = err.response?.data?.error || 'Error actualizando perfil'
      throw err
    } finally {
      loading.value = false
    }
  }

  const initializeAuth = async () => {
    if (accessToken.value && !user.value) {
      try {
        await fetchProfile()
      } catch (err) {
        clearTokens()
      }
    }
  }

  // Inicializar interceptors
  setupInterceptors()

  return {
    // Estado
    user,
    loading,
    error,
    // Getters
    isAuthenticated,
    userRole,
    isClient,
    isSupplier,
    // Acciones
    register,
    login,
    logout,
    fetchProfile,
    updateProfile,
    initializeAuth
  }
})