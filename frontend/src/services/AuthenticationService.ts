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
    const storedUser = localStorage.getItem('user')
    if (storedUser) {
      try {
        const user = JSON.parse(storedUser)
        this.authState.value = {
          user,
          isAuthenticated: true,
        }
      } catch (error) {
        console.error('Failed to parse stored user data:', error)
        localStorage.removeItem('user')
        this.authState.value = {
          user: null,
          isAuthenticated: false,
        }
      }
    } else {
      this.authState.value = {
        user: null,
        isAuthenticated: false,
      }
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

  public logout(): void {
    this.authState.value = {
      user: null,
      isAuthenticated: false,
    }
    localStorage.removeItem('user')
  }

  public isUserAuthenticated(): boolean {
    return this.authState.value.isAuthenticated
  }

  public getUser(): User | null {
    return this.authState.value.user
  }
}

export const authService = AuthenticationService.getInstance()
