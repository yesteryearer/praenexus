import { NavigationGuardNext, RouteLocationNormalized } from 'vue-router'
import { authService } from '@/services/AuthenticationService'

export const authGuard = (
  to: RouteLocationNormalized,
  from: RouteLocationNormalized,
  next: NavigationGuardNext,
) => {
  const isAuthenticated = authService.isUserAuthenticated()
  const isAuthRoute = to.meta.requiresAuth

  if (isAuthRoute && !isAuthenticated) {
    next({ name: 'login' })
  } else if (to.name === 'login' && isAuthenticated) {
    next({ name: 'home' })
  } else {
    next()
  }
}
