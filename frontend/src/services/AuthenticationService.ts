import axios from 'axios'
import { ref } from 'vue'

export interface User {
  id: string
  email: string
  name: string
  role: 'admin' | 'employee' | 'guest'
  status: 'active' | 'suspended' | 'banned'
}

export interface AuthState {
  user: User | null
  isAuthenticated: boolean
}

class AuthenticationService {
  private static instance: AuthenticationService
  private authState = ref<AuthState>({
    user: null,
    isAuthenticated: false,
  })

  private constructor() {
    this.initializeAuthState()
  }

  public static getInstance(): AuthenticationService {
    if (!AuthenticationService.instance) {
      AuthenticationService.instance = new AuthenticationService()
    }
    return AuthenticationService.instance
  }

  private initializeAuthState(): void {
    localStorage.removeItem('user')
    this.authState.value = {
      user: null,
      isAuthenticated: false,
    }
  }

  public async loginWithGoogle(credential: string): Promise<User> {
    try {
      const response = await axios.post(
        '/api/auth/google',
        {
          credential,
        },
        {
          headers: {
            'Content-Type': 'application/json',
          },
        },
      )

      if (!response.data || !response.data.user) {
        throw new Error('Invalid response from server')
      }

      const user = response.data.user

      this.authState.value = {
        user,
        isAuthenticated: true,
      }

      localStorage.setItem('user', JSON.stringify(user))
      return user
    } catch (error) {
      if (axios.isAxiosError(error)) {
        if (error.response?.status === 401) {
          throw new Error('Invalid Google credentials')
        }
        if (error.response?.status === 500) {
          throw new Error('Server error. Please try again later')
        }
        if (!error.response) {
          throw new Error('Network error. Please check your connection')
        }
      }
      throw new Error('Google authentication failed')
    }
  }

  public async login(email: string, password: string): Promise<User> {
    try {
      const response = await axios.post('/api/auth/login', {
        email,
        password
      })

      if (!response.data || !response.data.user) {
        throw new Error('Invalid response from server')
      }

      const user = response.data.user
      this.authState.value = {
        user,
        isAuthenticated: true
      }

      localStorage.setItem('user', JSON.stringify(user))
      return user
    } catch (error) {
      if (axios.isAxiosError(error)) {
        if (error.response?.status === 401) {
          throw new Error('Invalid credentials')
        }
        if (!error.response) {
          throw new Error('Network error. Please check your connection')
        }
      }
      throw new Error('Login failed')
    }
  }

  public async register(email: string, password: string, name: string): Promise<User> {
    try {
      const response = await axios.post('/api/auth/register', {
        email,
        password,
        name
      })

      if (!response.data || !response.data.user) {
        throw new Error('Invalid response from server')
      }

      const user = response.data.user
      this.authState.value = {
        user,
        isAuthenticated: true
      }

      localStorage.setItem('user', JSON.stringify(user))
      return user
    } catch (error) {
      if (axios.isAxiosError(error)) {
        if (error.response?.status === 409) {
          throw new Error('User already exists')
        }
        if (!error.response) {
          throw new Error('Network error. Please check your connection')
        }
      }
      throw new Error('Registration failed')
    }
  }

  public logout(): void {
    this.authState.value = {
      user: null,
      isAuthenticated: false,
    }
    localStorage.removeItem('user')
  }

  public getAuthState() {
    return this.authState
  }

  public isUserAuthenticated(): boolean {
    return this.authState.value.isAuthenticated
  }

  public getCurrentUser(): User | null {
    return this.authState.value.user
  }
}

export const authService = AuthenticationService.getInstance()